$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$finderPath = Join-Path (Get-Location) "src\components\home\CourseFinderSection.jsx"
$finderDir = Split-Path $finderPath -Parent
if (!(Test-Path $finderDir)) {
    New-Item -ItemType Directory -Path $finderDir -Force | Out-Null
}

$finderContent = @'
import { useState } from 'react';
import {
  ArrowRight,
  Award,
  CalendarCheck,
  CheckCircle2,
  Compass,
  Sparkles,
} from 'lucide-react';
import Button from '../common/Button';
import { TechBadge } from '../common/TechIcon';

const TRACKS = [
  {
    key: 'pm',
    label: 'Project Management & Agile',
    recommendedTitle: 'IT Project Management - Professional',
    slug: 'it-project-management-professional',
    duration: '10-12 weeks',
    tools: ['Jira', 'Confluence', 'Trello', 'Asana', 'MS Project', 'AWS'],
    fees: { group_5_8: '₹6,999', group_3_4: '₹9,999', one_to_one: '₹14,999' },
    why: 'Covers end-to-end SDLC, Scrum boards, sprint planning, and modern cloud/AI delivery workflows.',
  },
  {
    key: 'dev',
    label: 'Web & Software Development',
    recommendedTitle: 'Frontend Development',
    slug: 'frontend-development',
    duration: '8 weeks',
    tools: ['HTML', 'CSS', 'JavaScript', 'React', 'Git & GitHub'],
    fees: { group_5_8: '₹4,999', group_3_4: '₹6,999', one_to_one: '₹14,999' },
    why: 'Build responsive, component-driven web applications from scratch with hands-on code reviews.',
  },
  {
    key: 'java',
    label: 'Java & Coding Interviews (DSA)',
    recommendedTitle: 'Java + DSA',
    slug: 'java-plus-dsa',
    duration: '12-16 weeks',
    tools: ['Java', 'Data Structures', 'Algorithms', 'Git & GitHub'],
    fees: { group_5_8: '₹8,999', group_3_4: '₹11,999', one_to_one: '₹19,999' },
    why: 'Combines Core Java, OOP, and structured problem-solving across arrays, trees, and graphs.',
  },
  {
    key: 'cloud',
    label: 'Cloud Computing & DevOps',
    recommendedTitle: 'AWS & DevOps',
    slug: 'aws-and-devops',
    duration: '6-8 weeks',
    tools: ['AWS', 'Docker', 'CI/CD', 'Git & GitHub'],
    fees: { group_5_8: '₹4,999', group_3_4: '₹6,999', one_to_one: '₹11,999' },
    why: 'Practical cloud infrastructure setup, containerization, and automated CI/CD deployment pipelines.',
  },
  {
    key: 'data',
    label: 'Data Analytics, SQL & Power BI',
    recommendedTitle: 'Data Analytics - Excel, SQL & Power BI',
    slug: 'data-analytics-excel-sql-power-bi',
    duration: '8-10 weeks',
    tools: ['Microsoft Excel', 'SQL', 'Power BI'],
    fees: { group_5_8: '₹5,999', group_3_4: '₹7,999', one_to_one: '₹12,999' },
    why: 'End-to-end data cleaning, relational SQL querying, and executive Power BI reporting dashboards.',
  },
  {
    key: 'ai',
    label: 'AI, LLMs & Workflow Automation',
    recommendedTitle: 'AI & Generative AI Fundamentals',
    slug: 'ai-and-generative-ai-fundamentals',
    duration: '4-6 weeks',
    tools: ['Generative AI', 'LLMs', 'RAG', 'Automation'],
    fees: { group_5_8: '₹3,999', group_3_4: '₹5,999', one_to_one: '₹9,999' },
    why: 'Hands-on prompt engineering, Retrieval-Augmented Generation (RAG), and practical AI workflows.',
  },
];

const MODE_OPTIONS = [
  { key: 'group_5_8', label: 'Group (5-8 Students)', note: 'Best value cohort' },
  { key: 'group_3_4', label: 'Group (3-4 Students)', note: 'Extra-small batch' },
  { key: 'one_to_one', label: 'One-to-One', note: 'Dedicated 1-on-1 mentor' },
];

