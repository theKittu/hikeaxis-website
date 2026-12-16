import { MessageSquareQuote, Star } from 'lucide-react';
import SectionHeading from '../common/SectionHeading';
import { EmptyState, LoadingCardsSkeleton } from '../common/StateViews';

export default function TestimonialsSection({ testimonials = [], loading }) {
  return (
    <section className="border-t border-slate-200 bg-brand-surface py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Learner Feedback"
          title="Student Testimonials"
          description="Verified feedback shared by HikeAxis learners and published through our Admin Panel."
          align="center"
        />

        {loading ? (
          <LoadingCardsSkeleton count={3} />
        ) : testimonials.length > 0 ? (
          <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {testimonials.map((item) => (
              <figure
                key={item.id}
                className="flex flex-col justify-between rounded-xl border border-slate-200 bg-white p-6 shadow-card"
              >
                <div>
                  {item.rating && (
                    <div className="mb-3 flex items-center gap-0.5 text-amber-500" aria-label={`Rated ${item.rating} out of 5`}>
                      {Array.from({ length: item.rating }).map((_, idx) => (
                        <Star key={idx} className="h-4 w-4 fill-current" />
                      ))}
                    </div>
                  )}
                  <blockquote className="text-sm leading-relaxed text-brand-navy">
                    &ldquo;{item.quote}&rdquo;
                  </blockquote>
                </div>
                <figcaption className="mt-5 border-t border-slate-100 pt-4">
                  <div className="text-sm font-bold text-brand-navy">{item.student_name}</div>
                  {item.course_or_role && (
                    <div className="text-xs text-brand-muted">{item.course_or_role}</div>
                  )}
                </figcaption>
              </figure>
            ))}
          </div>
        ) : (
          <EmptyState
            icon={MessageSquareQuote}
            title="Verified student reviews will appear here"
            description="HikeAxis only publishes authentic learner feedback approved through the Admin Dashboard."
          />
        )}
      </div>
    </section>
  );
}