import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  ArrowRight,
  CalendarCheck,
  Check,
  Clock,
  Info,
  Layers,
  Tag,
  User,
  Users,
} from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import {
  TRAINING_MODE_LABELS,
  calculateEffectivePrice,
  formatINR,
} from '../lib/pricing';
import PageHeader from '../components/common/PageHeader';
import SectionHeading from '../components/common/SectionHeading';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';
import { TechBadge, TechIcon } from '../components/common/TechIcon';
import { EmptyState, ErrorBanner } from '../components/common/StateViews';

const MODE_ORDER = ['group_5_10', 'group_2_4', 'one_to_one'];

const MODE_CARDS = [
  {
    key: 'group_5_10',
    icon: Users,
    title: 'Group (5–10 Students)',
    tag: 'Most Affordable',
    description:
      'Collaborative small-cohort training with structured weekly schedules, peer learning, and full LMS resources.',
    features: [
      'Cohort size capped at 5 to 8 learners',
      'Live interactive instructor sessions',
      'LMS assignments, quizzes & study PDFs',
      'Course completion certificate',
    ],
  },
  {
    key: 'group_2_4',
    icon: Users,
    title: 'Group (2–4 Students)',
    tag: 'Small Focus Cohort',
    description:
      'Extra-small batch format combining peer discussion with deeper individual code reviews and Q&A time.',
    features: [
      'Cohort size capped at 3 to 4 learners',
      'More 1-on-1 Q&A time during live classes',
      'LMS assignments, quizzes & study PDFs',
      'Course completion certificate',
    ],
  },
  {
    key: 'one_to_one',
    icon: User,
    title: 'One-to-One Training',
    tag: 'Dedicated Mentorship',
    description:
      '100% personalized coaching tailored to your pace, background, project requirements, and preferred schedule.',
    features: [
      'Dedicated trainer exclusively for you',
      'Flexible class timings & custom pacing',
      'Personalized feedback on real projects',
      'Course completion certificate',
    ],
  },
];

function getCoursePrimaryIconName(course) {
  const tools = Array.isArray(course?.tools_technologies) ? course.tools_technologies : [];
  if (tools.length > 0) return tools[0];
  return course?.title || course?.category?.name || '';
}

