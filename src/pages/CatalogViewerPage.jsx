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
          badge.textContent = `HikeAxis Course Catalog â€¢ Page ${pageNum} of ${pdf.numPages}`;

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