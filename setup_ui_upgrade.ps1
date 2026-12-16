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

Write-CodeFile "src/components/common/TechIcon.jsx" @'
import {
  BarChart3,
  Bot,
  Cloud,
  Code2,
  Cpu,
  Database,
  FileSpreadsheet,
  GitBranch,
  Kanban,
  Layers,
  Terminal,
} from 'lucide-react';

export function TechIcon({ name = '', className = 'h-4 w-4' }) {
  const key = name.toLowerCase();

  if (key.includes('jira')) {
    return (
      <svg viewBox="0 0 24 24" className={className} fill="none" aria-hidden="true">
        <path d="M12.4 2L4 10.4l4.2 4.2 4.2-4.2 4.2 4.2L20.8 10.4 12.4 2z" fill="#2684FF" />
        <path d="M12.4 10.4L8.2 14.6 12.4 18.8l4.2-4.2-4.2-4.2z" fill="#0052CC" />
      </svg>
    );
  }

  if (key.includes('confluence')) {
    return (
      <svg viewBox="0 0 24 24" className={className} fill="none" aria-hidden="true">
        <path
          d="M3.5 16.2c-.3.5-.1 1.1.4 1.4l4.1 2.4c.5.3 1.1.1 1.4-.4 1.6-2.7 3.4-2.4 6.6-.9l4.1 1.9c.5.2 1.1 0 1.4-.5l1.9-4.2c.2-.5 0-1.1-.5-1.3-4.6-2.1-9.6-4.1-14.3 1.6h-5.1z"
          fill="#2684FF"
        />
        <path
          d="M20.5 7.8c.3-.5.1-1.1-.4-1.4L16 4c-.5-.3-1.1-.1-1.4.4-1.6 2.7-3.4 2.4-6.6.9L3.9 3.4c-.5-.2-1.1 0-1.4.5L.6 8.1c-.2.5 0 1.1.5 1.3 4.6 2.1 9.6 4.1 14.3-1.6h5.1z"
          fill="#0052CC"
        />
      </svg>
    );
  }

  if (key.includes('aws') || key.includes('cloud')) {
    return (
      <svg viewBox="0 0 24 24" className={className} fill="none" aria-hidden="true">
        <path
          d="M6.5 14.5h11a3.5 3.5 0 0 0 .4-6.98A5 5 0 0 0 8.2 6.4 4 4 0 0 0 6.5 14.5z"
          fill="#2563EB"
          fillOpacity="0.18"
          stroke="#1E3A8A"
          strokeWidth="1.7"
        />
        <path
          d="M4.5 17.5c4.5 2.7 10.5 2.7 15 0"
          stroke="#F59E0B"
          strokeWidth="2.1"
          strokeLinecap="round"
        />
        <path
          d="M17.8 16.2l2.1.7-.7 2.1"
          stroke="#F59E0B"
          strokeWidth="1.8"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </svg>
    );
  }

  if (key.includes('docker') || key.includes('devops') || key.includes('ci/cd')) {
    return <Cloud className={`${className} text-sky-600`} />;
  }

  if (key.includes('react')) {
    return (
      <svg viewBox="0 0 24 24" className={className} fill="none" aria-hidden="true">
        <circle cx="12" cy="12" r="2.1" fill="#0284C7" />
        <ellipse cx="12" cy="12" rx="9.5" ry="3.8" stroke="#0284C7" strokeWidth="1.5" />
        <ellipse
          cx="12"
          cy="12"
          rx="9.5"
          ry="3.8"
          transform="rotate(60 12 12)"
          stroke="#0284C7"
          strokeWidth="1.5"
        />
        <ellipse
          cx="12"
          cy="12"
          rx="9.5"
          ry="3.8"
          transform="rotate(120 12 12)"
          stroke="#0284C7"
          strokeWidth="1.5"
        />
      </svg>
    );
  }

  if (key.includes('python') || key.includes('flask') || key.includes('fastapi')) {
    return <Terminal className={`${className} text-indigo-600`} />;
  }

  if (key.includes('java') && !key.includes('javascript')) {
    return <Cpu className={`${className} text-orange-600`} />;
  }

  if (key.includes('html') || key.includes('css') || key.includes('javascript') || key.includes('dsa')) {
    return <Code2 className={`${className} text-blue-600`} />;
  }

  if (key.includes('sql') || key.includes('database')) {
    return <Database className={`${className} text-blue-700`} />;
  }

  if (key.includes('power bi')) {
    return <BarChart3 className={`${className} text-amber-500`} />;
  }

  if (key.includes('excel')) {
    return <FileSpreadsheet className={`${className} text-emerald-600`} />;
  }

  if (key.includes('git')) {
    return <GitBranch className={`${className} text-orange-600`} />;
  }

  if (
    key.includes('ai') ||
    key.includes('llm') ||
    key.includes('rag') ||
    key.includes('generative') ||
    key.includes('automation')
  ) {
    return <Bot className={`${className} text-violet-600`} />;
  }

  if (
    key.includes('trello') ||
    key.includes('asana') ||
    key.includes('monday') ||
    key.includes('ms project') ||
    key.includes('scrum') ||
    key.includes('agile')
  ) {
    return <Kanban className={`${className} text-blue-600`} />;
  }

  return <Layers className={`${className} text-brand-secondary`} />;
}

export function TechBadge({ name, onClick, active = false }) {
  return (
    <button
      type={onClick ? 'button' : undefined}
      onClick={onClick}
      className={`inline-flex items-center gap-1.5 rounded-lg border px-2.5 py-1 text-xs font-semibold transition-all ${
        active
          ? 'border-brand-primary bg-brand-primary text-white shadow-xs'
          : onClick
          ? 'border-slate-200 bg-white text-brand-navy hover:-translate-y-0.5 hover:border-brand-secondary hover:bg-brand-light/60'
          : 'border-slate-200/90 bg-brand-surface/90 text-brand-navy'
      }`}
    >
      <TechIcon name={name} className="h-3.5 w-3.5 shrink-0" />
      <span>{name}</span>
    </button>
  );
}
'@

