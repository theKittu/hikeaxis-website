$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-CodeFile($path, $content) {
    $fullPath = Join-Path (Get-Location) $path
    $dir = Split-Path $fullPath -Parent
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($fullPath, $content.TrimStart("`r", "`n"), $utf8NoBom)
    Write-Host "Updated: $path" -ForegroundColor Green
}

# 1. Fix garbled dash in InstructorSpotlightSection.jsx
Write-CodeFile "src/components/home/InstructorSpotlightSection.jsx" @'
import { ArrowRight, Award, Briefcase, CalendarCheck, CheckCircle2 } from 'lucide-react';
import Button from '../common/Button';
import { TechBadge } from '../common/TechIcon';

const MENTOR_PHOTO =
  'https://images.unsplash.com/photo-1573497019940-1c28c88b4f3e?auto=format&fit=crop&w=800&q=80';

const MENTOR_STACK = [
  'Jira',
  'Confluence',
  'Trello',
  'Asana',
  'MS Project',
  'AWS',
  'Agile & Scrum',
];

export default function InstructorSpotlightSection({ onOpenDemoModal }) {
  return (
    <section className="bg-white py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid gap-8 lg:grid-cols-12 lg:items-stretch">
          {/* Left 7 Cols: Photo-Rich Mentor Spotlight */}
          <div className="overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-card lg:col-span-7">
            <div className="grid h-full sm:grid-cols-12">
              <div className="relative min-h-[260px] bg-slate-900 sm:col-span-5">
                <img
                  src={MENTOR_PHOTO}
                  alt="HikeAxis Lead IT Project Management Mentor"
                  loading="lazy"
                  className="h-full w-full object-cover"
                />
                <div className="absolute inset-0 bg-gradient-to-t from-slate-950/85 via-slate-950/20 to-transparent" />
                <div className="absolute bottom-4 left-4 right-4 text-white">
                  <span className="rounded bg-amber-500 px-2 py-0.5 text-[10px] font-extrabold uppercase text-slate-950">
                    Lead Instructor
                  </span>
                  <h3 className="mt-1.5 text-lg font-extrabold">Kavita Raikwar</h3>
                  <p className="text-xs text-slate-200">IT Project Manager (5+ Yrs Exp)</p>
                </div>
              </div>

              <div className="flex flex-col justify-between p-6 sm:col-span-7 sm:p-7">
                <div>
                  <span className="inline-flex items-center gap-1.5 text-xs font-extrabold uppercase tracking-wider text-amber-700">
                    <Briefcase className="h-3.5 w-3.5" />
                    Practitioner-Led Mentorship
                  </span>
                  <h2 className="mt-1.5 text-xl font-extrabold text-brand-navy">
                    Learn From Working IT Practitioners
                  </h2>
                  <p className="mt-2 text-xs leading-relaxed text-brand-muted sm:text-sm">
                    Every HikeAxis program is built around real SDLC workflows - sprint planning,
                    backlog grooming, risk registers, cloud deployments, and code reviews - not
                    outdated theory.
                  </p>

                  <div className="mt-4 flex flex-wrap gap-1.5">
                    {MENTOR_STACK.map((tool) => (
                      <TechBadge key={tool} name={tool} />
                    ))}
                  </div>
                </div>

                <div className="mt-6 flex flex-wrap gap-2.5 border-t border-slate-100 pt-4">
                  {onOpenDemoModal && (
                    <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                      <CalendarCheck className="h-4 w-4" />
                      Book Free Demo Call
                    </Button>
                  )}
                  <Button variant="outline" size="sm" to="/about">
                    About HikeAxis
                    <ArrowRight className="h-4 w-4" />
                  </Button>
                </div>
              </div>
            </div>
          </div>

          {/* Right 5 Cols: Warm Verifiable Certificate Card */}
          <div className="flex flex-col justify-between rounded-3xl border border-amber-200/80 bg-gradient-to-br from-[#0F294A] via-[#1E3A8A] to-[#1D4ED8] p-6 text-white shadow-card sm:p-7 lg:col-span-5">
            <div>
              <div className="flex items-center justify-between">
                <span className="inline-flex items-center gap-1.5 rounded-full bg-amber-400/20 px-3 py-1 text-xs font-bold text-amber-200 border border-amber-300/30">
                  <Award className="h-3.5 w-3.5 text-amber-300" />
                  Official Credential
                </span>
                <span className="text-[11px] font-semibold text-blue-200">LMS Verified</span>
              </div>

              <h3 className="mt-3 text-xl font-extrabold">
                HikeAxis Certificate of Completion
              </h3>

              <div className="mt-4 rounded-2xl border-2 border-amber-300/70 bg-[#FFFDF9] p-4 text-brand-navy shadow-lg">
                <div className="flex items-center justify-between border-b border-amber-200/70 pb-2.5">
                  <div>
                    <span className="text-xs font-extrabold tracking-wide text-brand-primary">
                      HIKEAXIS INSTITUTE
                    </span>
                    <span className="block text-[10px] text-brand-muted">Learn. Build. Grow.</span>
                  </div>
                  <Award className="h-6 w-6 text-amber-500" />
                </div>

                <div className="py-2.5 text-center">
                  <span className="text-[9px] font-extrabold uppercase tracking-widest text-amber-700">
                    Certificate of Completion
                  </span>
                  <p className="mt-0.5 text-sm font-extrabold text-brand-navy">Learner Full Name</p>
                  <p className="text-[11px] text-brand-muted">
                    IT Project Management - Professional
                  </p>
                </div>

                <div className="flex items-center justify-between border-t border-slate-200/80 pt-2 text-[10px] text-brand-muted">
                  <span>ID: HX-CERT-2026-XXXXXX</span>
                  <span className="font-bold text-emerald-700">Verified Record</span>
                </div>
              </div>
            </div>

            <div className="mt-4 flex items-center gap-2 text-xs text-blue-100">
              <CheckCircle2 className="h-4 w-4 shrink-0 text-amber-300" />
              <span>Downloadable &amp; print-ready inside your Student Portal</span>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
'@

# 2. Unique Non-Repeating Photos for All 14 Courses
Write-CodeFile "src/components/courses/CourseArtwork.jsx" @'
import { useState } from 'react';
import { TechIcon } from '../common/TechIcon';

const COURSE_PHOTOS = {
  'it-project-management-professional':
    'https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=800&q=80',
  'jira-and-confluence':
    'https://images.unsplash.com/photo-1531403009284-440f080d1e12?auto=format&fit=crop&w=800&q=80',
  'frontend-development':
    'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=800&q=80',
  'backend-development':
    'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=800&q=80',
  'java-programming':
    'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&w=800&q=80',
  'data-structures-and-algorithms':
    'https://images.unsplash.com/photo-1509228468518-180dd4864904?auto=format&fit=crop&w=800&q=80',
  'java-plus-dsa':
    'https://images.unsplash.com/photo-1542831371-29b0f74f9713?auto=format&fit=crop&w=800&q=80',
  'aws-and-devops':
    'https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=800&q=80',
  'sql-and-database-management':
    'https://images.unsplash.com/photo-1558494949-ef010cbdcc31?auto=format&fit=crop&w=800&q=80',
  'data-analytics-excel-sql-power-bi':
    'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=800&q=80',
  'advanced-excel-and-power-bi':
    'https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=800&q=80',
  'ai-tools-and-automation':
    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?auto=format&fit=crop&w=800&q=80',
  'ai-and-generative-ai-fundamentals':
    'https://images.unsplash.com/photo-1677442136019-21780ecad995?auto=format&fit=crop&w=800&q=80',
  'git-and-github':
    'https://images.unsplash.com/photo-1556075798-4825dfaaf498?auto=format&fit=crop&w=800&q=80',
};

const FALLBACK_POOL = Object.values(COURSE_PHOTOS);

function detectTheme(course) {
  const slug = (course?.slug || '').toLowerCase();
  const hay = `${slug} ${course?.title || ''} ${course?.category?.name || ''}`.toLowerCase();

  let photo = COURSE_PHOTOS[slug];
  if (!photo) {
    let hash = 0;
    for (let i = 0; i < hay.length; i += 1) {
      hash = (hash * 31 + hay.charCodeAt(i)) % FALLBACK_POOL.length;
    }
    photo = FALLBACK_POOL[Math.abs(hash)];
  }

  if (hay.includes('jira') || hay.includes('project management') || hay.includes('agile')) {
    return {
      photo,
      bg: 'from-[#0F294A] via-[#1E40AF] to-[#2563EB]',
      badgeBg: 'bg-amber-500 text-slate-950',
      label: 'Project Management',
      tools: ['Jira', 'Confluence', 'Trello'],
    };
  }

  if (hay.includes('aws') || hay.includes('devops') || hay.includes('git')) {
    return {
      photo,
      bg: 'from-[#0F172A] via-[#1E3A8A] to-[#0284C7]',
      badgeBg: 'bg-sky-400 text-slate-950',
      label: 'Cloud & DevOps',
      tools: ['AWS', 'Docker', 'Git'],
    };
  }

  if (hay.includes('data') || hay.includes('sql') || hay.includes('excel') || hay.includes('power bi')) {
    return {
      photo,
      bg: 'from-[#064E3B] via-[#0F766E] to-[#1D4ED8]',
      badgeBg: 'bg-emerald-400 text-slate-950',
      label: 'Data & Analytics',
      tools: ['Power BI', 'SQL', 'Excel'],
    };
  }

  if (hay.includes('ai') || hay.includes('generative') || hay.includes('automation')) {
    return {
      photo,
      bg: 'from-[#1E1B4B] via-[#4338CA] to-[#2563EB]',
      badgeBg: 'bg-amber-400 text-slate-950',
      label: 'AI & Automation',
      tools: ['AI', 'LLMs', 'RAG'],
    };
  }

  return {
    photo,
    bg: 'from-[#0F294A] via-[#1D4ED8] to-[#0EA5E9]',
    badgeBg: 'bg-amber-400 text-slate-950',
    label: 'Software Development',
    tools: ['React', 'Python', 'Java'],
  };
}

export default function CourseArtwork({ course }) {
  const [imgFailed, setImgFailed] = useState(false);
  const theme = detectTheme(course);

  const displayTools =
    Array.isArray(course?.tools_technologies) && course.tools_technologies.length > 0
      ? course.tools_technologies.slice(0, 3)
      : theme.tools;

  return (
    <div className={`relative h-44 w-full overflow-hidden bg-gradient-to-br ${theme.bg}`}>
      {!imgFailed && (
        <img
          src={theme.photo}
          alt={course?.title || theme.label}
          onError={() => setImgFailed(true)}
          loading="lazy"
          className="h-full w-full object-cover transition-transform duration-500 group-hover:scale-105"
        />
      )}

      <div className="absolute inset-0 bg-gradient-to-t from-slate-950/85 via-slate-950/35 to-slate-950/20" />

      <div className="relative z-10 flex h-full flex-col justify-between p-4">
        <div className="flex items-center justify-between gap-2">
          <span className={`rounded-md px-2.5 py-1 text-[11px] font-extrabold shadow-xs ${theme.badgeBg}`}>
            {course?.category?.name || theme.label}
          </span>
        </div>

        <div className="flex flex-wrap items-center gap-1.5">
          {displayTools.map((tool) => (
            <span
              key={tool}
              className="inline-flex items-center gap-1 rounded-md bg-white/95 px-2 py-1 text-[11px] font-bold text-brand-navy shadow-xs"
            >
              <TechIcon name={tool} className="h-3.5 w-3.5" />
              <span>{tool}</span>
            </span>
          ))}
        </div>
      </div>
    </div>
  );
}
'@

# 3. Add Course & Tool Icons to PricingPage (Course-Wise Fee Comparison)
Write-CodeFile "src/pages/PricingPage.jsx" @'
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

const MODE_ORDER = ['group_5_8', 'group_3_4', 'one_to_one'];

const MODE_CARDS = [
  {
    key: 'group_5_8',
    icon: Users,
    title: 'Group (5-8 Students)',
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
    key: 'group_3_4',
    icon: Users,
    title: 'Group (3-4 Students)',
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
      <section className="bg-white py-14">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-6 lg:grid-cols-3">
            {MODE_CARDS.map((card) => {
              const Icon = card.icon;
              return (
                <div
                  key={card.key}
                  className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-brand-surface/50 p-6 shadow-card"
                >
                  <div>
                    <div className="flex items-center justify-between">
                      <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
                        <Icon className="h-5 w-5" />
                      </span>
                      <Badge variant="blue">{card.tag}</Badge>
                    </div>
                    <h2 className="mt-4 text-xl font-bold text-brand-navy">{card.title}</h2>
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

      {/* Dynamic Course Pricing Matrix with Icons */}
      <section className="border-t border-slate-200 bg-brand-surface py-16">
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
            <div className="overflow-x-auto rounded-2xl border border-slate-200 bg-white shadow-card">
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
'@

# 4. Add Instagram, Email, Facebook, and Twitter Social Icons to Footer
Write-CodeFile "src/components/layout/Footer.jsx" @'
import { Link } from 'react-router-dom';
import { Mail } from 'lucide-react';
import Logo from '../common/Logo';

const LEGAL_LINKS = [
  { label: 'Privacy Policy', to: '/privacy-policy' },
  { label: 'Terms & Conditions', to: '/terms-and-conditions' },
  { label: 'Refund & Cancellation Policy', to: '/refund-policy' },
  { label: 'Payment Policy', to: '/payment-policy' },
  { label: 'Enrollment Policy', to: '/enrollment-policy' },
  { label: 'Student Code of Conduct', to: '/code-of-conduct' },
];

export default function Footer({ settings }) {
  const emailAddress = settings?.contact_email || 'admissions@hikeaxis.com';
  const instagramUrl = settings?.instagram_url || 'https://instagram.com';
  const facebookUrl = settings?.facebook_url || 'https://facebook.com';
  const twitterUrl = settings?.twitter_url || 'https://x.com';

  const socialItems = [
    {
      name: 'Instagram',
      href: instagramUrl,
      external: true,
      icon: (
        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2">
          <rect x="2" y="2" width="20" height="20" rx="5" ry="5" />
          <path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z" />
          <line x1="17.5" y1="6.5" x2="17.51" y2="6.5" />
        </svg>
      ),
    },
    {
      name: 'Email',
      href: `mailto:${emailAddress}`,
      external: false,
      icon: <Mail className="h-4 w-4" />,
    },
    {
      name: 'Facebook',
      href: facebookUrl,
      external: true,
      icon: (
        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="currentColor">
          <path d="M13.5 22v-8.2h2.8l.4-3.2h-3.2V8.5c0-.9.3-1.6 1.6-1.6h1.7V4.1c-.3 0-1.3-.1-2.5-.1-2.5 0-4.1 1.5-4.1 4.2v2.4H7.5v3.2h2.7V22h3.3z" />
        </svg>
      ),
    },
    {
      name: 'Twitter',
      href: twitterUrl,
      external: true,
      icon: (
        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="currentColor">
          <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
        </svg>
      ),
    },
  ];

  return (
    <footer className="border-t border-slate-200 bg-brand-navy text-slate-300">
      <div className="mx-auto max-w-7xl px-4 py-14 sm:px-6 lg:px-8">
        <div className="grid gap-10 md:grid-cols-2 lg:grid-cols-4">
          <div>
            <Logo variant="dark" />
            <p className="mt-4 text-sm leading-relaxed text-slate-300">
              Online IT training institute and learning management platform offering One-to-One
              coaching and structured Group batches focused on practical skills and real-world
              projects.
            </p>

            {/* Social Media Icons: Instagram, Email, Facebook, Twitter */}
            <div className="mt-5 flex items-center gap-2.5">
              {socialItems.map((item) => (
                <a
                  key={item.name}
                  href={item.href}
                  target={item.external ? '_blank' : undefined}
                  rel={item.external ? 'noopener noreferrer' : undefined}
                  aria-label={item.name}
                  title={item.name}
                  className="flex h-9 w-9 items-center justify-center rounded-lg border border-slate-700 bg-slate-800/80 text-slate-200 transition-all hover:-translate-y-0.5 hover:border-amber-400 hover:bg-amber-500 hover:text-slate-950"
                >
                  {item.icon}
                </a>
              ))}
            </div>
          </div>

          <div>
            <h3 className="text-xs font-semibold uppercase tracking-wider text-white">Training</h3>
            <ul className="mt-4 space-y-2.5 text-sm">
              <li>
                <Link to="/" className="hover:text-white">
                  Home
                </Link>
              </li>
              <li>
                <Link to="/about" className="hover:text-white">
                  About Us
                </Link>
              </li>
              <li>
                <Link to="/courses" className="hover:text-white">
                  Courses
                </Link>
              </li>
              <li>
                <Link to="/batches" className="hover:text-white">
                  Upcoming Batches
                </Link>
              </li>
              <li>
                <Link to="/pricing" className="hover:text-white">
                  Pricing
                </Link>
              </li>
            </ul>
          </div>

          <div>
            <h3 className="text-xs font-semibold uppercase tracking-wider text-white">Resources</h3>
            <ul className="mt-4 space-y-2.5 text-sm">
              <li>
                <Link to="/corporate-training" className="hover:text-white">
                  Corporate Training
                </Link>
              </li>
              <li>
                <Link to="/careers" className="hover:text-white">
                  Careers
                </Link>
              </li>
              <li>
                <Link to="/faq" className="hover:text-white">
                  FAQs
                </Link>
              </li>
              <li>
                <Link to="/contact" className="hover:text-white">
                  Contact Us
                </Link>
              </li>
              <li>
                <Link to="/login" className="hover:text-white">
                  Student Login
                </Link>
              </li>
            </ul>
          </div>

          <div>
            <h3 className="text-xs font-semibold uppercase tracking-wider text-white">Contact</h3>
            <p className="mt-4 text-sm leading-relaxed text-slate-300">
              Use our{' '}
              <Link to="/contact" className="text-sky-300 underline hover:text-white">
                Contact &amp; Enquiry form
              </Link>{' '}
              to reach the HikeAxis admissions team, or email us directly at{' '}
              <a
                href={`mailto:${emailAddress}`}
                className="text-sky-300 underline hover:text-white"
              >
                {emailAddress}
              </a>
              .
            </p>
          </div>
        </div>

        <div className="mt-12 border-t border-slate-800 pt-8">
          <div className="flex flex-wrap gap-x-6 gap-y-2 text-xs text-slate-400">
            {LEGAL_LINKS.map((link) => (
              <Link key={link.to} to={link.to} className="hover:text-white">
                {link.label}
              </Link>
            ))}
          </div>
          <div className="mt-6 flex flex-col justify-between gap-2 text-xs text-slate-400 sm:flex-row">
            <p>&copy; {new Date().getFullYear()} HikeAxis. All rights reserved.</p>
            <p>Learn. Build. Grow.</p>
          </div>
        </div>
      </div>
    </footer>
  );
}
'@

Write-Host ""
Write-Host "All 4 updates applied: clean text, 14 unique course photos, pricing icons, and footer social icons!" -ForegroundColor Cyan
