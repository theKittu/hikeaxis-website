import { ArrowRight, Calendar, Clock, Sparkles, UserCheck, Users } from 'lucide-react';
import {
  TRAINING_MODE_SHORT_LABELS,
  calculateEffectivePrice,
  formatINR,
} from '../../lib/pricing';
import Badge from '../common/Badge';
import Button from '../common/Button';
import SectionHeading from '../common/SectionHeading';
import { EmptyState, LoadingCardsSkeleton } from '../common/StateViews';

function formatBatchDate(dateStr) {
  if (!dateStr) return 'TBA';
  const d = new Date(dateStr);
  if (Number.isNaN(d.getTime())) return dateStr;
  return new Intl.DateTimeFormat('en-IN', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  }).format(d);
}

function getBatchDisplayFee(batch) {
  if (batch.fee_override !== null && batch.fee_override !== undefined) {
    return formatINR(batch.fee_override);
  }
  const pricingMatch = (batch.course?.pricing || []).find(
    (p) => p.training_mode === batch.training_mode && p.is_active && p.show_price
  );
  if (!pricingMatch) return null;
  const computed = calculateEffectivePrice(pricingMatch);
  return computed ? formatINR(computed.effectivePrice) : null;
}

function BatchCard({ batch }) {
  const seatsLeft = Math.max(0, Number(batch.capacity || 0) - Number(batch.enrolled_count || 0));
  const feeDisplay = getBatchDisplayFee(batch);
  const isOngoing = batch.status === 'ongoing';

  return (
    <div className="flex flex-col justify-between rounded-xl border border-slate-200 bg-white p-5 shadow-card">
      <div>
        <div className="flex flex-wrap items-center justify-between gap-2">
          <Badge variant={isOngoing ? 'green' : 'blue'}>
            {isOngoing ? 'Ongoing' : batch.is_starting_soon ? 'Starting Soon' : 'Upcoming'}
          </Badge>
          <span className="text-xs font-medium text-brand-muted">
            {TRAINING_MODE_SHORT_LABELS[batch.training_mode] || batch.training_mode}
          </span>
        </div>

        <h3 className="mt-3 text-base font-bold text-brand-navy">
          {batch.course?.title || batch.batch_name}
        </h3>
        <p className="mt-0.5 text-xs font-medium text-brand-secondary">{batch.batch_name}</p>

        <dl className="mt-4 space-y-2 text-xs text-brand-muted">
          <div className="flex items-center gap-2">
            <Calendar className="h-3.5 w-3.5 text-brand-secondary" />
            <span>
              <strong className="text-brand-navy">Starts:</strong> {formatBatchDate(batch.start_date)}
            </span>
          </div>
          <div className="flex items-center gap-2">
            <Clock className="h-3.5 w-3.5 text-brand-secondary" />
            <span>
              <strong className="text-brand-navy">Schedule:</strong> {batch.schedule_text}
            </span>
          </div>
          {batch.trainer_display_name && (
            <div className="flex items-center gap-2">
              <UserCheck className="h-3.5 w-3.5 text-brand-secondary" />
              <span>
                <strong className="text-brand-navy">Trainer:</strong> {batch.trainer_display_name}
              </span>
            </div>
          )}
          <div className="flex items-center gap-2">
            <Users className="h-3.5 w-3.5 text-brand-secondary" />
            <span>
              <strong className="text-brand-navy">Available Seats:</strong>{' '}
              {seatsLeft > 0 ? `${seatsLeft} of ${batch.capacity}` : 'Batch Full'}
            </span>
          </div>
        </dl>
      </div>

      <div className="mt-5 flex items-center justify-between border-t border-slate-100 pt-4">
        <div>
          <span className="block text-[11px] text-brand-muted">Batch Fee</span>
          <span className="text-base font-bold text-brand-primary">
            {feeDisplay || 'See Course'}
          </span>
        </div>
        <Button
          variant="primary"
          size="sm"
          to={batch.course?.slug ? `/courses/${batch.course.slug}?batch=${batch.id}` : '/batches'}
        >
          View Batch
        </Button>
      </div>
    </div>
  );
}

export default function BatchesShowcase({ batches = [], loading, onOpenDemoModal }) {
  const upcomingBatches = batches.filter((b) => b.status === 'upcoming');
  const startingSoonBatches = upcomingBatches.filter((b) => b.is_starting_soon);
  const ongoingBatches = batches.filter((b) => b.status === 'ongoing');

  return (
    <div className="bg-brand-surface/70 border-b border-slate-200">
      {!loading && startingSoonBatches.length > 0 && (
        <div className="border-b border-blue-200/70 bg-brand-light">
          <div className="mx-auto max-w-7xl px-4 py-6 sm:px-6 lg:px-8">
            <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
              <div className="flex items-start gap-3">
                <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-brand-primary text-white">
                  <Sparkles className="h-5 w-5" />
                </span>
                <div>
                  <h2 className="text-base font-bold text-brand-navy">New Batch Starting Soon</h2>
                  <p className="mt-0.5 text-sm text-brand-muted">
                    {startingSoonBatches
                      .slice(0, 2)
                      .map(
                        (b) =>
                          `${b.course?.title || b.batch_name} (${formatBatchDate(b.start_date)})`
                      )
                      .join(' â€¢ ')}
                  </p>
                </div>
              </div>
              <div className="flex flex-wrap gap-2.5">
                <Button variant="primary" size="sm" to="/batches">
                  View Schedule
                  <ArrowRight className="h-4 w-4" />
                </Button>
                <Button variant="outline" size="sm" onClick={onOpenDemoModal}>
                  Book Free Demo
                </Button>
              </div>
            </div>
          </div>
        </div>
      )}

      <section className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Live Schedule"
          title="Upcoming Batches"
          description="Reserve your seat in our upcoming instructor-led online batches."
          action={
            <Button variant="outline" size="sm" to="/batches">
              View All Batches
              <ArrowRight className="h-4 w-4" />
            </Button>
          }
        />

        {loading ? (
          <LoadingCardsSkeleton count={3} />
        ) : upcomingBatches.length > 0 ? (
          <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {upcomingBatches.slice(0, 6).map((batch) => (
              <BatchCard key={batch.id} batch={batch} />
            ))}
          </div>
        ) : (
          <EmptyState
            icon={Calendar}
            title="Upcoming batches will be published soon"
            description="New batch schedules are managed directly from the Admin Panel. Request a free demo or enquire to get notified first."
            action={
              <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                Request Batch Notification
              </Button>
            }
          />
        )}

        <div className="mt-16 border-t border-slate-200 pt-14">
          <SectionHeading
            eyebrow="Currently Running"
            title="Ongoing Batches"
            description="Active cohorts currently in progress across our online IT programs."
          />

          {loading ? (
            <LoadingCardsSkeleton count={3} />
          ) : ongoingBatches.length > 0 ? (
            <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
              {ongoingBatches.slice(0, 3).map((batch) => (
                <BatchCard key={batch.id} batch={batch} />
              ))}
            </div>
          ) : (
            <EmptyState
              icon={Clock}
              title="No ongoing batches listed right now"
              description="Active batches published by Admin appear here automatically."
            />
          )}
        </div>
      </section>
    </div>
  );
}