Write-CodeFile "src/components/courses/CourseArtwork.jsx" @'
import { TechIcon } from '../common/TechIcon';

function detectTheme(course) {
  const hay = `${course?.slug || ''} ${course?.title || ''} ${course?.category?.name || ''}`.toLowerCase();
  if (hay.includes('jira') || hay.includes('project management') || hay.includes('agile')) {
    return {
      bg: 'from-[#0F294A] via-[#1E40AF] to-[#2563EB]',
      accent: '#60A5FA',
      label: 'Agile & Delivery',
      tools: ['Jira', 'Confluence', 'Trello'],
      variant: 'pm',
    };
  }
  if (hay.includes('aws') || hay.includes('devops') || hay.includes('git')) {
    return {
      bg: 'from-[#0F172A] via-[#1E3A8A] to-[#0284C7]',
      accent: '#F59E0B',
      label: 'Cloud & DevOps',
      tools: ['AWS', 'Docker', 'Git'],
      variant: 'cloud',
    };
  }
  if (hay.includes('data') || hay.includes('sql') || hay.includes('excel') || hay.includes('power bi')) {
    return {
      bg: 'from-[#064E3B] via-[#0F766E] to-[#1D4ED8]',
      accent: '#34D399',
      label: 'Analytics & BI',
      tools: ['Power BI', 'SQL', 'Excel'],
      variant: 'data',
    };
  }
  if (hay.includes('ai') || hay.includes('generative') || hay.includes('automation')) {
    return {
      bg: 'from-[#1E1B4B] via-[#4338CA] to-[#2563EB]',
      accent: '#A78BFA',
      label: 'AI & Automation',
      tools: ['AI', 'LLMs', 'RAG'],
      variant: 'ai',
    };
  }
  return {
    bg: 'from-[#0F294A] via-[#1D4ED8] to-[#0EA5E9]',
    accent: '#38BDF8',
    label: 'Software Engineering',
    tools: ['React', 'Python', 'Java'],
    variant: 'dev',
  };
}

