import { useEffect, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import {
  ArrowLeft,
  ArrowRight,
  CheckCircle2,
  CreditCard,
  Loader2,
  Lock,
  ShieldCheck,
  Tag,
} from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import {
  TRAINING_MODE_LABELS,
  calculateEffectivePrice,
  formatINR,
} from '../lib/pricing';
import PageHeader from '../components/common/PageHeader';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';

const MODE_ORDER = ['group_5_10', 'group_2_4', 'one_to_one'];
const GST_RATE = 0.18;

export default function EnrollPage() {
  const { user, profile, loading: authLoading } = useAuth();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();

  const initialCourseSlug = searchParams.get('course') || '';
  const initialMode = searchParams.get('mode') || 'group_5_10';
  const initialBatchId = searchParams.get('batch') || '';

  const [courses, setCourses] = useState([]);
  const [selectedSlug, setSelectedSlug] = useState(initialCourseSlug);
  const [selectedMode, setSelectedMode] = useState(initialMode);
  const [batches, setBatches] = useState([]);
  const [selectedBatchId, setSelectedBatchId] = useState(initialBatchId);
  const [paymentMethod, setPaymentMethod] = useState('UPI / Card / NetBanking (INR)');
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const [alreadyEnrolled, setAlreadyEnrolled] = useState(false);

  useEffect(() => {
    async function loadCourses() {
      if (!isSupabaseConfigured || !supabase) {
        setLoading(false);
        return;
      }

      const { data } = await supabase
        .from('courses')
        .select('id, title, slug, duration_label, level, pricing:course_pricing(*)')
        .eq('is_published', true)
        .eq('is_active', true)
        .order('display_order', { ascending: true });

      const list = data || [];
      setCourses(list);
      if (!initialCourseSlug && list.length > 0) {
        setSelectedSlug(list[0].slug);
      }
      setLoading(false);
    }
    loadCourses();
  }, [initialCourseSlug]);

  const selectedCourse = courses.find((c) => c.slug === selectedSlug) || null;

  useEffect(() => {
    async function loadCourseExtras() {
      if (!selectedCourse || !supabase) {
        setBatches([]);
        setAlreadyEnrolled(false);
        return;
      }

      const { data: batchData } = await supabase
        .from('batches')
        .select('*')
        .eq('course_id', selectedCourse.id)
        .order('start_date', { ascending: true });

      const openBatches = (batchData || []).filter(
        (b) =>
          b.is_published !== false &&
          (!b.status || ['upcoming', 'ongoing', 'active'].includes(String(b.status).toLowerCase()))
      );
      setBatches(openBatches);

      if (user) {
        const { data: existing } = await supabase
          .from('enrollments')
          .select('id, status')
          .eq('student_id', user.id)
          .eq('course_id', selectedCourse.id)
          .maybeSingle();

        setAlreadyEnrolled(Boolean(existing && existing.status !== 'cancelled'));
      } else {
        setAlreadyEnrolled(false);
      }
    }
    loadCourseExtras();
  }, [selectedCourse, user]);

  const rawPricing = (selectedCourse?.pricing || []).find(
    (p) => p.training_mode === selectedMode && p.is_active && p.show_price
  );
  const tier = rawPricing ? calculateEffectivePrice(rawPricing) : null;

  const baseFee = tier ? tier.effectivePrice : 0;
  const gstAmount = Math.round(baseFee * GST_RATE);
  const totalPayable = baseFee + gstAmount;

  const handleConfirmEnrollment = async () => {
    if (!user || !selectedCourse || !supabase) return;
    setSubmitting(true);
    setError('');

    const txRef = `HX-${Date.now().toString().slice(-8)}`;

    const { data: enrollmentRow, error: enrollErr } = await supabase
      .from('enrollments')
      .upsert(
        [
          {
            student_id: user.id,
            course_id: selectedCourse.id,
            batch_id: selectedBatchId || null,
            training_mode: selectedMode,
            status: 'active',
            progress_percent: 0,
            enrolled_at: new Date().toISOString(),
          },
        ],
        { onConflict: 'student_id,course_id' }
      )
      .select()
      .single();

    if (enrollErr) {
      setSubmitting(false);
      setError(enrollErr.message || 'Unable to complete enrollment.');
      return;
    }

    const { error: payErr } = await supabase.from('payments').insert([
      {
        enrollment_id: enrollmentRow.id,
        student_id: user.id,
        course_id: selectedCourse.id,
        training_mode: selectedMode,
        amount_inr: tier ? tier.originalPrice : 0,
        discount_amount_inr: tier ? tier.discountAmount : 0,
        gst_amount_inr: gstAmount,
        total_paid_inr: totalPayable,
        payment_method: paymentMethod,
        transaction_ref: txRef,
        status: 'paid',
        paid_at: new Date().toISOString(),
      },
    ]);

    if (payErr) {
      setSubmitting(false);
      setError(payErr.message || 'Enrollment created, but receipt could not be saved.');
      return;
    }

    if (selectedBatchId) {
      const targetBatch = batches.find((b) => String(b.id) === String(selectedBatchId));
      if (targetBatch && typeof targetBatch.enrolled_count === 'number') {
        await supabase
          .from('batches')
          .update({ enrolled_count: targetBatch.enrolled_count + 1 })
          .eq('id', selectedBatchId);
      }
    }

    setSubmitting(false);
    navigate('/student?enrolled=1');
  };

  const redirectTarget = encodeURIComponent(
    `/enroll?course=${selectedSlug}&mode=${selectedMode}${selectedBatchId ? `&batch=${selectedBatchId}` : ''}`
  );

  return (
    <>
      <PageHeader
        eyebrow="Course Enrollment"
        title="Enroll in a HikeAxis Program"
        description="Review your selected course, training mode, and transparent INR fee breakdown before confirming enrollment."
        breadcrumbs={[
          { label: 'Courses', to: '/courses' },
          { label: 'Enroll' },
        ]}
      />

      <section className="bg-brand-surface/60 py-12">
        <div className="mx-auto max-w-5xl px-4 sm:px-6 lg:px-8">
          {loading || authLoading ? (
            <div className="flex justify-center py-20">
              <Loader2 className="h-8 w-8 animate-spin text-brand-primary" />
            </div>
          ) : (
            <div className="grid gap-8 lg:grid-cols-12">
              <div className="space-y-6 lg:col-span-7">
                <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <h2 className="text-lg font-bold text-brand-navy">1. Select Course &amp; Training Mode</h2>

                  <div className="mt-4 space-y-4">
                    <div>
                      <label className="block text-xs font-semibold text-brand-navy">
                        Course Program
                      </label>
                      <select
                        value={selectedSlug}
                        onChange={(e) => {
                          setSelectedSlug(e.target.value);
                          setSelectedBatchId('');
                        }}
                        className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm font-semibold text-brand-navy"
                      >
                        {courses.map((c) => (
                          <option key={c.id} value={c.slug}>
                            {c.title} ({c.duration_label})
                          </option>
                        ))}
                      </select>
                    </div>

                    <div>
                      <label className="block text-xs font-semibold text-brand-navy">
                        Training Mode
                      </label>
                      <div className="mt-2 grid gap-2.5 sm:grid-cols-3">
                        {MODE_ORDER.map((mode) => {
                          const p = (selectedCourse?.pricing || []).find(
                            (item) => item.training_mode === mode && item.is_active
                          );
                          const calc = p ? calculateEffectivePrice(p) : null;
                          const isSelected = selectedMode === mode;

                          return (
                            <button
                              key={mode}
                              type="button"
                              onClick={() => setSelectedMode(mode)}
                              className={`rounded-xl border p-3 text-left transition-colors ${
                                isSelected
                                  ? 'border-brand-primary bg-brand-light/70'
                                  : 'border-slate-200 bg-white hover:bg-brand-surface'
                              }`}
                            >
                              <span className="block text-xs font-bold text-brand-navy">
                                {TRAINING_MODE_LABELS[mode]}
                              </span>
                              <span className="mt-1 block text-sm font-extrabold text-brand-primary">
                                {calc ? formatINR(calc.effectivePrice) : 'N/A'}
                              </span>
                            </button>
                          );
                        })}
                      </div>
                    </div>

                    {batches.length > 0 && (
                      <div>
                        <label className="block text-xs font-semibold text-brand-navy">
                          Preferred Batch (Optional)
                        </label>
                        <select
                          value={selectedBatchId}
                          onChange={(e) => setSelectedBatchId(e.target.value)}
                          className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy"
                        >
                          <option value="">Assign next available schedule</option>
                          {batches.map((b) => {
                            const label = b.batch_name || b.batch_code;
                            const sched =
                              b.schedule_text ||
                              [b.days_of_week, b.time_slot_ist].filter(Boolean).join(' • ') ||
                              'Scheduled';
                            return (
                              <option key={b.id} value={b.id}>
                                {label} - Starts {b.start_date} ({sched})
                              </option>
                            );
                          })}
                        </select>
                      </div>
                    )}
                  </div>
                </div>

                <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <h2 className="text-lg font-bold text-brand-navy">2. Learner Account &amp; Payment</h2>

                  {!user ? (
                    <div className="mt-4 rounded-xl border border-blue-200 bg-brand-light/60 p-5">
                      <p className="text-sm font-semibold text-brand-navy">
                        Sign in or create your Student Account to complete enrollment
                      </p>
                      <p className="mt-1 text-xs text-brand-muted">
                        Your course selection will be saved automatically when you return.
                      </p>
                      <div className="mt-4 flex flex-wrap gap-3">
                        <Button variant="primary" size="sm" to={`/register?redirect=${redirectTarget}`}>
                          Create Student Account
                        </Button>
                        <Button variant="outline" size="sm" to={`/login?redirect=${redirectTarget}`}>
                          Sign In
                        </Button>
                      </div>
                    </div>
                  ) : alreadyEnrolled ? (
                    <div className="mt-4 rounded-xl border border-emerald-200 bg-emerald-50 p-5">
                      <div className="flex items-center gap-2 text-emerald-900">
                        <CheckCircle2 className="h-5 w-5 text-emerald-600" />
                        <span className="text-sm font-bold">You are already enrolled in this course!</span>
                      </div>
                      <p className="mt-1 text-xs text-emerald-800">
                        Open your Student Dashboard to access syllabus modules, study materials, assignments, and quizzes.
                      </p>
                      <div className="mt-4">
                        <Button variant="primary" size="sm" to="/student">
                          Go to Student Dashboard
                          <ArrowRight className="h-4 w-4" />
                        </Button>
                      </div>
                    </div>
                  ) : (
                    <div className="mt-4 space-y-4">
                      <div className="rounded-xl bg-brand-surface p-3.5 text-xs">
                        <span className="text-brand-muted">Enrolling Learner: </span>
                        <strong className="text-brand-navy">{profile?.full_name || user.email}</strong>{' '}
                        <span className="text-brand-muted">({user.email})</span>
                      </div>

                      <div>
                        <label className="block text-xs font-semibold text-brand-navy">
                          Payment Option
                        </label>
                        <select
                          value={paymentMethod}
                          onChange={(e) => setPaymentMethod(e.target.value)}
                          className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy"
                        >
                          <option value="UPI / Card / NetBanking (INR)">
                            UPI / Debit Card / Credit Card / NetBanking (INR)
                          </option>
                          <option value="Direct Bank Transfer / NEFT">
                            Direct Bank Transfer / NEFT
                          </option>
                        </select>
                      </div>

                      {error && (
                        <div className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-xs text-red-700">
                          {error}
                        </div>
                      )}

                      <Button
                        variant="primary"
                        size="lg"
                        onClick={handleConfirmEnrollment}
                        disabled={submitting || !tier}
                        className="w-full"
                      >
                        {submitting ? (
                          <Loader2 className="h-4 w-4 animate-spin" />
                        ) : (
                          <CreditCard className="h-4 w-4" />
                        )}
                        {submitting
                          ? 'Activating Enrollment...'
                          : `Confirm Enrollment & Pay ${formatINR(totalPayable)}`}
                      </Button>

                      <p className="flex items-center justify-center gap-1.5 text-center text-[11px] text-brand-muted">
                        <Lock className="h-3.5 w-3.5 text-brand-secondary" />
                        Instant LMS access &amp; digital fee receipt generated upon confirmation.
                      </p>
                    </div>
                  )}
                </div>
              </div>

              <aside className="lg:col-span-5">
                <div className="sticky top-24 rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <h2 className="text-base font-bold text-brand-navy">Fee Summary</h2>

                  {selectedCourse && (
                    <div className="mt-4 border-b border-slate-100 pb-4">
                      <Badge variant="blue">{selectedCourse.level}</Badge>
                      <h3 className="mt-2 text-lg font-bold text-brand-navy">{selectedCourse.title}</h3>
                      <p className="mt-1 text-xs text-brand-muted">
                        Duration: {selectedCourse.duration_label} |{' '}
                        {TRAINING_MODE_LABELS[selectedMode]}
                      </p>
                    </div>
                  )}

                  {tier ? (
                    <dl className="mt-4 space-y-2.5 text-sm">
                      <div className="flex justify-between text-brand-muted">
                        <dt>Course Fee</dt>
                        <dd className="font-medium text-brand-navy">{formatINR(tier.originalPrice)}</dd>
                      </div>

                      {tier.isDiscountActive && (
                        <div className="flex justify-between text-emerald-700">
                          <dt className="inline-flex items-center gap-1">
                            <Tag className="h-3.5 w-3.5" />
                            Promotional Discount ({tier.discountPercentage}% OFF)
                          </dt>
                          <dd className="font-semibold">- {formatINR(tier.discountAmount)}</dd>
                        </div>
                      )}

                      <div className="flex justify-between text-brand-muted">
                        <dt>Subtotal</dt>
                        <dd className="font-medium text-brand-navy">{formatINR(baseFee)}</dd>
                      </div>

                      <div className="flex justify-between text-brand-muted">
                        <dt>GST (18%)</dt>
                        <dd className="font-medium text-brand-navy">{formatINR(gstAmount)}</dd>
                      </div>

                      <div className="flex justify-between border-t border-slate-200 pt-3 text-base font-extrabold text-brand-primary">
                        <dt>Total Payable (INR)</dt>
                        <dd>{formatINR(totalPayable)}</dd>
                      </div>
                    </dl>
                  ) : (
                    <p className="mt-4 text-xs text-brand-muted">
                      Pricing for this training mode is not configured yet.
                    </p>
                  )}

                  <div className="mt-6 rounded-xl bg-brand-surface p-4 text-xs text-brand-muted">
                    <div className="flex items-center gap-2 font-semibold text-brand-navy">
                      <ShieldCheck className="h-4 w-4 text-brand-primary" />
                      Included With Your Enrollment
                    </div>
                    <ul className="mt-2 space-y-1 pl-6 list-disc">
                      <li>Live instructor-led sessions &amp; doubt resolution</li>
                      <li>Full syllabus modules, study PDFs &amp; assignments</li>
                      <li>Module quizzes, attendance tracking &amp; certificate</li>
                    </ul>
                  </div>

                  <div className="mt-4 text-center">
                    <Link
                      to="/courses"
                      className="inline-flex items-center gap-1 text-xs font-semibold text-brand-primary hover:underline"
                    >
                      <ArrowLeft className="h-3.5 w-3.5" />
                      Back to All Courses
                    </Link>
                  </div>
                </div>
              </aside>
            </div>
          )}
        </div>
      </section>
    </>
  );
}