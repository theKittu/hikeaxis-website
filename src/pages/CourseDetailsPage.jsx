import { useEffect, useState } from 'react';
import { useParams, useSearchParams } from 'react-router-dom';
import {
  ArrowLeft,
  ArrowRight,
  Award,
  BookOpen,
  CalendarCheck,
  CheckCircle2,
  ChevronDown,
  ClipboardCheck,
  Clock,
  Download,
  Eye,
  FileText,
  FolderKanban,
  Layers,
  Tag,
  UserCheck,
  Wrench,
} from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import {
  TRAINING_MODE_SHORT_LABELS,
  calculateEffectivePrice,
  formatINR,
  formatOfferDate,
} from '../lib/pricing';
import PageHeader from '../components/common/PageHeader';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';
import CourseCard from '../components/courses/CourseCard';
import CourseArtwork from '../components/courses/CourseArtwork';
import PublicPdfModal from '../components/courses/PublicPdfModal';
import { TechBadge } from '../components/common/TechIcon';
import { EmptyState, ErrorBanner } from '../components/common/StateViews';

const MODE_ORDER = ['group_5_10', 'group_2_4', 'one_to_one'];

function toArray(val) {
  if (Array.isArray(val)) return val;
  return [];
}

export default function CourseDetailsPage({ onOpenDemoModal }) {
  const { slug } = useParams();
  const [searchParams] = useSearchParams();
  const preselectedBatchId = searchParams.get('batch') || '';

  const [course, setCourse] = useState(null);
  const [modules, setModules] = useState([]);
  const [batches, setBatches] = useState([]);
  const [faqs, setFaqs] = useState([]);
  const [publicPdf, setPublicPdf] = useState(null);
  const [relatedCourses, setRelatedCourses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const [selectedMode, setSelectedMode] = useState('group_5_10');
  const [selectedBatchId, setSelectedBatchId] = useState(preselectedBatchId);
  const [openModuleId, setOpenModuleId] = useState(null);
  const [pdfModalOpen, setPdfModalOpen] = useState(false);

  const fetchCourseDetails = async () => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      setError('Database connection is not configured.');
      return;
    }

    setLoading(true);
    setError(null);

    try {
      const { data: courseData, error: courseErr } = await supabase
        .from('courses')
        .select(`
          *,
          category:course_categories(id, name, slug),
          pricing:course_pricing(*)
        `)
        .eq('slug', slug)
        .eq('is_published', true)
        .eq('is_active', true)
        .maybeSingle();

      if (courseErr) throw courseErr;

      if (!courseData) {
        setCourse(null);
        setLoading(false);
        return;
      }

      setCourse(courseData);

      const activePricing = (courseData.pricing || []).filter((p) => p.is_active && p.show_price);
      if (activePricing.length > 0) {
        const ordered = MODE_ORDER.find((m) => activePricing.some((p) => p.training_mode === m));
        setSelectedMode(ordered || activePricing[0].training_mode);
      }

      const [modRes, batchRes, faqRes, docRes, relRes] = await Promise.all([
        supabase
          .from('course_modules')
          .select(`
            id,
            title,
            description,
            display_order,
            lessons:course_lessons(id, title, summary, duration_minutes, display_order)
          `)
          .eq('course_id', courseData.id)
          .order('display_order', { ascending: true }),
        supabase
          .from('batches')
          .select('*')
          .eq('course_id', courseData.id)
          .order('start_date', { ascending: true }),
        supabase
          .from('faqs')
          .select('*')
          .eq('course_id', courseData.id)
          .eq('is_published', true)
          .order('display_order', { ascending: true }),
        supabase
          .from('course_documents')
          .select('*')
          .eq('course_id', courseData.id)
          .eq('visibility', 'public')
          .eq('is_published', true)
          .order('created_at', { ascending: false })
          .limit(1),
        supabase
          .from('courses')
          .select(`
            id,
            title,
            slug,
            short_description,
            duration_label,
            level,
            image_url,
            tools_technologies,
            category:course_categories(id, name, slug),
            pricing:course_pricing(*)
          `)
          .eq('is_published', true)
          .eq('is_active', true)
          .neq('id', courseData.id)
          .limit(3),
      ]);

      const sortedModules = (modRes.data || []).map((m) => ({
        ...m,
        lessons: (m.lessons || []).sort((a, b) => a.display_order - b.display_order),
      }));

      setModules(sortedModules);
      if (sortedModules.length > 0) {
        setOpenModuleId(sortedModules[0].id);
      }
      const visibleBatches = (batchRes.data || []).filter(
        (b) =>
          b.is_published !== false &&
          (!b.status || ['upcoming', 'ongoing', 'active'].includes(String(b.status).toLowerCase()))
      );
      setBatches(visibleBatches);
      setFaqs(faqRes.data || []);
      setPublicPdf((docRes.data || [])[0] || null);
      setRelatedCourses(relRes.data || []);
    } catch (err) {
      setError(err?.message || 'Unable to load course details.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCourseDetails();
  }, [slug]);

  if (loading) {
    return (
      <div className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8 animate-pulse">
        <div className="h-6 w-48 rounded bg-slate-200" />
        <div className="mt-4 h-10 w-2/3 rounded bg-slate-200" />
        <div className="mt-3 h-5 w-1/2 rounded bg-slate-100" />
        <div className="mt-10 grid gap-8 lg:grid-cols-12">
          <div className="h-96 rounded-2xl bg-slate-100 lg:col-span-8" />
          <div className="h-96 rounded-2xl bg-slate-100 lg:col-span-4" />
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="mx-auto max-w-4xl px-4 py-16 sm:px-6 lg:px-8">
        <ErrorBanner message={error} onRetry={fetchCourseDetails} />
      </div>
    );
  }

  if (!course) {
    return (
      <section className="mx-auto max-w-xl px-4 py-24 text-center sm:px-6 lg:px-8">
        <h1 className="text-2xl font-bold text-brand-navy">Course Not Found</h1>
        <p className="mt-2 text-sm text-brand-muted">
          This course may not be published yet or the link may have changed.
        </p>
        <div className="mt-6">
          <Button variant="primary" to="/courses">
            <ArrowLeft className="h-4 w-4" />
            Browse All Courses
          </Button>
        </div>
      </section>
    );
  }

  const pricingTiers = MODE_ORDER.map((mode) => {
    const raw = (course.pricing || []).find(
      (p) => p.training_mode === mode && p.is_active && p.show_price
    );
    return raw ? calculateEffectivePrice(raw) : null;
  }).filter(Boolean);

  const activeTier =
    pricingTiers.find((t) => t.trainingMode === selectedMode) || pricingTiers[0] || null;

  const objectives = toArray(course.learning_objectives);
  const skills = toArray(course.skills_learned);
  const tools = toArray(course.tools_technologies);
  const projects = toArray(course.practical_projects);

  const syllabusPdfUrl = course.syllabus_pdf_url || publicPdf?.file_url || '';
  const activePdfDoc =
    publicPdf ||
    (syllabusPdfUrl
      ? {
          id: `course-syllabus-${course.id}`,
          title: `${course.title} — Syllabus PDF`,
          file_url: syllabusPdfUrl,
          allow_download: false,
        }
      : null);

  const enrollHref = selectedBatchId
    ? `/enroll?course=${course.slug}&mode=${selectedMode}&batch=${selectedBatchId}`
    : `/enroll?course=${course.slug}&mode=${selectedMode}`;

  return (
    <>
      <PageHeader
        eyebrow={course.category?.name || 'IT Training Program'}
        title={course.title}
        description={course.short_description}
        breadcrumbs={[{ label: 'Courses', to: '/courses' }, { label: course.title }]}
      />

      <section className="bg-white py-12">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-10 lg:grid-cols-12">
            <div className="space-y-10 lg:col-span-8">
              <div className="overflow-hidden rounded-2xl border border-slate-200 shadow-card">
                {course.image_url ? (
                  <img src={course.image_url} alt={course.title} className="h-56 w-full object-cover" />
                ) : (
                  <CourseArtwork course={course} />
                )}
              </div>

              <div className="grid gap-4 rounded-2xl border border-slate-200 bg-brand-surface p-5 sm:grid-cols-3">
                <div className="flex items-center gap-3">
                  <Clock className="h-5 w-5 text-brand-primary" />
                  <div>
                    <span className="block text-xs text-brand-muted">Duration</span>
                    <span className="text-sm font-bold text-brand-navy">{course.duration_label}</span>
                  </div>
                </div>
                <div className="flex items-center gap-3">
                  <Award className="h-5 w-5 text-brand-primary" />
                  <div>
                    <span className="block text-xs text-brand-muted">Course Level</span>
                    <span className="text-sm font-bold text-brand-navy">{course.level}</span>
                  </div>
                </div>
                <div className="flex items-center gap-3">
                  <Layers className="h-5 w-5 text-brand-primary" />
                  <div>
                    <span className="block text-xs text-brand-muted">Training Modes</span>
                    <span className="text-sm font-bold text-brand-navy">
                      {pricingTiers.length > 0
                        ? pricingTiers
                            .map((t) => TRAINING_MODE_SHORT_LABELS[t.trainingMode])
                            .join(', ')
                        : 'One-to-One & Group'}
                    </span>
                  </div>
                </div>
              </div>

              {(course.full_description || course.detailed_overview) && (
                <div>
                  <h2 className="text-xl font-bold text-brand-navy">Course Overview</h2>
                  <div className="mt-3 whitespace-pre-line text-sm leading-relaxed text-brand-muted sm:text-base">
                    {course.full_description || course.detailed_overview}
                  </div>
                </div>
              )}

              {objectives.length > 0 && (
                <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <h2 className="text-lg font-bold text-brand-navy">Learning Objectives</h2>
                  <ul className="mt-4 grid gap-3 sm:grid-cols-2">
                    {objectives.map((obj, idx) => (
                      <li key={idx} className="flex items-start gap-2.5 text-sm text-brand-navy">
                        <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                        <span>{obj}</span>
                      </li>
                    ))}
                  </ul>
                </div>
              )}

              {(skills.length > 0 || tools.length > 0) && (
                <div className="grid gap-6 sm:grid-cols-2">
                  {skills.length > 0 && (
                    <div className="rounded-2xl border border-slate-200 bg-brand-surface/60 p-6">
                      <h3 className="flex items-center gap-2 text-base font-bold text-brand-navy">
                        <BookOpen className="h-4 w-4 text-brand-primary" />
                        Skills You Will Learn
                      </h3>
                      <div className="mt-4 flex flex-wrap gap-2">
                        {skills.map((skill, idx) => (
                          <Badge key={idx} variant="blue">
                            {skill}
                          </Badge>
                        ))}
                      </div>
                    </div>
                  )}

                  {tools.length > 0 && (
                    <div className="rounded-2xl border border-slate-200 bg-brand-surface/60 p-6">
                      <h3 className="flex items-center gap-2 text-base font-bold text-brand-navy">
                        <Wrench className="h-4 w-4 text-brand-primary" />
                        Tools &amp; Technologies
                      </h3>
                      <div className="mt-4 flex flex-wrap gap-2">
                        {tools.map((tool, idx) => (
                          <TechBadge key={idx} name={tool} />
                        ))}
                      </div>
                    </div>
                  )}
                </div>
              )}

              <div>
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <h2 className="text-xl font-bold text-brand-navy">Course Modules &amp; Syllabus</h2>
                  {syllabusPdfUrl && (
                    <button
                      type="button"
                      onClick={() => setPdfModalOpen(true)}
                      className="inline-flex items-center gap-1.5 rounded-lg border border-brand-primary/30 bg-brand-light/60 px-3 py-1.5 text-xs font-bold text-brand-navy hover:bg-brand-light"
                    >
                      <FileText className="h-3.5 w-3.5 text-brand-primary" />
                      <span>View Syllabus PDF</span>
                    </button>
                  )}
                </div>

                {modules.length > 0 ? (
                  <div className="mt-4 divide-y divide-slate-200 rounded-2xl border border-slate-200 bg-white shadow-card">
                    {modules.map((mod, index) => {
                      const isOpen = openModuleId === mod.id;
                      return (
                        <div key={mod.id} className="p-5">
                          <button
                            type="button"
                            onClick={() => setOpenModuleId(isOpen ? null : mod.id)}
                            className="flex w-full items-center justify-between gap-4 text-left"
                            aria-expanded={isOpen}
                          >
                            <div>
                              <span className="text-xs font-semibold uppercase tracking-wider text-brand-secondary">
                                Module {index + 1}
                              </span>
                              <h3 className="mt-0.5 text-base font-bold text-brand-navy">
                                {mod.title}
                              </h3>
                            </div>
                            <ChevronDown
                              className={`h-5 w-5 shrink-0 text-brand-secondary transition-transform ${
                                isOpen ? 'rotate-180' : ''
                              }`}
                            />
                          </button>

                          {isOpen && (
                            <div className="mt-4 border-t border-slate-100 pt-4">
                              {mod.description && (
                                <p className="mb-3 text-sm text-brand-muted">{mod.description}</p>
                              )}
                              {mod.lessons.length > 0 ? (
                                <ul className="space-y-2.5">
                                  {mod.lessons.map((lesson, lIdx) => (
                                    <li
                                      key={lesson.id}
                                      className="flex items-start justify-between gap-3 rounded-lg bg-brand-surface px-3.5 py-2.5 text-sm"
                                    >
                                      <div>
                                        <span className="font-semibold text-brand-navy">
                                          {index + 1}.{lIdx + 1} {lesson.title}
                                        </span>
                                        {lesson.summary && (
                                          <p className="mt-0.5 text-xs text-brand-muted">
                                            {lesson.summary}
                                          </p>
                                        )}
                                      </div>
                                      {lesson.duration_minutes && (
                                        <span className="shrink-0 text-xs font-medium text-brand-muted">
                                          {lesson.duration_minutes} mins
                                        </span>
                                      )}
                                    </li>
                                  ))}
                                </ul>
                              ) : (
                                <p className="text-xs text-brand-muted">
                                  Lesson topics are covered in live instructor sessions and the course PDF.
                                </p>
                              )}
                            </div>
                          )}
                        </div>
                      );
                    })}
                  </div>
                ) : syllabusPdfUrl ? (
                  <div className="mt-4 flex flex-wrap items-center justify-between gap-4 rounded-2xl border border-slate-200 bg-brand-surface p-5">
                    <div className="flex items-start gap-3">
                      <FileText className="mt-0.5 h-5 w-5 shrink-0 text-brand-primary" />
                      <div>
                        <h3 className="text-sm font-bold text-brand-navy">
                          Syllabus PDF Available
                        </h3>
                        <p className="mt-1 text-xs text-brand-muted">
                          Open the uploaded course syllabus or book a free demo to walk through the modules.
                        </p>
                      </div>
                    </div>
                    <Button variant="outline" size="sm" onClick={() => setPdfModalOpen(true)}>
                      <Eye className="h-3.5 w-3.5" />
                      View Full PDF
                    </Button>
                  </div>
                ) : (
                  <div className="mt-4">
                    <EmptyState
                      icon={BookOpen}
                      title="Detailed module breakdown coming soon"
                      description="Contact our team or book a free demo to walk through the complete syllabus."
                    />
                  </div>
                )}
              </div>

              {(course.assignments_summary ||
                projects.length > 0 ||
                course.assessment_method ||
                course.prerequisites) && (
                <div className="grid gap-6 sm:grid-cols-2">
                  {course.assignments_summary && (
                    <div className="rounded-xl border border-slate-200 p-5">
                      <h3 className="flex items-center gap-2 text-base font-bold text-brand-navy">
                        <ClipboardCheck className="h-4 w-4 text-brand-primary" />
                        Assignments
                      </h3>
                      <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                        {course.assignments_summary}
                      </p>
                    </div>
                  )}

                  {projects.length > 0 && (
                    <div className="rounded-xl border border-slate-200 p-5">
                      <h3 className="flex items-center gap-2 text-base font-bold text-brand-navy">
                        <FolderKanban className="h-4 w-4 text-brand-primary" />
                        Practical Projects
                      </h3>
                      <ul className="mt-2 space-y-1.5 text-sm text-brand-muted">
                        {projects.map((proj, idx) => (
                          <li key={idx} className="flex items-start gap-2">
                            <span className="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-brand-secondary" />
                            <span>{proj}</span>
                          </li>
                        ))}
                      </ul>
                    </div>
                  )}

                  {course.assessment_method && (
                    <div className="rounded-xl border border-slate-200 p-5">
                      <h3 className="text-base font-bold text-brand-navy">Assessment Method</h3>
                      <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                        {course.assessment_method}
                      </p>
                    </div>
                  )}

                  {course.prerequisites && (
                    <div className="rounded-xl border border-slate-200 p-5">
                      <h3 className="text-base font-bold text-brand-navy">Prerequisites</h3>
                      <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                        {course.prerequisites}
                      </p>
                    </div>
                  )}
                </div>
              )}

              {course.trainer_name && (
                <div className="rounded-2xl border border-slate-200 bg-brand-surface p-6">
                  <div className="flex items-center gap-3">
                    <span className="flex h-11 w-11 items-center justify-center rounded-full bg-brand-primary text-white">
                      <UserCheck className="h-5 w-5" />
                    </span>
                    <div>
                      <span className="text-xs font-semibold uppercase tracking-wider text-brand-secondary">
                        Course Instructor
                      </span>
                      <h3 className="text-lg font-bold text-brand-navy">{course.trainer_name}</h3>
                    </div>
                  </div>
                  {course.trainer_bio && (
                    <p className="mt-3 text-sm leading-relaxed text-brand-muted">
                      {course.trainer_bio}
                    </p>
                  )}
                </div>
              )}

              <div>
                <h2 className="text-xl font-bold text-brand-navy">Upcoming Batches</h2>
                {batches.length > 0 ? (
                  <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
                    <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
                      <thead className="bg-brand-surface text-xs font-semibold uppercase text-brand-navy">
                        <tr>
                          <th className="px-4 py-3">Batch</th>
                          <th className="px-4 py-3">Mode</th>
                          <th className="px-4 py-3">Start Date</th>
                          <th className="px-4 py-3">Schedule</th>
                          <th className="px-4 py-3">Seats</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y divide-slate-200 bg-white">
                        {batches.map((b) => {
                          const capacity = Number(b.capacity ?? b.max_seats ?? 0);
                          const enrolled = Number(b.enrolled_count ?? 0);
                          const seatsLeft = capacity > 0 ? Math.max(0, capacity - enrolled) : null;
                          const isChosen = String(selectedBatchId) === String(b.id);
                          const scheduleLabel =
                            b.schedule_text ||
                            [b.days_of_week, b.time_slot_ist].filter(Boolean).join(' • ') ||
                            'Scheduled';

                          return (
                            <tr
                              key={b.id}
                              onClick={() => setSelectedBatchId(isChosen ? '' : String(b.id))}
                              className={`cursor-pointer transition-colors ${
                                isChosen ? 'bg-brand-light/70' : 'hover:bg-slate-50'
                              }`}
                            >
                              <td className="px-4 py-3 font-semibold text-brand-navy">
                                {b.batch_name || b.batch_code}
                              </td>
                              <td className="px-4 py-3 text-brand-muted">
                                {TRAINING_MODE_SHORT_LABELS[b.training_mode] ||
                                  b.training_mode ||
                                  'Group'}
                              </td>
                              <td className="px-4 py-3 text-brand-navy">{b.start_date}</td>
                              <td className="px-4 py-3 text-brand-muted">{scheduleLabel}</td>
                              <td className="px-4 py-3 font-medium text-brand-primary">
                                {seatsLeft === null
                                  ? 'Open'
                                  : seatsLeft > 0
                                  ? `${seatsLeft} available`
                                  : 'Full'}
                              </td>
                            </tr>
                          );
                        })}
                      </tbody>
                    </table>
                  </div>
                ) : (
                  <p className="mt-2 text-sm text-brand-muted">
                    Flexible One-to-One starts anytime, and new Group batch dates can be requested via Book Free Demo.
                  </p>
                )}
              </div>

              {faqs.length > 0 && (
                <div>
                  <h2 className="text-xl font-bold text-brand-navy">Course FAQs</h2>
                  <div className="mt-4 divide-y divide-slate-200 rounded-xl border border-slate-200 bg-white">
                    {faqs.map((f) => (
                      <div key={f.id} className="p-5">
                        <h3 className="text-sm font-bold text-brand-navy">{f.question}</h3>
                        <p className="mt-1.5 text-sm text-brand-muted">{f.answer}</p>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </div>

            <aside className="lg:col-span-4">
              <div className="sticky top-24 space-y-6 rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                <div>
                  <h2 className="text-lg font-bold text-brand-navy">Course Pricing &amp; Modes</h2>
                  <p className="mt-1 text-xs text-brand-muted">
                    Select your preferred training mode to view fees and enroll.
                  </p>
                </div>

                {pricingTiers.length > 0 ? (
                  <>
                    <div className="space-y-2.5">
                      {pricingTiers.map((tier) => {
                        const isSelected = activeTier?.trainingMode === tier.trainingMode;
                        return (
                          <button
                            key={tier.trainingMode}
                            type="button"
                            onClick={() => setSelectedMode(tier.trainingMode)}
                            className={`flex w-full items-center justify-between rounded-xl border p-3.5 text-left transition-all ${
                              isSelected
                                ? 'border-brand-primary bg-brand-light/70 shadow-xs'
                                : 'border-slate-200 bg-white hover:bg-brand-surface'
                            }`}
                          >
                            <div>
                              <span className="block text-sm font-bold text-brand-navy">
                                {tier.trainingModeLabel}
                              </span>
                              {tier.isDiscountActive && (
                                <span className="mt-0.5 inline-flex items-center gap-1 text-xs font-semibold text-emerald-700">
                                  <Tag className="h-3 w-3" />
                                  {tier.discountPercentage}% OFF
                                </span>
                              )}
                            </div>

                            <div className="text-right">
                              <span className="block text-base font-extrabold text-brand-primary">
                                {formatINR(tier.effectivePrice)}
                              </span>
                              {tier.isDiscountActive && (
                                <span className="text-xs text-brand-muted line-through">
                                  {formatINR(tier.originalPrice)}
                                </span>
                              )}
                            </div>
                          </button>
                        );
                      })}
                    </div>

                    {activeTier && (
                      <div className="rounded-xl bg-brand-surface p-4">
                        <div className="flex items-baseline justify-between">
                          <span className="text-xs font-medium text-brand-muted">Selected Fee</span>
                          {activeTier.isDiscountActive && (
                            <Badge variant="green">
                              Save {formatINR(activeTier.discountAmount)} ({activeTier.discountPercentage}% OFF)
                            </Badge>
                          )}
                        </div>
                        <div className="mt-1 flex items-baseline gap-2.5">
                          <span className="text-2xl font-extrabold text-brand-primary">
                            {formatINR(activeTier.effectivePrice)}
                          </span>
                          {activeTier.isDiscountActive && (
                            <span className="text-sm text-brand-muted line-through">
                              {formatINR(activeTier.originalPrice)}
                            </span>
                          )}
                        </div>
                        {activeTier.isDiscountActive && activeTier.offerEndDate && (
                          <p className="mt-1 text-xs font-medium text-brand-secondary">
                            Offer valid until {formatOfferDate(activeTier.offerEndDate)}
                          </p>
                        )}
                        <p className="mt-2 text-[11px] text-brand-muted">
                          Applicable taxes (18% GST) will be displayed clearly before payment.
                        </p>
                      </div>
                    )}
                  </>
                ) : (
                  <div className="rounded-xl bg-brand-surface p-4 text-sm text-brand-muted">
                    Pricing tiers for this course are managed in the Admin Dashboard.
                  </div>
                )}

                <div className="space-y-2.5">
                  <Button variant="primary" size="lg" to={enrollHref} className="w-full">
                    Enroll Now
                    <ArrowRight className="h-4 w-4" />
                  </Button>

                  <Button variant="outline" size="md" onClick={onOpenDemoModal} className="w-full">
                    <CalendarCheck className="h-4 w-4" />
                    Book Free Demo
                  </Button>

                  {activePdfDoc && (
                    <div className="grid grid-cols-2 gap-2 pt-2 border-t border-slate-100">
                      <Button
                        variant="ghost"
                        size="sm"
                        onClick={() => setPdfModalOpen(true)}
                        className="border border-slate-200"
                      >
                        <Eye className="h-3.5 w-3.5" />
                        View Full PDF
                      </Button>

                      {activePdfDoc.allow_download && activePdfDoc.file_url ? (
                        <a
                          href={activePdfDoc.file_url}
                          download
                          target="_blank"
                          rel="noopener noreferrer"
                          className="inline-flex items-center justify-center gap-1.5 rounded-lg border border-slate-200 px-3 py-2 text-xs font-semibold text-brand-navy hover:bg-brand-light"
                        >
                          <Download className="h-3.5 w-3.5" />
                          Download PDF
                        </a>
                      ) : (
                        <Button
                          variant="ghost"
                          size="sm"
                          onClick={() => setPdfModalOpen(true)}
                          className="border border-slate-200"
                        >
                          <FileText className="h-3.5 w-3.5" />
                          Syllabus Info
                        </Button>
                      )}
                    </div>
                  )}
                </div>
              </div>
            </aside>
          </div>

          {relatedCourses.length > 0 && (
            <div className="mt-16 border-t border-slate-200 pt-14">
              <h2 className="text-2xl font-bold text-brand-navy">Related Courses</h2>
              <div className="mt-6 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
                {relatedCourses.map((rel) => (
                  <CourseCard key={rel.id} course={rel} />
                ))}
              </div>
            </div>
          )}
        </div>
      </section>

      <PublicPdfModal
        isOpen={pdfModalOpen}
        onClose={() => setPdfModalOpen(false)}
        documentItem={activePdfDoc}
      />
    </>
  );
}
