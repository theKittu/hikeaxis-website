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

# 1. SEO & OpenGraph Meta Tags in index.html
Write-CodeFile "index.html" @'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>HikeAxis | Practical Online IT Training &amp; LMS — Learn. Build. Grow.</title>
    <meta
      name="description"
      content="Instructor-led One-to-One and small Group online IT training in Project Management, Jira, Confluence, AWS & DevOps, Java + DSA, React, Python, Data Analytics, and Generative AI."
    />
    <meta property="og:type" content="website" />
    <meta property="og:title" content="HikeAxis | Online IT Training &amp; Mentorship" />
    <meta
      property="og:description"
      content="Master practical IT skills in One-to-One or small Group batches (3-4 & 5-8 learners) with live projects, quizzes, and verifiable certificates."
    />
    <meta name="theme-color" content="#1D4ED8" />
  </head>
  <body class="bg-white text-brand-navy antialiased">
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
'@

# 2. Floating WhatsApp Admissions Button
Write-CodeFile "src/components/common/WhatsAppFloatButton.jsx" @'
import { useEffect, useState } from 'react';
import { useLocation } from 'react-router-dom';
import { MessageCircle } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../../lib/supabase';

export default function WhatsAppFloatButton() {
  const location = useLocation();
  const [whatsappNumber, setWhatsappNumber] = useState('');

  useEffect(() => {
    let active = true;
    async function loadWhatsapp() {
      if (!isSupabaseConfigured || !supabase) return;
      const { data } = await supabase
        .from('website_settings')
        .select('whatsapp_number')
        .limit(1)
        .maybeSingle();
      if (active && data?.whatsapp_number) {
        setWhatsappNumber(data.whatsapp_number.replace(/[^0-9]/g, ''));
      }
    }
    loadWhatsapp();
    return () => {
      active = false;
    };
  }, []);

  if (!whatsappNumber) return null;

  // Hide inside private portals to keep dashboards clean
  if (
    location.pathname.startsWith('/admin') ||
    location.pathname.startsWith('/trainer') ||
    location.pathname.startsWith('/student')
  ) {
    return null;
  }

  let prefill = 'Hi HikeAxis, I would like to know more about your online IT training courses and batch timings.';
  if (location.pathname.startsWith('/courses/')) {
    const slug = location.pathname.replace('/courses/', '').replace(/-/g, ' ');
    prefill = `Hi HikeAxis, I am interested in the "${slug}" course. Please share upcoming batch timings and fee details.`;
  } else if (location.pathname.startsWith('/enroll')) {
    prefill = 'Hi HikeAxis, I have a question regarding course enrollment and batch schedules.';
  }

  const href = `https://wa.me/${whatsappNumber}?text=${encodeURIComponent(prefill)}`;

  return (
    <a
      href={href}
      target="_blank"
      rel="noopener noreferrer"
      aria-label="Chat with HikeAxis Admissions on WhatsApp"
      className="fixed bottom-16 left-4 z-40 inline-flex items-center gap-2 rounded-full bg-emerald-600 px-4 py-3 text-xs font-bold text-white shadow-lg transition-transform hover:-translate-y-0.5 hover:bg-emerald-700 lg:bottom-6 lg:left-6"
    >
      <MessageCircle className="h-4 w-4 fill-white/20" />
      <span>WhatsApp Admissions</span>
    </a>
  );
}
'@

# 3. Instructor Spotlight & Credentials Section
Write-CodeFile "src/components/home/InstructorSpotlightSection.jsx" @'
import { ArrowRight, Award, Briefcase, CalendarCheck, CheckCircle2, Layers } from 'lucide-react';
import Button from '../common/Button';
import { TechBadge } from '../common/TechIcon';

const MENTOR_STACK = [
  'Jira',
  'Confluence',
  'Trello',
  'Asana',
  'MS Project',
  'AWS',
  'Agile & Scrum',
  'SDLC Governance',
];

