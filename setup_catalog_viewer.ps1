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

# 1. Remove any separate CatalogPdfManager component & references
$separateManager = Join-Path (Get-Location) "src\components\admin\CatalogPdfManager.jsx"
if (Test-Path $separateManager) {
    Remove-Item $separateManager -Force
    Write-Host "Removed separate component: src/components/admin/CatalogPdfManager.jsx" -ForegroundColor Yellow
}

Get-ChildItem -Path (Join-Path (Get-Location) "src") -Recurse -Filter "*.jsx" -File | ForEach-Object {
    $txt = [System.IO.File]::ReadAllText($_.FullName, $utf8NoBom) -replace "`r`n", "`n"
    if ($txt.Contains("CatalogPdfManager")) {
        $lines = ($txt -split "`n") | Where-Object { -not $_.Contains("CatalogPdfManager") }
        [System.IO.File]::WriteAllText($_.FullName, ($lines -join "`n"), $utf8NoBom)
        Write-Host "Cleaned separate PDF uploader from: $($_.Name)" -ForegroundColor Green
    }
}

# 2. Ensure public/catalogs exists & copy any local catalog PDFs
$catalogDir = Join-Path (Get-Location) "public\catalogs"
if (!(Test-Path $catalogDir)) {
    New-Item -ItemType Directory -Path $catalogDir -Force | Out-Null
}

$pdfMappings = @(
    @{ Slug = "aws-and-devops"; Pattern = "*AWS*Cloud*Catalog*.pdf*" },
    @{ Slug = "backend-development"; Pattern = "*Backend*Development*Catalog*.pdf*" },
    @{ Slug = "data-structures-and-algorithms"; Pattern = "*Data*Structures*Algorithms*Catalog*.pdf*" },
    @{ Slug = "frontend-development"; Pattern = "*Frontend*Development*Catalog*.pdf*" },
    @{ Slug = "it-project-management-professional"; Pattern = "*IT*Project*Management*Catalog*.pdf*" },
    @{ Slug = "java-programming"; Pattern = "*Java*Programming*Catalog*.pdf*" },
    @{ Slug = "jira-and-confluence"; Pattern = "*Jira*Confluence*Catalog*.pdf*" }
)

foreach ($map in $pdfMappings) {
    $destFile = Join-Path $catalogDir "$($map.Slug).pdf"
    if (-not (Test-Path $destFile)) {
        $found = Get-ChildItem -Path $env:USERPROFILE -Filter $map.Pattern -Recurse -File -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending |
            Select-Object -First 1
        if ($found) {
            Copy-Item -Path $found.FullName -Destination $destFile -Force
            Write-Host "Copied PDF: $($found.Name) -> public/catalogs/$($map.Slug).pdf" -ForegroundColor Cyan
        }
    }
}

