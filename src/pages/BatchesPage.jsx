import { useEffect, useMemo, useState } from 'react';
import { Calendar, CalendarCheck, Clock, UserCheck, Users } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import {
  TRAINING_MODE_SHORT_LABELS,
  calculateEffectivePrice,
  formatINR,
} from '../lib/pricing';
import PageHeader from '../components/common/PageHeader';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';
import { EmptyState, ErrorBanner, LoadingCardsSkeleton } from '../components/common/StateViews';

const STATUS_TABS = [
  { key: 'upcoming', label: 'Upcoming Batches' },
  { key: 'ongoing', label: 'Ongoing Batches' },
  { key: 'completed', label: 'Completed Batches' },
];

function getFee(batch) {
  if (batch.fee_override !== null && batch.fee_override !== undefined) {
    return formatINR(batch.fee_override);
  }
  const match = (batch.course?.pricing || []).find(
    (p) => p.training_mode === batch.training_mode && p.is_active && p.show_price
  );
  if (!match) return null;
  const computed = calculateEffectivePrice(match);
  return computed ? formatINR(computed.effectivePrice) : null;
}

export default function BatchesPage({ onOpenDemoModal }) {
  const [batches, setBatches] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [activeTab, setActiveTab] = useState('upcoming');
  const [modeFilter, setModeFilter] = useState('all');

  const fetchBatches = async () => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      setError('Database connection is not configured.');
      return;
    }

    setLoading(true);
    setError(null);

    const { data, error: fetchErr } = await supabase
      .from('batches')
      .select(`
        id,
        batch_name,
        batch_code,
        training_mode,
        start_date,
        end_date,
        days_of_week,
        time_slot_ist,
        schedule_text,
        capacity,
        max_seats,
        enrolled_count,
        trainer_display_name,
        fee_override,
        status,
        is_starting_soon,
        course:courses(
          id,
          title,
          slug,
          pricing:course_pricing(*)
        )
      `)
      .eq('is_published', true)
      .in('status', ['upcoming', 'ongoing', 'completed'])
      .order('start_date', { ascending: true });

    if (fetchErr) {
      setError(fetchErr.message);
    } else {
      setBatches(data || []);
    }
    setLoading(false);
  };

  useEffect(() => {
    fetchBatches();
  }, []);

  const visibleBatches = useMemo(() => {
    return batches.filter((b) => {
      if (b.status !== activeTab) return false;
      if (modeFilter !== 'all' && b.training_mode !== modeFilter) return false;
      return true;
    });
  }, [batches, activeTab, modeFilter]);

  return (
    <>
      <PageHeader
        eyebrow="Training Calendar"
        title="Course Batches & Schedules"
        description="View upcoming, ongoing, and completed online batches across HikeAxis programs."
        breadcrumbs={[{ label: 'Batches' }]}
        actions={
          <Button variant="primary" onClick={onOpenDemoModal}>
            <CalendarCheck className="h-4 w-4" />
            Book a Free Demo
          </Button>
        }
      />

      <section className="bg-white py-12">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          {error && (
            <div className="mb-8">
              <ErrorBanner message={error} onRetry={fetchBatches} />
            </div>
          )}

          <div className="flex flex-col justify-between gap-4 border-b border-slate-200 pb-4 sm:flex-row sm:items-center">
            <div className="flex flex-wrap gap-2" role="tablist">
              {STATUS_TABS.map((tab) => {
                const count = batches.filter((b) => b.status === tab.key).length;
                const isSelected = activeTab === tab.key;
                return (
                  <button
                    key={tab.key}
                    type="button"
                    role="tab"
                    aria-selected={isSelected}
                    onClick={() => setActiveTab(tab.key)}
                    className={`inline-flex items-center gap-2 rounded-lg px-4 py-2 text-sm font-semibold transition-colors ${
                      isSelected
                        ? 'bg-brand-primary text-white'
                        : 'bg-brand-surface text-brand-navy hover:bg-brand-light'
                    }`}
                  >
                    <span>{tab.label}</span>
                    <span
                      className={`rounded-full px-2 py-0.5 text-xs ${
                        isSelected ? 'bg-white/20 text-white' : 'bg-white text-brand-muted'
                      }`}
                    >
                      {count}
                    </span>
                  </button>
                );
              })}
            </div>

            <select
              value={modeFilter}
              onChange={(e) => setModeFilter(e.target.value)}
              aria-label="Filter batches by training mode"
              className="rounded-lg border border-slate-300 bg-white px-3.5 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
            >
              <option value="all">All Training Modes</option>
              <option value="group_5_10">Group Training (5-10)</option>
              <option value="group_2_4">Group Training (3-4)</option>
              <option value="one_to_one">One-to-One Training</option>
            </select>
          </div>

          <div className="mt-8">
            {loading ? (
              <LoadingCardsSkeleton count={3} />
            ) : visibleBatches.length > 0 ? (
              <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
                {visibleBatches.map((batch) => {
                  const capacity = Number(batch.capacity ?? batch.max_seats ?? 0);
                  const enrolled = Number(batch.enrolled_count ?? 0);
                  const seatsLeft = capacity > 0 ? Math.max(0, capacity - enrolled) : null;
                  const fee = getFee(batch);
                  const batchTitle = batch.batch_name || batch.batch_code || 'Batch';
                  const scheduleLabel =
                    batch.schedule_text ||
                    [batch.days_of_week, batch.time_slot_ist].filter(Boolean).join(' • ') ||
                    'Flexible / Scheduled';

                  return (
                    <div
                      key={batch.id}
                      className="flex flex-col justify-between rounded-xl border border-slate-200 bg-white p-6 shadow-card"
                    >
                      <div>
                        <div className="flex items-center justify-between gap-2">
                          <Badge
                            variant={
                              batch.status === 'ongoing'
                                ? 'green'
                                : batch.status === 'completed'
                                ? 'neutral'
                                : 'blue'
                            }
                          >
                            {batch.status.charAt(0).toUpperCase() + batch.status.slice(1)}
                          </Badge>
                          <span className="text-xs font-medium text-brand-muted">
                            {TRAINING_MODE_SHORT_LABELS[batch.training_mode] ||
                              batch.training_mode ||
                              'Group'}
                          </span>
                        </div>

                        <h2 className="mt-3 text-lg font-bold text-brand-navy">
                          {batch.course?.title || batchTitle}
                        </h2>
                        <p className="text-xs font-semibold text-brand-secondary">{batchTitle}</p>

                        <dl className="mt-4 space-y-2 text-xs text-brand-muted">
                          <div className="flex items-center gap-2">
                            <Calendar className="h-3.5 w-3.5 text-brand-secondary" />
                            <span>
                              <strong className="text-brand-navy">Dates:</strong> {batch.start_date}
                              {batch.end_date ? ` to ${batch.end_date}` : ''}
                            </span>
                          </div>
                          <div className="flex items-center gap-2">
                            <Clock className="h-3.5 w-3.5 text-brand-secondary" />
                            <span>
                              <strong className="text-brand-navy">Schedule:</strong> {scheduleLabel}
                            </span>
                          </div>
                          {batch.trainer_display_name && (
                            <div className="flex items-center gap-2">
                              <UserCheck className="h-3.5 w-3.5 text-brand-secondary" />
                              <span>
                                <strong className="text-brand-navy">Trainer:</strong>{' '}
                                {batch.trainer_display_name}
                              </span>
                            </div>
                          )}
                          {batch.status !== 'completed' && (
                            <div className="flex items-center gap-2">
                              <Users className="h-3.5 w-3.5 text-brand-secondary" />
                              <span>
                                <strong className="text-brand-navy">Available Seats:</strong>{' '}
                                {seatsLeft === null
                                  ? 'Open'
                                  : seatsLeft > 0
                                  ? `${seatsLeft} of ${capacity}`
                                  : 'Batch Full'}
                              </span>
                            </div>
                          )}
                        </dl>
                      </div>

                      <div className="mt-6 flex items-center justify-between border-t border-slate-100 pt-4">
                        <div>
                          <span className="block text-[11px] text-brand-muted">Course Fee</span>
                          <span className="text-base font-bold text-brand-primary">
                            {fee || 'See Course Details'}
                          </span>
                        </div>
                        {batch.course?.slug &&
                        batch.status === 'upcoming' &&
                        (seatsLeft === null || seatsLeft > 0) ? (
                          <Button
                            variant="primary"
                            size="sm"
                            to={`/courses/${batch.course.slug}?batch=${batch.id}`}
                          >
                            Enroll Batch
                          </Button>
                        ) : batch.course?.slug ? (
                          <Button variant="outline" size="sm" to={`/courses/${batch.course.slug}`}>
                            View Course
                          </Button>
                        ) : null}
                      </div>
                    </div>
                  );
                })}
              </div>
            ) : (
              <EmptyState
                icon={Calendar}
                title={`No ${activeTab} batches found`}
                description="Published batch schedules from the Admin Dashboard appear here automatically. Request a demo or custom schedule anytime."
                action={
                  <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                    Request Preferred Schedule
                  </Button>
                }
              />
            )}
          </div>
        </div>
      </section>
    </>
  );
}