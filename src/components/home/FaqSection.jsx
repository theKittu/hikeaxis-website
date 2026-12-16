import { useState } from 'react';
import { ChevronDown, HelpCircle } from 'lucide-react';
import SectionHeading from '../common/SectionHeading';
import { EmptyState } from '../common/StateViews';

const DEFAULT_GENERAL_FAQS = [
  {
    id: 'default-1',
    question: 'What training modes does HikeAxis offer?',
    answer:
      'HikeAxis offers One-to-One Online Training as well as small Group Training batches (3â€“4 students and 5â€“8 students). Each course details page lists its available modes and corresponding pricing.',
  },
  {
    id: 'default-2',
    question: 'Can I attend a demo session before enrolling?',
    answer:
      'Yes. Click "Book a Free Demo" anywhere on the website to request a session with our team and understand the course structure before enrolling.',
  },
  {
    id: 'default-3',
    question: 'How do I access course materials, assignments, and quizzes?',
    answer:
      'Once enrolled, you receive access to the HikeAxis Student Dashboard where all your authorized PDFs, module lessons, assignments, quizzes, attendance logs, and certificates are available in one place.',
  },
  {
    id: 'default-4',
    question: 'How are course payments processed?',
    answer:
      'All online enrollments are securely processed via Razorpay (supporting UPI, cards, and net banking) with server-side payment verification and downloadable payment receipts.',
  },
];

export default function FaqSection({ faqs = [], loading }) {
  const displayFaqs = faqs.length > 0 ? faqs : DEFAULT_GENERAL_FAQS;
  const [openId, setOpenId] = useState(displayFaqs[0]?.id || null);

  return (
    <section className="border-t border-slate-200 bg-white py-16 lg:py-20">
      <div className="mx-auto max-w-4xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Common Questions"
          title="Frequently Asked Questions"
          description="Clear answers about our online IT courses, batch formats, demo sessions, and student portal."
          align="center"
        />

        {loading ? (
          <div className="space-y-3 animate-pulse">
            {[1, 2, 3].map((i) => (
              <div key={i} className="h-16 rounded-xl bg-slate-100" />
            ))}
          </div>
        ) : displayFaqs.length > 0 ? (
          <div className="divide-y divide-slate-200 rounded-2xl border border-slate-200 bg-white shadow-card">
            {displayFaqs.map((faq) => {
              const isOpen = openId === faq.id;
              return (
                <div key={faq.id} className="p-5 sm:p-6">
                  <button
                    type="button"
                    onClick={() => setOpenId(isOpen ? null : faq.id)}
                    className="flex w-full items-center justify-between gap-4 text-left focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-secondary rounded"
                    aria-expanded={isOpen}
                  >
                    <span className="text-base font-semibold text-brand-navy">{faq.question}</span>
                    <ChevronDown
                      className={`h-5 w-5 shrink-0 text-brand-secondary transition-transform duration-200 ${
                        isOpen ? 'rotate-180' : ''
                      }`}
                    />
                  </button>
                  {isOpen && (
                    <p className="mt-3 text-sm leading-relaxed text-brand-muted">{faq.answer}</p>
                  )}
                </div>
              );
            })}
          </div>
        ) : (
          <EmptyState
            icon={HelpCircle}
            title="No FAQs available yet"
            description="FAQs managed in the Admin Dashboard will appear here."
          />
        )}
      </div>
    </section>
  );
}