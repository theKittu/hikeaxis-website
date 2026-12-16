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
                  <span className="text-[11px] text-brand-muted">1-on-1, 3-4, or 5–10 Learners</span>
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