# 3. View-Only Canvas PDF Viewer (/catalog/:slug)
Write-CodeFile "src/pages/CatalogViewerPage.jsx" @'
import { useEffect, useRef, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import * as pdfjsLib from 'pdfjs-dist';
import {
  ArrowRight,
  BookOpen,
  FileText,
  Loader2,
  Lock,
  ZoomIn,
  ZoomOut,
} from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import Button from '../components/common/Button';

pdfjsLib.GlobalWorkerOptions.workerSrc = new URL(
  'pdfjs-dist/build/pdf.worker.min.mjs',
  import.meta.url
).toString();

const CATALOG_FILES = {
  'it-project-management-professional': '/catalogs/it-project-management-professional.pdf',
  'jira-and-confluence': '/catalogs/jira-and-confluence.pdf',
  'frontend-development': '/catalogs/frontend-development.pdf',
  'backend-development': '/catalogs/backend-development.pdf',
  'java-programming': '/catalogs/java-programming.pdf',
  'data-structures-and-algorithms': '/catalogs/data-structures-and-algorithms.pdf',
  'java-plus-dsa': '/catalogs/java-plus-dsa.pdf',
  'aws-and-devops': '/catalogs/aws-and-devops.pdf',
  'sql-and-database-management': '/catalogs/sql-and-database-management.pdf',
  'data-analytics-excel-sql-power-bi': '/catalogs/data-analytics-excel-sql-power-bi.pdf',
  'advanced-excel-and-power-bi': '/catalogs/advanced-excel-and-power-bi.pdf',
  'ai-tools-and-automation': '/catalogs/ai-tools-and-automation.pdf',
  'ai-and-generative-ai-fundamentals': '/catalogs/ai-and-generative-ai-fundamentals.pdf',
  'git-and-github': '/catalogs/git-and-github.pdf',
};

export default function CatalogViewerPage() {
  const { slug } = useParams();
  const containerRef = useRef(null);
  const localFallbackUrl = CATALOG_FILES[slug] || `/catalogs/${slug}.pdf`;

  const [course, setCourse] = useState(null);
  const [pdfUrl, setPdfUrl] = useState(localFallbackUrl);
  const [numPages, setNumPages] = useState(0);
  const [scale, setScale] = useState(1.2);
  const [loading, setLoading] = useState(true);
  const [pdfMissing, setPdfMissing] = useState(false);
  const [useFrameFallback, setUseFrameFallback] = useState(false);

  useEffect(() => {
    const handleKeyDown = (e) => {
      if ((e.ctrlKey || e.metaKey) && ['s', 'p'].includes(e.key.toLowerCase())) {
        e.preventDefault();
        e.stopPropagation();
      }
    };
    window.addEventListener('keydown', handleKeyDown, { capture: true });
    return () => window.removeEventListener('keydown', handleKeyDown, { capture: true });
  }, []);

  useEffect(() => {
    let active = true;
    setPdfUrl(localFallbackUrl);

    async function loadCourseMeta() {
      if (!isSupabaseConfigured || !supabase) return;

      const { data: courseData } = await supabase
        .from('courses')
        .select('id, title, slug')
        .eq('slug', slug)
        .maybeSingle();

      if (!active) return;
      if (courseData) {
        setCourse(courseData);
        const { data: docData } = await supabase
          .from('course_documents')
          .select('file_url')
          .eq('course_id', courseData.id)
          .eq('visibility', 'public')
          .eq('is_published', true)
          .order('created_at', { ascending: false })
          .limit(1)
          .maybeSingle();

        if (active && docData?.file_url) {
          setPdfUrl(docData.file_url);
        }
      }
    }
    loadCourseMeta();
    return () => {
      active = false;
    };
  }, [slug, localFallbackUrl]);

  useEffect(() => {
    let cancelled = false;

    async function renderPdf() {
      setLoading(true);
      setPdfMissing(false);
      setUseFrameFallback(false);

      let bytes = null;
      try {
        const response = await fetch(pdfUrl);
        if (!response.ok) throw new Error('File not found');
        const buffer = await response.arrayBuffer();
        const candidate = new Uint8Array(buffer);

        const isValidPdf =
          candidate.length > 4 &&
          candidate[0] === 0x25 &&
          candidate[1] === 0x50 &&
          candidate[2] === 0x44 &&
          candidate[3] === 0x46;

        if (!isValidPdf) throw new Error('Not a PDF file');
        bytes = candidate;
      } catch {
        if (!cancelled) {
          if (pdfUrl !== localFallbackUrl) {
            setPdfUrl(localFallbackUrl);
            return;
          }
          setPdfMissing(true);
          setLoading(false);
        }
        return;
      }

      try {
        const loadingTask = pdfjsLib.getDocument({ data: bytes });
        const pdf = await loadingTask.promise;
        if (cancelled) return;

        setNumPages(pdf.numPages);
        const container = containerRef.current;
        if (!container) return;
        container.innerHTML = '';

        const dpr = window.devicePixelRatio || 1;

        for (let pageNum = 1; pageNum <= pdf.numPages; pageNum += 1) {
          if (cancelled) return;
          const page = await pdf.getPage(pageNum);
          const viewport = page.getViewport({ scale });

          const pageWrapper = document.createElement('div');
          pageWrapper.className =
            'relative mx-auto mb-6 overflow-hidden rounded-xl border border-slate-300 bg-white shadow-lg select-none';
          pageWrapper.style.width = `${viewport.width}px`;
          pageWrapper.style.maxWidth = '100%';

          const canvas = document.createElement('canvas');
          const context = canvas.getContext('2d');
          canvas.width = Math.floor(viewport.width * dpr);
          canvas.height = Math.floor(viewport.height * dpr);
          canvas.style.width = '100%';
          canvas.style.height = 'auto';
          canvas.style.display = 'block';
          canvas.oncontextmenu = (e) => e.preventDefault();

          context.setTransform(dpr, 0, 0, dpr, 0, 0);
          await page.render({ canvasContext: context, viewport }).promise;

          const badge = document.createElement('div');
          badge.className =
            'bg-slate-900/85 px-3 py-1 text-right text-[11px] font-semibold text-slate-200';
          badge.textContent = `HikeAxis Course Catalog • Page ${pageNum} of ${pdf.numPages}`;

          pageWrapper.appendChild(canvas);
          pageWrapper.appendChild(badge);
          container.appendChild(pageWrapper);
        }

        setLoading(false);
      } catch {
        if (!cancelled) {
          setUseFrameFallback(true);
          setLoading(false);
        }
      }
    }

    renderPdf();
    return () => {
      cancelled = true;
    };
  }, [pdfUrl, scale, localFallbackUrl]);

  const title =
    course?.title ||
    slug
      .split('-')
      .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
      .join(' ');

  return (
    <div
      onContextMenu={(e) => e.preventDefault()}
      onDragStart={(e) => e.preventDefault()}
      className="min-h-screen select-none bg-slate-100 text-brand-navy"
    >
      <style>{`@media print { body { display: none !important; } }`}</style>

      <div className="sticky top-0 z-30 border-b border-slate-200 bg-white/95 px-4 py-3 shadow-xs backdrop-blur sm:px-6">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-3">
          <div>
            <h1 className="text-sm font-extrabold text-brand-navy sm:text-base">{title}</h1>
            <span className="inline-flex items-center gap-1 text-[11px] font-semibold text-amber-700">
              <Lock className="h-3 w-3" />
              View-Only Course Catalog {numPages > 0 ? `(${numPages} Pages)` : ''}
            </span>
          </div>

          <div className="flex items-center gap-2">
            {!pdfMissing && !useFrameFallback && (
              <div className="inline-flex items-center rounded-lg border border-slate-200 bg-brand-surface p-0.5">
                <button
                  type="button"
                  onClick={() => setScale((s) => Math.max(0.75, Number((s - 0.15).toFixed(2))))}
                  className="rounded-md p-1.5 text-brand-navy hover:bg-white"
                  title="Zoom Out"
                >
                  <ZoomOut className="h-4 w-4" />
                </button>
                <span className="px-2 text-xs font-bold text-brand-navy">
                  {Math.round(scale * 100)}%
                </span>
                <button
                  type="button"
                  onClick={() => setScale((s) => Math.min(2.0, Number((s + 0.15).toFixed(2))))}
                  className="rounded-md p-1.5 text-brand-navy hover:bg-white"
                  title="Zoom In"
                >
                  <ZoomIn className="h-4 w-4" />
                </button>
              </div>
            )}

            <Button variant="outline" size="sm" to={`/courses/${slug}`}>
              <BookOpen className="h-3.5 w-3.5" />
              Course Details
            </Button>

            <Button variant="primary" size="sm" to={`/enroll?course=${slug}`}>
              Enroll Now
              <ArrowRight className="h-3.5 w-3.5" />
            </Button>
          </div>
        </div>
      </div>

      <main className="mx-auto max-w-5xl px-4 py-8 sm:px-6">
        {loading && (
          <div className="flex flex-col items-center justify-center py-20 text-brand-muted">
            <Loader2 className="h-8 w-8 animate-spin text-brand-primary" />
            <p className="mt-3 text-sm font-semibold">Loading Course Catalog...</p>
          </div>
        )}

        {pdfMissing ? (
          <div className="mx-auto max-w-xl rounded-2xl border border-slate-200 bg-white p-8 text-center shadow-card">
            <FileText className="mx-auto h-10 w-10 text-amber-500" />
            <h2 className="mt-3 text-lg font-extrabold text-brand-navy">
              Catalog PDF Uploading Soon for {title}
            </h2>
            <p className="mt-2 text-sm text-brand-muted">
              The detailed brochure PDF for this track is being finalized. You can still review the full syllabus topics and fee tiers on the Course Details page.
            </p>
            <div className="mt-6 flex flex-wrap justify-center gap-3">
              <Button variant="primary" size="sm" to={`/courses/${slug}`}>
                View Course Syllabus &amp; Fees
              </Button>
              <Link
                to="/courses"
                className="inline-flex items-center rounded-lg border border-slate-300 px-4 py-2 text-xs font-bold text-brand-navy hover:bg-brand-surface"
              >
                Browse All Courses
              </Link>
            </div>
          </div>
        ) : useFrameFallback ? (
          <div className="overflow-hidden rounded-2xl border border-slate-300 bg-white shadow-lg">
            <iframe
              src={`${pdfUrl}#toolbar=0&navpanes=0&scrollbar=1`}
              title={title}
              className="h-[85vh] w-full border-0"
            />
          </div>
        ) : (
          <div ref={containerRef} className="overflow-x-auto" />
        )}
      </main>
    </div>
  );
}
'@

# 4. Write AdminCoursesTab.jsx with Cover Image Upload + Course Catalog PDF Upload inside Add & Edit Course
Write-CodeFile "src/pages/admin/AdminCoursesTab.jsx" @'
import { useEffect, useRef, useState } from 'react';
import {
  CheckCircle2,
  Edit3,
  ExternalLink,
  FileText,
  FolderPlus,
  Image as ImageIcon,
  Loader2,
  Plus,
  Trash2,
  Upload,
} from 'lucide-react';
import { supabase } from '../../lib/supabase';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

const FALLBACK_CATEGORY_NAMES = [
  'Project Management & Agile',
  'Web & Software Development',
  'Cloud & DevOps',
  'Data & Analytics',
  'AI & Automation',
];

const LEVELS = ['All Levels', 'Beginner', 'Intermediate', 'Advanced'];

const EMPTY_FORM = {
  title: '',
  slug: '',
  category_id: '',
  category_name: 'Project Management & Agile',
  level: 'All Levels',
  duration_label: '8-10 weeks',
  display_order: 1,
  image_url: '',
  short_description: '',
  full_description: '',
  learning_objectives: '',
  practical_projects: '',
  skills_learned: '',
  tools_technologies: '',
  prerequisites: 'Basic computer literacy; no prior coding required',
  assessment_method: 'Weekly assignments, module quizzes & capstone review',
  is_published: true,
  is_featured: false,
};

function slugify(text) {
  return (text || '')
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

export default function AdminCoursesTab({
  courses: propCourses,
  categories: propCategories,
  onRefresh,
  fetchCourses,
  onCourseSaved,
}) {
  const catalogFileInputRef = useRef(null);
  const coverFileInputRef = useRef(null);

  const [courses, setCourses] = useState(Array.isArray(propCourses) ? propCourses : []);
  const [categories, setCategories] = useState(Array.isArray(propCategories) ? propCategories : []);
  const [docsByCourseId, setDocsByCourseId] = useState({});
  const [showForm, setShowForm] = useState(false);
  const [editingCourse, setEditingCourse] = useState(null);
  const [form, setForm] = useState(EMPTY_FORM);
  const [catalogPdfFile, setCatalogPdfFile] = useState(null);
  const [coverImageFile, setCoverImageFile] = useState(null);
  const [coverPreviewDataUrl, setCoverPreviewDataUrl] = useState('');
  const [saving, setSaving] = useState(false);
  const [statusMessage, setStatusMessage] = useState({ type: '', text: '' });

  useEffect(() => {
    if (Array.isArray(propCourses)) {
      setCourses(propCourses);
    }
  }, [propCourses]);

  useEffect(() => {
    if (Array.isArray(propCategories) && propCategories.length > 0) {
      setCategories(propCategories);
    }
  }, [propCategories]);

  function getCategoryLabel(course) {
    if (!course) return 'General';
    if (typeof course.category === 'string' && course.category.trim()) {
      return course.category;
    }
    if (course.category && typeof course.category === 'object' && course.category.name) {
      return String(course.category.name);
    }
    if (course.categories && typeof course.categories === 'object' && course.categories.name) {
      return String(course.categories.name);
    }
    if (course.category_id && categories.length > 0) {
      const matched = categories.find((c) => c.id === course.category_id);
      if (matched?.name) return String(matched.name);
    }
    return 'General';
  }

  async function loadCoursesAndDocs() {
    if (!supabase) return;

    const [{ data: catList }, { data: cList }, { data: dList }] = await Promise.all([
      supabase.from('categories').select('id, name').order('display_order', { ascending: true }),
      supabase
        .from('courses')
        .select('*, category:categories(id, name)')
        .order('display_order', { ascending: true }),
      supabase
        .from('course_documents')
        .select('id, course_id, title, file_url, created_at')
        .eq('visibility', 'public')
        .eq('is_published', true)
        .order('created_at', { ascending: false }),
    ]);

    if (Array.isArray(catList) && catList.length > 0) {
      setCategories(catList);
    }

    if (Array.isArray(cList)) {
      setCourses(cList);
    } else {
      const { data: fallbackList } = await supabase
        .from('courses')
        .select('*')
        .order('display_order', { ascending: true });
      if (Array.isArray(fallbackList)) setCourses(fallbackList);
    }

    const docMap = {};
    (dList || []).forEach((doc) => {
      if (!docMap[doc.course_id]) {
        docMap[doc.course_id] = doc;
      }
    });
    setDocsByCourseId(docMap);

    if (typeof onRefresh === 'function') await onRefresh();
    if (typeof fetchCourses === 'function') await fetchCourses();
    if (typeof onCourseSaved === 'function') await onCourseSaved();
  }

  useEffect(() => {
    loadCoursesAndDocs();
  }, []);

  function resetMediaInputs() {
    setCatalogPdfFile(null);
    setCoverImageFile(null);
    setCoverPreviewDataUrl('');
    if (catalogFileInputRef.current) catalogFileInputRef.current.value = '';
    if (coverFileInputRef.current) coverFileInputRef.current.value = '';
  }

  function openAddForm() {
    const defaultCat = categories[0] || null;
    setEditingCourse(null);
    setForm({
      ...EMPTY_FORM,
      category_id: defaultCat?.id || '',
      category_name: defaultCat?.name || FALLBACK_CATEGORY_NAMES[0],
      display_order: (courses?.length || 0) + 1,
    });
    resetMediaInputs();
    setStatusMessage({ type: '', text: '' });
    setShowForm(true);
  }

  function openEditForm(course) {
    const resolvedCatId =
      course.category_id ||
      (course.category && typeof course.category === 'object' ? course.category.id : '') ||
      categories[0]?.id ||
      '';
    const resolvedCatName = getCategoryLabel(course);

    setEditingCourse(course);
    setForm({
      title: course.title || '',
      slug: course.slug || '',
      category_id: resolvedCatId,
      category_name: resolvedCatName,
      level: course.level || 'All Levels',
      duration_label: course.duration_label || '8-10 weeks',
      display_order: course.display_order ?? 1,
      image_url: course.image_url || '',
      short_description: course.short_description || '',
      full_description: course.full_description || course.description || '',
      learning_objectives: Array.isArray(course.learning_objectives)
        ? course.learning_objectives.join('\n')
        : '',
      practical_projects: Array.isArray(course.practical_projects)
        ? course.practical_projects.join('\n')
        : '',
      skills_learned: Array.isArray(course.skills_learned)
        ? course.skills_learned.join(', ')
        : '',
      tools_technologies: Array.isArray(course.tools_technologies)
        ? course.tools_technologies.join(', ')
        : '',
      prerequisites: course.prerequisites || '',
      assessment_method: course.assessment_method || '',
      is_published: course.is_published ?? true,
      is_featured: course.is_featured ?? false,
    });
    resetMediaInputs();
    setStatusMessage({ type: '', text: '' });
    setShowForm(true);
  }

  function closeForm() {
    setShowForm(false);
    setEditingCourse(null);
    resetMediaInputs();
  }

  function handleCoverImageSelect(e) {
    const file = e.target.files?.[0];
    if (!file) return;
    if (!file.type.startsWith('image/')) {
      setStatusMessage({ type: 'error', text: 'Please choose a valid PNG, JPG, or WebP image.' });
      return;
    }
    if (file.size > 5 * 1024 * 1024) {
      setStatusMessage({ type: 'error', text: 'Cover image must be under 5 MB.' });
      return;
    }
    setCoverImageFile(file);
    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        setCoverPreviewDataUrl(reader.result);
      }
    };
    reader.readAsDataURL(file);
  }

  async function uploadCoverImageFile(cleanSlug, file) {
    if (!file || !supabase) return null;

    const ext = (file.name.split('.').pop() || 'png').toLowerCase().replace(/[^a-z0-9]/g, '') || 'png';
    const fileName = `${cleanSlug}/${Date.now()}-${cleanSlug}-cover.${ext}`;

    // Try dedicated course-images bucket first; fall back to course-catalogs/covers if needed
    let bucketName = 'course-images';
    let objectPath = fileName;

    let { error: uploadErr } = await supabase.storage
      .from(bucketName)
      .upload(objectPath, file, {
        contentType: file.type || 'image/png',
        upsert: true,
      });

    if (uploadErr) {
      bucketName = 'course-catalogs';
      objectPath = `covers/${fileName}`;
      const fallbackRes = await supabase.storage
        .from(bucketName)
        .upload(objectPath, file, {
          contentType: file.type || 'image/png',
          upsert: true,
        });
      if (fallbackRes.error) throw fallbackRes.error;
    }

    const { data: publicData } = supabase.storage.from(bucketName).getPublicUrl(objectPath);
    if (!publicData?.publicUrl) {
      throw new Error('Could not generate public URL for uploaded cover image.');
    }
    return publicData.publicUrl;
  }

  async function uploadCatalogPdf(courseRecord, file) {
    if (!courseRecord?.id || !file || !supabase) return;

    const storagePath = `${courseRecord.slug}/${Date.now()}-${courseRecord.slug}-catalog.pdf`;
    const { error: uploadError } = await supabase.storage
      .from('course-catalogs')
      .upload(storagePath, file, {
        contentType: 'application/pdf',
        upsert: true,
      });

    if (uploadError) throw uploadError;

    const { data: publicData } = supabase.storage
      .from('course-catalogs')
      .getPublicUrl(storagePath);

    if (!publicData?.publicUrl) {
      throw new Error('Could not generate public URL for uploaded PDF.');
    }

    await supabase
      .from('course_documents')
      .delete()
      .eq('course_id', courseRecord.id)
      .eq('visibility', 'public');

    const { error: docError } = await supabase.from('course_documents').insert({
      course_id: courseRecord.id,
      title: `${courseRecord.title} - Course Catalog`,
      file_url: publicData.publicUrl,
      visibility: 'public',
      is_published: true,
      allow_download: false,
    });

    if (docError) throw docError;
  }

  async function handleRemoveUploadedPdf(courseId) {
    const existingDoc = docsByCourseId[courseId];
    if (!existingDoc || !supabase) return;

    setSaving(true);
    try {
      const { error } = await supabase
        .from('course_documents')
        .delete()
        .eq('id', existingDoc.id);
      if (error) throw error;
      await loadCoursesAndDocs();
      setStatusMessage({ type: 'success', text: 'Uploaded catalog PDF removed.' });
    } catch (err) {
      setStatusMessage({
        type: 'error',
        text: err?.message || 'Failed to remove uploaded PDF.',
      });
    } finally {
      setSaving(false);
    }
  }

  async function handleSaveCourse(e) {
    e.preventDefault();
    if (!supabase) return;

    const cleanTitle = form.title.trim();
    const cleanSlug = slugify(form.slug || cleanTitle);
    if (!cleanTitle || !cleanSlug) {
      setStatusMessage({ type: 'error', text: 'Course Title is required.' });
      return;
    }

    setSaving(true);
    setStatusMessage({ type: '', text: '' });

    try {
      let finalImageUrl = (form.image_url || '').trim() || null;
      if (coverImageFile) {
        finalImageUrl = await uploadCoverImageFile(cleanSlug, coverImageFile);
      }

      const payload = {
        title: cleanTitle,
        slug: cleanSlug,
        level: form.level,
        duration_label: form.duration_label.trim() || '8-10 weeks',
        display_order: Number(form.display_order) || 1,
        image_url: finalImageUrl,
        short_description: form.short_description.trim(),
        full_description: form.full_description.trim() || null,
        learning_objectives: form.learning_objectives
          .split('\n')
          .map((s) => s.trim())
          .filter(Boolean),
        practical_projects: form.practical_projects
          .split('\n')
          .map((s) => s.trim())
          .filter(Boolean),
        skills_learned: form.skills_learned
          .split(',')
          .map((s) => s.trim())
          .filter(Boolean),
        tools_technologies: form.tools_technologies
          .split(',')
          .map((s) => s.trim())
          .filter(Boolean),
        prerequisites: form.prerequisites.trim() || null,
        assessment_method: form.assessment_method.trim() || null,
        is_published: Boolean(form.is_published),
        is_featured: Boolean(form.is_featured),
      };

      if (form.category_id) {
        payload.category_id = form.category_id;
      } else if (form.category_name) {
        payload.category = form.category_name;
      }

      let savedRecord = null;

      if (editingCourse?.id) {
        const { data, error } = await supabase
          .from('courses')
          .update(payload)
          .eq('id', editingCourse.id)
          .select('id, title, slug')
          .single();
        if (error) throw error;
        savedRecord = data;
      } else {
        const { data, error } = await supabase
          .from('courses')
          .insert(payload)
          .select('id, title, slug')
          .single();
        if (error) throw error;
        savedRecord = data;
      }

      const hadPdfSelected = Boolean(catalogPdfFile);
      const hadImgSelected = Boolean(coverImageFile);

      if (catalogPdfFile && savedRecord) {
        try {
          await uploadCatalogPdf(savedRecord, catalogPdfFile);
        } catch (pdfErr) {
          await loadCoursesAndDocs();
          closeForm();
          setStatusMessage({
            type: 'error',
            text: `Course saved, but PDF upload failed: ${pdfErr?.message || 'Check course-catalogs bucket in Supabase.'}`,
          });
          return;
        }
      }

      await loadCoursesAndDocs();
      closeForm();
      setStatusMessage({
        type: 'success',
        text:
          hadPdfSelected && hadImgSelected
            ? `Saved "${cleanTitle}" with cover image and view-only Catalog PDF.`
            : hadPdfSelected
            ? `Saved "${cleanTitle}" and uploaded its view-only Catalog PDF.`
            : hadImgSelected
            ? `Saved "${cleanTitle}" and uploaded its cover image.`
            : `Saved "${cleanTitle}" successfully.`,
      });
    } catch (err) {
      setStatusMessage({
        type: 'error',
        text: err?.message || 'Failed to save course.',
      });
    } finally {
      setSaving(false);
    }
  }

  async function handleTogglePublish(course) {
    if (!supabase) return;
    const { error } = await supabase
      .from('courses')
      .update({ is_published: !course.is_published })
      .eq('id', course.id);
    if (!error) {
      await loadCoursesAndDocs();
    }
  }

  async function handleDeleteCourse(course) {
    if (!supabase) return;
    if (!window.confirm(`Delete "${course.title}"? This action cannot be undone.`)) return;
    const { error } = await supabase.from('courses').delete().eq('id', course.id);
    if (!error) {
      await loadCoursesAndDocs();
      setStatusMessage({ type: 'success', text: `Deleted "${course.title}".` });
    }
  }

  const activeExistingDoc = editingCourse?.id ? docsByCourseId[editingCourse.id] : null;
  const activeCoverPreview = coverPreviewDataUrl || (form.image_url || '').trim();

  return (
    <section className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card sm:p-8">
      {/* Header */}
      <div className="flex flex-wrap items-center justify-between gap-4 border-b border-slate-100 pb-5">
        <div>
          <h2 className="text-lg font-extrabold text-brand-navy">
            2. Courses Catalog ({courses.length})
          </h2>
          <p className="mt-1 text-xs text-brand-muted">
            Published courses immediately appear on your Homepage, Courses Catalog, and Pricing pages.
          </p>
        </div>

        <Button variant="primary" size="sm" onClick={openAddForm}>
          <Plus className="h-4 w-4" />
          <span>Add New Course</span>
        </Button>
      </div>

      {/* Status Alert */}
      {statusMessage.text && (
        <div
          className={`mt-4 flex items-center gap-2 rounded-xl border p-3.5 text-xs font-semibold ${
            statusMessage.type === 'success'
              ? 'border-emerald-200 bg-emerald-50 text-emerald-900'
              : 'border-rose-200 bg-rose-50 text-rose-900'
          }`}
        >
          <CheckCircle2 className="h-4 w-4 shrink-0" />
          <span>{statusMessage.text}</span>
        </div>
      )}

      {/* Add / Edit Course Form */}
      {showForm && (
        <form
          onSubmit={handleSaveCourse}
          className="mt-6 rounded-2xl border border-slate-200 bg-brand-surface/50 p-5 sm:p-6"
        >
          <div className="mb-5 flex items-center justify-between border-b border-slate-200/80 pb-3">
            <h3 className="flex items-center gap-2 text-base font-extrabold text-brand-navy">
              <FolderPlus className="h-4 w-4 text-brand-primary" />
              <span>{editingCourse ? `Edit Course: ${editingCourse.title}` : 'Add New Course'}</span>
            </h3>
            <button
              type="button"
              onClick={closeForm}
              className="text-xs font-bold text-brand-muted hover:text-brand-navy"
            >
              Cancel
            </button>
          </div>

          {/* Row 1: Title, Slug, Category */}
          <div className="grid gap-4 sm:grid-cols-3">
            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">
                Course Title *
              </label>
              <input
                type="text"
                required
                value={form.title}
                onChange={(e) => {
                  const nextTitle = e.target.value;
                  setForm((prev) => ({
                    ...prev,
                    title: nextTitle,
                    slug: editingCourse ? prev.slug : slugify(nextTitle),
                  }));
                }}
                placeholder="e.g., Jira & Confluence Mastery"
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>

            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">URL Slug</label>
              <input
                type="text"
                value={form.slug}
                onChange={(e) => setForm((prev) => ({ ...prev, slug: slugify(e.target.value) }))}
                placeholder="jira-and-confluence"
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>

            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">Category</label>
              {categories.length > 0 ? (
                <select
                  value={form.category_id}
                  onChange={(e) => {
                    const selectedId = e.target.value;
                    const foundCat = categories.find((c) => c.id === selectedId);
                    setForm((prev) => ({
                      ...prev,
                      category_id: selectedId,
                      category_name: foundCat?.name || prev.category_name,
                    }));
                  }}
                  className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
                >
                  {categories.map((cat) => (
                    <option key={cat.id} value={cat.id}>
                      {String(cat.name)}
                    </option>
                  ))}
                </select>
              ) : (
                <select
                  value={form.category_name}
                  onChange={(e) =>
                    setForm((prev) => ({ ...prev, category_name: e.target.value }))
                  }
                  className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
                >
                  {FALLBACK_CATEGORY_NAMES.map((catName) => (
                    <option key={catName} value={catName}>
                      {catName}
                    </option>
                  ))}
                </select>
              )}
            </div>
          </div>

          {/* Row 2: Level, Duration, Display Order */}
          <div className="mt-4 grid gap-4 sm:grid-cols-3">
            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">
                Difficulty Level
              </label>
              <select
                value={form.level}
                onChange={(e) => setForm((prev) => ({ ...prev, level: e.target.value }))}
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              >
                {LEVELS.map((lvl) => (
                  <option key={lvl} value={lvl}>
                    {lvl}
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">Duration Label</label>
              <input
                type="text"
                value={form.duration_label}
                onChange={(e) =>
                  setForm((prev) => ({ ...prev, duration_label: e.target.value }))
                }
                placeholder="e.g., 10-12 weeks"
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>

            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">Display Order</label>
              <input
                type="number"
                min="1"
                value={form.display_order}
                onChange={(e) =>
                  setForm((prev) => ({ ...prev, display_order: e.target.value }))
                }
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>
          </div>

          {/* Short Summary */}
          <div className="mt-4">
            <label className="mb-1 block text-xs font-bold text-brand-navy">
              Short Summary (Shown on Course Cards) *
            </label>
            <textarea
              rows={2}
              required
              value={form.short_description}
              onChange={(e) =>
                setForm((prev) => ({ ...prev, short_description: e.target.value }))
              }
              placeholder="Concise 1-2 line overview shown on the Course Card..."
              className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
            />
          </div>

          {/* Detailed Course Overview */}
          <div className="mt-4">
            <label className="mb-1 block text-xs font-bold text-brand-navy">
              Detailed Course Overview
            </label>
            <textarea
              rows={3}
              value={form.full_description}
              onChange={(e) =>
                setForm((prev) => ({ ...prev, full_description: e.target.value }))
              }
              placeholder="Full description shown on the Course Details page..."
              className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
            />
          </div>

          {/* Learning Objectives & Practical Projects */}
          <div className="mt-4 grid gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">
                Learning Objectives (One per line)
              </label>
              <textarea
                rows={3}
                value={form.learning_objectives}
                onChange={(e) =>
                  setForm((prev) => ({ ...prev, learning_objectives: e.target.value }))
                }
                placeholder={'Plan end-to-end SDLC delivery\nConfigure Scrum & Kanban boards'}
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>

            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">
                Practical Projects (One per line)
              </label>
              <textarea
                rows={3}
                value={form.practical_projects}
                onChange={(e) =>
                  setForm((prev) => ({ ...prev, practical_projects: e.target.value }))
                }
                placeholder={'End-to-End Agile Release Plan\nRisk Register & Stakeholder Matrix'}
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>
          </div>

          {/* Skills Learned & Tools */}
          <div className="mt-4 grid gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">
                Skills Learned (Comma-separated)
              </label>
              <input
                type="text"
                value={form.skills_learned}
                onChange={(e) =>
                  setForm((prev) => ({ ...prev, skills_learned: e.target.value }))
                }
                placeholder="Agile, Scrum, Sprint Planning, Risk Management"
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>

            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">
                Tools &amp; Technologies (Comma-separated)
              </label>
              <input
                type="text"
                value={form.tools_technologies}
                onChange={(e) =>
                  setForm((prev) => ({ ...prev, tools_technologies: e.target.value }))
                }
                placeholder="Jira, Confluence, Trello, Asana, MS Project"
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>
          </div>

          {/* Prerequisites & Assessment Method */}
          <div className="mt-4 grid gap-4 sm:grid-cols-2">
            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">Prerequisites</label>
              <input
                type="text"
                value={form.prerequisites}
                onChange={(e) =>
                  setForm((prev) => ({ ...prev, prerequisites: e.target.value }))
                }
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>

            <div>
              <label className="mb-1 block text-xs font-bold text-brand-navy">
                Assessment Method
              </label>
              <input
                type="text"
                value={form.assessment_method}
                onChange={(e) =>
                  setForm((prev) => ({ ...prev, assessment_method: e.target.value }))
                }
                className="w-full rounded-xl border border-slate-300 bg-white px-3.5 py-2 text-sm text-brand-navy focus:border-brand-primary focus:outline-none"
              />
            </div>
          </div>

          {/* Course Media Row: Cover Image (Left) + Catalog PDF (Right) */}
          <div className="mt-5 grid gap-4 lg:grid-cols-2">
            {/* 1. Course Cover Image Upload */}
            <div className="rounded-xl border border-slate-200 bg-white p-4">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div>
                  <div className="flex items-center gap-1.5 text-xs font-bold text-brand-navy">
                    <ImageIcon className="h-4 w-4 text-brand-primary" />
                    <span>Course Cover Image (Optional)</span>
                  </div>
                  <p className="mt-0.5 text-[11px] text-brand-muted">
                    Recommended 16:9 banner (PNG, JPG, WebP). Falls back to built-in artwork if blank.
                  </p>
                </div>

                {activeCoverPreview && (
                  <button
                    type="button"
                    onClick={() => {
                      setCoverImageFile(null);
                      setCoverPreviewDataUrl('');
                      if (coverFileInputRef.current) coverFileInputRef.current.value = '';
                      setForm((prev) => ({ ...prev, image_url: '' }));
                    }}
                    className="inline-flex items-center gap-1 rounded-lg border border-rose-200 bg-rose-50 px-2.5 py-1 text-[11px] font-bold text-rose-700 hover:bg-rose-100"
                  >
                    <Trash2 className="h-3 w-3" />
                    <span>Remove</span>
                  </button>
                )}
              </div>

              {activeCoverPreview && (
                <div className="mt-3 overflow-hidden rounded-lg border border-slate-200 bg-slate-900">
                  <img
                    src={activeCoverPreview}
                    alt="Course cover preview"
                    className="h-28 w-full object-cover"
                  />
                </div>
              )}

              <div className="mt-3 flex flex-wrap items-center gap-2.5">
                <label className="inline-flex cursor-pointer items-center gap-2 rounded-lg bg-brand-navy px-3.5 py-2 text-xs font-bold text-white shadow-xs transition-colors hover:bg-brand-primary">
                  <Upload className="h-3.5 w-3.5" />
                  <span>{activeCoverPreview ? 'Change Cover Image' : 'Upload Cover Image'}</span>
                  <input
                    ref={coverFileInputRef}
                    type="file"
                    accept="image/png,image/jpeg,image/webp"
                    className="hidden"
                    onChange={handleCoverImageSelect}
                  />
                </label>

                {coverImageFile && (
                  <span className="text-xs font-semibold text-brand-navy">
                    {coverImageFile.name}
                  </span>
                )}
              </div>

              <div className="mt-2.5">
                <input
                  type="url"
                  value={form.image_url}
                  onChange={(e) => {
                    setCoverImageFile(null);
                    setCoverPreviewDataUrl('');
                    setForm((prev) => ({ ...prev, image_url: e.target.value }));
                  }}
                  placeholder="Or paste cover image URL (https://...)"
                  className="w-full rounded-lg border border-slate-200 bg-brand-surface/50 px-3 py-1.5 text-xs text-brand-navy focus:border-brand-primary focus:bg-white focus:outline-none"
                />
              </div>
            </div>

            {/* 2. Course Catalog / Syllabus PDF Upload */}
            <div className="rounded-xl border border-amber-200/90 bg-amber-50/50 p-4">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div>
                  <div className="flex items-center gap-1.5 text-xs font-bold text-brand-navy">
                    <FileText className="h-4 w-4 text-amber-700" />
                    <span>Course Catalog / Syllabus PDF (View-Only, Optional)</span>
                  </div>
                  <p className="mt-0.5 text-[11px] text-brand-muted">
                    Choose a .pdf brochure from your computer. Uploads automatically when you click{' '}
                    {editingCourse ? 'Update Course' : 'Create Course'}.
                  </p>
                </div>

                {activeExistingDoc && (
                  <div className="flex items-center gap-2">
                    <a
                      href={`/catalog/${editingCourse.slug}`}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1 rounded-lg border border-emerald-300 bg-emerald-50 px-2.5 py-1 text-[11px] font-bold text-emerald-800 hover:bg-emerald-100"
                    >
                      <span>View PDF</span>
                      <ExternalLink className="h-3 w-3" />
                    </a>
                    <button
                      type="button"
                      onClick={() => handleRemoveUploadedPdf(editingCourse.id)}
                      disabled={saving}
                      className="inline-flex items-center gap-1 rounded-lg border border-rose-200 bg-rose-50 px-2.5 py-1 text-[11px] font-bold text-rose-700 hover:bg-rose-100"
                    >
                      <Trash2 className="h-3 w-3" />
                      <span>Remove</span>
                    </button>
                  </div>
                )}
              </div>

              <div className="mt-3 flex flex-wrap items-center gap-3">
                <label className="inline-flex cursor-pointer items-center gap-2 rounded-lg bg-brand-primary px-3.5 py-2 text-xs font-bold text-white shadow-xs transition-colors hover:bg-brand-navy">
                  <Upload className="h-3.5 w-3.5" />
                  <span>{catalogPdfFile ? 'Change PDF File' : 'Upload PDF'}</span>
                  <input
                    ref={catalogFileInputRef}
                    type="file"
                    accept=".pdf,application/pdf"
                    className="hidden"
                    onChange={(e) => {
                      const f = e.target.files?.[0];
                      if (f && (f.type === 'application/pdf' || f.name.toLowerCase().endsWith('.pdf'))) {
                        setCatalogPdfFile(f);
                      }
                    }}
                  />
                </label>

                {catalogPdfFile ? (
                  <div className="flex items-center gap-2 text-xs font-semibold text-brand-navy">
                    <span>{catalogPdfFile.name}</span>
                    <button
                      type="button"
                      onClick={() => {
                        setCatalogPdfFile(null);
                        if (catalogFileInputRef.current) catalogFileInputRef.current.value = '';
                      }}
                      className="text-[11px] font-bold text-rose-600 hover:underline"
                    >
                      Clear
                    </button>
                  </div>
                ) : (
                  <span className="text-xs text-brand-muted">
                    {activeExistingDoc
                      ? 'Custom PDF active (upload a new PDF to replace it).'
                      : 'No custom PDF selected (built-in catalog used if available).'}
                  </span>
                )}
              </div>
            </div>
          </div>

          {/* Checkboxes & Form Submit */}
          <div className="mt-5 flex flex-wrap items-center justify-between gap-4 border-t border-slate-200/80 pt-4">
            <div className="flex flex-wrap items-center gap-5">
              <label className="inline-flex items-center gap-2 text-xs font-semibold text-brand-navy">
                <input
                  type="checkbox"
                  checked={form.is_published}
                  onChange={(e) =>
                    setForm((prev) => ({ ...prev, is_published: e.target.checked }))
                  }
                  className="h-4 w-4 rounded border-slate-300 text-brand-primary"
                />
                <span>Published on Website</span>
              </label>

              <label className="inline-flex items-center gap-2 text-xs font-semibold text-brand-navy">
                <input
                  type="checkbox"
                  checked={form.is_featured}
                  onChange={(e) =>
                    setForm((prev) => ({ ...prev, is_featured: e.target.checked }))
                  }
                  className="h-4 w-4 rounded border-slate-300 text-brand-primary"
                />
                <span>Featured on Homepage</span>
              </label>
            </div>

            <div className="flex items-center gap-2.5">
              <Button type="button" variant="outline" size="sm" onClick={closeForm}>
                Cancel
              </Button>
              <Button type="submit" variant="primary" size="sm" disabled={saving}>
                {saving ? (
                  <>
                    <Loader2 className="h-4 w-4 animate-spin" />
                    <span>Saving...</span>
                  </>
                ) : (
                  <span>{editingCourse ? 'Update Course' : 'Create Course'}</span>
                )}
              </Button>
            </div>
          </div>
        </form>
      )}

      {/* Courses List Table */}
      <div className="mt-6 overflow-x-auto rounded-xl border border-slate-200">
        <table className="w-full text-left text-xs">
          <thead className="bg-brand-surface text-[11px] font-bold uppercase text-brand-muted">
            <tr>
              <th className="px-4 py-3">Course</th>
              <th className="px-4 py-3">Category</th>
              <th className="px-4 py-3">Duration / Level</th>
              <th className="px-4 py-3">Status</th>
              <th className="px-4 py-3 text-right">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {courses.map((course) => {
              const hasUploadedPdf = Boolean(docsByCourseId[course.id]);
              return (
                <tr key={course.id} className="hover:bg-slate-50/70">
                  <td className="px-4 py-3">
                    <div className="flex items-center gap-3">
                      {course.image_url ? (
                        <img
                          src={course.image_url}
                          alt={String(course.title || '')}
                          className="h-9 w-14 shrink-0 rounded-md border border-slate-200 object-cover"
                        />
                      ) : (
                        <div className="flex h-9 w-14 shrink-0 items-center justify-center rounded-md border border-slate-200 bg-brand-surface text-[10px] font-bold text-brand-muted">
                          Auto
                        </div>
                      )}
                      <div>
                        <div className="font-bold text-brand-navy">{String(course.title || '')}</div>
                        <div className="text-[11px] text-brand-muted">{String(course.slug || '')}</div>
                      </div>
                    </div>
                  </td>
                  <td className="px-4 py-3 text-brand-muted">{getCategoryLabel(course)}</td>
                  <td className="px-4 py-3 text-brand-muted">
                    {String(course.duration_label || '')} ({String(course.level || '')})
                  </td>
                  <td className="px-4 py-3">
                    <div className="flex flex-wrap items-center gap-1.5">
                      <Badge variant={course.is_published ? 'green' : 'slate'}>
                        {course.is_published ? 'Published' : 'Draft'}
                      </Badge>
                      {course.is_featured && <Badge variant="blue">Featured</Badge>}
                      {hasUploadedPdf && <Badge variant="amber">PDF</Badge>}
                    </div>
                  </td>
                  <td className="px-4 py-3 text-right">
                    <div className="inline-flex items-center gap-2">
                      <a
                        href={`/catalog/${course.slug}`}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="rounded-lg border border-amber-200 bg-amber-50/70 px-2 py-1 text-[11px] font-bold text-amber-900 hover:bg-amber-100"
                        title="Open View-Only Catalog PDF"
                      >
                        PDF
                      </a>
                      <button
                        type="button"
                        onClick={() => handleTogglePublish(course)}
                        className="rounded-lg border border-slate-200 px-2.5 py-1 text-[11px] font-semibold text-brand-navy hover:bg-brand-surface"
                      >
                        {course.is_published ? 'Unpublish' : 'Publish'}
                      </button>
                      <button
                        type="button"
                        onClick={() => openEditForm(course)}
                        className="rounded-lg p-1.5 text-brand-primary hover:bg-brand-surface"
                        title="Edit Course, Cover Image & PDF"
                      >
                        <Edit3 className="h-3.5 w-3.5" />
                      </button>
                      <button
                        type="button"
                        onClick={() => handleDeleteCourse(course)}
                        className="rounded-lg p-1.5 text-rose-600 hover:bg-rose-50"
                        title="Delete Course"
                      >
                        <Trash2 className="h-3.5 w-3.5" />
                      </button>
                    </div>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </section>
  );
}
'@

Write-Host ""
Write-Host "Updated AdminCoursesTab.jsx with Cover Image + PDF Upload! Reload /admin in Chrome." -ForegroundColor Cyan