export default function PricingPage({ onOpenDemoModal }) {
  const [courses, setCourses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchPricing = async () => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      setError('Database connection is not configured.');
      return;
    }

    setLoading(true);
    setError(null);

    try {
      const { data, error: err } = await supabase
        .from('courses')
        .select(`
          id,
          title,
          slug,
          duration_label,
          level,
          tools_technologies,
          category:course_categories(id, name, slug),
          pricing:course_pricing(*)
        `)
        .eq('is_published', true)
        .eq('is_active', true)
        .order('display_order', { ascending: true });

      if (err) throw err;
      setCourses(data || []);
    } catch (err) {
      setError(err?.message || 'Unable to load pricing table.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchPricing();
  }, []);

  return (
    <>
      <PageHeader
        eyebrow="Transparent INR Pricing"
        title="Training Modes & Course Fee Structure"
        description="Compare One-to-One coaching and small Group batch fees across all published HikeAxis programs. Promotional discounts are calculated automatically when active."
        breadcrumbs={[{ label: 'Pricing' }]}
        actions={
          <>
            <Button variant="primary" to="/courses">
              Browse Courses
              <ArrowRight className="h-4 w-4" />
            </Button>
            <Button variant="outline" onClick={onOpenDemoModal}>
              <CalendarCheck className="h-4 w-4" />
              Book Free Demo
            </Button>
          </>
        }
      />

      {/* 3 Training Mode Tier Cards */}
      <section className="bg-white py-10 sm:py-14">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
            {MODE_CARDS.map((card) => {
              const Icon = card.icon;
              return (
                <div
                  key={card.key}
                  className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-brand-surface/50 p-5 sm:p-6 shadow-card"
                >
                  <div>
                    <div className="flex items-center justify-between gap-2">
                      <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
                        <Icon className="h-5 w-5" />
                      </span>
                      <Badge variant="blue">{card.tag}</Badge>
                    </div>
                    <h2 className="mt-4 text-lg sm:text-xl font-bold text-brand-navy">{card.title}</h2>
                    <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                      {card.description}
                    </p>
                    <ul className="mt-5 space-y-2.5 border-t border-slate-200/70 pt-4">
                      {card.features.map((f) => (
                        <li key={f} className="flex items-start gap-2 text-xs text-brand-navy sm:text-sm">
                          <Check className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                          <span>{f}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </section>

      {/* Dynamic Course Pricing Comparison (Responsive Mobile/Tablet Cards + Desktop Matrix) */}
      <section className="border-t border-slate-200 bg-brand-surface py-12 sm:py-16">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <SectionHeading
            eyebrow="Course-Wise Fee Comparison"
            title="Compare Fees Across Published Courses"
            description="All fees are listed in Indian Rupees (INR). Applicable taxes (18% GST) and any active discount savings are displayed transparently prior to enrollment."
          />

          {error && (
            <div className="mb-8">
              <ErrorBanner message={error} onRetry={fetchPricing} />
            </div>
          )}

          {loading ? (
            <div className="h-64 animate-pulse rounded-2xl border border-slate-200 bg-white" />
          ) : courses.length > 0 ? (
            <>
              {/* Mobile & Tablet Card Stack (below 1024px) */}
              <div className="grid gap-4 sm:grid-cols-2 lg:hidden">
                {courses.map((course) => {
                  const tools = Array.isArray(course.tools_technologies)
                    ? course.tools_technologies
                    : [];
                  const primaryIconName = getCoursePrimaryIconName(course);

                  return (
                    <div
                      key={course.id}
                      className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-white p-5 shadow-card"
                    >
                      <div>
                        <div className="flex items-start gap-3">
                          <span className="mt-0.5 flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-slate-200 bg-brand-surface shadow-2xs">
                            <TechIcon name={primaryIconName} className="h-5 w-5" />
                          </span>
                          <div className="min-w-0 flex-1">
                            <Link
                              to={`/courses/${course.slug}`}
                              className="block text-base font-bold leading-snug text-brand-navy hover:text-brand-primary"
                            >
                              {course.title}
                            </Link>
                            <div className="mt-1 flex flex-wrap items-center gap-2 text-xs text-brand-muted">
                              <span>{course.level}</span>
                              {course.category?.name && (
                                <>
                                  <span>•</span>
                                  <span className="font-medium text-brand-secondary">
                                    {course.category.name}
                                  </span>
                                </>
                              )}
                              <span>•</span>
                              <span className="inline-flex items-center gap-1">
                                <Clock className="h-3 w-3 text-amber-600" />
                                {course.duration_label}
                              </span>
                            </div>
                          </div>
                        </div>

                        {tools.length > 0 && (
                          <div className="mt-3 flex flex-wrap gap-1.5">
                            {tools.slice(0, 4).map((t) => (
                              <TechBadge key={t} name={t} />
                            ))}
                          </div>
                        )}

                        <div className="mt-4 space-y-2 border-t border-slate-100 pt-3.5">
                          {MODE_ORDER.map((mode) => {
                            const raw = (course.pricing || []).find(
                              (p) => p.training_mode === mode && p.is_active && p.show_price
                            );
                            const calc = raw ? calculateEffectivePrice(raw) : null;

                            return (
                              <div
                                key={mode}
                                className="flex items-center justify-between rounded-xl bg-brand-surface px-3.5 py-2.5 text-xs"
                              >
                                <span className="font-semibold text-brand-navy">
                                  {TRAINING_MODE_LABELS[mode].replace(' Training', '')}
                                </span>
                                {calc ? (
                                  <div className="text-right">
                                    <span className="font-extrabold text-brand-primary">
                                      {formatINR(calc.effectivePrice)}
                                    </span>
                                    {calc.isDiscountActive && (
                                      <div className="flex items-center justify-end gap-1">
                                        <span className="text-[11px] text-brand-muted line-through">
                                          {formatINR(calc.originalPrice)}
                                        </span>
                                        <span className="rounded bg-emerald-100 px-1.5 py-0.5 text-[10px] font-bold text-emerald-800">
                                          {calc.discountPercentage}% OFF
                                        </span>
                                      </div>
                                    )}
                                  </div>
                                ) : (
                                  <span className="text-slate-400">On Request</span>
                                )}
                              </div>
                            );
                          })}
                        </div>
                      </div>

                      <div className="mt-4">
                        <Button
                          variant="primary"
                          size="sm"
                          to={`/courses/${course.slug}`}
                          className="w-full justify-center"
                        >
                          Select Mode &amp; Enroll
                          <ArrowRight className="h-3.5 w-3.5" />
                        </Button>
                      </div>
                    </div>
                  );
                })}
              </div>

              {/* Desktop Comparison Table (1024px and up) */}
              <div className="hidden overflow-x-auto rounded-2xl border border-slate-200 bg-white shadow-card lg:block">
                <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
                  <thead className="bg-brand-primary text-xs font-semibold uppercase tracking-wider text-white">
                    <tr>
                      <th className="px-5 py-4">Course &amp; Tech Stack</th>
                      <th className="px-5 py-4">Duration</th>
                      {MODE_ORDER.map((m) => (
                        <th key={m} className="px-5 py-4">
                          {TRAINING_MODE_LABELS[m].replace(' Training', '')}
                        </th>
                      ))}
                      <th className="px-5 py-4 text-right">Action</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-200 bg-white">
                    {courses.map((course) => {
                      const tools = Array.isArray(course.tools_technologies)
                        ? course.tools_technologies
                        : [];
                      const primaryIconName = getCoursePrimaryIconName(course);

                      return (
                        <tr key={course.id} className="transition-colors hover:bg-brand-surface/70">
                          <td className="px-5 py-4">
                            <div className="flex items-start gap-3">
                              <span className="mt-0.5 flex h-10 w-10 shrink-0 items-center justify-center rounded-xl border border-slate-200 bg-brand-surface shadow-2xs">
                                <TechIcon name={primaryIconName} className="h-5 w-5" />
                              </span>
                              <div>
                                <Link
                                  to={`/courses/${course.slug}`}
                                  className="font-bold text-brand-navy hover:text-brand-primary"
                                >
                                  {course.title}
                                </Link>
                                <div className="mt-0.5 flex flex-wrap items-center gap-2 text-xs text-brand-muted">
                                  <span>{course.level}</span>
                                  {course.category?.name && (
                                    <>
                                      <span>|</span>
                                      <span className="font-medium text-brand-secondary">
                                        {course.category.name}
                                      </span>
                                    </>
                                  )}
                                </div>
                                {tools.length > 0 && (
                                  <div className="mt-2 flex flex-wrap gap-1.5">
                                    {tools.slice(0, 4).map((t) => (
                                      <TechBadge key={t} name={t} />
                                    ))}
                                  </div>
                                )}
                              </div>
                            </div>
                          </td>

                          <td className="px-5 py-4 text-xs font-medium text-brand-muted whitespace-nowrap">
                            <span className="inline-flex items-center gap-1.5">
                              <Clock className="h-3.5 w-3.5 text-amber-600" />
                              {course.duration_label}
                            </span>
                          </td>

                          {MODE_ORDER.map((mode) => {
                            const raw = (course.pricing || []).find(
                              (p) => p.training_mode === mode && p.is_active && p.show_price
                            );
                            const calc = raw ? calculateEffectivePrice(raw) : null;

                            return (
                              <td key={mode} className="px-5 py-4 align-middle whitespace-nowrap">
                                {calc ? (
                                  <div>
                                    <span className="block font-extrabold text-brand-primary">
                                      {formatINR(calc.effectivePrice)}
                                    </span>
                                    {calc.isDiscountActive && (
                                      <div className="mt-0.5 flex items-center gap-1.5">
                                        <span className="text-xs text-brand-muted line-through">
                                          {formatINR(calc.originalPrice)}
                                        </span>
                                        <span className="inline-flex items-center gap-0.5 rounded bg-emerald-100 px-1.5 py-0.5 text-[10px] font-bold text-emerald-800">
                                          <Tag className="h-2.5 w-2.5" />
                                          {calc.discountPercentage}% OFF
                                        </span>
                                      </div>
                                    )}
                                  </div>
                                ) : (
                                  <span className="text-xs text-slate-400">On Request</span>
                                )}
                              </td>
                            );
                          })}

                          <td className="px-5 py-4 text-right whitespace-nowrap">
                            <Button variant="outline" size="sm" to={`/courses/${course.slug}`}>
                              Select Mode
                              <ArrowRight className="h-3.5 w-3.5" />
                            </Button>
                          </td>
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>
            </>
          ) : (
            <EmptyState
              icon={Layers}
              title="No published pricing tiers available yet"
              description="Once courses and pricing tiers are added in the HikeAxis Admin Dashboard, they will appear automatically in this table."
            />
          )}

          {/* Billing & Policy Note */}
          <div className="mt-8 flex items-start gap-3 rounded-xl border border-blue-200 bg-white p-4 text-xs text-brand-muted">
            <Info className="mt-0.5 h-4 w-4 shrink-0 text-brand-primary" />
            <p>
              <strong>Transparent Billing:</strong> Course fees are processed in Indian Rupees (INR).
              Applicable GST (18%) and final payable amounts are itemized before checkout. Review our{' '}
              <Link to="/payment-policy" className="font-semibold text-brand-primary underline">
                Payment Policy
              </Link>{' '}
              and{' '}
              <Link to="/refund-policy" className="font-semibold text-brand-primary underline">
                Refund Policy
              </Link>{' '}
              for full details.
            </p>
          </div>
        </div>
      </section>
    </>
  );
}