export default function CourseArtwork({ course }) {
  const theme = detectTheme(course);
  const displayTools =
    Array.isArray(course?.tools_technologies) && course.tools_technologies.length > 0
      ? course.tools_technologies.slice(0, 3)
      : theme.tools;

  return (
    <div className={`relative h-44 w-full overflow-hidden bg-gradient-to-br ${theme.bg} p-5 text-white`}>
      {/* Subtle architectural dot pattern */}
      <div
        className="pointer-events-none absolute inset-0 opacity-20"
        style={{
          backgroundImage: 'radial-gradient(#ffffff 1px, transparent 1px)',
          backgroundSize: '16px 16px',
        }}
      />

      {/* Decorative Right-Side Vector Scene */}
      <div className="pointer-events-none absolute -right-3 bottom-2 opacity-90 transition-transform duration-500 group-hover:scale-105">
        {theme.variant === 'pm' && (
          <svg width="150" height="105" viewBox="0 0 150 105" fill="none">
            <rect x="8" y="12" width="40" height="80" rx="8" fill="white" fillOpacity="0.12" stroke="white" strokeOpacity="0.25" />
            <rect x="14" y="22" width="28" height="14" rx="4" fill="#60A5FA" fillOpacity="0.8" />
            <rect x="14" y="42" width="28" height="14" rx="4" fill="white" fillOpacity="0.35" />
            <rect x="55" y="12" width="40" height="80" rx="8" fill="white" fillOpacity="0.14" stroke="white" strokeOpacity="0.25" />
            <rect x="61" y="22" width="28" height="18" rx="4" fill="#34D399" fillOpacity="0.85" />
            <rect x="61" y="46" width="28" height="14" rx="4" fill="white" fillOpacity="0.3" />
            <rect x="102" y="12" width="40" height="80" rx="8" fill="white" fillOpacity="0.12" stroke="white" strokeOpacity="0.25" />
            <rect x="108" y="22" width="28" height="24" rx="4" fill="#FBBF24" fillOpacity="0.85" />
          </svg>
        )}

        {theme.variant === 'cloud' && (
          <svg width="155" height="105" viewBox="0 0 155 105" fill="none">
            <rect x="20" y="18" width="110" height="32" rx="10" fill="white" fillOpacity="0.14" stroke="white" strokeOpacity="0.3" />
            <circle cx="40" cy="34" r="7" fill="#F59E0B" />
            <rect x="55" y="28" width="60" height="5" rx="2.5" fill="white" fillOpacity="0.7" />
            <rect x="55" y="37" width="40" height="4" rx="2" fill="white" fillOpacity="0.4" />
            <rect x="14" y="62" width="56" height="28" rx="7" fill="white" fillOpacity="0.14" stroke="white" strokeOpacity="0.25" />
            <rect x="78" y="62" width="56" height="28" rx="7" fill="white" fillOpacity="0.14" stroke="white" strokeOpacity="0.25" />
            <path d="M42 50v12M106 50v12" stroke="#38BDF8" strokeWidth="2" strokeDasharray="3 3" />
          </svg>
        )}

        {theme.variant === 'data' && (
          <svg width="150" height="105" viewBox="0 0 150 105" fill="none">
            <rect x="12" y="14" width="126" height="78" rx="10" fill="white" fillOpacity="0.12" stroke="white" strokeOpacity="0.25" />
            <rect x="26" y="54" width="14" height="26" rx="3" fill="#34D399" />
            <rect x="48" y="40" width="14" height="40" rx="3" fill="#60A5FA" />
            <rect x="70" y="28" width="14" height="52" rx="3" fill="#FBBF24" />
            <rect x="92" y="46" width="14" height="34" rx="3" fill="#38BDF8" />
            <rect x="114" y="22" width="14" height="58" rx="3" fill="#A7F3D0" />
          </svg>
        )}

        {theme.variant === 'ai' && (
          <svg width="150" height="105" viewBox="0 0 150 105" fill="none">
            <circle cx="35" cy="32" r="10" fill="#A78BFA" fillOpacity="0.85" />
            <circle cx="35" cy="74" r="10" fill="#38BDF8" fillOpacity="0.85" />
            <circle cx="82" cy="53" r="14" fill="white" fillOpacity="0.22" stroke="white" strokeWidth="2" />
            <circle cx="126" cy="32" r="10" fill="#34D399" fillOpacity="0.85" />
            <circle cx="126" cy="74" r="10" fill="#FBBF24" fillOpacity="0.85" />
            <path d="M45 32l24 16M45 74l24-16M95 48l21-14M95 58l21 14" stroke="white" strokeOpacity="0.55" strokeWidth="1.8" />
          </svg>
        )}

        {theme.variant === 'dev' && (
          <svg width="155" height="105" viewBox="0 0 155 105" fill="none">
            <rect x="14" y="14" width="126" height="78" rx="10" fill="white" fillOpacity="0.12" stroke="white" strokeOpacity="0.25" />
            <circle cx="26" cy="24" r="3" fill="#F87171" />
            <circle cx="36" cy="24" r="3" fill="#FBBF24" />
            <circle cx="46" cy="24" r="3" fill="#34D399" />
            <rect x="24" y="38" width="54" height="6" rx="3" fill="#38BDF8" />
            <rect x="34" y="50" width="76" height="6" rx="3" fill="white" fillOpacity="0.65" />
            <rect x="34" y="62" width="60" height="6" rx="3" fill="#A7F3D0" />
            <rect x="24" y="74" width="44" height="6" rx="3" fill="white" fillOpacity="0.45" />
          </svg>
        )}
      </div>

      {/* Top Tag & Floating Tool Icons */}
      <div className="relative z-10 flex h-full flex-col justify-between">
        <div className="flex items-center gap-1.5">
          <span className="rounded-md bg-white/15 px-2.5 py-1 text-[11px] font-semibold tracking-wide text-blue-50 backdrop-blur-xs">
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
    <article className="group flex h-full flex-col justify-between overflow-hidden rounded-2xl border border-slate-200/90 bg-white shadow-card transition-all duration-300 hover:-translate-y-1.5 hover:border-brand-secondary/50 hover:shadow-xl">
      <div>
        <div className="relative overflow-hidden">
          {course.image_url ? (
            <div className="h-44 w-full overflow-hidden bg-brand-primary">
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
            <Badge variant="neutral">{course.level}</Badge>
            <span className="inline-flex items-center gap-1 text-xs font-medium text-brand-muted">
              <Clock className="h-3.5 w-3.5 text-brand-secondary" />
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

      <div className="border-t border-slate-100 bg-brand-surface/40 px-5 pb-5 pt-4">
        {startingPrice ? (
          <div className="mb-4 flex items-center justify-between rounded-xl border border-slate-200/80 bg-white px-3.5 py-2.5">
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
            <span className="rounded-md bg-brand-light px-2 py-1 text-[10px] font-bold uppercase text-brand-primary">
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

Write-CodeFile "src/components/home/TrainingModesSection.jsx" @'
import { useNavigate } from 'react-router-dom';
import { ArrowRight, Check, Sparkles, User, Users } from 'lucide-react';
import Button from '../common/Button';
import SectionHeading from '../common/SectionHeading';
import { TechBadge } from '../common/TechIcon';

const POPULAR_TOOLS = [
  'Jira',
  'Confluence',
  'AWS',
  'Docker',
  'React',
  'Python',
  'Java',
  'SQL',
  'Power BI',
  'Microsoft Excel',
  'Git & GitHub',
  'Generative AI',
];

const DEFAULT_ONE_TO_ONE = [
  'Dedicated trainer with 100% individual attention',
  'Flexible session schedule aligned with your availability',
  'Customized pacing for beginners or experienced professionals',
  'Direct feedback on assignments, tools, and project deliverables',
];

const DEFAULT_GROUP = [
  'Structured cohort sizes: Group (3-4) and Group (5-8) students',
  'Interactive live discussions and collaborative problem-solving',
  'Fixed weekly class calendar for consistent accountability',
  'Cost-effective training without sacrificing trainer access',
];

export default function TrainingModesSection({ oneToOneSection, groupSection, onOpenDemoModal }) {
  const navigate = useNavigate();
  const oneToOnePoints = oneToOneSection?.content?.points || DEFAULT_ONE_TO_ONE;
  const groupPoints = groupSection?.content?.points || DEFAULT_GROUP;

  return (
    <>
      {/* Interactive Tools & Technologies Ecosystem Strip */}
      <section className="border-t border-slate-200 bg-white py-14">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="rounded-3xl border border-blue-100 bg-gradient-to-br from-brand-surface via-white to-brand-light/50 p-7 shadow-card sm:p-10">
            <div className="flex flex-col justify-between gap-4 md:flex-row md:items-end">
              <div>
                <span className="inline-flex items-center gap-1.5 rounded-full bg-brand-light px-3 py-1 text-xs font-bold text-brand-primary">
                  <Sparkles className="h-3.5 w-3.5 text-brand-secondary" />
                  Hands-On Industry Stack
                </span>
                <h2 className="mt-3 text-2xl font-extrabold text-brand-navy sm:text-3xl">
                  Tools &amp; Technologies You Will Master
                </h2>
                <p className="mt-1.5 max-w-2xl text-sm text-brand-muted">
                  Click any tool below to immediately filter HikeAxis courses covering that technology.
                </p>
              </div>
              <Button variant="outline" size="sm" to="/courses">
                Browse All 14 Programs
                <ArrowRight className="h-4 w-4" />
              </Button>
            </div>

            <div className="mt-6 flex flex-wrap gap-2.5">
              {POPULAR_TOOLS.map((tool) => (
                <TechBadge
                  key={tool}
                  name={tool}
                  onClick={() => navigate(`/courses?q=${encodeURIComponent(tool)}`)}
                />
              ))}
            </div>
          </div>
        </div>
      </section>

      {/* Flexible Learning Formats */}
      <section className="border-y border-slate-200 bg-brand-surface py-16 lg:py-20">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <SectionHeading
            eyebrow="Flexible Learning Formats"
            title="Choose the Training Mode That Fits You"
            description="Every HikeAxis program is available in structured Group batches and personalized One-to-One coaching."
            align="center"
          />

          <div className="grid gap-8 lg:grid-cols-2">
            <div className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-white p-7 shadow-card transition-all duration-300 hover:-translate-y-1 hover:shadow-xl sm:p-8">
              <div>
                <div className="flex items-center justify-between">
                  <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
                    <User className="h-6 w-6" />
                  </div>
                  <span className="rounded-full bg-brand-light px-3 py-1 text-xs font-bold text-brand-primary">
                    Personalized Mentorship
                  </span>
                </div>
                <h3 className="mt-5 text-xl font-bold text-brand-navy">
                  {oneToOneSection?.title || 'One-to-One Training'}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                  {oneToOneSection?.subtitle ||
                    'Ideal for working professionals and focused learners who want personalized mentorship, flexible timings, and targeted project support.'}
                </p>

                <ul className="mt-6 space-y-3">
                  {oneToOnePoints.map((point, idx) => (
                    <li key={idx} className="flex items-start gap-2.5 text-sm text-brand-navy">
                      <Check className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <span>{point}</span>
                    </li>
                  ))}
                </ul>
              </div>

              <div className="mt-8 flex flex-wrap gap-3 border-t border-slate-100 pt-6">
                <Button variant="primary" size="sm" to="/pricing">
                  View One-to-One Pricing
                  <ArrowRight className="h-4 w-4" />
                </Button>
                <Button variant="outline" size="sm" onClick={onOpenDemoModal}>
                  Book a Free Demo
                </Button>
              </div>
            </div>

            <div className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-white p-7 shadow-card transition-all duration-300 hover:-translate-y-1 hover:shadow-xl sm:p-8">
              <div>
                <div className="flex items-center justify-between">
                  <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
                    <Users className="h-6 w-6" />
                  </div>
                  <span className="rounded-full bg-emerald-50 px-3 py-1 text-xs font-bold text-emerald-700">
                    Small Cohorts (3-4 &amp; 5-8)
                  </span>
                </div>
                <h3 className="mt-5 text-xl font-bold text-brand-navy">
                  {groupSection?.title || 'Group Training'}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                  {groupSection?.subtitle ||
                    'Designed for collaborative learning in intentionally small batches of 3-4 or 5-8 learners with scheduled milestones and peer discussions.'}
                </p>

                <ul className="mt-6 space-y-3">
                  {groupPoints.map((point, idx) => (
                    <li key={idx} className="flex items-start gap-2.5 text-sm text-brand-navy">
                      <Check className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <span>{point}</span>
                    </li>
                  ))}
                </ul>
              </div>

              <div className="mt-8 flex flex-wrap gap-3 border-t border-slate-100 pt-6">
                <Button variant="primary" size="sm" to="/batches">
                  Explore Group Batches
                  <ArrowRight className="h-4 w-4" />
                </Button>
                <Button variant="outline" size="sm" to="/pricing">
                  Compare Group Tiers
                </Button>
              </div>
            </div>
          </div>
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/pages/CoursesPage.jsx" @'
import { useEffect, useMemo, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import {
  BarChart3,
  BookOpen,
  Bot,
  Cloud,
  Code2,
  Kanban,
  Layers,
  RotateCcw,
  Search,
  SlidersHorizontal,
} from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import { getStartingCoursePrice } from '../lib/pricing';
import PageHeader from '../components/common/PageHeader';
import CourseCard from '../components/courses/CourseCard';
import Button from '../components/common/Button';
import { EmptyState, ErrorBanner, LoadingCardsSkeleton } from '../components/common/StateViews';
import { TechBadge } from '../components/common/TechIcon';

const QUICK_TOOLS = ['Jira', 'Confluence', 'AWS', 'React', 'Python', 'Java', 'Power BI', 'SQL', 'Generative AI'];

function getCategoryIcon(slug = '') {
  if (slug.includes('project')) return Kanban;
  if (slug.includes('web') || slug.includes('software')) return Code2;
  if (slug.includes('cloud')) return Cloud;
  if (slug.includes('data')) return BarChart3;
  if (slug.includes('ai')) return Bot;
  return Layers;
}

export default function CoursesPage({ onOpenDemoModal }) {
  const [searchParams, setSearchParams] = useSearchParams();
  const initialQuery = searchParams.get('q') || '';

  const [courses, setCourses] = useState([]);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const [searchQuery, setSearchQuery] = useState(initialQuery);
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [selectedLevel, setSelectedLevel] = useState('all');
  const [selectedDuration, setSelectedDuration] = useState('all');
  const [selectedMode, setSelectedMode] = useState('all');
  const [priceRange, setPriceRange] = useState('all');
  const [sortBy, setSortBy] = useState('default');

  useEffect(() => {
    const q = searchParams.get('q');
    if (q !== null) {
      setSearchQuery(q);
    }
  }, [searchParams]);

  const fetchCatalog = async () => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      setError('Database connection is not configured.');
      return;
    }

    setLoading(true);
    setError(null);

    try {
      const [catRes, courseRes] = await Promise.all([
        supabase
          .from('course_categories')
          .select('id, name, slug')
          .eq('is_active', true)
          .order('display_order', { ascending: true }),
        supabase
          .from('courses')
          .select(`
            id,
            title,
            slug,
            short_description,
            duration_label,
            duration_weeks,
            level,
            image_url,
            tools_technologies,
            skills_learned,
            is_featured,
            display_order,
            category_id,
            category:course_categories(id, name, slug),
            pricing:course_pricing(
              id,
              training_mode,
              original_price,
              discounted_price,
              is_discount_enabled,
              offer_start_date,
              offer_end_date,
              show_price,
              is_active
            )
          `)
          .eq('is_published', true)
          .eq('is_active', true)
          .order('display_order', { ascending: true }),
      ]);

      if (catRes.error) throw catRes.error;
      if (courseRes.error) throw courseRes.error;

      setCategories(catRes.data || []);
      setCourses(courseRes.data || []);
    } catch (err) {
      setError(err?.message || 'Unable to load courses right now.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCatalog();
  }, []);

  const durationOptions = useMemo(() => {
    const labels = new Set(courses.map((c) => c.duration_label).filter(Boolean));
    return Array.from(labels);
  }, [courses]);

  const filteredCourses = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();

    const list = courses.filter((course) => {
      if (q) {
        const toolsText = Array.isArray(course.tools_technologies)
          ? course.tools_technologies.join(' ')
          : '';
        const skillsText = Array.isArray(course.skills_learned)
          ? course.skills_learned.join(' ')
          : '';
        const hay = `${course.title} ${course.short_description} ${course.category?.name || ''} ${toolsText} ${skillsText}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }

      if (selectedCategory !== 'all' && course.category_id !== selectedCategory) {
        return false;
      }

      if (selectedLevel !== 'all' && course.level !== selectedLevel) {
        return false;
      }

      if (selectedDuration !== 'all' && course.duration_label !== selectedDuration) {
        return false;
      }

      if (selectedMode !== 'all') {
        const hasMode = (course.pricing || []).some(
          (p) => p.is_active && p.training_mode === selectedMode
        );
        if (!hasMode) return false;
      }

      if (priceRange !== 'all') {
        const start = getStartingCoursePrice(course.pricing || []);
        if (!start) return false;
        const price = start.effectivePrice;
        if (priceRange === 'under_5000' && price >= 5000) return false;
        if (priceRange === '5000_10000' && (price < 5000 || price > 10000)) return false;
        if (priceRange === '10000_20000' && (price <= 10000 || price > 20000)) return false;
        if (priceRange === 'above_20000' && price <= 20000) return false;
      }

      return true;
    });

    if (sortBy === 'price_asc' || sortBy === 'price_desc') {
      return [...list].sort((a, b) => {
        const pa = getStartingCoursePrice(a.pricing || [])?.effectivePrice ?? Number.MAX_SAFE_INTEGER;
        const pb = getStartingCoursePrice(b.pricing || [])?.effectivePrice ?? Number.MAX_SAFE_INTEGER;
        return sortBy === 'price_asc' ? pa - pb : pb - pa;
      });
    }

    return list;
  }, [
    courses,
    searchQuery,
    selectedCategory,
    selectedLevel,
    selectedDuration,
    selectedMode,
    priceRange,
    sortBy,
  ]);

  const hasActiveFilters =
    searchQuery !== '' ||
    selectedCategory !== 'all' ||
    selectedLevel !== 'all' ||
    selectedDuration !== 'all' ||
    selectedMode !== 'all' ||
    priceRange !== 'all' ||
    sortBy !== 'default';

  const resetFilters = () => {
    setSearchQuery('');
    setSelectedCategory('all');
    setSelectedLevel('all');
    setSelectedDuration('all');
    setSelectedMode('all');
    setPriceRange('all');
    setSortBy('default');
    setSearchParams({});
  };

  return (
    <>
      <PageHeader
        eyebrow="Course Catalog"
        title="Online IT Training Courses"
        description="Explore practical, instructor-led programs across Project Management, Jira, AWS, Software Development, Data Analytics, and AI."
        breadcrumbs={[{ label: 'Courses' }]}
      />

      <section className="bg-white py-10">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          {error && (
            <div className="mb-8">
              <ErrorBanner message={error} onRetry={fetchCatalog} />
            </div>
          )}

          {/* Visual Category Pills */}
          {categories.length > 0 && (
            <div className="mb-6 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={() => setSelectedCategory('all')}
                className={`inline-flex items-center gap-2 rounded-xl border px-4 py-2 text-xs font-bold transition-all ${
                  selectedCategory === 'all'
                    ? 'border-brand-primary bg-brand-primary text-white shadow-xs'
                    : 'border-slate-200 bg-brand-surface text-brand-navy hover:bg-brand-light'
                }`}
              >
                <Layers className="h-3.5 w-3.5" />
                <span>All Programs ({courses.length})</span>
              </button>

              {categories.map((cat) => {
                const Icon = getCategoryIcon(cat.slug);
                const isSelected = selectedCategory === cat.id;
                return (
                  <button
                    key={cat.id}
                    type="button"
                    onClick={() => setSelectedCategory(cat.id)}
                    className={`inline-flex items-center gap-2 rounded-xl border px-4 py-2 text-xs font-bold transition-all ${
                      isSelected
                        ? 'border-brand-primary bg-brand-primary text-white shadow-xs'
                        : 'border-slate-200 bg-brand-surface text-brand-navy hover:bg-brand-light'
                    }`}
                  >
                    <Icon className="h-3.5 w-3.5" />
                    <span>{cat.name}</span>
                  </button>
                );
              })}
            </div>
          )}

          {/* Search & Filters Bar */}
          <div className="rounded-2xl border border-slate-200 bg-brand-surface p-5 shadow-card">
            <div className="flex flex-col gap-4 lg:flex-row lg:items-center">
              <div className="relative flex-1">
                <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-brand-muted" />
                <input
                  type="search"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="Search by course or tool (e.g., Jira, AWS, React, Java, Power BI)..."
                  aria-label="Search courses"
                  className="block w-full rounded-xl border border-slate-300 bg-white py-2.5 pl-10 pr-4 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                />
              </div>

              <div className="flex items-center gap-2 text-xs font-semibold text-brand-navy">
                <SlidersHorizontal className="h-4 w-4 text-brand-secondary" />
                <span>Refine:</span>
              </div>
            </div>

            {/* Quick Clickable Tool Chips */}
            <div className="mt-3.5 flex flex-wrap items-center gap-1.5">
              <span className="mr-1 text-[11px] font-semibold text-brand-muted">Quick Tool Filter:</span>
              {QUICK_TOOLS.map((tool) => {
                const isActive = searchQuery.toLowerCase() === tool.toLowerCase();
                return (
                  <TechBadge
                    key={tool}
                    name={tool}
                    active={isActive}
                    onClick={() => setSearchQuery(isActive ? '' : tool)}
                  />
                );
              })}
            </div>

            <div className="mt-4 grid gap-3 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-5">
              <select
                value={selectedLevel}
                onChange={(e) => setSelectedLevel(e.target.value)}
                aria-label="Filter by level"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">All Levels</option>
                <option value="Beginner">Beginner</option>
                <option value="Intermediate">Intermediate</option>
                <option value="Advanced">Advanced</option>
                <option value="All Levels">All Levels (General)</option>
              </select>

              <select
                value={selectedDuration}
                onChange={(e) => setSelectedDuration(e.target.value)}
                aria-label="Filter by duration"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">Any Duration</option>
                {durationOptions.map((dur) => (
                  <option key={dur} value={dur}>
                    {dur}
                  </option>
                ))}
              </select>

              <select
                value={selectedMode}
                onChange={(e) => setSelectedMode(e.target.value)}
                aria-label="Filter by training mode"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">All Training Modes</option>
                <option value="one_to_one">One-to-One Training</option>
                <option value="group_3_4">Group (3-4 Students)</option>
                <option value="group_5_8">Group (5-8 Students)</option>
              </select>

              <select
                value={priceRange}
                onChange={(e) => setPriceRange(e.target.value)}
                aria-label="Filter by price range"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">Any Price Range</option>
                <option value="under_5000">Under INR 5,000</option>
                <option value="5000_10000">INR 5,000 - INR 10,000</option>
                <option value="10000_20000">INR 10,001 - INR 20,000</option>
                <option value="above_20000">Above INR 20,000</option>
              </select>

              <select
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value)}
                aria-label="Sort courses"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="default">Sort: Featured Order</option>
                <option value="price_asc">Price: Low to High</option>
                <option value="price_desc">Price: High to Low</option>
              </select>
            </div>

            {hasActiveFilters && (
              <div className="mt-3 flex items-center justify-between border-t border-slate-200 pt-3 text-xs">
                <span className="text-brand-muted">
                  Showing <strong className="text-brand-navy">{filteredCourses.length}</strong> of{' '}
                  {courses.length} published courses
                </span>
                <button
                  type="button"
                  onClick={resetFilters}
                  className="inline-flex items-center gap-1 font-semibold text-brand-primary hover:text-brand-secondary"
                >
                  <RotateCcw className="h-3.5 w-3.5" />
                  Reset Filters
                </button>
              </div>
            )}
          </div>

          {/* Courses Grid */}
          <div className="mt-10">
            {loading ? (
              <LoadingCardsSkeleton count={6} />
            ) : filteredCourses.length > 0 ? (
              <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
                {filteredCourses.map((course) => (
                  <CourseCard key={course.id} course={course} />
                ))}
              </div>
            ) : courses.length > 0 ? (
              <EmptyState
                icon={Search}
                title="No courses match your selected filters"
                description="Try clearing one or more filters or searching with a broader keyword."
                action={
                  <Button variant="outline" size="sm" onClick={resetFilters}>
                    Clear All Filters
                  </Button>
                }
              />
            ) : (
              <EmptyState
                icon={BookOpen}
                title="No published courses available yet"
                description="Courses created and published in the HikeAxis Admin Dashboard will automatically appear here."
                action={
                  <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                    Request Course Information
                  </Button>
                }
              />
            )}
          </div>
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/pages/CourseDetailsPage.jsx" @'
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
  TRAINING_MODE_LABELS,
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

const MODE_ORDER = ['group_5_8', 'group_3_4', 'one_to_one'];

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

  const [selectedMode, setSelectedMode] = useState('group_5_8');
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
          .eq('is_published', true)
          .in('status', ['upcoming', 'ongoing'])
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
      setBatches(batchRes.data || []);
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

  return (
    <>
      <PageHeader
        eyebrow={course.category?.name || 'IT Training Program'}
        title={course.title}
        description={course.short_description}
        breadcrumbs={[
          { label: 'Courses', to: '/courses' },
          { label: course.title },
        ]}
      />

      <section className="bg-white py-12">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-10 lg:grid-cols-12">
            {/* Left Main Curriculum & Details Column */}
            <div className="space-y-10 lg:col-span-8">
              {/* Visual Banner */}
              <div className="overflow-hidden rounded-2xl border border-slate-200 shadow-card">
                {course.image_url ? (
                  <img src={course.image_url} alt={course.title} className="h-56 w-full object-cover" />
                ) : (
                  <CourseArtwork course={course} />
                )}
              </div>

              {/* Quick Facts Strip */}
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
                        ? pricingTiers.map((t) => TRAINING_MODE_SHORT_LABELS[t.trainingMode]).join(', ')
                        : 'One-to-One & Group'}
                    </span>
                  </div>
                </div>
              </div>

              {/* Detailed Overview */}
              {course.detailed_overview && (
                <div>
                  <h2 className="text-xl font-bold text-brand-navy">Course Overview</h2>
                  <div className="mt-3 whitespace-pre-line text-sm leading-relaxed text-brand-muted sm:text-base">
                    {course.detailed_overview}
                  </div>
                </div>
              )}

              {/* Learning Objectives */}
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

              {/* Skills & Tools with Brand/Tech Icons */}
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

              {/* Course Modules & Lessons */}
              <div>
                <h2 className="text-xl font-bold text-brand-navy">Course Modules &amp; Syllabus</h2>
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

              {/* Assignments, Practical Projects, Assessment & Prerequisites */}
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

              {/* Trainer Information */}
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

              {/* Upcoming Batches */}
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
                          const seatsLeft = Math.max(0, b.capacity - b.enrolled_count);
                          return (
                            <tr
                              key={b.id}
                              className={preselectedBatchId === b.id ? 'bg-brand-light/60' : ''}
                            >
                              <td className="px-4 py-3 font-semibold text-brand-navy">
                                {b.batch_name}
                              </td>
                              <td className="px-4 py-3 text-brand-muted">
                                {TRAINING_MODE_SHORT_LABELS[b.training_mode] || b.training_mode}
                              </td>
                              <td className="px-4 py-3 text-brand-navy">{b.start_date}</td>
                              <td className="px-4 py-3 text-brand-muted">{b.schedule_text}</td>
                              <td className="px-4 py-3 font-medium text-brand-primary">
                                {seatsLeft > 0 ? `${seatsLeft} available` : 'Full'}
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

              {/* Course FAQs */}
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

            {/* Right Sticky Pricing & Action Card */}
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
                  <Button
                    variant="primary"
                    size="lg"
                    to={`/enroll?course=${course.slug}&mode=${selectedMode}`}
                    className="w-full"
                  >
                    Enroll Now
                    <ArrowRight className="h-4 w-4" />
                  </Button>

                  <Button
                    variant="outline"
                    size="md"
                    onClick={onOpenDemoModal}
                    className="w-full"
                  >
                    <CalendarCheck className="h-4 w-4" />
                    Book Free Demo
                  </Button>

                  {publicPdf && (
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

                      {publicPdf.allow_download && publicPdf.file_url ? (
                        <a
                          href={publicPdf.file_url}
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

          {/* Related Courses */}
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
        documentItem={publicPdf}
      />
    </>
  );
}
'@

Write-CodeFile "src/components/common/PageHeader.jsx" @'
import { Link } from 'react-router-dom';
import { ChevronRight } from 'lucide-react';
import Badge from './Badge';

export default function PageHeader({ eyebrow, title, description, breadcrumbs = [], actions = null }) {
  return (
    <section className="relative overflow-hidden border-b border-slate-200 bg-gradient-to-br from-brand-light/90 via-white to-blue-50/70 py-12 sm:py-16">
      <div
        className="pointer-events-none absolute inset-0 opacity-35"
        style={{
          backgroundImage: 'radial-gradient(#93C5FD 1px, transparent 1px)',
          backgroundSize: '20px 20px',
        }}
      />
      <div className="relative mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        {breadcrumbs.length > 0 && (
          <nav aria-label="Breadcrumb" className="mb-4 flex flex-wrap items-center gap-1.5 text-xs font-medium text-brand-muted">
            <Link to="/" className="hover:text-brand-primary">
              Home
            </Link>
            {breadcrumbs.map((crumb, idx) => (
              <span key={idx} className="inline-flex items-center gap-1.5">
                <ChevronRight className="h-3.5 w-3.5 text-slate-400" />
                {crumb.to ? (
                  <Link to={crumb.to} className="hover:text-brand-primary">
                    {crumb.label}
                  </Link>
                ) : (
                  <span className="text-brand-navy font-semibold">{crumb.label}</span>
                )}
              </span>
            ))}
          </nav>
        )}

        <div className="flex flex-col justify-between gap-6 lg:flex-row lg:items-end">
          <div className="max-w-3xl">
            {eyebrow && (
              <div className="mb-3">
                <Badge variant="blue">{eyebrow}</Badge>
              </div>
            )}
            <h1 className="text-3xl font-extrabold tracking-tight text-brand-navy sm:text-4xl">
              {title}
            </h1>
            {description && (
              <p className="mt-3 text-base leading-relaxed text-brand-muted sm:text-lg">
                {description}
              </p>
            )}
          </div>
          {actions && <div className="flex flex-wrap gap-3 shrink-0">{actions}</div>}
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/layout/Header.jsx" @'
import { useState } from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import { BookOpen, CalendarCheck, LayoutDashboard, LogOut, Menu, X } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import Logo from '../common/Logo';
import Button from '../common/Button';

const NAV_ITEMS = [
  { label: 'Home', to: '/' },
  { label: 'About Us', to: '/about' },
  { label: 'Courses', to: '/courses' },
  { label: 'Batches', to: '/batches' },
  { label: 'Pricing', to: '/pricing' },
  { label: 'Contact Us', to: '/contact' },
];

export default function Header({ onOpenDemoModal }) {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const { user, profile, roles, getPrimaryDashboardPath, signOut } = useAuth();
  const navigate = useNavigate();

  const linkClass = ({ isActive }) =>
    `rounded-lg px-3 py-1.5 text-sm font-medium transition-all ${
      isActive
        ? 'bg-brand-light/80 text-brand-primary font-semibold'
        : 'text-brand-muted hover:bg-brand-surface hover:text-brand-primary'
    }`;

  const handleLogout = async () => {
    setMobileMenuOpen(false);
    await signOut();
    navigate('/');
  };

  const dashboardPath = getPrimaryDashboardPath();
  const roleLabel = roles.includes('admin')
    ? 'Admin Portal'
    : roles.includes('trainer')
    ? 'Trainer Portal'
    : 'Student Dashboard';

  return (
    <>
      <header className="sticky top-0 z-40 border-b border-slate-200/80 bg-white/95 backdrop-blur-md">
        <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
          <Logo variant="light" />

          <nav className="hidden items-center gap-1.5 lg:flex" aria-label="Primary Navigation">
            {NAV_ITEMS.map((item) => (
              <NavLink key={item.to} to={item.to} end={item.to === '/'} className={linkClass}>
                {item.label}
              </NavLink>
            ))}
          </nav>

          <div className="hidden items-center gap-2.5 lg:flex">
            {user ? (
              <>
                <Button variant="primary" size="sm" to={dashboardPath}>
                  <LayoutDashboard className="h-4 w-4" />
                  {roleLabel}
                </Button>
                <Button variant="outline" size="sm" onClick={handleLogout} title={profile?.email || user.email}>
                  <LogOut className="h-4 w-4" />
                  Logout
                </Button>
              </>
            ) : (
              <>
                <Button variant="ghost" size="sm" to="/login">
                  Login
                </Button>
                <Button variant="outline" size="sm" to="/register">
                  Register
                </Button>
                {onOpenDemoModal && (
                  <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                    Book Free Demo
                  </Button>
                )}
              </>
            )}
          </div>

          <button
            type="button"
            onClick={() => setMobileMenuOpen((prev) => !prev)}
            className="inline-flex items-center justify-center rounded-lg p-2 text-brand-navy hover:bg-brand-surface focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-secondary lg:hidden"
            aria-expanded={mobileMenuOpen}
            aria-label="Toggle navigation menu"
          >
            {mobileMenuOpen ? <X className="h-6 w-6" /> : <Menu className="h-6 w-6" />}
          </button>
        </div>

        {mobileMenuOpen && (
          <div className="border-t border-slate-200 bg-white px-4 pb-6 pt-4 shadow-lg lg:hidden">
            <nav className="flex flex-col space-y-1.5" aria-label="Mobile Navigation">
              {NAV_ITEMS.map((item) => (
                <NavLink
                  key={item.to}
                  to={item.to}
                  end={item.to === '/'}
                  onClick={() => setMobileMenuOpen(false)}
                  className={({ isActive }) =>
                    `rounded-lg px-3 py-2.5 text-sm font-medium ${
                      isActive
                        ? 'bg-brand-light text-brand-primary font-semibold'
                        : 'text-brand-navy hover:bg-brand-surface'
                    }`
                  }
                >
                  {item.label}
                </NavLink>
              ))}
            </nav>

            <div className="mt-4 flex flex-col gap-2.5 border-t border-slate-100 pt-4">
              {user ? (
                <>
                  <div className="px-2 text-xs text-brand-muted">
                    Signed in as <strong className="text-brand-navy">{profile?.full_name || user.email}</strong>
                  </div>
                  <Button
                    variant="primary"
                    to={dashboardPath}
                    onClick={() => setMobileMenuOpen(false)}
                    className="w-full"
                  >
                    <LayoutDashboard className="h-4 w-4" />
                    {roleLabel}
                  </Button>
                  <Button variant="outline" onClick={handleLogout} className="w-full">
                    <LogOut className="h-4 w-4" />
                    Logout
                  </Button>
                </>
              ) : (
                <>
                  <Button
                    variant="outline"
                    to="/login"
                    onClick={() => setMobileMenuOpen(false)}
                    className="w-full"
                  >
                    Login
                  </Button>
                  <Button
                    variant="secondary"
                    to="/register"
                    onClick={() => setMobileMenuOpen(false)}
                    className="w-full"
                  >
                    Register as Student
                  </Button>
                  {onOpenDemoModal && (
                    <Button
                      variant="primary"
                      onClick={() => {
                        setMobileMenuOpen(false);
                        onOpenDemoModal();
                      }}
                      className="w-full"
                    >
                      Book a Free Demo
                    </Button>
                  )}
                </>
              )}
            </div>
          </div>
        )}
      </header>

      {/* Sticky Mobile Quick-Action Bar */}
      <div className="fixed inset-x-0 bottom-0 z-30 grid grid-cols-2 gap-2 border-t border-slate-200 bg-white/95 p-2.5 shadow-lg backdrop-blur lg:hidden">
        <Button variant="outline" size="sm" to="/courses" className="w-full">
          <BookOpen className="h-4 w-4" />
          Courses
        </Button>
        {onOpenDemoModal && (
          <Button variant="primary" size="sm" onClick={onOpenDemoModal} className="w-full">
            <CalendarCheck className="h-4 w-4" />
            Free Demo
          </Button>
        )}
      </div>
    </>
  );
}
'@

Write-Host ""
Write-Host "HikeAxis Visual & Tech-Icon Upgrade applied successfully!" -ForegroundColor Cyan
