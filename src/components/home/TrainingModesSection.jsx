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
    key: 'group_5_10',
    label: 'Group (5–10)',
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
    key: 'group_2_4',
    label: 'Group (2–4)',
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
    fees: { group_5_10: '₹6,999', group_2_4: '₹9,999', one_to_one: '₹14,999' },
  },
  {
    key: 'jira',
    label: 'Jira & Confluence',
    recommendedTitle: 'Jira & Confluence',
    slug: 'jira-and-confluence',
    duration: '3-4 weeks',
    tools: ['Jira', 'Confluence'],
    fees: { group_5_10: '₹4,999', group_2_4: '₹6,999', one_to_one: '₹11,999' },
  },
  {
    key: 'dev',
    label: 'Frontend / Web',
    recommendedTitle: 'Frontend Development',
    slug: 'frontend-development',
    duration: '8 weeks',
    tools: ['HTML', 'CSS', 'JavaScript', 'React'],
    fees: { group_5_10: '₹4,999', group_2_4: '₹6,999', one_to_one: '₹14,999' },
  },
  {
    key: 'java',
    label: 'Java + DSA',
    recommendedTitle: 'Java + DSA',
    slug: 'java-plus-dsa',
    duration: '12-16 weeks',
    tools: ['Java', 'Data Structures', 'Algorithms'],
    fees: { group_5_10: '₹8,999', group_2_4: '₹11,999', one_to_one: '₹19,999' },
  },
  {
    key: 'cloud',
    label: 'AWS & DevOps',
    recommendedTitle: 'AWS & DevOps',
    slug: 'aws-and-devops',
    duration: '6-8 weeks',
    tools: ['AWS', 'Docker', 'CI/CD'],
    fees: { group_5_10: '₹4,999', group_2_4: '₹6,999', one_to_one: '₹11,999' },
  },
  {
    key: 'data',
    label: 'Data & Power BI',
    recommendedTitle: 'Data Analytics - Excel, SQL & Power BI',
    slug: 'data-analytics-excel-sql-power-bi',
    duration: '8-10 weeks',
    tools: ['Microsoft Excel', 'SQL', 'Power BI'],
    fees: { group_5_10: '₹5,999', group_2_4: '₹7,999', one_to_one: '₹12,999' },
  },
  {
    key: 'ai',
    label: 'Generative AI',
    recommendedTitle: 'AI & Generative AI Fundamentals',
    slug: 'ai-and-generative-ai-fundamentals',
    duration: '4-6 weeks',
    tools: ['Generative AI', 'LLMs', 'RAG'],
    fees: { group_5_10: '₹3,999', group_2_4: '₹5,999', one_to_one: '₹9,999' },
  },
];

export default function TrainingModesSection({ onOpenDemoModal }) {
  const [activeTierKey, setActiveTierKey] = useState('group_5_10');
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