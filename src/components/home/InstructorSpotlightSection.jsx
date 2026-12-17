import { ArrowRight, Award, Briefcase, CalendarCheck, CheckCircle2 } from 'lucide-react';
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
];

const WORKFLOW_PILLARS = [
  'Sprint planning, backlog grooming, BRDs/FRDs & Jira/Confluence workflows',
  'Risk registers, RAID logs, stakeholder updates & real project execution',
  'Live 1-on-1 mentorship and small cohorts with practical assignments',
];

export default function InstructorSpotlightSection({ onOpenDemoModal }) {
  return (
    <section className="bg-white py-12 sm:py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid gap-8 lg:grid-cols-12 lg:items-stretch">
          {/* Left 7 Cols: Mentor Spotlight */}
          <div className="flex flex-col justify-between rounded-3xl border border-slate-200 bg-white p-6 shadow-card sm:p-7 lg:col-span-7">
            <div>
              <div className="flex flex-wrap items-center justify-between gap-2">
                <span className="inline-flex items-center gap-1.5 text-xs font-extrabold uppercase tracking-wider text-amber-700">
                  <Briefcase className="h-3.5 w-3.5" />
                  Practitioner-Led Mentorship
                </span>
                <span className="rounded-full bg-amber-100 px-3 py-1 text-[11px] font-extrabold text-amber-900">
                  Lead Instructor: Kavita Raikwar · IT PM (5+ Yrs Exp)
                </span>
              </div>

              <h2 className="mt-3 text-2xl font-extrabold text-brand-navy">
                Learn From Working IT Practitioners
              </h2>
              <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                Every HikeAxis program is built around real SDLC workflows — sprint planning,
                backlog grooming, risk registers, cloud deployments, and code reviews — not
                outdated theory.
              </p>

              <div className="mt-4 flex flex-wrap gap-2">
                {MENTOR_STACK.map((tool) => (
                  <TechBadge key={tool} name={tool} />
                ))}
              </div>

              <ul className="mt-5 space-y-2.5 border-t border-slate-100 pt-4 text-xs text-brand-navy sm:text-sm">
                {WORKFLOW_PILLARS.map((pillar) => (
                  <li key={pillar} className="flex items-start gap-2.5">
                    <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-emerald-600" />
                    <span>{pillar}</span>
                  </li>
                ))}
              </ul>
            </div>

            <div className="mt-6 flex flex-wrap items-center justify-between gap-3 border-t border-slate-100 pt-4">
              <div className="flex flex-wrap gap-2.5">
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
              <span className="text-[11px] font-semibold text-brand-muted">
                1-on-1 &amp; Small Group Cohorts
              </span>
            </div>
          </div>

          {/* Right 5 Cols: Actual Certificate Image Showcase */}
          <div className="flex flex-col justify-between rounded-3xl border border-amber-200/80 bg-gradient-to-br from-[#0F294A] via-[#1E3A8A] to-[#1D4ED8] p-6 text-white shadow-card sm:p-7 lg:col-span-5">
            <div>
              <div className="flex items-center justify-between gap-2">
                <span className="inline-flex items-center gap-1.5 rounded-full border border-amber-300/30 bg-amber-400/20 px-3 py-1 text-xs font-bold text-amber-200">
                  <Award className="h-3.5 w-3.5 text-amber-300" />
                  Official Credential
                </span>
                <span className="text-[11px] font-semibold text-blue-200">LMS Verified</span>
              </div>

              <h3 className="mt-3 text-xl font-extrabold">
                HikeAxis Certificate of Completion
              </h3>

              <div className="mt-4 overflow-hidden rounded-2xl border-2 border-amber-300/70 bg-[#FFFDF9] p-2 shadow-lg">
                <img
                  src="/images/certificate-sample.png"
                  alt="HikeAxis Certificate of Completion sample"
                  loading="lazy"
                  className="h-auto w-full rounded-xl object-contain"
                />
              </div>
            </div>

            <div className="mt-4 flex items-center gap-2 text-xs text-blue-100">
              <CheckCircle2 className="h-4 w-4 shrink-0 text-amber-300" />
              <span>Issued upon course completion with unique Certificate ID</span>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
