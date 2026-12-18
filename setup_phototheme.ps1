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

# 1. Photo-Rich Hero Section + Compact Interactive Tech Ribbon
Write-CodeFile "src/components/home/HeroSection.jsx" @'
import { useNavigate } from 'react-router-dom';
import {
  ArrowRight,
  Award,
  CalendarCheck,
  CheckCircle2,
  Sparkles,
  Users,
  Video,
} from 'lucide-react';
import Button from '../common/Button';
import { TechIcon } from '../common/TechIcon';

const HERO_PHOTO =
  'https://images.unsplash.com/photo-1522071820081-009f0129c71c?auto=format&fit=crop&w=1200&q=80';

const TECH_RIBBON = [
  'Jira',
  'Confluence',
  'AWS',
  'Docker',
  'React',
  'Python',
  'Java',
  'SQL',
  'Power BI',
  'Generative AI',
];

export default function HeroSection({ hero, heroSection, onOpenDemoModal }) {
  const navigate = useNavigate();
  const content = hero || heroSection || {};

  return (
    <section className="relative overflow-hidden border-b border-amber-200/60 bg-gradient-to-br from-[#FFFDF9] via-white to-blue-50/70">
      {/* Subtle Warm Ambient Glow */}
      <div className="pointer-events-none absolute -right-24 -top-24 h-96 w-96 rounded-full bg-amber-200/30 blur-3xl" />
      <div className="pointer-events-none absolute -left-24 bottom-12 h-80 w-80 rounded-full bg-blue-200/30 blur-3xl" />

      <div className="relative mx-auto max-w-7xl px-4 pb-10 pt-10 sm:px-6 lg:px-8 lg:pb-12 lg:pt-14">
        <div className="grid items-center gap-10 lg:grid-cols-12">
          {/* Left Editorial Copy */}
          <div className="lg:col-span-6">
            <div className="inline-flex items-center gap-2 rounded-full border border-amber-300/80 bg-amber-50 px-3.5 py-1.5 text-xs font-bold text-amber-900 shadow-2xs">
              <Sparkles className="h-3.5 w-3.5 text-amber-600" />
              <span>Live Instructor-Led IT Coaching &amp; LMS</span>
            </div>

            <h1 className="mt-5 text-3xl font-extrabold tracking-tight text-brand-navy sm:text-5xl sm:leading-[1.12]">
              {content.title || (
                <>
                  Build Job-Ready{' '}
                  <span className="bg-gradient-to-r from-brand-primary to-blue-600 bg-clip-text text-transparent">
                    IT &amp; Project Delivery
                  </span>{' '}
                  Skills Live
                </>
              )}
            </h1>

            <p className="mt-4 max-w-xl text-base leading-relaxed text-brand-muted sm:text-lg">
              {content.subtitle ||
                'Master Jira, Confluence, AWS, Java + DSA, React, Data Analytics, and Generative AI in personalized One-to-One sessions or small cohorts of 3-8 learners.'}
            </p>

            {/* Primary & Secondary CTAs */}
            <div className="mt-7 flex flex-wrap items-center gap-3.5">
              <Button variant="primary" size="lg" to="/courses" className="shadow-md">
                Explore 14 Courses
                <ArrowRight className="h-4 w-4" />
              </Button>

              {onOpenDemoModal && (
                <button
                  type="button"
                  onClick={onOpenDemoModal}
                  className="inline-flex items-center gap-2 rounded-xl border-2 border-amber-500/80 bg-amber-50/80 px-5 py-3 text-sm font-bold text-amber-950 transition-all hover:bg-amber-100"
                >
                  <CalendarCheck className="h-4 w-4 text-amber-600" />
                  <span>Book Free 1-on-1 Demo</span>
                </button>
              )}
            </div>

            {/* Trust Highlights */}
            <div className="mt-7 grid grid-cols-3 gap-4 border-t border-slate-200/80 pt-6">
              <div>
                <span className="block text-xl font-extrabold text-brand-navy sm:text-2xl">14+</span>
                <span className="text-xs font-medium text-brand-muted">Industry Tracks</span>
              </div>
              <div>
                <span className="block text-xl font-extrabold text-amber-600 sm:text-2xl">3 Tiers</span>
                <span className="text-xs font-medium text-brand-muted">1-on-1 &amp; Small Batches</span>
              </div>
              <div>
                <span className="block text-xl font-extrabold text-emerald-700 sm:text-2xl">100%</span>
                <span className="text-xs font-medium text-brand-muted">Hands-On Projects</span>
              </div>
            </div>
          </div>

          {/* Right Photo-Rich Visual Collage */}
          <div className="lg:col-span-6">
            <div className="relative mx-auto max-w-xl">
              <div className="overflow-hidden rounded-3xl border-4 border-white bg-slate-900 shadow-2xl">
                <img
                  src={HERO_PHOTO}
                  alt="HikeAxis live online IT mentorship and collaborative project session"
                  className="h-[330px] w-full object-cover sm:h-[390px]"
                />
                <div className="absolute inset-0 rounded-3xl bg-gradient-to-t from-slate-950/75 via-slate-950/15 to-transparent" />

                {/* Bottom Overlay Info inside Hero Photo */}
                <div className="absolute bottom-4 left-4 right-4 flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-white/20 bg-slate-900/80 px-4 py-3 text-white backdrop-blur-md">
                  <div className="flex items-center gap-3">
                    <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-amber-500 text-slate-950">
                      <Video className="h-5 w-5" />
                    </span>
                    <div>
                      <span className="block text-xs font-bold">Live Interactive Workshops</span>
                      <span className="text-[11px] text-slate-300">
                        Real Scrum boards, cloud labs &amp; code reviews
                      </span>
                    </div>
                  </div>
                  <span className="rounded-lg bg-emerald-500/20 px-2.5 py-1 text-[11px] font-bold text-emerald-300 border border-emerald-400/30">
                    Starting ₹1,999
                  </span>
                </div>
              </div>

              {/* Top-Left Floating Cohort Pill */}
              <div className="hidden sm:flex items-center gap-2.5 rounded-2xl border border-slate-200/90 bg-white px-4 py-2.5 shadow-lg absolute -left-5 top-6">
                <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-blue-50 text-brand-primary">
                  <Users className="h-4 w-4" />
                </span>
                <div>
                  <span className="block text-xs font-extrabold text-brand-navy">Small Batch Cap</span>
                  <span className="text-[11px] text-brand-muted">1-on-1, 3-4, or 5-8 Learners</span>
                </div>
              </div>

              {/* Top-Right Floating Certificate Pill */}
              <div className="hidden sm:flex items-center gap-2.5 rounded-2xl border border-amber-200 bg-white px-4 py-2.5 shadow-lg absolute -right-4 top-16">
                <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-amber-50 text-amber-600">
                  <Award className="h-4 w-4" />
                </span>
                <div>
                  <span className="block text-xs font-extrabold text-brand-navy">Verified Credential</span>
                  <span className="text-[11px] text-brand-muted">Serialized LMS Certificate</span>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Sleek Compact Horizontal Tech-Stack Ribbon (Replaces Large Empty White Box) */}
        <div className="mt-10 rounded-2xl border border-slate-200/90 bg-white/95 px-4 py-3.5 shadow-xs backdrop-blur">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <span className="inline-flex items-center gap-1.5 text-xs font-extrabold uppercase tracking-wider text-brand-navy">
              <CheckCircle2 className="h-4 w-4 text-amber-500" />
              Master Tools:
            </span>

            <div className="flex flex-wrap items-center gap-2">
              {TECH_RIBBON.map((tool) => (
                <button
                  key={tool}
                  type="button"
                  onClick={() => navigate(`/courses?q=${encodeURIComponent(tool)}`)}
                  className="inline-flex items-center gap-1.5 rounded-lg border border-slate-200/90 bg-slate-50/80 px-2.5 py-1.5 text-xs font-semibold text-brand-navy transition-all hover:-translate-y-0.5 hover:border-amber-400 hover:bg-amber-50/70"
                >
                  <TechIcon name={tool} className="h-3.5 w-3.5 shrink-0" />
                  <span>{tool}</span>
                </button>
              ))}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
'@

# 2. Photo-Rich Course Artwork & Domain Photography
Write-CodeFile "src/components/courses/CourseArtwork.jsx" @'
import { useState } from 'react';
import { TechIcon } from '../common/TechIcon';

function detectTheme(course) {
  const hay = `${course?.slug || ''} ${course?.title || ''} ${course?.category?.name || ''}`.toLowerCase();

  if (hay.includes('jira') || hay.includes('project management') || hay.includes('agile')) {
    return {
      photo:
        'https://images.unsplash.com/photo-1531403009284-440f080d1e12?auto=format&fit=crop&w=800&q=80',
      bg: 'from-[#0F294A] via-[#1E40AF] to-[#2563EB]',
      badgeBg: 'bg-amber-500 text-slate-950',
      label: 'Project Management',
      tools: ['Jira', 'Confluence', 'Trello'],
    };
  }

  if (hay.includes('aws') || hay.includes('devops') || hay.includes('git')) {
    return {
      photo:
        'https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=800&q=80',
      bg: 'from-[#0F172A] via-[#1E3A8A] to-[#0284C7]',
      badgeBg: 'bg-sky-400 text-slate-950',
      label: 'Cloud & DevOps',
      tools: ['AWS', 'Docker', 'Git'],
    };
  }

  if (hay.includes('data') || hay.includes('sql') || hay.includes('excel') || hay.includes('power bi')) {
    return {
      photo:
        'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=800&q=80',
      bg: 'from-[#064E3B] via-[#0F766E] to-[#1D4ED8]',
      badgeBg: 'bg-emerald-400 text-slate-950',
      label: 'Data & Analytics',
      tools: ['Power BI', 'SQL', 'Excel'],
    };
  }

  if (hay.includes('ai') || hay.includes('generative') || hay.includes('automation')) {
    return {
      photo:
        'https://images.unsplash.com/photo-1677442136019-21780ecad995?auto=format&fit=crop&w=800&q=80',
      bg: 'from-[#1E1B4B] via-[#4338CA] to-[#2563EB]',
      badgeBg: 'bg-amber-400 text-slate-950',
      label: 'AI & Automation',
      tools: ['AI', 'LLMs', 'RAG'],
    };
  }

  return {
    photo:
      'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=800&q=80',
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

      {/* Rich Dark Scrim for High Text & Icon Contrast */}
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

# 3. Warm Photo-Rich Course Card
Write-CodeFile "src/components/courses/CourseCard.jsx" @'
import { ArrowRight, Clock, Layers } from 'lucide-react';
import { TRAINING_MODE_SHORT_LABELS, formatINR, getStartingCoursePrice } from '../../lib/pricing';
import Badge from '../common/Badge';
import Button from '../common/Button';
import CourseArtwork from './CourseArtwork';
import { TechBadge } from '../common/TechIcon';

export default function CourseCard({ course }) {
  const startingPrice = getStartingCoursePrice(course.pricing || []);
  const activeModes = (course.pricing || [])
    .filter((p) => p.is_active)
    .map((p) => TRAINING_MODE_SHORT_LABELS[p.training_mode] || p.training_mode);

  const tools = Array.isArray(course.tools_technologies) ? course.tools_technologies : [];

  return (
    <article className="group flex h-full flex-col justify-between overflow-hidden rounded-2xl border border-slate-200/90 bg-white shadow-card transition-all duration-300 hover:-translate-y-1.5 hover:border-amber-400/80 hover:shadow-xl">
      <div>
        <div className="relative overflow-hidden">
          {course.image_url ? (
            <div className="h-44 w-full overflow-hidden bg-slate-900">
              <img
                src={course.image_url}
                alt={course.title}
                className="h-full w-full object-cover transition-transform duration-500 group-hover:scale-105"
                loading="lazy"
              />
            </div>
          ) : (
            <CourseArtwork course={course} />
          )}

          {startingPrice?.isDiscountActive && (
            <div className="absolute right-3 top-3 z-20">
              <Badge variant="green" className="shadow-sm">
                {startingPrice.discountPercentage}% OFF
              </Badge>
            </div>
          )}
        </div>

        <div className="p-5">
          <div className="flex flex-wrap items-center gap-2">
            <span className="rounded-md bg-amber-50 px-2 py-0.5 text-[11px] font-bold text-amber-800 border border-amber-200/80">
              {course.level}
            </span>
            <span className="inline-flex items-center gap-1 text-xs font-medium text-brand-muted">
              <Clock className="h-3.5 w-3.5 text-amber-600" />
              {course.duration_label}
            </span>
          </div>

          <h3 className="mt-3 text-lg font-bold text-brand-navy transition-colors group-hover:text-brand-primary line-clamp-2">
            {course.title}
          </h3>
          <p className="mt-2 text-sm leading-relaxed text-brand-muted line-clamp-2">
            {course.short_description}
          </p>

          {tools.length > 0 && (
            <div className="mt-3.5 flex flex-wrap gap-1.5">
              {tools.slice(0, 4).map((tool) => (
                <TechBadge key={tool} name={tool} />
              ))}
            </div>
          )}

          <div className="mt-4 border-t border-slate-100 pt-3 text-xs text-brand-muted">
            <div className="flex items-center gap-2">
              <Layers className="h-3.5 w-3.5 shrink-0 text-brand-secondary" />
              <span className="truncate">
                {activeModes.length > 0
                  ? activeModes.join(' | ')
                  : 'Group (5-8) | Group (3-4) | One-to-One'}
              </span>
            </div>
          </div>
        </div>
      </div>

      <div className="border-t border-slate-100 bg-[#FFFDF9] px-5 pb-5 pt-4">
        {startingPrice ? (
          <div className="mb-4 flex items-center justify-between rounded-xl border border-amber-200/70 bg-white px-3.5 py-2.5">
            <div>
              <span className="block text-[11px] font-medium text-brand-muted">
                Starting from ({TRAINING_MODE_SHORT_LABELS[startingPrice.trainingMode]})
              </span>
              <div className="mt-0.5 flex items-baseline gap-2">
                <span className="text-lg font-extrabold text-brand-primary">
                  {formatINR(startingPrice.effectivePrice)}
                </span>
                {startingPrice.isDiscountActive && (
                  <span className="text-xs text-brand-muted line-through">
                    {formatINR(startingPrice.originalPrice)}
                  </span>
                )}
              </div>
            </div>
            <span className="rounded-md bg-amber-100 px-2 py-1 text-[10px] font-extrabold uppercase text-amber-900">
              3 Tiers
            </span>
          </div>
        ) : (
          <div className="mb-4 rounded-lg bg-white px-3.5 py-2.5 text-xs text-brand-muted">
            Contact team or book a demo for batch fee details
          </div>
        )}

        <div className="grid grid-cols-2 gap-2.5">
          <Button variant="outline" size="sm" to={`/courses/${course.slug}`} className="w-full bg-white">
            View Details
          </Button>
          <Button
            variant="primary"
            size="sm"
            to={`/enroll?course=${course.slug}&mode=${startingPrice?.trainingMode || 'group_5_8'}`}
            className="w-full"
          >
            Enroll Now
            <ArrowRight className="h-3.5 w-3.5 transition-transform group-hover:translate-x-0.5" />
          </Button>
        </div>
      </div>
    </article>
  );
}
'@

# 4. Streamlined Training Modes + Interactive Course Finder (Eliminates Stacked Bloat)
Write-CodeFile "src/components/home/TrainingModesSection.jsx" @'
import { useState } from 'react';
import {
  ArrowRight,
  CalendarCheck,
  CheckCircle2,
  Compass,
  Sparkles,
  User,
  Users,
} from 'lucide-react';
import { formatINR } from '../../lib/pricing';
import Button from '../common/Button';
import { TechBadge } from '../common/TechIcon';
import InstructorSpotlightSection from './InstructorSpotlightSection';

const TIER_TABS = [
  {
    key: 'group_5_8',
    label: 'Group (5-8)',
    badge: 'Most Affordable Cohort',
    title: 'Small Group Cohort (5 to 10 Learners)',
    photo:
      'https://images.unsplash.com/photo-1515187029135-18ee286d815b?auto=format&fit=crop&w=900&q=80',
    feeRange: `${formatINR(1999)} - ${formatINR(8999)}`,
    description:
      'Structured weekly live classes with peer collaboration, hands-on sprint exercises, and full LMS access.',
    highlights: [
      'Capped at 5-10 students so everyone participates actively',
      'Fixed weekend or weekday batch calendar for discipline',
      'Assignments, quizzes, study PDFs & completion certificate',
    ],
  },
  {
    key: 'group_3_4',
    label: 'Group (3-4)',
    badge: 'Focus Cohort',
    title: 'Mini Group Cohort (3 to 4 Learners)',
    photo:
      'https://images.unsplash.com/photo-1522202176988-66273c2fd55f?auto=format&fit=crop&w=900&q=80',
    feeRange: `${formatINR(2999)} - ${formatINR(11999)}`,
    description:
      'Extra-small study group combining peer discussion with extended live Q&A and project walkthroughs.',
    highlights: [
      'Maximum 4 learners per batch for deep code/tool reviews',
      'Extended live troubleshooting during every session',
      'Includes all LMS modules, quizzes & verified certificate',
    ],
  },
  {
    key: 'one_to_one',
    label: 'One-to-One',
    badge: '100% Personalized',
    title: 'Dedicated One-to-One Mentorship',
    photo:
      'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=900&q=80',
    feeRange: `${formatINR(4999)} - ${formatINR(19999)}`,
    description:
      'Tailored 1-on-1 coaching built around your schedule, current role, and target project goals.',
    highlights: [
      'Flexible class timings aligned with your work/college hours',
      'Custom pacing & direct feedback on your real deliverables',
      'Dedicated instructor focus from day one to certification',
    ],
  },
];

const TRACKS = [
  {
    key: 'pm',
    label: 'Project Management',
    recommendedTitle: 'IT Project Management - Professional',
    slug: 'it-project-management-professional',
    duration: '10-12 weeks',
    tools: ['Jira', 'Confluence', 'Trello', 'Asana', 'AWS'],
    fees: { group_5_8: '₹6,999', group_3_4: '₹9,999', one_to_one: '₹14,999' },
  },
  {
    key: 'jira',
    label: 'Jira & Confluence',
    recommendedTitle: 'Jira & Confluence',
    slug: 'jira-and-confluence',
    duration: '3-4 weeks',
    tools: ['Jira', 'Confluence'],
    fees: { group_5_8: '₹4,999', group_3_4: '₹6,999', one_to_one: '₹11,999' },
  },
  {
    key: 'dev',
    label: 'Frontend / Web',
    recommendedTitle: 'Frontend Development',
    slug: 'frontend-development',
    duration: '8 weeks',
    tools: ['HTML', 'CSS', 'JavaScript', 'React'],
    fees: { group_5_8: '₹4,999', group_3_4: '₹6,999', one_to_one: '₹14,999' },
  },
  {
    key: 'java',
    label: 'Java + DSA',
    recommendedTitle: 'Java + DSA',
    slug: 'java-plus-dsa',
    duration: '12-16 weeks',
    tools: ['Java', 'Data Structures', 'Algorithms'],
    fees: { group_5_8: '₹8,999', group_3_4: '₹11,999', one_to_one: '₹19,999' },
  },
  {
    key: 'cloud',
    label: 'AWS & DevOps',
    recommendedTitle: 'AWS & DevOps',
    slug: 'aws-and-devops',
    duration: '6-8 weeks',
    tools: ['AWS', 'Docker', 'CI/CD'],
    fees: { group_5_8: '₹4,999', group_3_4: '₹6,999', one_to_one: '₹11,999' },
  },
  {
    key: 'data',
    label: 'Data & Power BI',
    recommendedTitle: 'Data Analytics - Excel, SQL & Power BI',
    slug: 'data-analytics-excel-sql-power-bi',
    duration: '8-10 weeks',
    tools: ['Microsoft Excel', 'SQL', 'Power BI'],
    fees: { group_5_8: '₹5,999', group_3_4: '₹7,999', one_to_one: '₹12,999' },
  },
  {
    key: 'ai',
    label: 'Generative AI',
    recommendedTitle: 'AI & Generative AI Fundamentals',
    slug: 'ai-and-generative-ai-fundamentals',
    duration: '4-6 weeks',
    tools: ['Generative AI', 'LLMs', 'RAG'],
    fees: { group_5_8: '₹3,999', group_3_4: '₹5,999', one_to_one: '₹9,999' },
  },
];

export default function TrainingModesSection({ onOpenDemoModal }) {
  const [activeTierKey, setActiveTierKey] = useState('group_5_8');
  const [selectedTrack, setSelectedTrack] = useState('pm');

  const activeTier = TIER_TABS.find((t) => t.key === activeTierKey) || TIER_TABS[0];
  const match = TRACKS.find((t) => t.key === selectedTrack) || TRACKS[0];

  return (
    <>
      {/* Streamlined Learning Modes + Quick Course Recommender */}
      <section className="border-y border-amber-200/60 bg-[#FFFDF9] py-16">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-8 lg:grid-cols-12 lg:items-stretch">
            {/* Left 7 Cols: Interactive 3-Tier Format Explorer with Photography */}
            <div className="flex flex-col justify-between rounded-3xl border border-slate-200 bg-white p-6 shadow-card sm:p-8 lg:col-span-7">
              <div>
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div>
                    <span className="text-xs font-extrabold uppercase tracking-wider text-amber-700">
                      Flexible Learning Formats
                    </span>
                    <h2 className="mt-1 text-2xl font-extrabold text-brand-navy">
                      Choose Your Batch Size &amp; Pace
                    </h2>
                  </div>

                  {/* Interactive Tier Switcher Pills */}
                  <div className="inline-flex rounded-xl bg-slate-100 p-1">
                    {TIER_TABS.map((tab) => {
                      const active = tab.key === activeTierKey;
                      return (
                        <button
                          key={tab.key}
                          type="button"
                          onClick={() => setActiveTierKey(tab.key)}
                          className={`rounded-lg px-3 py-1.5 text-xs font-bold transition-all ${
                            active
                              ? 'bg-brand-primary text-white shadow-xs'
                              : 'text-brand-navy hover:text-brand-primary'
                          }`}
                        >
                          {tab.label}
                        </button>
                      );
                    })}
                  </div>
                </div>

                {/* Photo + Details Split */}
                <div className="mt-6 grid gap-5 sm:grid-cols-12 sm:items-center">
                  <div className="overflow-hidden rounded-2xl bg-slate-900 sm:col-span-5">
                    <img
                      src={activeTier.photo}
                      alt={activeTier.title}
                      loading="lazy"
                      className="h-48 w-full object-cover sm:h-56"
                    />
                  </div>

                  <div className="sm:col-span-7">
                    <span className="inline-flex items-center gap-1.5 rounded-full bg-amber-100 px-3 py-1 text-[11px] font-extrabold text-amber-900">
                      {activeTierKey === 'one_to_one' ? (
                        <User className="h-3.5 w-3.5 text-amber-700" />
                      ) : (
                        <Users className="h-3.5 w-3.5 text-amber-700" />
                      )}
                      {activeTier.badge}
                    </span>

                    <h3 className="mt-2.5 text-lg font-extrabold text-brand-navy">
                      {activeTier.title}
                    </h3>
                    <p className="mt-1.5 text-xs leading-relaxed text-brand-muted">
                      {activeTier.description}
                    </p>

                    <ul className="mt-3.5 space-y-2">
                      {activeTier.highlights.map((item) => (
                        <li key={item} className="flex items-start gap-2 text-xs text-brand-navy">
                          <CheckCircle2 className="mt-0.5 h-3.5 w-3.5 shrink-0 text-emerald-600" />
                          <span>{item}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                </div>
              </div>

              <div className="mt-6 flex flex-wrap items-center justify-between gap-3 border-t border-slate-100 pt-4">
                <div>
                  <span className="block text-[11px] text-brand-muted">Program Fee Range</span>
                  <span className="text-lg font-extrabold text-brand-primary">
                    {activeTier.feeRange}
                  </span>
                </div>
                <div className="flex flex-wrap gap-2.5">
                  <Button variant="outline" size="sm" to="/pricing">
                    Compare All 14 Courses
                  </Button>
                  <Button variant="primary" size="sm" to="/batches">
                    View Batches
                    <ArrowRight className="h-4 w-4" />
                  </Button>
                </div>
              </div>
            </div>

            {/* Right 5 Cols: Compact 30-Second Course Finder */}
            <div className="flex flex-col justify-between rounded-3xl border border-amber-200/80 bg-gradient-to-br from-amber-50/70 via-white to-blue-50/60 p-6 shadow-card sm:p-8 lg:col-span-5">
              <div>
                <span className="inline-flex items-center gap-1.5 rounded-full bg-brand-primary px-3 py-1 text-[11px] font-bold text-white">
                  <Compass className="h-3.5 w-3.5 text-amber-300" />
                  Quick Course Finder
                </span>
                <h3 className="mt-3 text-xl font-extrabold text-brand-navy">
                  Find Your Best-Fit Track
                </h3>
                <p className="mt-1 text-xs text-brand-muted">
                  Pick a skill domain to see the matched course for{' '}
                  <strong className="text-brand-navy">{activeTier.label}</strong>:
                </p>

                <div className="mt-4 flex flex-wrap gap-1.5">
                  {TRACKS.map((t) => {
                    const active = t.key === selectedTrack;
                    return (
                      <button
                        key={t.key}
                        type="button"
                        onClick={() => setSelectedTrack(t.key)}
                        className={`rounded-lg border px-2.5 py-1.5 text-xs font-semibold transition-all ${
                          active
                            ? 'border-amber-500 bg-amber-500 text-slate-950 shadow-2xs'
                            : 'border-slate-200 bg-white text-brand-navy hover:border-amber-400'
                        }`}
                      >
                        {t.label}
                      </button>
                    );
                  })}
                </div>

                <div className="mt-5 rounded-2xl border border-slate-200 bg-white p-4 shadow-2xs">
                  <div className="flex items-start justify-between gap-2">
                    <div>
                      <span className="inline-flex items-center gap-1 text-[10px] font-bold uppercase tracking-wider text-amber-700">
                        <Sparkles className="h-3 w-3" />
                        Recommended ({match.duration})
                      </span>
                      <h4 className="mt-0.5 text-base font-extrabold text-brand-navy">
                        {match.recommendedTitle}
                      </h4>
                    </div>
                    <span className="text-lg font-extrabold text-brand-primary">
                      {match.fees[activeTierKey]}
                    </span>
                  </div>

                  <div className="mt-3 flex flex-wrap gap-1.5">
                    {match.tools.map((tool) => (
                      <TechBadge key={tool} name={tool} />
                    ))}
                  </div>
                </div>
              </div>

              <div className="mt-5 flex flex-wrap gap-2.5 pt-2">
                <Button
                  variant="primary"
                  size="sm"
                  to={`/enroll?course=${match.slug}&mode=${activeTierKey}`}
                  className="flex-1"
                >
                  Enroll Now
                  <ArrowRight className="h-4 w-4" />
                </Button>
                {onOpenDemoModal && (
                  <Button variant="outline" size="sm" onClick={onOpenDemoModal} className="bg-white">
                    <CalendarCheck className="h-4 w-4 text-amber-600" />
                    Free Demo
                  </Button>
                )}
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Photo-Rich Mentor Spotlight & Verifiable Certificate Showcase */}
      <InstructorSpotlightSection onOpenDemoModal={onOpenDemoModal} />
    </>
  );
}
'@

# 5. Photo-Rich Mentor Spotlight & Verifiable Certificate Showcase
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
                    Every HikeAxis program is built around real SDLC workflows—sprint planning,
                    backlog grooming, risk registers, cloud deployments, and code reviews—not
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

              {/* Compact Visual Certificate Card */}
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

Write-Host ""
Write-Host "HikeAxis Photo-Rich EdTech Theme with Warm Accents applied successfully!" -ForegroundColor Cyan