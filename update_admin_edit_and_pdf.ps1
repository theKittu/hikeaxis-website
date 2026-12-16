$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

# 1. Re-apply setup_catalog_viewer.ps1 if it exists so /catalog/:slug & View Syllabus PDF buttons are active
if (Test-Path "setup_catalog_viewer.ps1") {
    Write-Host "Re-applying setup_catalog_viewer.ps1..." -ForegroundColor Cyan
    powershell -ExecutionPolicy Bypass -File "setup_catalog_viewer.ps1"
}

# 2. Update AdminCoursesTab.jsx so clicking Edit opens a clear centered modal ("Editing Course: ...") with PDF & Cover Image upload
$adminCoursesPath = Get-ChildItem -Path (Join-Path (Get-Location) "src") -Recurse -Filter "AdminCoursesTab.jsx" -File | Select-Object -First 1

if ($adminCoursesPath) {
    $adminCoursesCode = @'
import { useEffect, useRef, useState } from 'react';
import {
  CheckCircle2,
  Edit3,
  ExternalLink,
  FileText,
  Image as ImageIcon,
  Loader2,
  Plus,
  Search,
  Trash2,
  Upload,
  X,
} from 'lucide-react';
import { supabase } from '../../lib/supabase';

const EMPTY_FORM = {
  id: null,
  title: '',
  slug: '',
  category_id: '',
  level: 'All Levels',
  duration_label: '8-10 weeks',
  short_description: '',
  full_description: '',
  image_url: '',
  syllabus_pdf_url: '',
  tools_technologies: '',
  skills_learned: '',
  learning_objectives: '',
  practical_projects: '',
  prerequisites: '',
  assessment_method: '',
  display_order: 1,
  is_published: true,
};

function slugify(text) {
  return String(text || '')
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

function arrayToLines(val) {
  if (Array.isArray(val)) return val.join('\n');
  return typeof val === 'string' ? val : '';
}

function arrayToCsv(val) {
  if (Array.isArray(val)) return val.join(', ');
  return typeof val === 'string' ? val : '';
}

function csvToArray(str) {
  return String(str || '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean);
}

function linesToArray(str) {
  return String(str || '')
    .split('\n')
    .map((s) => s.trim())
    .filter(Boolean);
}

export default function AdminCoursesTab({
  courses: propCourses,
  categories: propCategories,
  onRefresh,
  fetchCourses,
  onCourseSaved,
}) {
  const [courses, setCourses] = useState(Array.isArray(propCourses) ? propCourses : []);
  const [categories, setCategories] = useState(Array.isArray(propCategories) ? propCategories : []);
  const [search, setSearch] = useState('');
  const [modalOpen, setModalOpen] = useState(false);
  const [form, setForm] = useState(EMPTY_FORM);
  const [saving, setSaving] = useState(false);
  const [uploadingImage, setUploadingImage] = useState(false);
  const [uploadingPdf, setUploadingPdf] = useState(false);
  const [banner, setBanner] = useState({ type: '', text: '' });
  const titleInputRef = useRef(null);

  useEffect(() => {
    if (Array.isArray(propCourses)) setCourses(propCourses);
  }, [propCourses]);

  useEffect(() => {
    if (Array.isArray(propCategories)) setCategories(propCategories);
  }, [propCategories]);

  async function loadLocalData() {
    if (!supabase) return;
    const [{ data: cData }, { data: catData }] = await Promise.all([
      supabase
        .from('courses')
        .select('*, category:categories(id, name)')
        .order('display_order', { ascending: true }),
      supabase.from('categories').select('id, name').order('display_order', { ascending: true }),
    ]);
    if (Array.isArray(cData)) setCourses(cData);
    if (Array.isArray(catData)) setCategories(catData);
  }

  useEffect(() => {
    if (!propCourses || propCourses.length === 0) {
      loadLocalData();
    }
  }, []);

  function openNewCourseModal() {
    setBanner({ type: '', text: '' });
    setForm({
      ...EMPTY_FORM,
      category_id: categories[0]?.id || '',
      display_order: courses.length + 1,
    });
    setModalOpen(true);
    setTimeout(() => titleInputRef.current?.focus(), 60);
  }

  function openEditCourseModal(course) {
    setBanner({ type: '', text: '' });
    setForm({
      id: course.id,
      title: course.title || '',
      slug: course.slug || '',
      category_id: course.category_id || course.category?.id || categories[0]?.id || '',
      level: course.level || 'All Levels',
      duration_label: course.duration_label || '8-10 weeks',
      short_description: course.short_description || '',
      full_description: course.full_description || '',
      image_url: course.image_url || '',
      syllabus_pdf_url: course.syllabus_pdf_url || '',
      tools_technologies: arrayToCsv(course.tools_technologies),
      skills_learned: arrayToCsv(course.skills_learned),
      learning_objectives: arrayToLines(course.learning_objectives),
      practical_projects: arrayToLines(course.practical_projects),
      prerequisites: course.prerequisites || '',
      assessment_method: course.assessment_method || '',
      display_order: course.display_order || 1,
      is_published: course.is_published !== false,
    });
    setModalOpen(true);
    setTimeout(() => titleInputRef.current?.focus(), 60);
  }

  async function handleFileUpload(file, folder) {
    if (!file || !supabase) return null;
    const ext = file.name.split('.').pop();
    const safeSlug = slugify(form.slug || form.title || 'course');
    const filePath = `${folder}/${safeSlug}-${Date.now()}.${ext}`;

    const { error: uploadErr } = await supabase.storage
      .from('course-assets')
      .upload(filePath, file, { upsert: true });

    if (uploadErr) {
      throw uploadErr;
    }

    const { data: pub } = supabase.storage.from('course-assets').getPublicUrl(filePath);
    return pub?.publicUrl || null;
  }

  async function onCoverImageChange(e) {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploadingImage(true);
    setBanner({ type: '', text: '' });
    try {
      const url = await handleFileUpload(file, 'covers');
      if (url) {
        setForm((p) => ({ ...p, image_url: url }));
        setBanner({ type: 'success', text: 'Cover image uploaded. Click Save Changes to apply.' });
      }
    } catch (err) {
      setBanner({ type: 'error', text: err?.message || 'Cover image upload failed.' });
    } finally {
      setUploadingImage(false);
    }
  }

  async function onSyllabusPdfChange(e) {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploadingPdf(true);
    setBanner({ type: '', text: '' });
    try {
      const url = await handleFileUpload(file, 'syllabi');
      if (url) {
        setForm((p) => ({ ...p, syllabus_pdf_url: url }));
        setBanner({ type: 'success', text: 'Syllabus PDF uploaded. Click Save Changes to apply.' });
      }
    } catch (err) {
      setBanner({ type: 'error', text: err?.message || 'PDF upload failed.' });
    } finally {
      setUploadingPdf(false);
    }
  }

  async function handleSaveCourse(e) {
    e.preventDefault();
    if (!supabase || !form.title.trim()) return;
    setSaving(true);
    setBanner({ type: '', text: '' });

    const payload = {
      title: form.title.trim(),
      slug: (form.slug.trim() || slugify(form.title)).toLowerCase(),
      category_id: form.category_id || null,
      level: form.level.trim() || 'All Levels',
      duration_label: form.duration_label.trim() || '8-10 weeks',
      short_description: form.short_description.trim(),
      full_description: form.full_description.trim(),
      image_url: form.image_url.trim() || null,
      syllabus_pdf_url: form.syllabus_pdf_url.trim() || null,
      tools_technologies: csvToArray(form.tools_technologies),
      skills_learned: csvToArray(form.skills_learned),
      learning_objectives: linesToArray(form.learning_objectives),
      practical_projects: linesToArray(form.practical_projects),
      prerequisites: form.prerequisites.trim() || null,
      assessment_method: form.assessment_method.trim() || null,
      display_order: Number(form.display_order) || 1,
      is_published: Boolean(form.is_published),
    };

    try {
      if (form.id) {
        const { error } = await supabase.from('courses').update(payload).eq('id', form.id);
        if (error) throw error;
      } else {
        const { error } = await supabase.from('courses').insert(payload);
        if (error) throw error;
      }

      await loadLocalData();
      if (typeof onRefresh === 'function') await onRefresh();
      if (typeof fetchCourses === 'function') await fetchCourses();
      if (typeof onCourseSaved === 'function') await onCourseSaved();

      setModalOpen(false);
      setBanner({
        type: 'success',
        text: form.id
          ? `Updated "${payload.title}" successfully.`
          : `Created new course "${payload.title}" successfully.`,
      });
    } catch (err) {
      setBanner({ type: 'error', text: err?.message || 'Could not save course.' });
    } finally {
      setSaving(false);
    }
  }

  async function handleDeleteCourse(course) {
    if (!supabase || !window.confirm(`Delete "${course.title}"?`)) return;
    await supabase.from('courses').delete().eq('id', course.id);
    await loadLocalData();
    if (typeof onRefresh === 'function') await onRefresh();
  }

  const filtered = courses.filter(
    (c) =>
      !search.trim() ||
      (c.title || '').toLowerCase().includes(search.toLowerCase()) ||
      (c.slug || '').toLowerCase().includes(search.toLowerCase())
  );

  return (
    <div className="space-y-6">
      {/* Top Action Bar */}
      <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-slate-200 bg-white p-5 shadow-xs">
        <div className="relative w-full sm:w-80">
          <Search className="pointer-events-none absolute left-3 top-2.5 h-4 w-4 text-slate-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Filter courses by title or slug..."
            className="w-full rounded-xl border border-slate-300 bg-white py-2 pl-9 pr-3 text-xs text-slate-900 focus:border-blue-600 focus:outline-none"
          />
        </div>

        <button
          type="button"
          onClick={openNewCourseModal}
          className="inline-flex items-center gap-2 rounded-xl bg-blue-600 px-4 py-2.5 text-xs font-extrabold text-white shadow-xs hover:bg-blue-700"
        >
          <Plus className="h-4 w-4" />
          <span>+ Add New Course</span>
        </button>
      </div>

      {banner.text && !modalOpen && (
        <div
          className={`flex items-center gap-2 rounded-xl border p-3.5 text-xs font-semibold ${
            banner.type === 'success'
              ? 'border-emerald-200 bg-emerald-50 text-emerald-900'
              : 'border-rose-200 bg-rose-50 text-rose-900'
          }`}
        >
          <CheckCircle2 className="h-4 w-4 shrink-0" />
          <span>{banner.text}</span>
        </div>
      )}

      {/* Courses Table */}
      <div className="overflow-x-auto rounded-2xl border border-slate-200 bg-white shadow-xs">
        <table className="w-full text-left text-xs">
          <thead className="bg-slate-50 text-[11px] font-extrabold uppercase text-slate-500">
            <tr>
              <th className="px-4 py-3.5">Course</th>
              <th className="px-4 py-3.5">Duration &amp; Level</th>
              <th className="px-4 py-3.5">Assets</th>
              <th className="px-4 py-3.5">Status</th>
              <th className="px-4 py-3.5 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {filtered.map((course) => (
              <tr key={course.id} className="hover:bg-slate-50/70">
                <td className="px-4 py-3.5">
                  <div className="font-extrabold text-slate-900">{String(course.title || '')}</div>
                  <div className="text-[11px] text-slate-500">/{course.slug}</div>
                </td>
                <td className="px-4 py-3.5 text-slate-600">
                  <div>{String(course.duration_label || '')}</div>
                  <div className="text-[11px] text-slate-400">{String(course.level || '')}</div>
                </td>
                <td className="px-4 py-3.5">
                  <div className="flex flex-wrap items-center gap-1.5">
                    <span
                      className={`rounded-md px-2 py-0.5 text-[10px] font-bold ${
                        course.image_url
                          ? 'bg-emerald-50 text-emerald-700'
                          : 'bg-slate-100 text-slate-500'
                      }`}
                    >
                      {course.image_url ? 'Cover Image' : 'Default Icon'}
                    </span>
                    <a
                      href={`/catalog/${course.slug}`}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1 rounded-md border border-amber-300 bg-amber-50 px-2 py-0.5 text-[10px] font-bold text-amber-900 hover:bg-amber-100"
                    >
                      <FileText className="h-3 w-3" />
                      <span>{course.syllabus_pdf_url ? 'Uploaded PDF' : 'Auto PDF'}</span>
                    </a>
                  </div>
                </td>
                <td className="px-4 py-3.5">
                  <span
                    className={`rounded-full px-2.5 py-0.5 text-[11px] font-bold ${
                      course.is_published
                        ? 'bg-emerald-50 text-emerald-700'
                        : 'bg-slate-100 text-slate-600'
                    }`}
                  >
                    {course.is_published ? 'Published' : 'Draft'}
                  </span>
                </td>
                <td className="px-4 py-3.5 text-right">
                  <div className="inline-flex items-center gap-2">
                    <button
                      type="button"
                      onClick={() => openEditCourseModal(course)}
                      className="inline-flex items-center gap-1 rounded-lg border border-blue-200 bg-blue-50 px-3 py-1.5 text-xs font-bold text-blue-700 hover:bg-blue-100"
                    >
                      <Edit3 className="h-3.5 w-3.5" />
                      <span>Edit</span>
                    </button>
                    <button
                      type="button"
                      onClick={() => handleDeleteCourse(course)}
                      className="rounded-lg p-1.5 text-rose-600 hover:bg-rose-50"
                      title="Delete Course"
                    >
                      <Trash2 className="h-4 w-4" />
                    </button>
                  </div>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Prominent Centered Modal for Adding OR Editing a Course */}
      {modalOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/60 p-4 backdrop-blur-xs">
          <div className="max-h-[92vh] w-full max-w-3xl overflow-y-auto rounded-2xl border border-slate-200 bg-white shadow-2xl">
            {/* Sticky Modal Header Clearly Showing Edit Mode vs New Course Mode */}
            <div
              className={`sticky top-0 z-10 flex items-center justify-between border-b px-6 py-4 ${
                form.id ? 'border-amber-200 bg-amber-50' : 'border-blue-200 bg-blue-50'
              }`}
            >
              <div>
                <span
                  className={`inline-block rounded-full px-2.5 py-0.5 text-[10px] font-extrabold uppercase tracking-wider ${
                    form.id ? 'bg-amber-200 text-amber-950' : 'bg-blue-200 text-blue-950'
                  }`}
                >
                  {form.id ? 'Edit Existing Course' : 'Create New Course'}
                </span>
                <h2 className="mt-1 text-lg font-extrabold text-slate-900">
                  {form.id ? `Editing: ${form.title}` : 'Add New Course to Catalog'}
                </h2>
              </div>

              <button
                type="button"
                onClick={() => setModalOpen(false)}
                className="rounded-xl border border-slate-300 bg-white p-2 text-slate-700 hover:bg-slate-100"
              >
                <X className="h-4 w-4" />
              </button>
            </div>

            <form onSubmit={handleSaveCourse} className="space-y-4 p-6 text-xs">
              {banner.text && (
                <div
                  className={`rounded-xl border p-3 font-semibold ${
                    banner.type === 'success'
                      ? 'border-emerald-200 bg-emerald-50 text-emerald-900'
                      : 'border-rose-200 bg-rose-50 text-rose-900'
                  }`}
                >
                  {banner.text}
                </div>
              )}

              <div className="grid gap-4 sm:grid-cols-2">
                <div>
                  <label className="mb-1 block font-bold text-slate-700">Course Title *</label>
                  <input
                    ref={titleInputRef}
                    type="text"
                    required
                    value={form.title}
                    onChange={(e) =>
                      setForm((p) => ({
                        ...p,
                        title: e.target.value,
                        slug: p.id ? p.slug : slugify(e.target.value),
                      }))
                    }
                    className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-slate-900"
                  />
                </div>

                <div>
                  <label className="mb-1 block font-bold text-slate-700">URL Slug *</label>
                  <input
                    type="text"
                    required
                    value={form.slug}
                    onChange={(e) => setForm((p) => ({ ...p, slug: slugify(e.target.value) }))}
                    className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-slate-900"
                  />
                </div>
              </div>

              <div className="grid gap-4 sm:grid-cols-3">
                <div>
                  <label className="mb-1 block font-bold text-slate-700">Category</label>
                  <select
                    value={form.category_id}
                    onChange={(e) => setForm((p) => ({ ...p, category_id: e.target.value }))}
                    className="w-full rounded-xl border border-slate-300 bg-white px-3 py-2.5 text-slate-900"
                  >
                    <option value="">-- Select Category --</option>
                    {categories.map((cat) => (
                      <option key={cat.id} value={cat.id}>
                        {String(cat.name)}
                      </option>
                    ))}
                  </select>
                </div>

                <div>
                  <label className="mb-1 block font-bold text-slate-700">Duration</label>
                  <input
                    type="text"
                    value={form.duration_label}
                    onChange={(e) => setForm((p) => ({ ...p, duration_label: e.target.value }))}
                    className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-slate-900"
                  />
                </div>

                <div>
                  <label className="mb-1 block font-bold text-slate-700">Skill Level</label>
                  <input
                    type="text"
                    value={form.level}
                    onChange={(e) => setForm((p) => ({ ...p, level: e.target.value }))}
                    className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-slate-900"
                  />
                </div>
              </div>

              <div>
                <label className="mb-1 block font-bold text-slate-700">Short Description</label>
                <textarea
                  rows={2}
                  value={form.short_description}
                  onChange={(e) => setForm((p) => ({ ...p, short_description: e.target.value }))}
                  className="w-full rounded-xl border border-slate-300 px-3.5 py-2 text-slate-900"
                />
              </div>

              <div>
                <label className="mb-1 block font-bold text-slate-700">Full Description</label>
                <textarea
                  rows={3}
                  value={form.full_description}
                  onChange={(e) => setForm((p) => ({ ...p, full_description: e.target.value }))}
                  className="w-full rounded-xl border border-slate-300 px-3.5 py-2 text-slate-900"
                />
              </div>

              {/* Cover Image & Syllabus PDF Upload Row */}
              <div className="grid gap-4 rounded-xl border border-slate-200 bg-slate-50 p-4 sm:grid-cols-2">
                <div>
                  <label className="mb-1 flex items-center gap-1.5 font-bold text-slate-700">
                    <ImageIcon className="h-3.5 w-3.5 text-blue-600" />
                    <span>Course Cover Image</span>
                  </label>
                  <input
                    type="url"
                    placeholder="https://... or upload below"
                    value={form.image_url}
                    onChange={(e) => setForm((p) => ({ ...p, image_url: e.target.value }))}
                    className="mb-2 w-full rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-slate-900"
                  />
                  <label className="inline-flex cursor-pointer items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 py-1.5 font-bold text-slate-700 hover:bg-slate-100">
                    {uploadingImage ? (
                      <Loader2 className="h-3.5 w-3.5 animate-spin" />
                    ) : (
                      <Upload className="h-3.5 w-3.5" />
                    )}
                    <span>{uploadingImage ? 'Uploading...' : 'Upload Cover Image'}</span>
                    <input
                      type="file"
                      accept="image/*"
                      onChange={onCoverImageChange}
                      className="hidden"
                    />
                  </label>
                </div>

                <div>
                  <label className="mb-1 flex items-center gap-1.5 font-bold text-slate-700">
                    <FileText className="h-3.5 w-3.5 text-amber-600" />
                    <span>Course Syllabus PDF (View-Only)</span>
                  </label>
                  <input
                    type="url"
                    placeholder="Auto-generated if left blank, or upload PDF"
                    value={form.syllabus_pdf_url}
                    onChange={(e) => setForm((p) => ({ ...p, syllabus_pdf_url: e.target.value }))}
                    className="mb-2 w-full rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-slate-900"
                  />
                  <div className="flex flex-wrap items-center gap-2">
                    <label className="inline-flex cursor-pointer items-center gap-1.5 rounded-lg border border-amber-300 bg-amber-50 px-3 py-1.5 font-bold text-amber-900 hover:bg-amber-100">
                      {uploadingPdf ? (
                        <Loader2 className="h-3.5 w-3.5 animate-spin" />
                      ) : (
                        <Upload className="h-3.5 w-3.5" />
                      )}
                      <span>{uploadingPdf ? 'Uploading...' : 'Upload PDF'}</span>
                      <input
                        type="file"
                        accept="application/pdf"
                        onChange={onSyllabusPdfChange}
                        className="hidden"
                      />
                    </label>
                    {form.slug && (
                      <a
                        href={`/catalog/${form.slug}`}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="inline-flex items-center gap-1 text-[11px] font-bold text-blue-600 hover:underline"
                      >
                        <span>Preview PDF</span>
                        <ExternalLink className="h-3 w-3" />
                      </a>
                    )}
                  </div>
                </div>
              </div>

              <div className="grid gap-4 sm:grid-cols-2">
                <div>
                  <label className="mb-1 block font-bold text-slate-700">
                    Tools &amp; Technologies (comma-separated)
                  </label>
                  <input
                    type="text"
                    value={form.tools_technologies}
                    onChange={(e) =>
                      setForm((p) => ({ ...p, tools_technologies: e.target.value }))
                    }
                    className="w-full rounded-xl border border-slate-300 px-3.5 py-2 text-slate-900"
                  />
                </div>
                <div>
                  <label className="mb-1 block font-bold text-slate-700">
                    Skills Learned (comma-separated)
                  </label>
                  <input
                    type="text"
                    value={form.skills_learned}
                    onChange={(e) => setForm((p) => ({ ...p, skills_learned: e.target.value }))}
                    className="w-full rounded-xl border border-slate-300 px-3.5 py-2 text-slate-900"
                  />
                </div>
              </div>

              <div className="flex items-center justify-between border-t border-slate-200 pt-4">
                <label className="inline-flex items-center gap-2 font-bold text-slate-700">
                  <input
                    type="checkbox"
                    checked={form.is_published}
                    onChange={(e) => setForm((p) => ({ ...p, is_published: e.target.checked }))}
                  />
                  <span>Published on Website</span>
                </label>

                <div className="flex items-center gap-2.5">
                  <button
                    type="button"
                    onClick={() => setModalOpen(false)}
                    className="rounded-xl border border-slate-300 px-4 py-2.5 font-bold text-slate-700 hover:bg-slate-50"
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    disabled={saving}
                    className="rounded-xl bg-blue-600 px-6 py-2.5 font-extrabold text-white hover:bg-blue-700 disabled:opacity-50"
                  >
                    {saving ? 'Saving...' : form.id ? 'Save Course Changes' : 'Create Course'}
                  </button>
                </div>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
'@
    [System.IO.File]::WriteAllText($adminCoursesPath.FullName, $adminCoursesCode.TrimStart("`r", "`n"), $utf8NoBom)
    Write-Host "Updated AdminCoursesTab modal editor at: $($adminCoursesPath.FullName)" -ForegroundColor Green
}

# 3. Ensure CourseDetailsPage.jsx shows the "View Course Syllabus PDF" button right next to "Enroll Now" / "Book Free Demo"
$detailsPath = Join-Path (Get-Location) "src\pages\CourseDetailsPage.jsx"
if (Test-Path $detailsPath) {
    $detailsText = [System.IO.File]::ReadAllText($detailsPath, $utf8NoBom)
    if (-not $detailsText.Contains("/catalog/")) {
        $detailsText = $detailsText.Replace(
            "Book Free Demo",
            "Book Free Demo`n                </a>`n                <a href={`/catalog/${course.slug}`} target=`"_blank`" rel=`"noopener noreferrer`" className=`"mt-2 flex w-full items-center justify-center gap-1.5 rounded-xl border border-amber-300 bg-amber-50 py-2.5 text-xs font-extrabold text-amber-900 hover:bg-amber-100`">View Syllabus PDF"
        )
        [System.IO.File]::WriteAllText($detailsPath, $detailsText, $utf8NoBom)
        Write-Host "Added View Syllabus PDF link to CourseDetailsPage.jsx" -ForegroundColor Green
    }
}
