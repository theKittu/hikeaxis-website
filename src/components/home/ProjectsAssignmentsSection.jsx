import { CheckCircle2, ClipboardCheck, FileCode2, FileText, LineChart } from 'lucide-react';
import Button from '../common/Button';

const DELIVERABLES = [
  {
    icon: ClipboardCheck,
    title: 'Module-Level Assignments',
    description:
      'Structured file uploads and project link submissions with clear due dates, trainer comments, and resubmission support.',
  },
  {
    icon: FileCode2,
    title: 'Real-World Practical Projects',
    description:
      'Scenario-based tasks reflecting actual IT team workflows, documentation standards, and delivery practices.',
  },
  {
    icon: FileText,
    title: 'Study Materials & Course PDFs',
    description:
      'Full syllabus previews and protected course reference documents organized directly inside your LMS portal.',
  },
  {
    icon: LineChart,
    title: 'Quizzes & Progress Tracking',
    description:
      'Automated objective assessments, attendance records, and module completion tracking throughout the batch.',
  },
];

export default function ProjectsAssignmentsSection({ section, onOpenDemoModal }) {
  return (
    <section className="bg-white py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid items-center gap-10 rounded-2xl border border-slate-200 bg-brand-primary p-8 text-white shadow-card sm:p-10 lg:grid-cols-12 lg:p-12">
          <div className="lg:col-span-5">
            <span className="inline-block rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-blue-100">
              Hands-On Practice
            </span>
            <h2 className="mt-4 text-2xl font-bold tracking-tight sm:text-3xl">
              {section?.title || 'Practical Projects and Assignments'}
            </h2>
            <p className="mt-3 text-sm leading-relaxed text-blue-100 sm:text-base">
              {section?.subtitle ||
                'Theory alone does not build confidence. Every HikeAxis program integrates practical assignments, structured feedback, and project work inside the Student Dashboard.'}
            </p>

            <ul className="mt-6 space-y-2.5 text-sm text-blue-50">
              <li className="flex items-center gap-2.5">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-blue-300" />
                <span>Direct trainer evaluation and written feedback</span>
              </li>
              <li className="flex items-center gap-2.5">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-blue-300" />
                <span>Track grades, attendance, and module milestones</span>
              </li>
              <li className="flex items-center gap-2.5">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-blue-300" />
                <span>Build demonstrable work aligned with IT roles</span>
              </li>
            </ul>

            <div className="mt-8 flex flex-wrap gap-3">
              <Button variant="white" size="md" to="/courses">
                Browse Curriculum
              </Button>
              <Button
                type="button"
                variant="primary"
                size="md"
                onClick={onOpenDemoModal}
                className="border border-amber-300 bg-amber-400 font-bold text-brand-navy hover:bg-amber-300"
              >
                Book Free Demo
              </Button>
            </div>
          </div>

          <div className="grid gap-4 sm:grid-cols-2 lg:col-span-7">
            {DELIVERABLES.map((item) => {
              const Icon = item.icon;
              return (
                <div
                  key={item.title}
                  className="rounded-xl border border-white/15 bg-white/10 p-5 backdrop-blur-sm"
                >
                  <Icon className="h-5 w-5 text-blue-200" />
                  <h3 className="mt-3 text-base font-semibold text-white">{item.title}</h3>
                  <p className="mt-1.5 text-xs leading-relaxed text-blue-100/90">
                    {item.description}
                  </p>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </section>
  );
}
