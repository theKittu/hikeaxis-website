$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-CodeFile($path, $content) {
    $fullPath = Join-Path (Get-Location) $path
    $dir = Split-Path $fullPath -Parent
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($fullPath, $content.TrimStart("`r", "`n"), $utf8NoBom)
    Write-Host "Updated/Created: $path" -ForegroundColor Green
}

Write-CodeFile "src/pages/admin/AdminCoursesTab.jsx" @'
import { useState } from 'react';
import { CheckCircle2, Edit3, FolderPlus, Loader2, Plus, Trash2 } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

function slugify(text) {
  return text
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

const EMPTY_COURSE = {
  id: null,
  category_id: '',
  title: '',
  slug: '',
  short_description: '',
  detailed_overview: '',
  duration_label: '6 Weeks',
  duration_weeks: 6,
  level: 'Beginner',
  image_url: '',
  learning_objectives_text: '',
  skills_learned_text: '',
  tools_technologies_text: '',
  practical_projects_text: '',
  assignments_summary: '',
  assessment_method: '',
  prerequisites: '',
  trainer_name: '',
  trainer_bio: '',
  display_order: 1,
  is_featured: false,
  is_published: true,
  is_active: true,
};

export default function AdminCoursesTab({ categories, courses, onRefresh }) {
  const [catName, setCatName] = useState('');
  const [catOrder, setCatOrder] = useState(1);
  const [savingCat, setSavingCat] = useState(false);

  const [form, setForm] = useState(EMPTY_COURSE);
  const [showForm, setShowForm] = useState(false);
  const [savingCourse, setSavingCourse] = useState(false);
  const [feedback, setFeedback] = useState({ type: '', text: '' });

  const handleAddCategory = async (e) => {
    e.preventDefault();
    if (!catName.trim()) return;
    setSavingCat(true);
    setFeedback({ type: '', text: '' });

    const { error } = await supabase.from('course_categories').insert([
      {
        name: catName.trim(),
        slug: slugify(catName),
        display_order: Number(catOrder) || 1,
        is_active: true,
      },
    ]);

    setSavingCat(false);
    if (error) {
      setFeedback({ type: 'error', text: error.message });
      return;
    }

    setCatName('');
    setCatOrder((prev) => Number(prev) + 1);
    setFeedback({ type: 'success', text: 'Category added.' });
    onRefresh();
  };

  const handleDeleteCategory = async (id) => {
    if (!window.confirm('Delete this category? Courses linked to it will become uncategorized.')) return;
    const { error } = await supabase.from('course_categories').delete().eq('id', id);
    if (error) {
      setFeedback({ type: 'error', text: error.message });
    } else {
      onRefresh();
    }
  };

  const startNewCourse = () => {
    setForm({
      ...EMPTY_COURSE,
      category_id: categories[0]?.id || '',
      display_order: courses.length + 1,
    });
    setShowForm(true);
    setFeedback({ type: '', text: '' });
  };

  const startEditCourse = (course) => {
    setForm({
      id: course.id,
      category_id: course.category_id || '',
      title: course.title || '',
      slug: course.slug || '',
      short_description: course.short_description || '',
      detailed_overview: course.detailed_overview || '',
      duration_label: course.duration_label || '',
      duration_weeks: course.duration_weeks || '',
      level: course.level || 'Beginner',
      image_url: course.image_url || '',
      learning_objectives_text: Array.isArray(course.learning_objectives)
        ? course.learning_objectives.join('\n')
        : '',
      skills_learned_text: Array.isArray(course.skills_learned)
        ? course.skills_learned.join(', ')
        : '',
      tools_technologies_text: Array.isArray(course.tools_technologies)
        ? course.tools_technologies.join(', ')
        : '',
      practical_projects_text: Array.isArray(course.practical_projects)
        ? course.practical_projects.join('\n')
        : '',
      assignments_summary: course.assignments_summary || '',
      assessment_method: course.assessment_method || '',
      prerequisites: course.prerequisites || '',
      trainer_name: course.trainer_name || '',
      trainer_bio: course.trainer_bio || '',
      display_order: course.display_order ?? 1,
      is_featured: Boolean(course.is_featured),
      is_published: Boolean(course.is_published),
      is_active: course.is_active !== false,
    });
    setShowForm(true);
    setFeedback({ type: '', text: '' });
  };

  const handleSaveCourse = async (e) => {
    e.preventDefault();
    if (!form.title.trim() || !form.short_description.trim()) {
      setFeedback({ type: 'error', text: 'Course Title and Short Description are required.' });
      return;
    }

    setSavingCourse(true);
    setFeedback({ type: '', text: '' });

    const payload = {
      category_id: form.category_id || null,
      title: form.title.trim(),
      slug: slugify(form.slug || form.title),
      short_description: form.short_description.trim(),
      detailed_overview: form.detailed_overview.trim() || null,
      duration_label: form.duration_label.trim() || '6 Weeks',
      duration_weeks: form.duration_weeks ? Number(form.duration_weeks) : null,
      level: form.level,
      image_url: form.image_url.trim() || null,
      learning_objectives: form.learning_objectives_text
        .split('\n')
        .map((s) => s.trim())
        .filter(Boolean),
      skills_learned: form.skills_learned_text
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean),
      tools_technologies: form.tools_technologies_text
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean),
      practical_projects: form.practical_projects_text
        .split('\n')
        .map((s) => s.trim())
        .filter(Boolean),
      assignments_summary: form.assignments_summary.trim() || null,
      assessment_method: form.assessment_method.trim() || null,
      prerequisites: form.prerequisites.trim() || null,
      trainer_name: form.trainer_name.trim() || null,
      trainer_bio: form.trainer_bio.trim() || null,
      display_order: Number(form.display_order) || 1,
      is_featured: form.is_featured,
      is_published: form.is_published,
      is_active: form.is_active,
    };

    const res = form.id
      ? await supabase.from('courses').update(payload).eq('id', form.id)
      : await supabase.from('courses').insert([payload]);

    setSavingCourse(false);
    if (res.error) {
      setFeedback({ type: 'error', text: res.error.message });
      return;
    }

    setShowForm(false);
    setForm(EMPTY_COURSE);
    setFeedback({
      type: 'success',
      text: form.id ? 'Course updated successfully.' : 'Course created successfully.',
    });
    onRefresh();
  };

  const togglePublish = async (course) => {
    const { error } = await supabase
      .from('courses')
      .update({ is_published: !course.is_published })
      .eq('id', course.id);
    if (!error) onRefresh();
  };

  const handleDeleteCourse = async (course) => {
    if (!window.confirm(`Delete "${course.title}" and all its pricing/modules?`)) return;
    const { error } = await supabase.from('courses').delete().eq('id', course.id);
    if (error) {
      setFeedback({ type: 'error', text: error.message });
    } else {
      onRefresh();
    }
  };

  return (
    <div className="space-y-8">
      {feedback.text && (
        <div
          className={`flex items-center gap-2 rounded-xl border px-4 py-3 text-sm ${
            feedback.type === 'error'
              ? 'border-red-200 bg-red-50 text-red-700'
              : 'border-emerald-200 bg-emerald-50 text-emerald-800'
          }`}
        >
          {feedback.type === 'success' && <CheckCircle2 className="h-4 w-4 text-emerald-600" />}
          <span>{feedback.text}</span>
        </div>
      )}

      {/* Categories Section */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">1. Course Categories</h2>
        <p className="mt-1 text-xs text-brand-muted">
          Create categories first (e.g., Project Management, Cloud &amp; AWS, Agile &amp; Jira, Web Development).
        </p>

        <form onSubmit={handleAddCategory} className="mt-4 flex flex-wrap items-end gap-3">
          <div className="min-w-[220px] flex-1">
            <label className="block text-xs font-semibold text-brand-navy">Category Name</label>
            <input
              type="text"
              value={catName}
              onChange={(e) => setCatName(e.target.value)}
              placeholder="e.g., Cloud & AWS Architecture"
              className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <div className="w-24">
            <label className="block text-xs font-semibold text-brand-navy">Order</label>
            <input
              type="number"
              value={catOrder}
              onChange={(e) => setCatOrder(e.target.value)}
              className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-sm"
            />
          </div>
          <Button type="submit" variant="secondary" size="sm" disabled={savingCat}>
            <FolderPlus className="h-4 w-4" />
            Add Category
          </Button>
        </form>

        {categories.length > 0 && (
          <div className="mt-4 flex flex-wrap gap-2">
            {categories.map((c) => (
              <span
                key={c.id}
                className="inline-flex items-center gap-2 rounded-lg border border-slate-200 bg-brand-surface px-3 py-1.5 text-xs font-semibold text-brand-navy"
              >
                <span>{c.name}</span>
                <button
                  type="button"
                  onClick={() => handleDeleteCategory(c.id)}
                  className="text-slate-400 hover:text-red-600"
                  title="Delete category"
                >
                  <Trash2 className="h-3.5 w-3.5" />
                </button>
              </span>
            ))}
          </div>
        )}
      </div>

      {/* Courses List & Builder */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div>
            <h2 className="text-lg font-bold text-brand-navy">2. Courses Catalog ({courses.length})</h2>
            <p className="mt-0.5 text-xs text-brand-muted">
              Published courses immediately appear on your Homepage, Courses Catalog, and Pricing pages.
            </p>
          </div>
          <Button variant="primary" size="sm" onClick={startNewCourse}>
            <Plus className="h-4 w-4" />
            Add New Course
          </Button>
        </div>

        {showForm && (
          <form
            onSubmit={handleSaveCourse}
            className="mt-6 space-y-5 rounded-xl border border-blue-200 bg-brand-surface/70 p-5"
          >
            <div className="flex items-center justify-between border-b border-slate-200 pb-3">
              <h3 className="text-base font-bold text-brand-navy">
                {form.id ? `Edit Course: ${form.title}` : 'Create New Course'}
              </h3>
              <button
                type="button"
                onClick={() => setShowForm(false)}
                className="text-xs font-semibold text-brand-muted hover:text-brand-navy"
              >
                Cancel
              </button>
            </div>

            <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
              <div>
                <label className="block text-xs font-semibold text-brand-navy">Course Title *</label>
                <input
                  type="text"
                  required
                  value={form.title}
                  onChange={(e) =>
                    setForm({
                      ...form,
                      title: e.target.value,
                      slug: form.id ? form.slug : slugify(e.target.value),
                    })
                  }
                  placeholder="e.g., IT Project Management & Agile Delivery"
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">URL Slug</label>
                <input
                  type="text"
                  value={form.slug}
                  onChange={(e) => setForm({ ...form, slug: e.target.value })}
                  placeholder="it-project-management"
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">Category</label>
                <select
                  value={form.category_id}
                  onChange={(e) => setForm({ ...form, category_id: e.target.value })}
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                >
                  <option value="">Uncategorized</option>
                  {categories.map((cat) => (
                    <option key={cat.id} value={cat.id}>
                      {cat.name}
                    </option>
                  ))}
                </select>
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">Difficulty Level</label>
                <select
                  value={form.level}
                  onChange={(e) => setForm({ ...form, level: e.target.value })}
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                >
                  <option value="Beginner">Beginner</option>
                  <option value="Intermediate">Intermediate</option>
                  <option value="Advanced">Advanced</option>
                  <option value="All Levels">All Levels</option>
                </select>
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">Duration Label</label>
                <input
                  type="text"
                  value={form.duration_label}
                  onChange={(e) => setForm({ ...form, duration_label: e.target.value })}
                  placeholder="e.g., 6 Weeks / 24 Hours"
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">Display Order</label>
                <input
                  type="number"
                  value={form.display_order}
                  onChange={(e) => setForm({ ...form, display_order: e.target.value })}
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>
            </div>

            <div>
              <label className="block text-xs font-semibold text-brand-navy">
                Short Summary (Shown on Course Cards) *
              </label>
              <textarea
                rows={2}
                required
                value={form.short_description}
                onChange={(e) => setForm({ ...form, short_description: e.target.value })}
                placeholder="Concise 1-2 sentence overview of what learners achieve..."
                className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
              />
            </div>

            <div>
              <label className="block text-xs font-semibold text-brand-navy">
                Detailed Course Overview
              </label>
              <textarea
                rows={3}
                value={form.detailed_overview}
                onChange={(e) => setForm({ ...form, detailed_overview: e.target.value })}
                placeholder="Full description shown on the Course Details page..."
                className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
              />
            </div>

            <div className="grid gap-4 sm:grid-cols-2">
              <div>
                <label className="block text-xs font-semibold text-brand-navy">
                  Learning Objectives (One per line)
                </label>
                <textarea
                  rows={3}
                  value={form.learning_objectives_text}
                  onChange={(e) => setForm({ ...form, learning_objectives_text: e.target.value })}
                  placeholder={"Plan end-to-end SDLC delivery\nConfigure Scrum & Kanban boards"}
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">
                  Practical Projects (One per line)
                </label>
                <textarea
                  rows={3}
                  value={form.practical_projects_text}
                  onChange={(e) => setForm({ ...form, practical_projects_text: e.target.value })}
                  placeholder={"End-to-End Agile Release Plan\nRisk Register & Stakeholder Matrix"}
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">
                  Skills Learned (Comma-separated)
                </label>
                <input
                  type="text"
                  value={form.skills_learned_text}
                  onChange={(e) => setForm({ ...form, skills_learned_text: e.target.value })}
                  placeholder="Agile Delivery, Sprint Planning, Risk Management"
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">
                  Tools &amp; Technologies (Comma-separated)
                </label>
                <input
                  type="text"
                  value={form.tools_technologies_text}
                  onChange={(e) => setForm({ ...form, tools_technologies_text: e.target.value })}
                  placeholder="Jira, Confluence, Trello, MS Excel"
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">Prerequisites</label>
                <input
                  type="text"
                  value={form.prerequisites}
                  onChange={(e) => setForm({ ...form, prerequisites: e.target.value })}
                  placeholder="Basic computer literacy; no prior coding required"
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold text-brand-navy">Assessment Method</label>
                <input
                  type="text"
                  value={form.assessment_method}
                  onChange={(e) => setForm({ ...form, assessment_method: e.target.value })}
                  placeholder="Weekly assignments, module quizzes & capstone review"
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                />
              </div>
            </div>

            <div className="flex flex-wrap items-center gap-6 pt-2">
              <label className="inline-flex items-center gap-2 text-xs font-semibold text-brand-navy">
                <input
                  type="checkbox"
                  checked={form.is_published}
                  onChange={(e) => setForm({ ...form, is_published: e.target.checked })}
                  className="h-4 w-4 rounded border-slate-300 text-brand-primary"
                />
                Published on Website
              </label>

              <label className="inline-flex items-center gap-2 text-xs font-semibold text-brand-navy">
                <input
                  type="checkbox"
                  checked={form.is_featured}
                  onChange={(e) => setForm({ ...form, is_featured: e.target.checked })}
                  className="h-4 w-4 rounded border-slate-300 text-brand-primary"
                />
                Featured on Homepage
              </label>
            </div>

            <div className="flex justify-end gap-3 pt-2">
              <Button variant="ghost" size="sm" onClick={() => setShowForm(false)}>
                Cancel
              </Button>
              <Button type="submit" variant="primary" size="sm" disabled={savingCourse}>
                {savingCourse && <Loader2 className="h-4 w-4 animate-spin" />}
                {form.id ? 'Update Course' : 'Save Course'}
              </Button>
            </div>
          </form>
        )}

        {/* Courses Table */}
        <div className="mt-6 overflow-x-auto rounded-xl border border-slate-200">
          <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
            <thead className="bg-brand-surface text-xs font-semibold uppercase text-brand-navy">
              <tr>
                <th className="px-4 py-3">Course</th>
                <th className="px-4 py-3">Category</th>
                <th className="px-4 py-3">Duration / Level</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {courses.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-4 py-8 text-center text-xs text-brand-muted">
                    No courses added yet. Click <strong>Add New Course</strong> above to create your first HikeAxis program.
                  </td>
                </tr>
              ) : (
                courses.map((course) => (
                  <tr key={course.id}>
                    <td className="px-4 py-3">
                      <span className="font-bold text-brand-navy">{course.title}</span>
                      <span className="block text-xs text-brand-muted">/{course.slug}</span>
                    </td>
                    <td className="px-4 py-3 text-xs text-brand-muted">
                      {course.category?.name || '-'}
                    </td>
                    <td className="px-4 py-3 text-xs text-brand-navy">
                      {course.duration_label} ({course.level})
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex flex-wrap gap-1.5">
                        <Badge variant={course.is_published ? 'green' : 'neutral'}>
                          {course.is_published ? 'Published' : 'Draft'}
                        </Badge>
                        {course.is_featured && <Badge variant="blue">Featured</Badge>}
                      </div>
                    </td>
                    <td className="px-4 py-3 text-right">
                      <div className="inline-flex items-center gap-2">
                        <button
                          type="button"
                          onClick={() => togglePublish(course)}
                          className="rounded border border-slate-200 px-2.5 py-1 text-xs font-semibold text-brand-navy hover:bg-brand-surface"
                        >
                          {course.is_published ? 'Unpublish' : 'Publish'}
                        </button>
                        <button
                          type="button"
                          onClick={() => startEditCourse(course)}
                          className="rounded border border-slate-200 p-1.5 text-brand-primary hover:bg-brand-light"
                          title="Edit course"
                        >
                          <Edit3 className="h-3.5 w-3.5" />
                        </button>
                        <button
                          type="button"
                          onClick={() => handleDeleteCourse(course)}
                          className="rounded border border-slate-200 p-1.5 text-red-600 hover:bg-red-50"
                          title="Delete course"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
'@

Write-CodeFile "src/pages/admin/AdminSyllabusPricingTab.jsx" @'
import { useEffect, useState } from 'react';
import { CheckCircle2, Loader2, Plus, Save, Trash2 } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { TRAINING_MODE_LABELS, calculateEffectivePrice, formatINR } from '../../lib/pricing';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

const MODES = ['group_5_8', 'group_3_4', 'one_to_one'];

export default function AdminSyllabusPricingTab({ courses, onRefresh }) {
  const [selectedCourseId, setSelectedCourseId] = useState(courses[0]?.id || '');
  const [modules, setModules] = useState([]);
  const [newModTitle, setNewModTitle] = useState('');
  const [newModDesc, setNewModDesc] = useState('');
  const [lessonInputs, setLessonInputs] = useState({});

  const [tierForms, setTierForms] = useState({});
  const [savingPricing, setSavingPricing] = useState(false);
  const [feedback, setFeedback] = useState({ type: '', text: '' });

  useEffect(() => {
    if (!selectedCourseId && courses.length > 0) {
      setSelectedCourseId(courses[0].id);
    }
  }, [courses, selectedCourseId]);

  const selectedCourse = courses.find((c) => c.id === selectedCourseId) || null;

  const loadModules = async (courseId) => {
    if (!courseId) {
      setModules([]);
      return;
    }
    const { data } = await supabase
      .from('course_modules')
      .select('*, lessons:course_lessons(*)')
      .eq('course_id', courseId)
      .order('display_order', { ascending: true });

    const sorted = (data || []).map((m) => ({
      ...m,
      lessons: (m.lessons || []).sort((a, b) => a.display_order - b.display_order),
    }));
    setModules(sorted);
  };

  useEffect(() => {
    if (!selectedCourse) return;
    loadModules(selectedCourse.id);

    const nextForms = {};
    MODES.forEach((mode) => {
      const existing = (selectedCourse.pricing || []).find((p) => p.training_mode === mode);
      nextForms[mode] = {
        id: existing?.id || null,
        original_price: existing?.original_price ?? '',
        discounted_price: existing?.discounted_price ?? '',
        is_discount_enabled: Boolean(existing?.is_discount_enabled),
        offer_end_date: existing?.offer_end_date ? existing.offer_end_date.slice(0, 10) : '',
        installment_available: Boolean(existing?.installment_available),
        show_price: existing ? Boolean(existing.show_price) : true,
        is_active: existing ? Boolean(existing.is_active) : true,
      };
    });
    setTierForms(nextForms);
  }, [selectedCourse]);

  const handleSavePricing = async (e) => {
    e.preventDefault();
    if (!selectedCourse) return;
    setSavingPricing(true);
    setFeedback({ type: '', text: '' });

    for (const mode of MODES) {
      const f = tierForms[mode];
      if (!f || f.original_price === '' || f.original_price === null) continue;

      const payload = {
        course_id: selectedCourse.id,
        training_mode: mode,
        original_price: Number(f.original_price),
        discounted_price:
          f.discounted_price !== '' && f.discounted_price !== null ? Number(f.discounted_price) : null,
        is_discount_enabled: Boolean(f.is_discount_enabled),
        offer_end_date: f.offer_end_date ? new Date(f.offer_end_date).toISOString() : null,
        installment_available: Boolean(f.installment_available),
        show_price: Boolean(f.show_price),
        is_active: Boolean(f.is_active),
      };

      const res = f.id
        ? await supabase.from('course_pricing').update(payload).eq('id', f.id)
        : await supabase.from('course_pricing').insert([payload]);

      if (res.error) {
        setSavingPricing(false);
        setFeedback({ type: 'error', text: res.error.message });
        return;
      }
    }

    setSavingPricing(false);
    setFeedback({ type: 'success', text: '3-tier course pricing saved.' });
    onRefresh();
  };

  const handleAddModule = async (e) => {
    e.preventDefault();
    if (!selectedCourse || !newModTitle.trim()) return;
    const { error } = await supabase.from('course_modules').insert([
      {
        course_id: selectedCourse.id,
        title: newModTitle.trim(),
        description: newModDesc.trim() || null,
        display_order: modules.length + 1,
      },
    ]);
    if (!error) {
      setNewModTitle('');
      setNewModDesc('');
      loadModules(selectedCourse.id);
    }
  };

  const handleDeleteModule = async (modId) => {
    await supabase.from('course_modules').delete().eq('id', modId);
    loadModules(selectedCourse.id);
  };

  const handleAddLesson = async (mod) => {
    const draft = lessonInputs[mod.id] || {};
    if (!draft.title?.trim()) return;

    const { error } = await supabase.from('course_lessons').insert([
      {
        module_id: mod.id,
        title: draft.title.trim(),
        summary: draft.summary?.trim() || null,
        duration_minutes: draft.duration ? Number(draft.duration) : null,
        display_order: mod.lessons.length + 1,
      },
    ]);

    if (!error) {
      setLessonInputs((prev) => ({ ...prev, [mod.id]: { title: '', summary: '', duration: '' } }));
      loadModules(selectedCourse.id);
    }
  };

  const handleDeleteLesson = async (lessonId) => {
    await supabase.from('course_lessons').delete().eq('id', lessonId);
    loadModules(selectedCourse.id);
  };

  if (courses.length === 0) {
    return (
      <div className="rounded-2xl border border-slate-200 bg-white p-8 text-center text-sm text-brand-muted">
        Create at least one course in the <strong>Courses &amp; Categories</strong> tab first, then configure its pricing and syllabus here.
      </div>
    );
  }

  return (
    <div className="space-y-8">
      <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-card">
        <label className="block text-xs font-bold uppercase tracking-wider text-brand-secondary">
          Select Course to Manage
        </label>
        <select
          value={selectedCourseId}
          onChange={(e) => setSelectedCourseId(e.target.value)}
          className="mt-2 block w-full max-w-xl rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm font-semibold text-brand-navy"
        >
          {courses.map((c) => (
            <option key={c.id} value={c.id}>
              {c.title}
            </option>
          ))}
        </select>
      </div>

      {feedback.text && (
        <div
          className={`flex items-center gap-2 rounded-xl border px-4 py-3 text-sm ${
            feedback.type === 'error'
              ? 'border-red-200 bg-red-50 text-red-700'
              : 'border-emerald-200 bg-emerald-50 text-emerald-800'
          }`}
        >
          <CheckCircle2 className="h-4 w-4" />
          <span>{feedback.text}</span>
        </div>
      )}

      {/* 3-Tier Pricing Editor */}
      <form
        onSubmit={handleSavePricing}
        className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card"
      >
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div>
            <h2 className="text-lg font-bold text-brand-navy">
              3-Tier Pricing &amp; Automatic Discounts
            </h2>
            <p className="mt-0.5 text-xs text-brand-muted">
              Set original INR fees and optional discounted offer prices per training mode.
            </p>
          </div>
          <Button type="submit" variant="primary" size="sm" disabled={savingPricing}>
            {savingPricing ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}
            Save Pricing Tiers
          </Button>
        </div>

        <div className="mt-6 grid gap-5 lg:grid-cols-3">
          {MODES.map((mode) => {
            const f = tierForms[mode] || {};
            const preview =
              f.original_price !== ''
                ? calculateEffectivePrice({
                    training_mode: mode,
                    original_price: Number(f.original_price),
                    discounted_price: f.discounted_price !== '' ? Number(f.discounted_price) : null,
                    is_discount_enabled: f.is_discount_enabled,
                    offer_end_date: f.offer_end_date || null,
                  })
                : null;

            return (
              <div key={mode} className="rounded-xl border border-slate-200 bg-brand-surface/70 p-4">
                <div className="flex items-center justify-between gap-2">
                  <h3 className="text-sm font-bold text-brand-navy">{TRAINING_MODE_LABELS[mode]}</h3>
                  {preview?.isDiscountActive && (
                    <Badge variant="green">{preview.discountPercentage}% OFF</Badge>
                  )}
                </div>

                <div className="mt-4 space-y-3">
                  <div>
                    <label className="block text-xs font-medium text-brand-navy">
                      Original Price (INR)
                    </label>
                    <input
                      type="number"
                      min="0"
                      value={f.original_price ?? ''}
                      onChange={(e) =>
                        setTierForms((prev) => ({
                          ...prev,
                          [mode]: { ...prev[mode], original_price: e.target.value },
                        }))
                      }
                      placeholder="e.g., 12000"
                      className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                    />
                  </div>

                  <label className="flex items-center gap-2 text-xs font-semibold text-brand-navy">
                    <input
                      type="checkbox"
                      checked={Boolean(f.is_discount_enabled)}
                      onChange={(e) =>
                        setTierForms((prev) => ({
                          ...prev,
                          [mode]: { ...prev[mode], is_discount_enabled: e.target.checked },
                        }))
                      }
                      className="h-4 w-4 rounded border-slate-300"
                    />
                    Enable Promotional Discount
                  </label>

                  {f.is_discount_enabled && (
                    <div className="grid grid-cols-2 gap-2">
                      <div>
                        <label className="block text-[11px] font-medium text-brand-navy">
                          Offer Price (INR)
                        </label>
                        <input
                          type="number"
                          min="0"
                          value={f.discounted_price ?? ''}
                          onChange={(e) =>
                            setTierForms((prev) => ({
                              ...prev,
                              [mode]: { ...prev[mode], discounted_price: e.target.value },
                            }))
                          }
                          placeholder="e.g., 8999"
                          className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs"
                        />
                      </div>
                      <div>
                        <label className="block text-[11px] font-medium text-brand-navy">
                          Offer End Date
                        </label>
                        <input
                          type="date"
                          value={f.offer_end_date ?? ''}
                          onChange={(e) =>
                            setTierForms((prev) => ({
                              ...prev,
                              [mode]: { ...prev[mode], offer_end_date: e.target.value },
                            }))
                          }
                          className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs"
                        />
                      </div>
                    </div>
                  )}

                  <div className="flex items-center justify-between pt-1 text-xs">
                    <label className="inline-flex items-center gap-1.5 text-brand-navy">
                      <input
                        type="checkbox"
                        checked={f.is_active !== false}
                        onChange={(e) =>
                          setTierForms((prev) => ({
                            ...prev,
                            [mode]: { ...prev[mode], is_active: e.target.checked },
                          }))
                        }
                      />
                      Active Tier
                    </label>
                    {preview && (
                      <span className="font-bold text-brand-primary">
                        Final: {formatINR(preview.effectivePrice)}
                      </span>
                    )}
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </form>

      {/* Syllabus Modules & Lessons Builder */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">Syllabus Modules &amp; Lessons</h2>
        <p className="mt-0.5 text-xs text-brand-muted">
          Add structured modules and lesson topics displayed on the public Course Details page.
        </p>

        <form onSubmit={handleAddModule} className="mt-4 grid gap-3 sm:grid-cols-12">
          <input
            type="text"
            value={newModTitle}
            onChange={(e) => setNewModTitle(e.target.value)}
            placeholder="Module Title (e.g., Module 1: Agile & Scrum Foundations)"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm sm:col-span-5"
          />
          <input
            type="text"
            value={newModDesc}
            onChange={(e) => setNewModDesc(e.target.value)}
            placeholder="Brief module summary (optional)"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm sm:col-span-5"
          />
          <Button type="submit" variant="secondary" size="sm" className="sm:col-span-2">
            <Plus className="h-4 w-4" />
            Add Module
          </Button>
        </form>

        <div className="mt-6 space-y-4">
          {modules.map((mod, idx) => {
            const draft = lessonInputs[mod.id] || { title: '', summary: '', duration: '' };
            return (
              <div key={mod.id} className="rounded-xl border border-slate-200 bg-brand-surface/50 p-4">
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <span className="text-xs font-bold text-brand-secondary">Module {idx + 1}</span>
                    <h3 className="text-base font-bold text-brand-navy">{mod.title}</h3>
                    {mod.description && <p className="text-xs text-brand-muted">{mod.description}</p>}
                  </div>
                  <button
                    type="button"
                    onClick={() => handleDeleteModule(mod.id)}
                    className="rounded p-1 text-red-600 hover:bg-red-50"
                    title="Delete module"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>

                {mod.lessons.length > 0 && (
                  <ul className="mt-3 space-y-1.5">
                    {mod.lessons.map((les, lIdx) => (
                      <li
                        key={les.id}
                        className="flex items-center justify-between rounded-lg bg-white px-3 py-2 text-xs"
                      >
                        <div>
                          <strong className="text-brand-navy">
                            {idx + 1}.{lIdx + 1} {les.title}
                          </strong>
                          {les.duration_minutes ? ` (${les.duration_minutes} mins)` : ''}
                        </div>
                        <button
                          type="button"
                          onClick={() => handleDeleteLesson(les.id)}
                          className="text-slate-400 hover:text-red-600"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </li>
                    ))}
                  </ul>
                )}

                <div className="mt-3 flex flex-wrap gap-2">
                  <input
                    type="text"
                    value={draft.title}
                    onChange={(e) =>
                      setLessonInputs((prev) => ({
                        ...prev,
                        [mod.id]: { ...draft, title: e.target.value },
                      }))
                    }
                    placeholder="New lesson title..."
                    className="min-w-[200px] flex-1 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs"
                  />
                  <input
                    type="number"
                    value={draft.duration}
                    onChange={(e) =>
                      setLessonInputs((prev) => ({
                        ...prev,
                        [mod.id]: { ...draft, duration: e.target.value },
                      }))
                    }
                    placeholder="Mins"
                    className="w-20 rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs"
                  />
                  <Button variant="outline" size="sm" onClick={() => handleAddLesson(mod)}>
                    + Add Lesson
                  </Button>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}
'@

Write-CodeFile "src/pages/admin/AdminOperationsTab.jsx" @'
import { useState } from 'react';
import { CheckCircle2, Plus, ShieldCheck, Trash2 } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { TRAINING_MODE_SHORT_LABELS } from '../../lib/pricing';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

export default function AdminOperationsTab({
  courses,
  batches,
  enquiries,
  faqs,
  users,
  onRefresh,
}) {
  const [batchForm, setBatchForm] = useState({
    course_id: courses[0]?.id || '',
    batch_name: '',
    training_mode: 'group_5_8',
    start_date: '',
    end_date: '',
    schedule_text: 'Sat & Sun, 10:00 AM - 12:00 PM IST',
    capacity: 8,
    trainer_display_name: '',
    status: 'upcoming',
    is_published: true,
  });

  const [faqQuestion, setFaqQuestion] = useState('');
  const [faqAnswer, setFaqAnswer] = useState('');
  const [message, setMessage] = useState('');

  const handleCreateBatch = async (e) => {
    e.preventDefault();
    const courseId = batchForm.course_id || courses[0]?.id;
    if (!courseId || !batchForm.batch_name.trim() || !batchForm.start_date) return;

    const { error } = await supabase.from('batches').insert([
      {
        course_id: courseId,
        batch_name: batchForm.batch_name.trim(),
        training_mode: batchForm.training_mode,
        start_date: batchForm.start_date,
        end_date: batchForm.end_date || null,
        schedule_text: batchForm.schedule_text.trim(),
        capacity: Number(batchForm.capacity) || 8,
        enrolled_count: 0,
        trainer_display_name: batchForm.trainer_display_name.trim() || null,
        status: batchForm.status,
        is_published: batchForm.is_published,
      },
    ]);

    if (error) {
      setMessage(`Error: ${error.message}`);
      return;
    }

    setBatchForm((prev) => ({ ...prev, batch_name: '' }));
    setMessage('Batch schedule published.');
    onRefresh();
  };

  const handleDeleteBatch = async (id) => {
    await supabase.from('batches').delete().eq('id', id);
    onRefresh();
  };

  const handleEnquiryStatus = async (id, status) => {
    await supabase.from('enquiries').update({ status }).eq('id', id);
    onRefresh();
  };

  const handleAddFaq = async (e) => {
    e.preventDefault();
    if (!faqQuestion.trim() || !faqAnswer.trim()) return;
    await supabase.from('faqs').insert([
      {
        question: faqQuestion.trim(),
        answer: faqAnswer.trim(),
        display_order: faqs.length + 1,
        is_published: true,
      },
    ]);
    setFaqQuestion('');
    setFaqAnswer('');
    onRefresh();
  };

  const toggleUserRole = async (userId, role, hasRole) => {
    if (hasRole) {
      await supabase.from('user_roles').delete().eq('user_id', userId).eq('role', role);
    } else {
      await supabase.from('user_roles').insert([{ user_id: userId, role }]);
    }
    onRefresh();
  };

  return (
    <div className="space-y-8">
      {message && (
        <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">
          <CheckCircle2 className="h-4 w-4" />
          <span>{message}</span>
        </div>
      )}

      {/* Enquiries & Demo Bookings */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">
          Demo Bookings &amp; Enquiries ({enquiries.length})
        </h2>
        <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
          <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
            <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
              <tr>
                <th className="px-4 py-3">Lead</th>
                <th className="px-4 py-3">Type</th>
                <th className="px-4 py-3">Course / Preference</th>
                <th className="px-4 py-3">Message</th>
                <th className="px-4 py-3">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {enquiries.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-4 py-6 text-center text-brand-muted">
                    No enquiries received yet.
                  </td>
                </tr>
              ) : (
                enquiries.map((enq) => (
                  <tr key={enq.id}>
                    <td className="px-4 py-3">
                      <strong className="block text-brand-navy">{enq.full_name}</strong>
                      <span className="text-brand-muted">{enq.email} | {enq.phone}</span>
                    </td>
                    <td className="px-4 py-3">
                      <Badge variant="blue">{enq.enquiry_type}</Badge>
                    </td>
                    <td className="px-4 py-3 text-brand-navy">
                      {enq.course_interest_text || '-'}
                      <span className="block text-brand-muted">
                        {TRAINING_MODE_SHORT_LABELS[enq.training_preference] || enq.training_preference}
                      </span>
                    </td>
                    <td className="max-w-xs truncate px-4 py-3 text-brand-muted">
                      {enq.message || '-'}
                    </td>
                    <td className="px-4 py-3">
                      <select
                        value={enq.status}
                        onChange={(e) => handleEnquiryStatus(enq.id, e.target.value)}
                        className="rounded border border-slate-300 bg-white px-2 py-1 text-xs font-semibold text-brand-navy"
                      >
                        <option value="new">New</option>
                        <option value="contacted">Contacted</option>
                        <option value="converted">Converted</option>
                        <option value="closed">Closed</option>
                      </select>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Batches Manager */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">Batch Schedule Manager ({batches.length})</h2>
        {courses.length > 0 && (
          <form onSubmit={handleCreateBatch} className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <select
              value={batchForm.course_id || courses[0]?.id}
              onChange={(e) => setBatchForm({ ...batchForm, course_id: e.target.value })}
              className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium"
            >
              {courses.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.title}
                </option>
              ))}
            </select>

            <input
              type="text"
              required
              value={batchForm.batch_name}
              onChange={(e) => setBatchForm({ ...batchForm, batch_name: e.target.value })}
              placeholder="Batch Name (e.g., Jan Weekend Batch 01)"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />

            <select
              value={batchForm.training_mode}
              onChange={(e) => setBatchForm({ ...batchForm, training_mode: e.target.value })}
              className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs"
            >
              <option value="group_5_8">Group (5-8)</option>
              <option value="group_3_4">Group (3-4)</option>
              <option value="one_to_one">One-to-One</option>
            </select>

            <input
              type="date"
              required
              value={batchForm.start_date}
              onChange={(e) => setBatchForm({ ...batchForm, start_date: e.target.value })}
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />

            <input
              type="text"
              value={batchForm.schedule_text}
              onChange={(e) => setBatchForm({ ...batchForm, schedule_text: e.target.value })}
              placeholder="Schedule (e.g., Sat & Sun 10 AM IST)"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs lg:col-span-2"
            />

            <input
              type="number"
              min="1"
              max="20"
              value={batchForm.capacity}
              onChange={(e) => setBatchForm({ ...batchForm, capacity: e.target.value })}
              placeholder="Seats"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />

            <Button type="submit" variant="primary" size="sm">
              <Plus className="h-4 w-4" />
              Add Batch
            </Button>
          </form>
        )}

        {batches.length > 0 && (
          <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
            <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
              <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
                <tr>
                  <th className="px-4 py-2.5">Batch</th>
                  <th className="px-4 py-2.5">Course</th>
                  <th className="px-4 py-2.5">Start Date</th>
                  <th className="px-4 py-2.5">Schedule</th>
                  <th className="px-4 py-2.5 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-200 bg-white">
                {batches.map((b) => (
                  <tr key={b.id}>
                    <td className="px-4 py-2.5 font-bold text-brand-navy">{b.batch_name}</td>
                    <td className="px-4 py-2.5 text-brand-muted">{b.course?.title || '-'}</td>
                    <td className="px-4 py-2.5">{b.start_date}</td>
                    <td className="px-4 py-2.5 text-brand-muted">{b.schedule_text}</td>
                    <td className="px-4 py-2.5 text-right">
                      <button
                        type="button"
                        onClick={() => handleDeleteBatch(b.id)}
                        className="text-red-600 hover:underline"
                      >
                        <Trash2 className="inline h-3.5 w-3.5" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* FAQs & User Roles */}
      <div className="grid gap-6 lg:grid-cols-2">
        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
          <h2 className="text-lg font-bold text-brand-navy">Website FAQs ({faqs.length})</h2>
          <form onSubmit={handleAddFaq} className="mt-4 space-y-3">
            <input
              type="text"
              value={faqQuestion}
              onChange={(e) => setFaqQuestion(e.target.value)}
              placeholder="FAQ Question"
              className="block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <textarea
              rows={2}
              value={faqAnswer}
              onChange={(e) => setFaqAnswer(e.target.value)}
              placeholder="Clear answer..."
              className="block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <Button type="submit" variant="secondary" size="sm">
              <Plus className="h-4 w-4" />
              Publish FAQ
            </Button>
          </form>
        </div>

        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
          <h2 className="flex items-center gap-2 text-lg font-bold text-brand-navy">
            <ShieldCheck className="h-5 w-5 text-brand-primary" />
            Registered Users &amp; Roles ({users.length})
          </h2>
          <div className="mt-4 space-y-3">
            {users.map((u) => {
              const userRoles = (u.roles || []).map((r) => r.role);
              return (
                <div
                  key={u.id}
                  className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-slate-200 bg-brand-surface/60 p-3 text-xs"
                >
                  <div>
                    <strong className="text-brand-navy">{u.full_name}</strong>
                    <span className="block text-brand-muted">{u.email}</span>
                  </div>
                  <div className="flex gap-1.5">
                    {['student', 'trainer', 'admin'].map((r) => {
                      const active = userRoles.includes(r);
                      return (
                        <button
                          key={r}
                          type="button"
                          onClick={() => toggleUserRole(u.id, r, active)}
                          className={`rounded-md px-2.5 py-1 font-semibold uppercase ${
                            active
                              ? 'bg-brand-primary text-white'
                              : 'border border-slate-300 bg-white text-brand-muted'
                          }`}
                        >
                          {r}
                        </button>
                      );
                    })}
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </div>
  );
}
'@

Write-CodeFile "src/pages/admin/AdminDashboardPage.jsx" @'
import { useCallback, useEffect, useState } from 'react';
import {
  BookOpen,
  Calendar,
  Inbox,
  Layers,
  LogOut,
  RefreshCw,
  Tag,
  Users,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import { supabase } from '../../lib/supabase';
import PageHeader from '../../components/common/PageHeader';
import Button from '../../components/common/Button';
import AdminCoursesTab from './AdminCoursesTab';
import AdminSyllabusPricingTab from './AdminSyllabusPricingTab';
import AdminOperationsTab from './AdminOperationsTab';

const ADMIN_TABS = [
  { key: 'courses', label: 'Courses & Categories', icon: BookOpen },
  { key: 'pricing', label: '3-Tier Pricing & Syllabus', icon: Tag },
  { key: 'operations', label: 'Batches, Enquiries & Users', icon: Inbox },
];

export default function AdminDashboardPage() {
  const { profile, signOut } = useAuth();
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState('courses');
  const [loading, setLoading] = useState(true);

  const [categories, setCategories] = useState([]);
  const [courses, setCourses] = useState([]);
  const [batches, setBatches] = useState([]);
  const [enquiries, setEnquiries] = useState([]);
  const [faqs, setFaqs] = useState([]);
  const [users, setUsers] = useState([]);

  const loadAdminData = useCallback(async () => {
    if (!supabase) return;
    setLoading(true);

    const [catRes, courseRes, batchRes, enqRes, faqRes, userRes] = await Promise.all([
      supabase.from('course_categories').select('*').order('display_order', { ascending: true }),
      supabase
        .from('courses')
        .select('*, category:course_categories(id, name), pricing:course_pricing(*)')
        .order('display_order', { ascending: true }),
      supabase
        .from('batches')
        .select('*, course:courses(id, title)')
        .order('start_date', { ascending: true }),
      supabase.from('enquiries').select('*').order('created_at', { ascending: false }),
      supabase.from('faqs').select('*').order('display_order', { ascending: true }),
      supabase.from('profiles').select('*, roles:user_roles(role)').order('created_at', { ascending: false }),
    ]);

    setCategories(catRes.data || []);
    setCourses(courseRes.data || []);
    setBatches(batchRes.data || []);
    setEnquiries(enqRes.data || []);
    setFaqs(faqRes.data || []);
    setUsers(userRes.data || []);
    setLoading(false);
  }, []);

  useEffect(() => {
    loadAdminData();
  }, [loadAdminData]);

  const handleLogout = async () => {
    await signOut();
    navigate('/');
  };

  const publishedCoursesCount = courses.filter((c) => c.is_published).length;
  const newEnquiriesCount = enquiries.filter((e) => e.status === 'new').length;

  return (
    <>
      <PageHeader
        eyebrow="Administrator Portal"
        title="HikeAxis Admin Control Panel"
        description={`Signed in as ${profile?.full_name || 'Administrator'}. Manage courses, 3-tier pricing, batches, demo leads, and user roles without editing code.`}
        breadcrumbs={[{ label: 'Admin Control Panel' }]}
        actions={
          <>
            <Button variant="outline" size="sm" onClick={loadAdminData}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </Button>
            <Button variant="ghost" size="sm" onClick={handleLogout}>
              <LogOut className="h-4 w-4" />
              Logout
            </Button>
          </>
        }
      />

      <section className="bg-brand-surface/50 py-10">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          {/* Live Metrics Row */}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>Published Courses</span>
                <BookOpen className="h-4 w-4 text-brand-primary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-navy">
                {publishedCoursesCount}{' '}
                <span className="text-xs font-normal text-brand-muted">/ {courses.length} total</span>
              </p>
            </div>

            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>Active Batches</span>
                <Calendar className="h-4 w-4 text-brand-primary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-navy">{batches.length}</p>
            </div>

            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>New Demo / Enquiries</span>
                <Inbox className="h-4 w-4 text-brand-secondary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-primary">
                {newEnquiriesCount}{' '}
                <span className="text-xs font-normal text-brand-muted">/ {enquiries.length} total</span>
              </p>
            </div>

            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>Registered Users</span>
                <Users className="h-4 w-4 text-brand-primary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-navy">{users.length}</p>
            </div>
          </div>

          {/* Navigation Tabs */}
          <div className="mt-8 flex flex-wrap gap-2 border-b border-slate-200 pb-4">
            {ADMIN_TABS.map((tab) => {
              const Icon = tab.icon;
              const isSelected = activeTab === tab.key;
              return (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => setActiveTab(tab.key)}
                  className={`inline-flex items-center gap-2 rounded-xl px-4 py-2.5 text-sm font-semibold transition-colors ${
                    isSelected
                      ? 'bg-brand-primary text-white shadow-xs'
                      : 'bg-white text-brand-navy hover:bg-brand-light'
                  }`}
                >
                  <Icon className="h-4 w-4" />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>

          {/* Active Tab Content */}
          <div className="mt-8">
            {activeTab === 'courses' && (
              <AdminCoursesTab
                categories={categories}
                courses={courses}
                onRefresh={loadAdminData}
              />
            )}

            {activeTab === 'pricing' && (
              <AdminSyllabusPricingTab courses={courses} onRefresh={loadAdminData} />
            )}

            {activeTab === 'operations' && (
              <AdminOperationsTab
                courses={courses}
                batches={batches}
                enquiries={enquiries}
                faqs={faqs}
                users={users}
                onRefresh={loadAdminData}
              />
            )}
          </div>
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/App.jsx" @'
import { useEffect, useState } from 'react';
import { BrowserRouter, Route, Routes, useLocation } from 'react-router-dom';
import { AuthProvider } from './context/AuthContext';
import ProtectedRoute from './components/auth/ProtectedRoute';
import MainLayout from './components/layout/MainLayout';
import DemoBookingModal from './components/common/DemoBookingModal';
import { useHomepageData } from './hooks/useHomepageData';
import HomePage from './pages/HomePage';
import AboutPage from './pages/AboutPage';
import CoursesPage from './pages/CoursesPage';
import CourseDetailsPage from './pages/CourseDetailsPage';
import BatchesPage from './pages/BatchesPage';
import PricingPage from './pages/PricingPage';
import ContactPage from './pages/ContactPage';
import FaqPage from './pages/FaqPage';
import CorporateTrainingPage from './pages/CorporateTrainingPage';
import CareersPage from './pages/CareersPage';
import LegalPage from './pages/LegalPage';
import RegisterPage from './pages/auth/RegisterPage';
import LoginPage from './pages/auth/LoginPage';
import ForgotPasswordPage from './pages/auth/ForgotPasswordPage';
import ResetPasswordPage from './pages/auth/ResetPasswordPage';
import PortalPreviewScaffold from './pages/portals/PortalPreviewScaffold';
import AdminDashboardPage from './pages/admin/AdminDashboardPage';
import NotFoundPage from './pages/NotFoundPage';

function ScrollToTop() {
  const { pathname } = useLocation();
  useEffect(() => {
    window.scrollTo(0, 0);
  }, [pathname]);
  return null;
}

function AppRoutes() {
  const homepageState = useHomepageData();
  const [demoModalOpen, setDemoModalOpen] = useState(false);

  const openDemoModal = () => setDemoModalOpen(true);
  const closeDemoModal = () => setDemoModalOpen(false);

  return (
    <>
      <ScrollToTop />
      <MainLayout
        settings={homepageState.data.settings}
        announcements={homepageState.data.announcements}
        onOpenDemoModal={openDemoModal}
      >
        <Routes>
          <Route
            path="/"
            element={
              <HomePage homepageState={homepageState} onOpenDemoModal={openDemoModal} />
            }
          />
          <Route path="/about" element={<AboutPage onOpenDemoModal={openDemoModal} />} />
          <Route path="/courses" element={<CoursesPage onOpenDemoModal={openDemoModal} />} />
          <Route
            path="/courses/:slug"
            element={<CourseDetailsPage onOpenDemoModal={openDemoModal} />}
          />
          <Route path="/batches" element={<BatchesPage onOpenDemoModal={openDemoModal} />} />
          <Route path="/pricing" element={<PricingPage onOpenDemoModal={openDemoModal} />} />
          <Route
            path="/contact"
            element={
              <ContactPage
                courses={homepageState.data.allPublishedCourses}
                settings={homepageState.data.settings}
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/faq"
            element={
              <FaqPage
                faqs={homepageState.data.faqs}
                loading={homepageState.loading}
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route path="/corporate-training" element={<CorporateTrainingPage />} />
          <Route path="/careers" element={<CareersPage />} />

          {/* Legal & Policy Pages */}
          <Route path="/privacy-policy" element={<LegalPage slug="privacy-policy" />} />
          <Route path="/terms-and-conditions" element={<LegalPage slug="terms-and-conditions" />} />
          <Route path="/refund-policy" element={<LegalPage slug="refund-policy" />} />
          <Route path="/payment-policy" element={<LegalPage slug="payment-policy" />} />
          <Route path="/enrollment-policy" element={<LegalPage slug="enrollment-policy" />} />
          <Route path="/code-of-conduct" element={<LegalPage slug="code-of-conduct" />} />

          {/* Authentication Routes */}
          <Route path="/register" element={<RegisterPage />} />
          <Route path="/login" element={<LoginPage />} />
          <Route path="/forgot-password" element={<ForgotPasswordPage />} />
          <Route path="/reset-password" element={<ResetPasswordPage />} />

          {/* Protected Role-Based Portals */}
          <Route
            path="/student/*"
            element={
              <ProtectedRoute allowedRoles={['student', 'admin']}>
                <PortalPreviewScaffold
                  portalTitle="Student Dashboard"
                  roleName="Student"
                  nextPhaseLabel="Phase 4"
                  features={[
                    'Enrolled Courses, Modules & Study Materials',
                    'Assignments Upload, Feedback & Marks',
                    'Timed Quizzes & Assessment History',
                    'Attendance Tracking, Certificates & Payment Receipts',
                  ]}
                />
              </ProtectedRoute>
            }
          />

          <Route
            path="/trainer/*"
            element={
              <ProtectedRoute allowedRoles={['trainer', 'admin']}>
                <PortalPreviewScaffold
                  portalTitle="Trainer Dashboard"
                  roleName="Trainer"
                  nextPhaseLabel="Phase 5"
                  features={[
                    'Assigned Courses, Batches & Student Roster',
                    'Assignment Creation, Grading & Resubmission Requests',
                    'Quiz Builder, Attendance Marking & Class Notes',
                    'Batch Announcements & Student Progress Monitoring',
                  ]}
                />
              </ProtectedRoute>
            }
          />

          <Route
            path="/admin/*"
            element={
              <ProtectedRoute allowedRoles={['admin']}>
                <AdminDashboardPage />
              </ProtectedRoute>
            }
          />

          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </MainLayout>

      <DemoBookingModal
        isOpen={demoModalOpen}
        onClose={closeDemoModal}
        courses={homepageState.data.allPublishedCourses}
      />
    </>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <AppRoutes />
      </AuthProvider>
    </BrowserRouter>
  );
}
'@

Write-Host ""
Write-Host "Admin Control Panel created successfully!" -ForegroundColor Cyan
