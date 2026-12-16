import SectionHeading from '../common/SectionHeading';

const DEFAULT_STEPS = [
  {
    step: '01',
    title: 'Concept Clarity',
    description:
      'Live sessions break down core principles, architecture, and workplace terminology using structured modules and reference PDFs.',
  },
  {
    step: '02',
    title: 'Guided Tool Walkthroughs',
    description:
      'Follow hands-on demonstrations using industry tools and workflows step by step with live Q&A.',
  },
  {
    step: '03',
    title: 'Assignments & Assessments',
    description:
      'Submit practical exercises and timed quizzes inside the LMS to reinforce understanding and identify gaps early.',
  },
  {
    step: '04',
    title: 'Capstone Review & Feedback',
    description:
      'Complete real-world project deliverables and receive actionable trainer reviews to prepare for workplace execution.',
  },
];

export default function TrainingApproachSection({ section }) {
  const steps = section?.content?.steps || DEFAULT_STEPS;

  return (
    <section className="border-y border-slate-200 bg-brand-surface py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Methodology"
          title={section?.title || 'Our Training Approach'}
          description={
            section?.subtitle ||
            'A four-stage learning cycle engineered to move learners from foundational understanding to independent execution.'
          }
          align="center"
        />

        <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
          {steps.map((item) => (
            <div
              key={item.step}
              className="relative rounded-xl border border-slate-200 bg-white p-6 shadow-card"
            >
              <span className="inline-flex h-10 w-10 items-center justify-center rounded-lg bg-brand-primary text-sm font-bold text-white">
                {item.step}
              </span>
              <h3 className="mt-4 text-base font-bold text-brand-navy">{item.title}</h3>
              <p className="mt-2 text-sm leading-relaxed text-brand-muted">{item.description}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}