export default function CourseFinderSection({ onOpenDemoModal }) {
  const [selectedTrack, setSelectedTrack] = useState('pm');
  const [selectedMode, setSelectedMode] = useState('group_5_8');

  const match = TRACKS.find((t) => t.key === selectedTrack) || TRACKS[0];

  return (
    <section id="course-finder" className="bg-white py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid gap-8 lg:grid-cols-12 lg:items-stretch">
          <div className="flex flex-col justify-between rounded-3xl border border-slate-200 bg-brand-surface/70 p-7 shadow-card sm:p-8 lg:col-span-7">
            <div>
              <span className="inline-flex items-center gap-1.5 rounded-full bg-brand-light px-3 py-1 text-xs font-bold text-brand-primary">
                <Compass className="h-3.5 w-3.5 text-brand-secondary" />
                30-Second Course Finder
              </span>
              <h2 className="mt-3 text-2xl font-extrabold text-brand-navy">
                Not Sure Where to Start? Find Your Match
              </h2>
              <p className="mt-1 text-sm text-brand-muted">
                Choose your target domain and preferred batch size to see the recommended program and fee.
              </p>

              <div className="mt-5">
                <span className="block text-xs font-bold uppercase tracking-wider text-brand-navy">
                  1. Select Your Skill Track
                </span>
                <div className="mt-2 flex flex-wrap gap-2">
                  {TRACKS.map((track) => {
                    const active = track.key === selectedTrack;
                    return (
                      <button
                        key={track.key}
                        type="button"
                        onClick={() => setSelectedTrack(track.key)}
                        className={`rounded-xl border px-3 py-2 text-xs font-semibold transition-all ${
                          active
                            ? 'border-brand-primary bg-brand-primary text-white shadow-xs'
                            : 'border-slate-200 bg-white text-brand-navy hover:border-brand-secondary'
                        }`}
                      >
                        {track.label}
                      </button>
                    );
                  })}
                </div>
              </div>

              <div className="mt-5">
                <span className="block text-xs font-bold uppercase tracking-wider text-brand-navy">
                  2. Preferred Batch Format
                </span>
                <div className="mt-2 grid gap-2 sm:grid-cols-3">
                  {MODE_OPTIONS.map((m) => {
                    const active = m.key === selectedMode;
                    return (
                      <button
                        key={m.key}
                        type="button"
                        onClick={() => setSelectedMode(m.key)}
                        className={`rounded-xl border p-2.5 text-left transition-all ${
                          active
                            ? 'border-brand-primary bg-brand-light/80'
                            : 'border-slate-200 bg-white hover:bg-brand-surface'
                        }`}
                      >
                        <span className="block text-xs font-bold text-brand-navy">{m.label}</span>
                        <span className="block text-[11px] text-brand-muted">{m.note}</span>
                      </button>
                    );
                  })}
                </div>
              </div>
            </div>

            <div className="mt-6 rounded-2xl border border-blue-200 bg-white p-5 shadow-xs">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                  <span className="inline-flex items-center gap-1 text-[11px] font-bold uppercase tracking-wider text-brand-secondary">
                    <Sparkles className="h-3.5 w-3.5" />
                    Recommended Program ({match.duration})
                  </span>
                  <h3 className="mt-1 text-lg font-extrabold text-brand-navy">
                    {match.recommendedTitle}
                  </h3>
                </div>
                <div className="text-right">
                  <span className="block text-[11px] text-brand-muted">Program Fee</span>
                  <span className="text-xl font-extrabold text-brand-primary">
                    {match.fees[selectedMode]}
                  </span>
                </div>
              </div>

              <p className="mt-2 text-xs leading-relaxed text-brand-muted">{match.why}</p>

              <div className="mt-3 flex flex-wrap gap-1.5">
                {match.tools.map((t) => (
                  <TechBadge key={t} name={t} />
                ))}
              </div>

              <div className="mt-4 flex flex-wrap gap-2.5 border-t border-slate-100 pt-4">
                <Button variant="primary" size="sm" to={`/enroll?course=${match.slug}&mode=${selectedMode}`}>
                  Enroll Now
                  <ArrowRight className="h-4 w-4" />
                </Button>
                <Button variant="outline" size="sm" to={`/courses/${match.slug}`}>
                  View Full Syllabus
                </Button>
                {onOpenDemoModal && (
                  <Button variant="ghost" size="sm" onClick={onOpenDemoModal}>
                    <CalendarCheck className="h-4 w-4" />
                    Book Free Demo
                  </Button>
                )}
              </div>
            </div>
          </div>

          <div className="flex flex-col justify-between rounded-3xl border border-slate-200 bg-gradient-to-br from-[#0F294A] via-[#1E3A8A] to-[#1D4ED8] p-7 text-white shadow-card sm:p-8 lg:col-span-5">
            <div>
              <span className="inline-flex items-center gap-1.5 rounded-full bg-white/15 px-3 py-1 text-xs font-bold text-blue-100">
                <Award className="h-3.5 w-3.5 text-amber-300" />
                Verified Credentials
              </span>
              <h2 className="mt-3 text-2xl font-extrabold">
                Earn a Verifiable HikeAxis Certificate
              </h2>
              <p className="mt-2 text-sm leading-relaxed text-blue-100">
                Every learner who completes modules, practical assignments, and assessments receives a uniquely numbered digital certificate inside the Student Portal.
              </p>

              <div className="mt-6 rounded-2xl border border-amber-300/40 bg-white p-5 text-brand-navy shadow-lg">
                <div className="flex items-center justify-between border-b border-slate-200 pb-3">
                  <div>
                    <span className="text-xs font-extrabold tracking-wide text-brand-primary">
                      HIKEAXIS INSTITUTE
                    </span>
                    <span className="block text-[10px] text-brand-muted">
                      Learn. Build. Grow.
                    </span>
                  </div>
                  <Award className="h-7 w-7 text-amber-500" />
                </div>

                <div className="py-3 text-center">
                  <span className="text-[10px] font-bold uppercase tracking-widest text-brand-secondary">
                    Certificate of Completion
                  </span>
                  <p className="mt-1 text-base font-extrabold text-brand-navy">
                    Learner Full Name
                  </p>
                  <p className="mt-0.5 text-xs text-brand-muted">
                    has successfully completed practical training in
                  </p>
                  <p className="mt-1 text-xs font-bold text-brand-primary">
                    IT Project Management - Professional
                  </p>
                </div>

                <div className="flex items-center justify-between border-t border-slate-100 pt-2.5 text-[10px] text-brand-muted">
                  <span>ID: HX-CERT-2026-XXXXXX</span>
                  <span className="font-semibold text-emerald-700">Verified Record</span>
                </div>
              </div>
            </div>

            <ul className="mt-6 space-y-2 border-t border-white/15 pt-5 text-xs text-blue-100">
              <li className="flex items-center gap-2">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-emerald-300" />
                <span>Unique certificate serial ID tracked in your dashboard</span>
              </li>
              <li className="flex items-center gap-2">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-emerald-300" />
                <span>One-click PDF download &amp; print ready for LinkedIn/CVs</span>
              </li>
            </ul>
          </div>
        </div>
      </div>
    </section>
  );
}
'@

[System.IO.File]::WriteAllText($finderPath, $finderContent.TrimStart("`r", "`n"), $utf8NoBom)
Write-Host "Created: src/components/home/CourseFinderSection.jsx" -ForegroundColor Green

$hookPath = Join-Path (Get-Location) "src\hooks\useHomepageData.js"
if (Test-Path $hookPath) {
    $hookText = [System.IO.File]::ReadAllText($hookPath, $utf8NoBom)
    if ($hookText.Contains("image_url,") -and -not $hookText.Contains("tools_technologies")) {
        $hookText = $hookText.Replace("image_url,", "image_url,`n            tools_technologies,")
        [System.IO.File]::WriteAllText($hookPath, $hookText, $utf8NoBom)
        Write-Host "Updated: src/hooks/useHomepageData.js" -ForegroundColor Green
    }
}
