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
                  depth, attentive mentorship, and honest outcomes â€” guided by our core motto: Learn.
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