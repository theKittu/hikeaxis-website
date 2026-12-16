import { Award, BookOpenCheck, FolderKanban, Laptop, ShieldCheck, Users } from 'lucide-react';
import SectionHeading from '../common/SectionHeading';

const DEFAULT_REASONS = [
  {
    icon: Laptop,
    title: 'Live Instructor-Led Sessions',
    description:
      'Interactive online classes focused on real concepts and tool workflows rather than passive pre-recorded playlists.',
  },
  {
    icon: FolderKanban,
    title: 'Practical Assignments & Projects',
    description:
      'Apply each module immediately through structured assignments, case studies, and trainer-reviewed projects.',
  },
  {
    icon: Users,
    title: 'Small Batches & 1-on-1 Options',
    description:
      'Choose personalized One-to-One coaching or small group cohorts (3â€“4 or 5â€“8 students) for active trainer interaction.',
  },
  {
    icon: BookOpenCheck,
    title: 'Centralized Student LMS',
    description:
      'Access course modules, downloadable study PDFs, quizzes, attendance logs, and feedback from one clean dashboard.',
  },
  {
    icon: ShieldCheck,
    title: 'Transparent Course Pricing',
    description:
      'Clear original prices, valid promotional offers, and complete payment receipts with zero hidden fees.',
  },
  {
    icon: Award,
    title: 'Verified Completion Certificates',
    description:
      'Receive official course completion certificates directly in your Student Portal after meeting course requirements.',
  },
];

export default function WhyChooseSection({ section }) {
  const items = section?.content?.items || DEFAULT_REASONS;

  return (
    <section className="bg-white py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="The HikeAxis Standard"
          title={section?.title || 'Why Choose HikeAxis?'}
          description={
            section?.subtitle ||
            'A disciplined, practical online IT training experience built around clarity, accountability, and real-world skill development.'
          }
          align="center"
        />

        <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {items.map((item, idx) => {
            const IconComponent = item.icon || DEFAULT_REASONS[idx % DEFAULT_REASONS.length].icon;
            return (
              <div
                key={item.title}
                className="rounded-xl border border-slate-200 bg-white p-6 shadow-card"
              >
                <div className="flex h-11 w-11 items-center justify-center rounded-lg bg-brand-light text-brand-primary">
                  <IconComponent className="h-5 w-5" />
                </div>
                <h3 className="mt-4 text-base font-bold text-brand-navy">{item.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-brand-muted">{item.description}</p>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}