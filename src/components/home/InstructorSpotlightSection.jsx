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