export default function InstructorSpotlightSection({ onOpenDemoModal }) {
  return (
    <section className="border-t border-slate-200 bg-brand-surface/70 py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-card">
          <div className="grid lg:grid-cols-12">
            {/* Left Practitioner Profile Card */}
            <div className="flex flex-col justify-between bg-gradient-to-br from-[#0F294A] via-[#1E3A8A] to-[#1D4ED8] p-7 text-white sm:p-9 lg:col-span-5">
              <div>
                <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-bold text-blue-100">
                  <Award className="h-3.5 w-3.5 text-amber-300" />
                  Practitioner-Led Mentorship
                </span>

                <div className="mt-6 flex items-center gap-4">
                  <div className="flex h-16 w-16 shrink-0 items-center justify-center rounded-2xl border border-white/25 bg-white/15 text-xl font-extrabold text-white shadow-inner">
                    KR
                  </div>
                  <div>
                    <h2 className="text-xl font-extrabold">Kavita Raikwar</h2>
                    <p className="text-xs font-medium text-blue-100">
                      Founder &amp; Lead IT Project Management Instructor
                    </p>
                  </div>
                </div>

                <p className="mt-5 text-sm leading-relaxed text-blue-100">
                  IT Project Manager with 5+ years of hands-on IT industry experience leading
                  end-to-end Agile and Waterfall software delivery, sprint planning, stakeholder
                  governance, risk registers, and enterprise tool rollouts.
                </p>
              </div>

              <div className="mt-6 space-y-2.5 border-t border-white/15 pt-5 text-xs text-blue-50">
                <div className="flex items-center gap-2">
                  <Briefcase className="h-4 w-4 shrink-0 text-amber-300" />
                  <span>5+ Years IT Industry &amp; End-to-End SDLC Delivery Experience</span>
                </div>
                <div className="flex items-center gap-2">
                  <Layers className="h-4 w-4 shrink-0 text-emerald-300" />
                  <span>Corporate &amp; Batch Trainer for Jira, Confluence &amp; Agile Workflows</span>
                </div>
              </div>
            </div>

            {/* Right Mentorship Standards & Stack */}
            <div className="flex flex-col justify-between p-7 sm:p-9 lg:col-span-7">
              <div>
                <span className="text-xs font-bold uppercase tracking-wider text-brand-secondary">
                  Why Learn With HikeAxis Mentors
                </span>
                <h3 className="mt-1.5 text-2xl font-extrabold text-brand-navy">
                  Real Workplace Workflows — Not Just Slide Decks
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                  Every HikeAxis track is led by practitioners who actively use the tools they teach.
                  Whether you join a One-to-One mentorship track or a small cohort, you build real
                  project artifacts reviewed line-by-line by your instructor.
                </p>

                <div className="mt-5 grid gap-3 sm:grid-cols-2">
                  <div className="flex items-start gap-2.5 rounded-xl border border-slate-200 bg-brand-surface/60 p-3.5 text-xs">
                    <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-brand-primary" />
                    <div>
                      <strong className="block text-brand-navy">Live Tool Configuration</strong>
                      <span className="text-brand-muted">
                        Configure real Scrum boards, workflows, cloud services, and code repos live.
                      </span>
                    </div>
                  </div>
                  <div className="flex items-start gap-2.5 rounded-xl border border-slate-200 bg-brand-surface/60 p-3.5 text-xs">
                    <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-brand-primary" />
                    <div>
                      <strong className="block text-brand-navy">Direct Deliverable Reviews</strong>
                      <span className="text-brand-muted">
                        Personalized feedback on every assignment, sprint plan, and capstone project.
                      </span>
                    </div>
                  </div>
                </div>

                <div className="mt-5">
                  <span className="block text-xs font-bold text-brand-navy">
                    Core Delivery &amp; Cloud Ecosystem:
                  </span>
                  <div className="mt-2 flex flex-wrap gap-1.5">
                    {MENTOR_STACK.map((tool) => (
                      <TechBadge key={tool} name={tool} />
                    ))}
                  </div>
                </div>
              </div>

              <div className="mt-6 flex flex-wrap gap-3 border-t border-slate-100 pt-5">
                {onOpenDemoModal && (
                  <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                    <CalendarCheck className="h-4 w-4" />
                    Book a Free 1-on-1 Demo Call
                  </Button>
                )}
                <Button variant="outline" size="sm" to="/about">
                  Our Training Philosophy
                  <ArrowRight className="h-4 w-4" />
                </Button>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
'@

# 4. Interactive 3-Tier Comparison Matrix
Write-CodeFile "src/components/home/TierComparisonMatrix.jsx" @'
import { ArrowRight, Check, Minus } from 'lucide-react';
import { formatINR } from '../../lib/pricing';
import SectionHeading from '../common/SectionHeading';
import Button from '../common/Button';

const ROWS = [
  {
    feature: 'Batch Size',
    g58: '5 to 8 Learners',
    g34: '3 to 4 Learners',
    one: '1 Learner (Dedicated)',
  },
  {
    feature: 'Class Schedule',
    g58: 'Fixed Weekly Cohort',
    g34: 'Fixed Small Cohort',
    one: 'Flexible (Your Timings)',
  },
  {
    feature: '1-on-1 Doubt Resolution',
    g58: 'Group Q&A + LMS Feedback',
    g34: 'Extended Live Q&A',
    one: '100% Dedicated Attention',
  },
  {
    feature: 'Custom Pace & Project Focus',
    g58: false,
    g34: 'Semi-Custom Pacing',
    one: true,
  },
  {
    feature: 'Assignments, Quizzes & PDFs',
    g58: true,
    g34: true,
    one: true,
  },
  {
    feature: 'Completion Certificate',
    g58: true,
    g34: true,
    one: true,
  },
  {
    feature: 'Starting Program Fee',
    g58: `${formatINR(1999)} - ${formatINR(8999)}`,
    g34: `${formatINR(2999)} - ${formatINR(11999)}`,
    one: `${formatINR(4999)} - ${formatINR(19999)}`,
    highlight: true,
  },
];

function renderCell(val, highlight = false) {
  if (val === true) {
    return <Check className="mx-auto h-4 w-4 text-emerald-600" />;
  }
  if (val === false) {
    return <Minus className="mx-auto h-4 w-4 text-slate-300" />;
  }
  return (
    <span className={highlight ? 'font-extrabold text-brand-primary' : 'font-medium text-brand-navy'}>
      {val}
    </span>
  );
}

export default function TierComparisonMatrix() {
  return (
    <section className="border-t border-slate-200 bg-white py-16">
      <div className="mx-auto max-w-6xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Transparent Comparison"
          title="Compare Our 3 Training Tiers Side by Side"
          description="Every HikeAxis course is offered in three clear formats so you can balance budget, cohort interaction, and schedule flexibility."
          align="center"
        />

        <div className="overflow-x-auto rounded-2xl border border-slate-200 shadow-card">
          <table className="min-w-full divide-y divide-slate-200 text-center text-xs sm:text-sm">
            <thead>
              <tr className="bg-brand-primary text-white">
                <th className="px-5 py-4 text-left font-bold">Format Feature</th>
                <th className="px-5 py-4 font-bold">Group (5-8 Students)</th>
                <th className="bg-brand-secondary px-5 py-4 font-bold">Group (3-4 Students)</th>
                <th className="px-5 py-4 font-bold">One-to-One Training</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {ROWS.map((row) => (
                <tr key={row.feature} className={row.highlight ? 'bg-brand-surface' : 'hover:bg-slate-50'}>
                  <td className="px-5 py-3.5 text-left font-bold text-brand-navy">{row.feature}</td>
                  <td className="px-5 py-3.5">{renderCell(row.g58, row.highlight)}</td>
                  <td className="bg-brand-light/30 px-5 py-3.5">
                    {renderCell(row.g34, row.highlight)}
                  </td>
                  <td className="px-5 py-3.5">{renderCell(row.one, row.highlight)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <div className="mt-6 text-center">
          <Button variant="primary" size="sm" to="/pricing">
            View Full Course-by-Course Fee Table
            <ArrowRight className="h-4 w-4" />
          </Button>
        </div>
      </div>
    </section>
  );
}
'@

# 5. Visual "What You Will Build" Deliverables Gallery for CourseDetailsPage
Write-CodeFile "src/components/courses/CourseDeliverablesGallery.jsx" @'
import { FolderKanban } from 'lucide-react';

function getDeliverablesForCourse(course) {
  const hay = `${course?.slug || ''} ${course?.title || ''} ${course?.category?.name || ''}`.toLowerCase();

  if (hay.includes('jira') || hay.includes('project management') || hay.includes('agile')) {
    return [
      {
        title: 'Configured Jira Scrum Board & Sprints',
        caption: 'Custom workflows, epics, story points, velocity charts & sprint backlog.',
        accent: 'from-blue-600 to-indigo-700',
        tag: 'Jira & Agile',
      },
      {
        title: 'Risk Register & RACI Governance Matrix',
        caption: 'Stakeholder communication plan, RAID log & milestone schedule.',
        accent: 'from-slate-800 to-blue-900',
        tag: 'PM Governance',
      },
      {
        title: 'Confluence Project Documentation Space',
        caption: 'Structured BRD, sprint retrospectives, release notes & decision logs.',
        accent: 'from-sky-600 to-blue-700',
        tag: 'Confluence',
      },
    ];
  }

  if (hay.includes('aws') || hay.includes('devops') || hay.includes('git')) {
    return [
      {
        title: 'Multi-Tier AWS VPC & Cloud Architecture',
        caption: 'EC2, IAM security policies, S3 storage & auto-scaling setup.',
        accent: 'from-slate-900 to-blue-800',
        tag: 'AWS Cloud',
      },
      {
        title: 'Dockerized Application & CI/CD Pipeline',
        caption: 'Automated build, test & deployment workflow with Git branching.',
        accent: 'from-sky-700 to-indigo-800',
        tag: 'DevOps & CI/CD',
      },
      {
        title: 'Git Pull-Request & Release Workflow',
        caption: 'Repository branching strategy, code review checks & rollback tags.',
        accent: 'from-blue-700 to-slate-800',
        tag: 'Git & GitHub',
      },
    ];
  }

  if (hay.includes('data') || hay.includes('sql') || hay.includes('excel') || hay.includes('power bi')) {
    return [
      {
        title: 'Interactive Power BI Executive Dashboard',
        caption: 'Dynamic KPI cards, drill-down slicers & automated data refresh.',
        accent: 'from-emerald-700 to-teal-800',
        tag: 'Power BI',
      },
      {
        title: 'Relational SQL Reporting & Joins Suite',
        caption: 'Normalized schema queries, window functions & business aggregations.',
        accent: 'from-blue-700 to-indigo-800',
        tag: 'SQL Analytics',
      },
      {
        title: 'Automated Excel Pivot & Forecasting Model',
        caption: 'Data cleaning rules, lookup formulas & management summary sheets.',
        accent: 'from-teal-700 to-emerald-800',
        tag: 'Advanced Excel',
      },
    ];
  }

  if (hay.includes('ai') || hay.includes('generative') || hay.includes('automation')) {
    return [
      {
        title: 'Document Q&A RAG Knowledge Assistant',
        caption: 'Retrieval-Augmented Generation pipeline grounded on custom PDFs.',
        accent: 'from-indigo-700 to-violet-800',
        tag: 'RAG & LLMs',
      },
      {
        title: 'Structured Prompt Engineering Playbook',
        caption: 'Reusable role, chain-of-thought & validation prompt templates.',
        accent: 'from-blue-700 to-indigo-800',
        tag: 'Prompt Design',
      },
      {
        title: 'No-Code / API Workflow Automation',
        caption: 'Automated email triage, report drafting & task routing pipelines.',
        accent: 'from-violet-700 to-purple-800',
        tag: 'Automation',
      },
    ];
  }

  return [
    {
      title: 'Full-Stack / Modular Application Project',
      caption: 'Clean component architecture, API integration & error handling.',
      accent: 'from-blue-700 to-indigo-800',
      tag: 'Core Build',
    },
    {
      title: 'Algorithmic & Data Structure Solutions',
      caption: 'Optimized time/space complexity solutions across key patterns.',
      accent: 'from-slate-800 to-blue-900',
      tag: 'Problem Solving',
    },
    {
      title: 'Git-Versioned Portfolio Repository',
      caption: 'Documented codebase ready for technical interviews and reviews.',
      accent: 'from-sky-700 to-blue-800',
      tag: 'Portfolio',
    },
  ];
}

export default function CourseDeliverablesGallery({ course }) {
  const items = getDeliverablesForCourse(course);

  return (
    <div className="rounded-2xl border border-slate-200 bg-brand-surface/60 p-6">
      <div className="flex items-center gap-2">
        <FolderKanban className="h-5 w-5 text-brand-primary" />
        <h2 className="text-lg font-bold text-brand-navy">What You Will Build &amp; Practice</h2>
      </div>
      <p className="mt-1 text-xs text-brand-muted">
        Hands-on artifacts and practical deliverables covered during live sessions and assignments:
      </p>

      <div className="mt-4 grid gap-4 sm:grid-cols-3">
        {items.map((item) => (
          <div
            key={item.title}
            className="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-xs"
          >
            <div className={`bg-gradient-to-r ${item.accent} px-4 py-3 text-white`}>
              <span className="rounded bg-white/20 px-2 py-0.5 text-[10px] font-bold uppercase tracking-wider">
                {item.tag}
              </span>
              <h3 className="mt-2 text-sm font-bold leading-snug">{item.title}</h3>
            </div>
            <p className="p-3.5 text-xs leading-relaxed text-brand-muted">{item.caption}</p>
          </div>
        ))}
      </div>
    </div>
  );
}
'@

# 6. Include TierComparisonMatrix & InstructorSpotlight in TrainingModesSection
Write-CodeFile "src/components/home/TrainingModesSection.jsx" @'
import { useNavigate } from 'react-router-dom';
import { ArrowRight, Check, Sparkles, User, Users } from 'lucide-react';
import Button from '../common/Button';
import SectionHeading from '../common/SectionHeading';
import { TechBadge } from '../common/TechIcon';
import CourseFinderSection from './CourseFinderSection';
import TierComparisonMatrix from './TierComparisonMatrix';
import InstructorSpotlightSection from './InstructorSpotlightSection';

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

      {/* 3-Tier Side-by-Side Comparison Matrix */}
      <TierComparisonMatrix />

      {/* 30-Second Course Finder & Certificate Preview */}
      <CourseFinderSection onOpenDemoModal={onOpenDemoModal} />

      {/* Lead Mentor & Practitioner Spotlight */}
      <InstructorSpotlightSection onOpenDemoModal={onOpenDemoModal} />
    </>
  );
}
'@

# 7. Include InstructorSpotlightSection on AboutPage
Write-CodeFile "src/pages/AboutPage.jsx" @'
import { ArrowRight, BookOpenCheck, CalendarCheck, Eye, FolderKanban, Layers, Target, Users } from 'lucide-react';
import PageHeader from '../components/common/PageHeader';
import SectionHeading from '../components/common/SectionHeading';
import Button from '../components/common/Button';
import InstructorSpotlightSection from '../components/home/InstructorSpotlightSection';

const PHILOSOPHY_PILLARS = [
  {
    icon: BookOpenCheck,
    title: 'Concept-First Instruction',
    description:
      'Every topic begins with clear architectural and business context so learners understand why a tool or process is used before practicing commands or configurations.',
  },
  {
    icon: FolderKanban,
    title: 'Practice Over Passive Watching',
    description:
      'Sessions combine live instructor walkthroughs with structured assignments, quizzes, and practical project tasks managed inside the HikeAxis LMS.',
  },
  {
    icon: Users,
    title: 'Focused Batch Sizes',
    description:
      'Training is delivered exclusively through One-to-One sessions or small cohorts (3-4 and 5-8 learners) so trainers can review individual progress and answer every question.',
  },
  {
    icon: Layers,
    title: 'Transparent & Structured Delivery',
    description:
      'Clear module roadmaps, downloadable study PDFs, tracked attendance, and verifiable completion records give students and working professionals full visibility.',
  },
];

const LEARNING_STEPS = [
  {
    step: '01',
    title: 'Structured Curriculum Modules',
    description:
      'Courses are organized into logical modules and lessons with clear prerequisites, tool lists, and reference materials.',
  },
  {
    step: '02',
    title: 'Interactive Live Classes',
    description:
      'Trainers lead live online sessions with real-time demonstrations, Q&A discussions, and practical exercises.',
  },
  {
    step: '03',
    title: 'LMS Assignments & Assessments',
    description:
      'Learners submit assignments and complete module quizzes directly in the Student Dashboard with written trainer feedback.',
  },
  {
    step: '04',
    title: 'Project Review & Certification',
    description:
      'Capstone deliverables are evaluated against practical standards before issuing official HikeAxis completion certificates.',
  },
];

export default function AboutPage({ onOpenDemoModal }) {
  return (
    <>
      <PageHeader
        eyebrow="About HikeAxis"
        title="Practical Online IT Training Built for Real-World Execution"
        description="HikeAxis is an online IT training institute and Learning Management System dedicated to helping students, freshers, and working professionals build practical technical and project delivery skills."
        breadcrumbs={[{ label: 'About Us' }]}
        actions={
          <>
            <Button variant="primary" to="/courses">
              Explore Courses
              <ArrowRight className="h-4 w-4" />
            </Button>
            <Button variant="outline" onClick={onOpenDemoModal}>
              <CalendarCheck className="h-4 w-4" />
              Book a Free Demo
            </Button>
          </>
        }
      />

      {/* About HikeAxis Overview */}
      <section className="bg-white py-16">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-10 lg:grid-cols-12 lg:items-center">
            <div className="lg:col-span-7">
              <h2 className="text-2xl font-bold text-brand-navy sm:text-3xl">Who We Are</h2>
              <p className="mt-4 text-base leading-relaxed text-brand-muted">
                HikeAxis was created to bridge the gap between theoretical study and day-to-day IT
                workplace expectations. Instead of overcrowded webinars or unguided pre-recorded
                video libraries, HikeAxis focuses on live instructor-led training in One-to-One and
                small Group formats.
              </p>
              <p className="mt-4 text-base leading-relaxed text-brand-muted">
                Through our integrated Learning Management System, every learner gets centralized
                access to course modules, study PDFs, assignments, quizzes, attendance tracking, and
                direct trainer feedback from enrollment through course completion.
              </p>
            </div>

            <div className="grid gap-5 sm:grid-cols-2 lg:col-span-5 lg:grid-cols-1">
              <div className="rounded-2xl border border-slate-200 bg-brand-surface p-6 shadow-card">
                <div className="flex items-center gap-3">
                  <span className="flex h-10 w-10 items-center justify-center rounded-lg bg-brand-primary text-white">
                    <Target className="h-5 w-5" />
                  </span>
                  <h3 className="text-lg font-bold text-brand-navy">Our Mission</h3>
                </div>
                <p className="mt-3 text-sm leading-relaxed text-brand-muted">
                  To deliver accessible, transparent, and hands-on online IT education that equips
                  learners with practical skills, disciplined workflows, and measurable confidence.
                </p>
              </div>

              <div className="rounded-2xl border border-slate-200 bg-brand-surface p-6 shadow-card">
                <div className="flex items-center gap-3">
                  <span className="flex h-10 w-10 items-center justify-center rounded-lg bg-brand-secondary text-white">
                    <Eye className="h-5 w-5" />
                  </span>
                  <h3 className="text-lg font-bold text-brand-navy">Our Vision</h3>
                </div>
                <p className="mt-3 text-sm leading-relaxed text-brand-muted">
                  To be a trusted online IT learning platform recognized for practical curriculum
                  depth, attentive mentorship, and honest outcomes — guided by our core motto: Learn.
                  Build. Grow.
                </p>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Instructor Spotlight */}
      <InstructorSpotlightSection onOpenDemoModal={onOpenDemoModal} />

      {/* Training Philosophy */}
      <section className="border-y border-slate-200 bg-white py-16">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <SectionHeading
            eyebrow="How We Teach"
            title="Our Training Philosophy"
            description="Four core principles guide every course, batch, and mentoring session at HikeAxis."
            align="center"
          />

          <div className="grid gap-6 sm:grid-cols-2">
            {PHILOSOPHY_PILLARS.map((pillar) => {
              const Icon = pillar.icon;
              return (
                <div key={pillar.title} className="rounded-xl border border-slate-200 bg-brand-surface/50 p-6 shadow-card">
                  <div className="flex h-11 w-11 items-center justify-center rounded-lg bg-brand-light text-brand-primary">
                    <Icon className="h-5 w-5" />
                  </div>
                  <h3 className="mt-4 text-lg font-bold text-brand-navy">{pillar.title}</h3>
                  <p className="mt-2 text-sm leading-relaxed text-brand-muted">{pillar.description}</p>
                </div>
              );
            })}
          </div>
        </div>
      </section>

      {/* Learning Approach */}
      <section className="bg-white py-16">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <SectionHeading
            eyebrow="Step-by-Step Progression"
            title="Our Learning Approach"
            description="A structured workflow designed to keep learners engaged and accountable from day one."
            align="center"
          />

          <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
            {LEARNING_STEPS.map((item) => (
              <div key={item.step} className="rounded-xl border border-slate-200 bg-brand-surface/70 p-6">
                <span className="inline-flex h-9 w-9 items-center justify-center rounded-lg bg-brand-primary text-sm font-bold text-white">
                  {item.step}
                </span>
                <h3 className="mt-4 text-base font-bold text-brand-navy">{item.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-brand-muted">{item.description}</p>
              </div>
            ))}
          </div>
        </div>
      </section>
    </>
  );
}
'@

# 8. Add CourseDeliverablesGallery to CourseDetailsPage
$detailsPath = Join-Path (Get-Location) "src\pages\CourseDetailsPage.jsx"
if (Test-Path $detailsPath) {
    $detailsText = [System.IO.File]::ReadAllText($detailsPath, $utf8NoBom)
    if (-not $detailsText.Contains("CourseDeliverablesGallery")) {
        $detailsText = $detailsText.Replace(
            "import CourseArtwork from '../components/courses/CourseArtwork';",
            "import CourseArtwork from '../components/courses/CourseArtwork';`nimport CourseDeliverablesGallery from '../components/courses/CourseDeliverablesGallery';"
        )
        $detailsText = $detailsText.Replace(
            "{/* Course Modules & Lessons */}",
            "{/* What You Will Build Gallery */}`n              <CourseDeliverablesGallery course={course} />`n`n              {/* Course Modules & Lessons */}"
        )
        [System.IO.File]::WriteAllText($detailsPath, $detailsText, $utf8NoBom)
        Write-Host "Updated: src/pages/CourseDetailsPage.jsx" -ForegroundColor Green
    }
}

# 9. Mount WhatsAppFloatButton inside Header
$headerPath = Join-Path (Get-Location) "src\components\layout\Header.jsx"
if (Test-Path $headerPath) {
    $headerText = [System.IO.File]::ReadAllText($headerPath, $utf8NoBom)
    if (-not $headerText.Contains("WhatsAppFloatButton")) {
        $headerText = $headerText.Replace(
            "import Button from '../common/Button';",
            "import Button from '../common/Button';`nimport WhatsAppFloatButton from '../common/WhatsAppFloatButton';"
        )
        $headerText = $headerText.Replace(
            "{/* Desktop Floating Admissions Quick-Guidance Widget */}",
            "<WhatsAppFloatButton />`n`n      {/* Desktop Floating Admissions Quick-Guidance Widget */}"
        )
        [System.IO.File]::WriteAllText($headerPath, $headerText, $utf8NoBom)
        Write-Host "Updated: src/components/layout/Header.jsx" -ForegroundColor Green
    }
}

# 10. Add WhatsApp & Contact Settings Editor to AdminCmsTab
Write-CodeFile "src/pages/admin/AdminCmsTab.jsx" @'
import { useEffect, useState } from 'react';
import { Briefcase, CheckCircle2, FileText, Loader2, MessageCircle, Plus, Save, Trash2 } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

const LEGAL_SLUGS = [
  { slug: 'privacy-policy', defaultTitle: 'Privacy Policy' },
  { slug: 'terms-and-conditions', defaultTitle: 'Terms and Conditions' },
  { slug: 'refund-policy', defaultTitle: 'Refund and Cancellation Policy' },
  { slug: 'payment-policy', defaultTitle: 'Payment Policy' },
  { slug: 'enrollment-policy', defaultTitle: 'Enrollment Policy' },
  { slug: 'code-of-conduct', defaultTitle: 'Student Code of Conduct' },
];

export default function AdminCmsTab() {
  const [settingsId, setSettingsId] = useState(null);
  const [whatsappNumber, setWhatsappNumber] = useState('');
  const [contactEmail, setContactEmail] = useState('');
  const [savingSettings, setSavingSettings] = useState(false);

  const [selectedSlug, setSelectedSlug] = useState('privacy-policy');
  const [policyTitle, setPolicyTitle] = useState('Privacy Policy');
  const [lastUpdatedLabel, setLastUpdatedLabel] = useState('December 2026');
  const [policyContent, setPolicyContent] = useState('');
  const [savingPolicy, setSavingPolicy] = useState(false);

  const [openings, setOpenings] = useState([]);
  const [jobForm, setJobForm] = useState({
    title: '',
    department: 'Training & Delivery',
    employment_type: 'Remote / Part-Time',
    location: 'Remote (India)',
    summary: '',
  });

  const [feedback, setFeedback] = useState('');

  const loadSettings = async () => {
    const { data } = await supabase.from('website_settings').select('*').limit(1).maybeSingle();
    if (data) {
      setSettingsId(data.id);
      setWhatsappNumber(data.whatsapp_number || '');
      setContactEmail(data.contact_email || '');
    }
  };

  const loadLegalPage = async (slug) => {
    const meta = LEGAL_SLUGS.find((s) => s.slug === slug);
    const { data } = await supabase
      .from('legal_pages')
      .select('*')
      .eq('slug', slug)
      .maybeSingle();

    if (data) {
      setPolicyTitle(data.title);
      setLastUpdatedLabel(data.last_updated_label || 'December 2026');
      setPolicyContent(data.content_markdown || '');
    } else {
      setPolicyTitle(meta?.defaultTitle || 'Policy Document');
      setLastUpdatedLabel('December 2026');
      setPolicyContent('');
    }
  };

  const loadCareers = async () => {
    const { data } = await supabase
      .from('career_openings')
      .select('*')
      .order('created_at', { ascending: false });
    setOpenings(data || []);
  };

  useEffect(() => {
    loadSettings();
    loadCareers();
  }, []);

  useEffect(() => {
    loadLegalPage(selectedSlug);
  }, [selectedSlug]);

  const handleSaveSettings = async (e) => {
    e.preventDefault();
    setSavingSettings(true);
    const payload = {
      whatsapp_number: whatsappNumber.trim() || null,
      contact_email: contactEmail.trim() || null,
    };

    const res = settingsId
      ? await supabase.from('website_settings').update(payload).eq('id', settingsId)
      : await supabase.from('website_settings').insert([payload]);

    setSavingSettings(false);
    if (res.error) {
      setFeedback(`Error: ${res.error.message}`);
    } else {
      setFeedback('Institute WhatsApp & Contact settings saved. The floating WhatsApp button is now active.');
      loadSettings();
    }
  };

  const handleSavePolicy = async (e) => {
    e.preventDefault();
    if (!policyContent.trim()) {
      setFeedback('Enter policy text before saving.');
      return;
    }

    setSavingPolicy(true);
    const { error } = await supabase.from('legal_pages').upsert(
      [
        {
          slug: selectedSlug,
          title: policyTitle.trim(),
          last_updated_label: lastUpdatedLabel.trim(),
          content_markdown: policyContent.trim(),
          is_published: true,
        },
      ],
      { onConflict: 'slug' }
    );

    setSavingPolicy(false);
    if (error) {
      setFeedback(`Error: ${error.message}`);
    } else {
      setFeedback(`Saved "${policyTitle}" to live website.`);
    }
  };

  const handleAddJob = async (e) => {
    e.preventDefault();
    if (!jobForm.title.trim() || !jobForm.summary.trim()) return;

    const { error } = await supabase.from('career_openings').insert([
      {
        title: jobForm.title.trim(),
        department: jobForm.department.trim() || null,
        employment_type: jobForm.employment_type.trim(),
        location: jobForm.location.trim(),
        summary: jobForm.summary.trim(),
        is_published: true,
      },
    ]);

    if (!error) {
      setJobForm({
        title: '',
        department: 'Training & Delivery',
        employment_type: 'Remote / Part-Time',
        location: 'Remote (India)',
        summary: '',
      });
      setFeedback('Career opening published to /careers.');
      loadCareers();
    }
  };

  const handleDeleteJob = async (id) => {
    await supabase.from('career_openings').delete().eq('id', id);
    loadCareers();
  };

  return (
    <div className="space-y-8">
      {feedback && (
        <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">
          <CheckCircle2 className="h-4 w-4" />
          <span>{feedback}</span>
        </div>
      )}

      {/* Institute WhatsApp & Admissions Contact Settings */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <div className="flex items-center gap-2">
          <MessageCircle className="h-5 w-5 text-emerald-600" />
          <h2 className="text-lg font-bold text-brand-navy">
            WhatsApp Admissions Button &amp; Official Contact
          </h2>
        </div>
        <p className="mt-1 text-xs text-brand-muted">
          Enter your WhatsApp number with country code (e.g., 919876543210) to enable the floating WhatsApp Admissions button across all public pages.
        </p>

        <form onSubmit={handleSaveSettings} className="mt-4 grid gap-4 sm:grid-cols-3 sm:items-end">
          <div>
            <label className="block text-xs font-semibold text-brand-navy">
              WhatsApp Number (With Country Code)
            </label>
            <input
              type="text"
              value={whatsappNumber}
              onChange={(e) => setWhatsappNumber(e.target.value)}
              placeholder="919876543210"
              className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
          </div>

          <div>
            <label className="block text-xs font-semibold text-brand-navy">
              Admissions Support Email
            </label>
            <input
              type="email"
              value={contactEmail}
              onChange={(e) => setContactEmail(e.target.value)}
              placeholder="admissions@hikeaxis.com"
              className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
          </div>

          <div>
            <Button type="submit" variant="primary" size="sm" disabled={savingSettings}>
              {savingSettings ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}
              Save Contact Settings
            </Button>
          </div>
        </form>
      </div>

      {/* Legal & Policy Editor */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <div className="flex items-center gap-2">
          <FileText className="h-5 w-5 text-brand-primary" />
          <h2 className="text-lg font-bold text-brand-navy">Legal &amp; Policy Pages Editor</h2>
        </div>

        <form onSubmit={handleSavePolicy} className="mt-5 space-y-4">
          <div className="grid gap-4 sm:grid-cols-3">
            <div>
              <label className="block text-xs font-semibold text-brand-navy">Policy Page</label>
              <select
                value={selectedSlug}
                onChange={(e) => setSelectedSlug(e.target.value)}
                className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-semibold"
              >
                {LEGAL_SLUGS.map((item) => (
                  <option key={item.slug} value={item.slug}>
                    {item.defaultTitle} (/{item.slug})
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="block text-xs font-semibold text-brand-navy">Page Heading</label>
              <input
                type="text"
                value={policyTitle}
                onChange={(e) => setPolicyTitle(e.target.value)}
                className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
              />
            </div>

            <div>
              <label className="block text-xs font-semibold text-brand-navy">Last Updated Label</label>
              <input
                type="text"
                value={lastUpdatedLabel}
                onChange={(e) => setLastUpdatedLabel(e.target.value)}
                className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold text-brand-navy">Policy Content</label>
            <textarea
              rows={6}
              value={policyContent}
              onChange={(e) => setPolicyContent(e.target.value)}
              placeholder="Write or paste your custom policy clauses here..."
              className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-xs leading-relaxed"
            />
          </div>

          <Button type="submit" variant="primary" size="sm" disabled={savingPolicy}>
            {savingPolicy ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}
            Publish Policy Page
          </Button>
        </form>
      </div>

      {/* Careers & Trainer Openings Manager */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <div className="flex items-center gap-2">
          <Briefcase className="h-5 w-5 text-brand-primary" />
          <h2 className="text-lg font-bold text-brand-navy">
            Careers &amp; Trainer Openings ({openings.length})
          </h2>
        </div>

        <form onSubmit={handleAddJob} className="mt-4 space-y-3">
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <input
              type="text"
              required
              value={jobForm.title}
              onChange={(e) => setJobForm({ ...jobForm, title: e.target.value })}
              placeholder="Role Title (e.g., AWS & DevOps Instructor)"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <input
              type="text"
              value={jobForm.department}
              onChange={(e) => setJobForm({ ...jobForm, department: e.target.value })}
              placeholder="Department"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <input
              type="text"
              value={jobForm.employment_type}
              onChange={(e) => setJobForm({ ...jobForm, employment_type: e.target.value })}
              placeholder="Type (e.g., Remote / Part-Time)"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <input
              type="text"
              value={jobForm.location}
              onChange={(e) => setJobForm({ ...jobForm, location: e.target.value })}
              placeholder="Location"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
          </div>

          <textarea
            rows={2}
            required
            value={jobForm.summary}
            onChange={(e) => setJobForm({ ...jobForm, summary: e.target.value })}
            placeholder="Role summary, required hands-on experience, and session schedule expectations..."
            className="block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
          />

          <Button type="submit" variant="secondary" size="sm">
            <Plus className="h-4 w-4" />
            Publish Opening
          </Button>
        </form>

        {openings.length > 0 && (
          <div className="mt-5 divide-y divide-slate-100 text-xs">
            {openings.map((job) => (
              <div key={job.id} className="flex items-center justify-between py-3">
                <div>
                  <strong className="text-brand-navy">{job.title}</strong>
                  <div className="mt-1 flex gap-2">
                    <Badge variant="blue">{job.employment_type}</Badge>
                    <span className="text-brand-muted">{job.location}</span>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => handleDeleteJob(job.id)}
                  className="text-red-600 hover:underline"
                >
                  <Trash2 className="h-4 w-4" />
                </button>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}
'@

Write-Host ""
Write-Host "HikeAxis WhatsApp Button, Instructor Spotlight, 3-Tier Matrix & Deliverables Gallery installed!" -ForegroundColor Cyan
