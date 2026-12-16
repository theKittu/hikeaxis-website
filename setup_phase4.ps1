$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-CodeFile($path, $content) {
    $fullPath = Join-Path (Get-Location) $path
    $dir = Split-Path $fullPath -Parent
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($fullPath, $content.TrimStart("`r", "`n"), $utf8NoBom)
    Write-Host "Updated/Created: $path" -ForegroundColor Green
}

Write-CodeFile "src/pages/EnrollPage.jsx" @'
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

const MODE_ORDER = ['group_5_8', 'group_3_4', 'one_to_one'];
const GST_RATE = 0.18;

export default function EnrollPage() {
  const { user, profile, loading: authLoading } = useAuth();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();

  const initialCourseSlug = searchParams.get('course') || '';
  const initialMode = searchParams.get('mode') || 'group_5_8';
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
        .eq('is_published', true)
        .eq('status', 'upcoming')
        .order('start_date', { ascending: true });

      setBatches(batchData || []);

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
      const targetBatch = batches.find((b) => b.id === selectedBatchId);
      if (targetBatch) {
        await supabase
          .from('batches')
          .update({ enrolled_count: (targetBatch.enrolled_count || 0) + 1 })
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
              {/* Left Configuration Column */}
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
                          Preferred Upcoming Batch (Optional)
                        </label>
                        <select
                          value={selectedBatchId}
                          onChange={(e) => setSelectedBatchId(e.target.value)}
                          className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy"
                        >
                          <option value="">Assign next available schedule</option>
                          {batches.map((b) => (
                            <option key={b.id} value={b.id}>
                              {b.batch_name} - Starts {b.start_date} ({b.schedule_text})
                            </option>
                          ))}
                        </select>
                      </div>
                    )}
                  </div>
                </div>

                {/* Step 2: Account & Checkout */}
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

              {/* Right Fee Summary Column */}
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
'@

Write-CodeFile "src/components/courses/CourseCard.jsx" @'
import { ArrowRight, Clock, Layers } from 'lucide-react';
import { TRAINING_MODE_SHORT_LABELS, formatINR, getStartingCoursePrice } from '../../lib/pricing';
import Badge from '../common/Badge';
import Button from '../common/Button';

export default function CourseCard({ course }) {
  const startingPrice = getStartingCoursePrice(course.pricing || []);
  const activeModes = (course.pricing || [])
    .filter((p) => p.is_active)
    .map((p) => TRAINING_MODE_SHORT_LABELS[p.training_mode] || p.training_mode);

  return (
    <article className="flex h-full flex-col justify-between rounded-xl border border-slate-200 bg-white shadow-card transition-shadow hover:shadow-md">
      <div>
        <div className="relative h-44 w-full overflow-hidden rounded-t-xl bg-gradient-to-br from-brand-primary to-brand-secondary">
          {course.image_url ? (
            <img
              src={course.image_url}
              alt={course.title}
              className="h-full w-full object-cover"
              loading="lazy"
            />
          ) : (
            <div className="flex h-full flex-col justify-between p-5 text-white">
              <span className="text-xs font-semibold uppercase tracking-wider text-blue-100">
                {course.category?.name || 'IT Training Program'}
              </span>
              <p className="line-clamp-2 text-lg font-bold leading-snug">{course.title}</p>
            </div>
          )}

          {startingPrice?.isDiscountActive && (
            <div className="absolute right-3 top-3">
              <Badge variant="green" className="shadow-sm">
                {startingPrice.discountPercentage}% OFF
              </Badge>
            </div>
          )}
        </div>

        <div className="p-5">
          <div className="flex flex-wrap items-center gap-2">
            {course.category?.name && <Badge variant="blue">{course.category.name}</Badge>}
            <Badge variant="neutral">{course.level}</Badge>
          </div>

          <h3 className="mt-3 text-lg font-bold text-brand-navy line-clamp-2">{course.title}</h3>
          <p className="mt-2 text-sm leading-relaxed text-brand-muted line-clamp-3">
            {course.short_description}
          </p>

          <div className="mt-4 space-y-1.5 border-t border-slate-100 pt-3 text-xs text-brand-muted">
            <div className="flex items-center gap-2">
              <Clock className="h-3.5 w-3.5 text-brand-secondary" />
              <span>Duration: {course.duration_label}</span>
            </div>
            <div className="flex items-center gap-2">
              <Layers className="h-3.5 w-3.5 text-brand-secondary" />
              <span>
                Modes:{' '}
                {activeModes.length > 0
                  ? activeModes.join(' | ')
                  : 'One-to-One | Group (3-4) | Group (5-8)'}
              </span>
            </div>
          </div>
        </div>
      </div>

      <div className="border-t border-slate-100 px-5 pb-5 pt-4">
        {startingPrice ? (
          <div className="mb-4 rounded-lg bg-brand-surface px-3.5 py-2.5">
            <span className="block text-[11px] font-medium text-brand-muted">
              Starting from ({TRAINING_MODE_SHORT_LABELS[startingPrice.trainingMode]})
            </span>
            <div className="mt-0.5 flex items-baseline gap-2">
              <span className="text-lg font-bold text-brand-primary">
                {formatINR(startingPrice.effectivePrice)}
              </span>
              {startingPrice.isDiscountActive && (
                <span className="text-xs text-brand-muted line-through">
                  {formatINR(startingPrice.originalPrice)}
                </span>
              )}
            </div>
          </div>
        ) : (
          <div className="mb-4 rounded-lg bg-brand-surface px-3.5 py-2.5 text-xs text-brand-muted">
            Contact team or book a demo for batch fee details
          </div>
        )}

        <div className="grid grid-cols-2 gap-2.5">
          <Button variant="outline" size="sm" to={`/courses/${course.slug}`} className="w-full">
            View Details
          </Button>
          <Button
            variant="primary"
            size="sm"
            to={`/enroll?course=${course.slug}&mode=${startingPrice?.trainingMode || 'group_5_8'}`}
            className="w-full"
          >
            Enroll Now
            <ArrowRight className="h-3.5 w-3.5" />
          </Button>
        </div>
      </div>
    </article>
  );
}
'@

Write-CodeFile "src/pages/auth/RegisterPage.jsx" @'
import { useState } from 'react';
import { Link, Navigate, useSearchParams } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { CheckCircle2, Eye, EyeOff, Loader2, MailCheck, UserPlus } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

const registerSchema = z
  .object({
    full_name: z.string().trim().min(2, 'Please enter your full name.'),
    email: z.string().trim().email('Please enter a valid email address.'),
    phone: z
      .string()
      .trim()
      .min(10, 'Please enter a valid 10-digit phone number.')
      .max(18, 'Phone number is too long.'),
    password: z
      .string()
      .min(8, 'Password must be at least 8 characters long.')
      .regex(/[A-Za-z]/, 'Password must include at least one letter.')
      .regex(/[0-9]/, 'Password must include at least one number.'),
    confirm_password: z.string(),
  })
  .refine((data) => data.password === data.confirm_password, {
    message: 'Passwords do not match.',
    path: ['confirm_password'],
  });

export default function RegisterPage() {
  const { user, signUpStudent, resendVerificationEmail, getPrimaryDashboardPath } = useAuth();
  const [searchParams] = useSearchParams();
  const redirectParam = searchParams.get('redirect') || '';
  const courseSlug = searchParams.get('course') || '';
  const modeParam = searchParams.get('mode') || '';

  const [showPassword, setShowPassword] = useState(false);
  const [serverError, setServerError] = useState('');
  const [registeredEmail, setRegisteredEmail] = useState('');
  const [needsEmailVerification, setNeedsEmailVerification] = useState(false);
  const [resendMessage, setResendMessage] = useState('');

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm({
    resolver: zodResolver(registerSchema),
  });

  if (user && !needsEmailVerification) {
    const fallbackCourseRedirect = courseSlug
      ? `/enroll?course=${courseSlug}${modeParam ? `&mode=${modeParam}` : ''}`
      : '';
    return <Navigate to={redirectParam || fallbackCourseRedirect || getPrimaryDashboardPath()} replace />;
  }

  const onSubmit = async (values) => {
    setServerError('');
    setResendMessage('');

    const { data, error } = await signUpStudent({
      fullName: values.full_name,
      email: values.email,
      phone: values.phone,
      password: values.password,
    });

    if (error) {
      setServerError(error.message || 'Unable to create student account. Please try again.');
      return;
    }

    setRegisteredEmail(values.email);
    if (!data?.session) {
      setNeedsEmailVerification(true);
    }
  };

  const handleResend = async () => {
    if (!registeredEmail) return;
    setResendMessage('');
    const { error } = await resendVerificationEmail(registeredEmail);
    if (error) {
      setResendMessage(error.message);
    } else {
      setResendMessage('Verification email resent. Please check your inbox and spam folder.');
    }
  };

  return (
    <section className="bg-brand-surface/70 py-14 sm:py-20">
      <div className="mx-auto max-w-md px-4 sm:px-6">
        <div className="rounded-2xl border border-slate-200 bg-white p-7 shadow-card sm:p-8">
          <div className="text-center">
            <Badge variant="blue">Student Portal</Badge>
            <h1 className="mt-3 text-2xl font-extrabold text-brand-navy">
              Create Your Student Account
            </h1>
            <p className="mt-1.5 text-sm text-brand-muted">
              Register to enroll in courses, access study materials, and track your learning progress.
            </p>
          </div>

          {needsEmailVerification ? (
            <div className="mt-6 rounded-xl border border-emerald-200 bg-emerald-50 p-6 text-center">
              <MailCheck className="mx-auto h-10 w-10 text-emerald-600" />
              <h2 className="mt-3 text-base font-bold text-emerald-950">Verify Your Email Address</h2>
              <p className="mt-2 text-sm text-emerald-800">
                We sent a confirmation link to <strong>{registeredEmail}</strong>. Please click the link in your email to activate your student account, then sign in.
              </p>

              {resendMessage && (
                <p className="mt-3 text-xs font-medium text-brand-primary">{resendMessage}</p>
              )}

              <div className="mt-5 flex flex-col gap-2.5">
                <Button variant="primary" to="/login" className="w-full">
                  Proceed to Login
                </Button>
                <Button variant="outline" size="sm" onClick={handleResend} className="w-full">
                  Resend Verification Email
                </Button>
              </div>
            </div>
          ) : (
            <form onSubmit={handleSubmit(onSubmit)} className="mt-6 space-y-4" noValidate>
              {serverError && (
                <div className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
                  {serverError}
                </div>
              )}

              <div>
                <label htmlFor="reg-name" className="block text-sm font-medium text-brand-navy">
                  Full Name <span className="text-red-600">*</span>
                </label>
                <input
                  id="reg-name"
                  type="text"
                  autoComplete="name"
                  {...register('full_name')}
                  placeholder="Enter your full name"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy"
                />
                {errors.full_name && (
                  <p className="mt-1 text-xs text-red-600">{errors.full_name.message}</p>
                )}
              </div>

              <div>
                <label htmlFor="reg-email" className="block text-sm font-medium text-brand-navy">
                  Email Address <span className="text-red-600">*</span>
                </label>
                <input
                  id="reg-email"
                  type="email"
                  autoComplete="email"
                  {...register('email')}
                  placeholder="you@example.com"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy"
                />
                {errors.email && (
                  <p className="mt-1 text-xs text-red-600">{errors.email.message}</p>
                )}
              </div>

              <div>
                <label htmlFor="reg-phone" className="block text-sm font-medium text-brand-navy">
                  Phone Number <span className="text-red-600">*</span>
                </label>
                <input
                  id="reg-phone"
                  type="tel"
                  autoComplete="tel"
                  {...register('phone')}
                  placeholder="+91 98765 43210"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy"
                />
                {errors.phone && (
                  <p className="mt-1 text-xs text-red-600">{errors.phone.message}</p>
                )}
              </div>

              <div>
                <label htmlFor="reg-pass" className="block text-sm font-medium text-brand-navy">
                  Password <span className="text-red-600">*</span>
                </label>
                <div className="relative mt-1">
                  <input
                    id="reg-pass"
                    type={showPassword ? 'text' : 'password'}
                    autoComplete="new-password"
                    {...register('password')}
                    placeholder="At least 8 characters with letters & numbers"
                    className="block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 pr-10 text-sm text-brand-navy"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword((p) => !p)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-brand-muted hover:text-brand-navy"
                  >
                    {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                  </button>
                </div>
                {errors.password && (
                  <p className="mt-1 text-xs text-red-600">{errors.password.message}</p>
                )}
              </div>

              <div>
                <label htmlFor="reg-confirm" className="block text-sm font-medium text-brand-navy">
                  Confirm Password <span className="text-red-600">*</span>
                </label>
                <input
                  id="reg-confirm"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="new-password"
                  {...register('confirm_password')}
                  placeholder="Re-enter your password"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy"
                />
                {errors.confirm_password && (
                  <p className="mt-1 text-xs text-red-600">{errors.confirm_password.message}</p>
                )}
              </div>

              <div className="flex items-start gap-2 rounded-lg bg-brand-surface p-3 text-xs text-brand-muted">
                <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                <span>
                  Public registration creates a <strong>Student</strong> account.
                </span>
              </div>

              <Button type="submit" variant="primary" size="lg" disabled={isSubmitting} className="w-full">
                {isSubmitting ? (
                  <Loader2 className="h-4 w-4 animate-spin" />
                ) : (
                  <UserPlus className="h-4 w-4" />
                )}
                {isSubmitting ? 'Creating Account...' : 'Register as Student'}
              </Button>
            </form>
          )}

          <p className="mt-6 text-center text-sm text-brand-muted">
            Already have an account?{' '}
            <Link
              to={redirectParam ? `/login?redirect=${encodeURIComponent(redirectParam)}` : '/login'}
              className="font-semibold text-brand-primary hover:underline"
            >
              Sign in here
            </Link>
          </p>
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/pages/student/StudentDashboardPage.jsx" @'
import { useCallback, useEffect, useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import {
  Award,
  BookOpen,
  CalendarCheck,
  CheckCircle2,
  ClipboardCheck,
  CreditCard,
  FileText,
  HelpCircle,
  LogOut,
  Plus,
  Printer,
  Send,
} from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import { supabase } from '../../lib/supabase';
import { TRAINING_MODE_LABELS, formatINR } from '../../lib/pricing';
import PageHeader from '../../components/common/PageHeader';
import Badge from '../../components/common/Badge';
import Button from '../../components/common/Button';
import PublicPdfModal from '../../components/courses/PublicPdfModal';

const STUDENT_TABS = [
  { key: 'courses', label: 'My Courses & Syllabus', icon: BookOpen },
  { key: 'assignments', label: 'Assignments', icon: ClipboardCheck },
  { key: 'quizzes', label: 'Quizzes', icon: HelpCircle },
  { key: 'attendance', label: 'Attendance', icon: CalendarCheck },
  { key: 'certificates', label: 'Certificates', icon: Award },
  { key: 'payments', label: 'Payments & Receipts', icon: CreditCard },
];

export default function StudentDashboardPage() {
  const { user, profile, signOut } = useAuth();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const justEnrolled = searchParams.get('enrolled') === '1';

  const [activeTab, setActiveTab] = useState('courses');
  const [enrollments, setEnrollments] = useState([]);
  const [modulesByCourse, setModulesByCourse] = useState({});
  const [docsByCourse, setDocsByCourse] = useState({});
  const [completedLessonIds, setCompletedLessonIds] = useState(new Set());
  const [assignments, setAssignments] = useState([]);
  const [submissionsMap, setSubmissionsMap] = useState({});
  const [submissionDrafts, setSubmissionDrafts] = useState({});
  const [quizzes, setQuizzes] = useState([]);
  const [quizAttempts, setQuizAttempts] = useState([]);
  const [activeQuiz, setActiveQuiz] = useState(null);
  const [quizAnswers, setQuizAnswers] = useState({});
  const [attendance, setAttendance] = useState([]);
  const [certificates, setCertificates] = useState([]);
  const [payments, setPayments] = useState([]);
  const [activePdf, setActivePdf] = useState(null);
  const [statusBanner, setStatusBanner] = useState(
    justEnrolled ? 'Enrollment confirmed! Your course is now active below.' : ''
  );

  const loadStudentPortal = useCallback(async () => {
    if (!user || !supabase) return;

    const [enrRes, progRes, subRes, attQuizRes, attendRes, certRes, payRes] = await Promise.all([
      supabase
        .from('enrollments')
        .select('*, course:courses(*, category:course_categories(name)), batch:batches(*)')
        .eq('student_id', user.id)
        .order('enrolled_at', { ascending: false }),
      supabase.from('student_lesson_progress').select('lesson_id, course_id').eq('student_id', user.id),
      supabase.from('assignment_submissions').select('*').eq('student_id', user.id),
      supabase
        .from('quiz_attempts')
        .select('*, quiz:quizzes(title)')
        .eq('student_id', user.id)
        .order('submitted_at', { ascending: false }),
      supabase
        .from('attendance_records')
        .select('*, course:courses(title)')
        .eq('student_id', user.id)
        .order('session_date', { ascending: false }),
      supabase
        .from('certificates')
        .select('*, course:courses(title, duration_label)')
        .eq('student_id', user.id)
        .eq('is_revoked', false),
      supabase
        .from('payments')
        .select('*, course:courses(title)')
        .eq('student_id', user.id)
        .order('paid_at', { ascending: false }),
    ]);

    const enrList = enrRes.data || [];
    setEnrollments(enrList);
    setCompletedLessonIds(new Set((progRes.data || []).map((r) => r.lesson_id)));

    const subObj = {};
    (subRes.data || []).forEach((s) => {
      subObj[s.assignment_id] = s;
    });
    setSubmissionsMap(subObj);
    setQuizAttempts(attQuizRes.data || []);
    setAttendance(attendRes.data || []);
    setCertificates(certRes.data || []);
    setPayments(payRes.data || []);

    const courseIds = enrList.map((e) => e.course_id).filter(Boolean);
    if (courseIds.length > 0) {
      const [modRes, docRes, assignRes, quizRes] = await Promise.all([
        supabase
          .from('course_modules')
          .select('*, lessons:course_lessons(*)')
          .in('course_id', courseIds)
          .order('display_order', { ascending: true }),
        supabase
          .from('course_documents')
          .select('*')
          .in('course_id', courseIds)
          .eq('is_published', true),
        supabase
          .from('assignments')
          .select('*, course:courses(title)')
          .in('course_id', courseIds)
          .eq('is_published', true)
          .order('created_at', { ascending: false }),
        supabase
          .from('quizzes')
          .select('*, course:courses(title)')
          .in('course_id', courseIds)
          .eq('is_published', true),
      ]);

      const modGrouped = {};
      (modRes.data || []).forEach((m) => {
        if (!modGrouped[m.course_id]) modGrouped[m.course_id] = [];
        modGrouped[m.course_id].push({
          ...m,
          lessons: (m.lessons || []).sort((a, b) => a.display_order - b.display_order),
        });
      });
      setModulesByCourse(modGrouped);

      const docGrouped = {};
      (docRes.data || []).forEach((d) => {
        if (!docGrouped[d.course_id]) docGrouped[d.course_id] = [];
        docGrouped[d.course_id].push(d);
      });
      setDocsByCourse(docGrouped);

      setAssignments(assignRes.data || []);
      setQuizzes(quizRes.data || []);
    }
  }, [user]);

  useEffect(() => {
    loadStudentPortal();
  }, [loadStudentPortal]);

  const toggleLessonComplete = async (courseId, lessonId, totalLessonsInCourse) => {
    if (!user || !supabase) return;
    const isDone = completedLessonIds.has(lessonId);
    const nextSet = new Set(completedLessonIds);

    if (isDone) {
      nextSet.delete(lessonId);
      await supabase
        .from('student_lesson_progress')
        .delete()
        .eq('student_id', user.id)
        .eq('lesson_id', lessonId);
    } else {
      nextSet.add(lessonId);
      await supabase
        .from('student_lesson_progress')
        .insert([{ student_id: user.id, course_id: courseId, lesson_id: lessonId }]);
    }

    setCompletedLessonIds(nextSet);

    if (totalLessonsInCourse > 0) {
      const courseModules = modulesByCourse[courseId] || [];
      const allLessonIds = courseModules.flatMap((m) => m.lessons.map((l) => l.id));
      const completedCount = allLessonIds.filter((id) => nextSet.has(id)).length;
      const pct = Math.round((completedCount / totalLessonsInCourse) * 100);
      await supabase
        .from('enrollments')
        .update({ progress_percent: pct })
        .eq('student_id', user.id)
        .eq('course_id', courseId);
      loadStudentPortal();
    }
  };

  const handleSubmitAssignment = async (assignmentId) => {
    const draft = submissionDrafts[assignmentId] || {};
    if (!draft.url?.trim() && !draft.notes?.trim()) return;

    await supabase.from('assignment_submissions').upsert(
      [
        {
          assignment_id: assignmentId,
          student_id: user.id,
          submission_url: draft.url?.trim() || null,
          submission_notes: draft.notes?.trim() || null,
          status: 'submitted',
          submitted_at: new Date().toISOString(),
        },
      ],
      { onConflict: 'assignment_id,student_id' }
    );

    setStatusBanner('Assignment submitted for trainer evaluation.');
    loadStudentPortal();
  };

  const handleSubmitQuiz = async () => {
    if (!activeQuiz || !user) return;
    const questions = Array.isArray(activeQuiz.questions) ? activeQuiz.questions : [];
    if (questions.length === 0) return;

    let correct = 0;
    questions.forEach((q, idx) => {
      if (Number(quizAnswers[idx]) === Number(q.correct_index)) {
        correct += 1;
      }
    });

    const scorePercent = Math.round((correct / questions.length) * 100);
    const passed = scorePercent >= (activeQuiz.passing_score_percent || 60);

    await supabase.from('quiz_attempts').insert([
      {
        quiz_id: activeQuiz.id,
        student_id: user.id,
        answers: quizAnswers,
        score_percent: scorePercent,
        passed,
        submitted_at: new Date().toISOString(),
      },
    ]);

    setActiveQuiz(null);
    setQuizAnswers({});
    setStatusBanner(`Quiz submitted! Your score: ${scorePercent}% (${passed ? 'Passed' : 'Review & Retry'}).`);
    loadStudentPortal();
  };

  const handleLogout = async () => {
    await signOut();
    navigate('/');
  };

  const presentCount = attendance.filter((a) => a.status === 'present').length;
  const attendancePct =
    attendance.length > 0 ? Math.round((presentCount / attendance.length) * 100) : null;

  return (
    <>
      <PageHeader
        eyebrow="Student Learning Portal"
        title={`Welcome, ${profile?.full_name || user?.email}`}
        description="Access your enrolled courses, syllabus lessons, study PDFs, assignments, quizzes, attendance, and completion certificates."
        breadcrumbs={[{ label: 'Student Dashboard' }]}
        actions={
          <>
            <Button variant="primary" size="sm" to="/enroll">
              <Plus className="h-4 w-4" />
              Enroll in Another Course
            </Button>
            <Button variant="outline" size="sm" onClick={handleLogout}>
              <LogOut className="h-4 w-4" />
              Logout
            </Button>
          </>
        }
      />

      <section className="bg-brand-surface/50 py-10">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          {statusBanner && (
            <div className="mb-6 flex items-center justify-between gap-3 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-900">
              <div className="flex items-center gap-2">
                <CheckCircle2 className="h-4 w-4 text-emerald-600" />
                <span>{statusBanner}</span>
              </div>
              <button
                type="button"
                onClick={() => setStatusBanner('')}
                className="text-xs font-bold text-emerald-800 hover:underline"
              >
                Dismiss
              </button>
            </div>
          )}

          {/* Student Summary Metrics */}
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <span className="text-xs font-medium text-brand-muted">Enrolled Courses</span>
              <p className="mt-1.5 text-2xl font-extrabold text-brand-navy">{enrollments.length}</p>
            </div>
            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <span className="text-xs font-medium text-brand-muted">Assignments</span>
              <p className="mt-1.5 text-2xl font-extrabold text-brand-navy">
                {Object.keys(submissionsMap).length} / {assignments.length}
              </p>
            </div>
            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <span className="text-xs font-medium text-brand-muted">Session Attendance</span>
              <p className="mt-1.5 text-2xl font-extrabold text-brand-primary">
                {attendancePct !== null ? `${attendancePct}%` : 'No sessions yet'}
              </p>
            </div>
            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <span className="text-xs font-medium text-brand-muted">Certificates Earned</span>
              <p className="mt-1.5 text-2xl font-extrabold text-brand-navy">{certificates.length}</p>
            </div>
          </div>

          {/* Dashboard Navigation Tabs */}
          <div className="mt-8 flex flex-wrap gap-2 border-b border-slate-200 pb-4">
            {STUDENT_TABS.map((tab) => {
              const Icon = tab.icon;
              const isSelected = activeTab === tab.key;
              return (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => setActiveTab(tab.key)}
                  className={`inline-flex items-center gap-2 rounded-xl px-4 py-2 text-xs font-semibold sm:text-sm ${
                    isSelected
                      ? 'bg-brand-primary text-white shadow-xs'
                      : 'bg-white text-brand-navy hover:bg-brand-light'
                  }`}
                >
                  <Icon className="h-4 w-4" />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>

          {/* TAB 1: MY COURSES & SYLLABUS */}
          {activeTab === 'courses' && (
            <div className="mt-8 space-y-6">
              {enrollments.length === 0 ? (
                <div className="rounded-2xl border border-slate-200 bg-white p-10 text-center shadow-card">
                  <BookOpen className="mx-auto h-10 w-10 text-brand-secondary" />
                  <h2 className="mt-3 text-lg font-bold text-brand-navy">No Active Course Enrollments Yet</h2>
                  <p className="mt-1 text-sm text-brand-muted">
                    Browse HikeAxis courses and select your preferred training tier to begin learning.
                  </p>
                  <div className="mt-5 flex justify-center gap-3">
                    <Button variant="primary" to="/courses">
                      Explore Courses
                    </Button>
                    <Button variant="outline" to="/enroll">
                      Quick Enroll
                    </Button>
                  </div>
                </div>
              ) : (
                enrollments.map((enr) => {
                  const courseMods = modulesByCourse[enr.course_id] || [];
                  const courseDocs = docsByCourse[enr.course_id] || [];
                  const totalLessons = courseMods.reduce((acc, m) => acc + m.lessons.length, 0);

                  return (
                    <div key={enr.id} className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                      <div className="flex flex-wrap items-start justify-between gap-4 border-b border-slate-100 pb-4">
                        <div>
                          <div className="flex flex-wrap items-center gap-2">
                            <Badge variant={enr.status === 'completed' ? 'green' : 'blue'}>
                              {enr.status.toUpperCase()}
                            </Badge>
                            <span className="text-xs font-semibold text-brand-secondary">
                              {TRAINING_MODE_LABELS[enr.training_mode] || enr.training_mode}
                            </span>
                          </div>
                          <h2 className="mt-2 text-xl font-bold text-brand-navy">
                            {enr.course?.title}
                          </h2>
                          {enr.batch && (
                            <p className="mt-1 text-xs text-brand-muted">
                              Batch: <strong>{enr.batch.batch_name}</strong> ({enr.batch.schedule_text})
                            </p>
                          )}
                        </div>

                        <div className="w-full sm:w-56">
                          <div className="flex justify-between text-xs font-semibold text-brand-navy">
                            <span>Course Progress</span>
                            <span>{enr.progress_percent}%</span>
                          </div>
                          <div className="mt-1.5 h-2.5 w-full overflow-hidden rounded-full bg-slate-100">
                            <div
                              className="h-full rounded-full bg-brand-primary transition-all"
                              style={{ width: `${enr.progress_percent}%` }}
                            />
                          </div>
                        </div>
                      </div>

                      {/* Study Materials / PDFs */}
                      {courseDocs.length > 0 && (
                        <div className="mt-4">
                          <h3 className="text-xs font-bold uppercase tracking-wider text-brand-secondary">
                            Study Materials &amp; Syllabus PDFs
                          </h3>
                          <div className="mt-2 flex flex-wrap gap-2">
                            {courseDocs.map((doc) => (
                              <button
                                key={doc.id}
                                type="button"
                                onClick={() => setActivePdf(doc)}
                                className="inline-flex items-center gap-2 rounded-lg border border-slate-200 bg-brand-surface px-3 py-2 text-xs font-semibold text-brand-navy hover:bg-brand-light"
                              >
                                <FileText className="h-4 w-4 text-brand-primary" />
                                <span>{doc.title}</span>
                              </button>
                            ))}
                          </div>
                        </div>
                      )}

                      {/* Syllabus Modules & Lesson Checklist */}
                      <div className="mt-5">
                        <h3 className="text-xs font-bold uppercase tracking-wider text-brand-secondary">
                          Syllabus Modules &amp; Lesson Checklist
                        </h3>
                        {courseMods.length > 0 ? (
                          <div className="mt-3 space-y-3">
                            {courseMods.map((mod, mIdx) => (
                              <div key={mod.id} className="rounded-xl border border-slate-200 bg-brand-surface/50 p-4">
                                <h4 className="text-sm font-bold text-brand-navy">
                                  Module {mIdx + 1}: {mod.title}
                                </h4>
                                {mod.lessons.length > 0 && (
                                  <ul className="mt-2.5 space-y-1.5">
                                    {mod.lessons.map((les) => {
                                      const checked = completedLessonIds.has(les.id);
                                      return (
                                        <li key={les.id}>
                                          <label className="flex cursor-pointer items-center justify-between rounded-lg bg-white px-3 py-2 text-xs hover:bg-brand-light/40">
                                            <span className="flex items-center gap-2.5">
                                              <input
                                                type="checkbox"
                                                checked={checked}
                                                onChange={() =>
                                                  toggleLessonComplete(enr.course_id, les.id, totalLessons)
                                                }
                                                className="h-4 w-4 rounded border-slate-300 text-brand-primary"
                                              />
                                              <span
                                                className={
                                                  checked
                                                    ? 'line-through text-brand-muted'
                                                    : 'font-medium text-brand-navy'
                                                }
                                              >
                                                {les.title}
                                              </span>
                                            </span>
                                            {les.duration_minutes && (
                                              <span className="text-brand-muted">
                                                {les.duration_minutes} mins
                                              </span>
                                            )}
                                          </label>
                                        </li>
                                      );
                                    })}
                                  </ul>
                                )}
                              </div>
                            ))}
                          </div>
                        ) : (
                          <p className="mt-2 text-xs text-brand-muted">
                            Live session topics and module checklists added by your instructor will appear here.
                          </p>
                        )}
                      </div>
                    </div>
                  );
                })
              )}
            </div>
          )}

          {/* TAB 2: ASSIGNMENTS */}
          {activeTab === 'assignments' && (
            <div className="mt-8 space-y-4">
              {assignments.length === 0 ? (
                <div className="rounded-2xl border border-slate-200 bg-white p-8 text-center text-sm text-brand-muted">
                  No assignments posted for your enrolled courses yet.
                </div>
              ) : (
                assignments.map((asg) => {
                  const sub = submissionsMap[asg.id];
                  const draft = submissionDrafts[asg.id] || {
                    url: sub?.submission_url || '',
                    notes: sub?.submission_notes || '',
                  };
                  return (
                    <div key={asg.id} className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                      <div className="flex flex-wrap items-center justify-between gap-2">
                        <div>
                          <span className="text-xs font-semibold text-brand-secondary">
                            {asg.course?.title}
                          </span>
                          <h3 className="text-lg font-bold text-brand-navy">{asg.title}</h3>
                        </div>
                        <Badge variant={sub?.status === 'graded' ? 'green' : sub ? 'blue' : 'neutral'}>
                          {sub ? sub.status.toUpperCase() : 'PENDING SUBMISSION'}
                        </Badge>
                      </div>
                      {asg.description && (
                        <p className="mt-2 text-sm text-brand-muted">{asg.description}</p>
                      )}
                      {sub?.status === 'graded' && (
                        <div className="mt-3 rounded-xl bg-emerald-50 p-3.5 text-xs text-emerald-900">
                          <strong>Score:</strong> {sub.marks_obtained} / {asg.max_marks}
                          {sub.trainer_feedback && (
                            <p className="mt-1">
                              <strong>Trainer Feedback:</strong> {sub.trainer_feedback}
                            </p>
                          )}
                        </div>
                      )}
                      <div className="mt-4 grid gap-3 sm:grid-cols-12">
                        <input
                          type="url"
                          value={draft.url}
                          onChange={(e) =>
                            setSubmissionDrafts((prev) => ({
                              ...prev,
                              [asg.id]: { ...draft, url: e.target.value },
                            }))
                          }
                          placeholder="Submission link (Google Drive, GitHub, Figma, etc.)"
                          className="rounded-lg border border-slate-300 px-3 py-2 text-xs sm:col-span-5"
                        />
                        <input
                          type="text"
                          value={draft.notes}
                          onChange={(e) =>
                            setSubmissionDrafts((prev) => ({
                              ...prev,
                              [asg.id]: { ...draft, notes: e.target.value },
                            }))
                          }
                          placeholder="Notes for your trainer..."
                          className="rounded-lg border border-slate-300 px-3 py-2 text-xs sm:col-span-5"
                        />
                        <Button
                          variant="primary"
                          size="sm"
                          onClick={() => handleSubmitAssignment(asg.id)}
                          className="sm:col-span-2"
                        >
                          <Send className="h-3.5 w-3.5" />
                          Submit
                        </Button>
                      </div>
                    </div>
                  );
                })
              )}
            </div>
          )}

          {/* TAB 3: QUIZZES */}
          {activeTab === 'quizzes' && (
            <div className="mt-8 space-y-6">
              {activeQuiz ? (
                <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <h3 className="text-lg font-bold text-brand-navy">{activeQuiz.title}</h3>
                  <div className="mt-4 space-y-5">
                    {(activeQuiz.questions || []).map((q, qIdx) => (
                      <div key={qIdx} className="rounded-xl bg-brand-surface p-4">
                        <p className="text-sm font-bold text-brand-navy">
                          {qIdx + 1}. {q.question}
                        </p>
                        <div className="mt-2.5 space-y-2">
                          {(q.options || []).map((opt, oIdx) => (
                            <label key={oIdx} className="flex items-center gap-2 text-xs text-brand-navy">
                              <input
                                type="radio"
                                name={`q-${qIdx}`}
                                checked={Number(quizAnswers[qIdx]) === oIdx}
                                onChange={() =>
                                  setQuizAnswers((prev) => ({ ...prev, [qIdx]: oIdx }))
                                }
                              />
                              <span>{opt}</span>
                            </label>
                          ))}
                        </div>
                      </div>
                    ))}
                  </div>
                  <div className="mt-5 flex gap-3">
                    <Button variant="primary" size="sm" onClick={handleSubmitQuiz}>
                      Submit Quiz
                    </Button>
                    <Button variant="ghost" size="sm" onClick={() => setActiveQuiz(null)}>
                      Cancel
                    </Button>
                  </div>
                </div>
              ) : quizzes.length === 0 ? (
                <div className="rounded-2xl border border-slate-200 bg-white p-8 text-center text-sm text-brand-muted">
                  No quizzes published for your enrolled courses yet.
                </div>
              ) : (
                <div className="grid gap-4 sm:grid-cols-2">
                  {quizzes.map((qz) => (
                    <div key={qz.id} className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                      <span className="text-xs font-semibold text-brand-secondary">{qz.course?.title}</span>
                      <h3 className="mt-1 text-lg font-bold text-brand-navy">{qz.title}</h3>
                      <p className="mt-1 text-xs text-brand-muted">
                        Passing Score: {qz.passing_score_percent}% | Duration: {qz.duration_minutes} mins
                      </p>
                      <div className="mt-4">
                        <Button
                          variant="primary"
                          size="sm"
                          onClick={() => {
                            setQuizAnswers({});
                            setActiveQuiz(qz);
                          }}
                        >
                          Start Quiz
                        </Button>
                      </div>
                    </div>
                  ))}
                </div>
              )}

              {quizAttempts.length > 0 && (
                <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <h3 className="text-base font-bold text-brand-navy">Past Quiz Attempts</h3>
                  <ul className="mt-3 divide-y divide-slate-100 text-xs">
                    {quizAttempts.map((att) => (
                      <li key={att.id} className="flex items-center justify-between py-2.5">
                        <span className="font-semibold text-brand-navy">{att.quiz?.title}</span>
                        <Badge variant={att.passed ? 'green' : 'neutral'}>
                          {att.score_percent}% - {att.passed ? 'PASSED' : 'RETRY'}
                        </Badge>
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </div>
          )}

          {/* TAB 4: ATTENDANCE */}
          {activeTab === 'attendance' && (
            <div className="mt-8 rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
              <h2 className="text-lg font-bold text-brand-navy">Session Attendance Log</h2>
              {attendance.length === 0 ? (
                <p className="mt-3 text-sm text-brand-muted">
                  Your live class attendance records will appear here once sessions begin.
                </p>
              ) : (
                <div className="mt-4 overflow-x-auto">
                  <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
                    <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
                      <tr>
                        <th className="px-4 py-3">Date</th>
                        <th className="px-4 py-3">Course</th>
                        <th className="px-4 py-3">Session Topic</th>
                        <th className="px-4 py-3">Status</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-200">
                      {attendance.map((rec) => (
                        <tr key={rec.id}>
                          <td className="px-4 py-3 font-medium text-brand-navy">{rec.session_date}</td>
                          <td className="px-4 py-3 text-brand-muted">{rec.course?.title}</td>
                          <td className="px-4 py-3 text-brand-navy">{rec.session_topic || 'Live Session'}</td>
                          <td className="px-4 py-3">
                            <Badge variant={rec.status === 'present' ? 'green' : 'neutral'}>
                              {rec.status.toUpperCase()}
                            </Badge>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          )}

          {/* TAB 5: CERTIFICATES */}
          {activeTab === 'certificates' && (
            <div className="mt-8 space-y-6">
              {certificates.length === 0 ? (
                <div className="rounded-2xl border border-slate-200 bg-white p-8 text-center shadow-card">
                  <Award className="mx-auto h-10 w-10 text-brand-secondary" />
                  <h3 className="mt-3 text-base font-bold text-brand-navy">
                    No Completion Certificates Issued Yet
                  </h3>
                  <p className="mt-1 text-xs text-brand-muted">
                    Upon completing your course modules, assignments, and assessment criteria, your verifiable HikeAxis certificate will appear here.
                  </p>
                </div>
              ) : (
                certificates.map((cert) => (
                  <div
                    key={cert.id}
                    className="rounded-2xl border-2 border-brand-primary/30 bg-white p-8 shadow-card"
                  >
                    <div className="flex flex-wrap items-start justify-between gap-4">
                      <div>
                        <Badge variant="green">VERIFIED HIKEAXIS CERTIFICATE</Badge>
                        <h3 className="mt-3 text-2xl font-extrabold text-brand-navy">
                          Certificate of Completion
                        </h3>
                        <p className="mt-2 text-sm text-brand-muted">
                          This certifies that{' '}
                          <strong className="text-brand-navy">{profile?.full_name}</strong> has
                          successfully completed{' '}
                          <strong className="text-brand-primary">{cert.course?.title}</strong> (
                          {cert.course?.duration_label}).
                        </p>
                        <p className="mt-3 text-xs text-brand-muted">
                          Certificate ID: <strong>{cert.certificate_number}</strong> | Issued:{' '}
                          <strong>{cert.issued_date}</strong> | {cert.grade_label}
                        </p>
                      </div>
                      <Button variant="outline" size="sm" onClick={() => window.print()}>
                        <Printer className="h-4 w-4" />
                        Print / Save PDF
                      </Button>
                    </div>
                  </div>
                ))
              )}
            </div>
          )}

          {/* TAB 6: PAYMENTS & RECEIPTS */}
          {activeTab === 'payments' && (
            <div className="mt-8 rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
              <div className="flex items-center justify-between">
                <h2 className="text-lg font-bold text-brand-navy">Payment History &amp; Receipts</h2>
                {payments.length > 0 && (
                  <Button variant="outline" size="sm" onClick={() => window.print()}>
                    <Printer className="h-4 w-4" />
                    Print Statement
                  </Button>
                )}
              </div>

              {payments.length === 0 ? (
                <p className="mt-3 text-sm text-brand-muted">No payment records found.</p>
              ) : (
                <div className="mt-4 overflow-x-auto">
                  <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
                    <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
                      <tr>
                        <th className="px-4 py-3">Receipt / Ref</th>
                        <th className="px-4 py-3">Course</th>
                        <th className="px-4 py-3">Fee + GST</th>
                        <th className="px-4 py-3">Total Paid</th>
                        <th className="px-4 py-3">Status</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-slate-200">
                      {payments.map((pay) => (
                        <tr key={pay.id}>
                          <td className="px-4 py-3 font-bold text-brand-navy">{pay.transaction_ref}</td>
                          <td className="px-4 py-3 text-brand-navy">{pay.course?.title}</td>
                          <td className="px-4 py-3 text-brand-muted">
                            {formatINR(Number(pay.amount_inr) - Number(pay.discount_amount_inr))} +{' '}
                            {formatINR(pay.gst_amount_inr)} GST
                          </td>
                          <td className="px-4 py-3 font-extrabold text-brand-primary">
                            {formatINR(pay.total_paid_inr)}
                          </td>
                          <td className="px-4 py-3">
                            <Badge variant="green">{pay.status.toUpperCase()}</Badge>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          )}
        </div>
      </section>

      <PublicPdfModal
        isOpen={Boolean(activePdf)}
        onClose={() => setActivePdf(null)}
        documentItem={activePdf}
      />
    </>
  );
}
'@

Write-CodeFile "src/pages/admin/AdminEnrollmentsTab.jsx" @'
import { useState } from 'react';
import { Award, CheckCircle2, Plus } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { TRAINING_MODE_SHORT_LABELS, formatINR } from '../../lib/pricing';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

export default function AdminEnrollmentsTab({ courses, users, enrollments, payments, onRefresh }) {
  const [studentId, setStudentId] = useState(users[0]?.id || '');
  const [courseId, setCourseId] = useState(courses[0]?.id || '');
  const [mode, setMode] = useState('group_5_8');
  const [banner, setBanner] = useState('');

  const handleManualEnroll = async (e) => {
    e.preventDefault();
    const sId = studentId || users[0]?.id;
    const cId = courseId || courses[0]?.id;
    if (!sId || !cId) return;

    const { error } = await supabase.from('enrollments').upsert(
      [
        {
          student_id: sId,
          course_id: cId,
          training_mode: mode,
          status: 'active',
          progress_percent: 0,
        },
      ],
      { onConflict: 'student_id,course_id' }
    );

    if (error) {
      setBanner(`Error: ${error.message}`);
      return;
    }

    setBanner('Student enrolled successfully.');
    onRefresh();
  };

  const handleIssueCertificate = async (enr) => {
    const certNumber = `HX-CERT-${new Date().getFullYear()}-${Math.floor(100000 + Math.random() * 900000)}`;

    await supabase
      .from('enrollments')
      .update({
        status: 'completed',
        progress_percent: 100,
        completed_at: new Date().toISOString(),
      })
      .eq('id', enr.id);

    await supabase.from('certificates').insert([
      {
        certificate_number: certNumber,
        student_id: enr.student_id,
        course_id: enr.course_id,
        enrollment_id: enr.id,
        issued_date: new Date().toISOString().slice(0, 10),
        grade_label: 'Completed Successfully',
      },
    ]);

    setBanner(`Certificate ${certNumber} issued to ${enr.student?.full_name || 'student'}.`);
    onRefresh();
  };

  return (
    <div className="space-y-8">
      {banner && (
        <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">
          <CheckCircle2 className="h-4 w-4" />
          <span>{banner}</span>
        </div>
      )}

      {/* Manual Enrollment Card */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">Enroll a Registered Learner</h2>
        <form onSubmit={handleManualEnroll} className="mt-4 grid gap-3 sm:grid-cols-4">
          <select
            value={studentId || users[0]?.id || ''}
            onChange={(e) => setStudentId(e.target.value)}
            className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium"
          >
            {users.map((u) => (
              <option key={u.id} value={u.id}>
                {u.full_name} ({u.email})
              </option>
            ))}
          </select>

          <select
            value={courseId || courses[0]?.id || ''}
            onChange={(e) => setCourseId(e.target.value)}
            className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium"
          >
            {courses.map((c) => (
              <option key={c.id} value={c.id}>
                {c.title}
              </option>
            ))}
          </select>

          <select
            value={mode}
            onChange={(e) => setMode(e.target.value)}
            className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs"
          >
            <option value="group_5_8">Group (5-8)</option>
            <option value="group_3_4">Group (3-4)</option>
            <option value="one_to_one">One-to-One</option>
          </select>

          <Button type="submit" variant="primary" size="sm">
            <Plus className="h-4 w-4" />
            Grant Course Access
          </Button>
        </form>
      </div>

      {/* Active Enrollments Table */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">
          Student Enrollments ({enrollments.length})
        </h2>
        <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
          <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
            <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
              <tr>
                <th className="px-4 py-3">Student</th>
                <th className="px-4 py-3">Course</th>
                <th className="px-4 py-3">Mode</th>
                <th className="px-4 py-3">Progress</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3 text-right">Certificate</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {enrollments.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-4 py-6 text-center text-brand-muted">
                    No enrollments recorded yet.
                  </td>
                </tr>
              ) : (
                enrollments.map((enr) => (
                  <tr key={enr.id}>
                    <td className="px-4 py-3">
                      <strong className="block text-brand-navy">{enr.student?.full_name}</strong>
                      <span className="text-brand-muted">{enr.student?.email}</span>
                    </td>
                    <td className="px-4 py-3 font-semibold text-brand-navy">{enr.course?.title}</td>
                    <td className="px-4 py-3 text-brand-muted">
                      {TRAINING_MODE_SHORT_LABELS[enr.training_mode] || enr.training_mode}
                    </td>
                    <td className="px-4 py-3 font-bold text-brand-primary">{enr.progress_percent}%</td>
                    <td className="px-4 py-3">
                      <Badge variant={enr.status === 'completed' ? 'green' : 'blue'}>
                        {enr.status.toUpperCase()}
                      </Badge>
                    </td>
                    <td className="px-4 py-3 text-right">
                      {enr.status === 'completed' ? (
                        <span className="text-xs font-semibold text-emerald-700">Issued</span>
                      ) : (
                        <Button
                          variant="outline"
                          size="sm"
                          onClick={() => handleIssueCertificate(enr)}
                        >
                          <Award className="h-3.5 w-3.5" />
                          Complete &amp; Issue Certificate
                        </Button>
                      )}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Payments Table */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">Recorded Payments ({payments.length})</h2>
        <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
          <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
            <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
              <tr>
                <th className="px-4 py-3">Ref</th>
                <th className="px-4 py-3">Learner</th>
                <th className="px-4 py-3">Course</th>
                <th className="px-4 py-3">Total Paid</th>
                <th className="px-4 py-3">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {payments.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-4 py-6 text-center text-brand-muted">
                    No payments recorded yet.
                  </td>
                </tr>
              ) : (
                payments.map((p) => (
                  <tr key={p.id}>
                    <td className="px-4 py-3 font-bold text-brand-navy">{p.transaction_ref}</td>
                    <td className="px-4 py-3 text-brand-muted">{p.student?.full_name}</td>
                    <td className="px-4 py-3 text-brand-navy">{p.course?.title}</td>
                    <td className="px-4 py-3 font-extrabold text-brand-primary">
                      {formatINR(p.total_paid_inr)}
                    </td>
                    <td className="px-4 py-3">
                      <Badge variant="green">{p.status.toUpperCase()}</Badge>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}
'@

Write-CodeFile "src/pages/admin/AdminDashboardPage.jsx" @'
import { useCallback, useEffect, useState } from 'react';
import {
  BookOpen,
  Calendar,
  GraduationCap,
  Inbox,
  LogOut,
  RefreshCw,
  Tag,
  Users,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import { supabase } from '../../lib/supabase';
import PageHeader from '../../components/common/PageHeader';
import Button from '../../components/common/Button';
import AdminCoursesTab from './AdminCoursesTab';
import AdminSyllabusPricingTab from './AdminSyllabusPricingTab';
import AdminOperationsTab from './AdminOperationsTab';
import AdminEnrollmentsTab from './AdminEnrollmentsTab';

const ADMIN_TABS = [
  { key: 'courses', label: 'Courses & Categories', icon: BookOpen },
  { key: 'pricing', label: '3-Tier Pricing & Syllabus', icon: Tag },
  { key: 'enrollments', label: 'Enrollments & Certificates', icon: GraduationCap },
  { key: 'operations', label: 'Batches, Enquiries & Users', icon: Inbox },
];

export default function AdminDashboardPage() {
  const { profile, signOut } = useAuth();
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState('courses');
  const [loading, setLoading] = useState(true);

  const [categories, setCategories] = useState([]);
  const [courses, setCourses] = useState([]);
  const [batches, setBatches] = useState([]);
  const [enquiries, setEnquiries] = useState([]);
  const [faqs, setFaqs] = useState([]);
  const [users, setUsers] = useState([]);
  const [enrollments, setEnrollments] = useState([]);
  const [payments, setPayments] = useState([]);

  const loadAdminData = useCallback(async () => {
    if (!supabase) return;
    setLoading(true);

    const [catRes, courseRes, batchRes, enqRes, faqRes, userRes, enrRes, payRes] = await Promise.all([
      supabase.from('course_categories').select('*').order('display_order', { ascending: true }),
      supabase
        .from('courses')
        .select('*, category:course_categories(id, name), pricing:course_pricing(*)')
        .order('display_order', { ascending: true }),
      supabase
        .from('batches')
        .select('*, course:courses(id, title)')
        .order('start_date', { ascending: true }),
      supabase.from('enquiries').select('*').order('created_at', { ascending: false }),
      supabase.from('faqs').select('*').order('display_order', { ascending: true }),
      supabase.from('profiles').select('*, roles:user_roles(role)').order('created_at', { ascending: false }),
      supabase
        .from('enrollments')
        .select('*, student:profiles(full_name, email), course:courses(title)')
        .order('enrolled_at', { ascending: false }),
      supabase
        .from('payments')
        .select('*, student:profiles(full_name), course:courses(title)')
        .order('paid_at', { ascending: false }),
    ]);

    setCategories(catRes.data || []);
    setCourses(courseRes.data || []);
    setBatches(batchRes.data || []);
    setEnquiries(enqRes.data || []);
    setFaqs(faqRes.data || []);
    setUsers(userRes.data || []);
    setEnrollments(enrRes.data || []);
    setPayments(payRes.data || []);
    setLoading(false);
  }, []);

  useEffect(() => {
    loadAdminData();
  }, [loadAdminData]);

  const handleLogout = async () => {
    await signOut();
    navigate('/');
  };

  const publishedCoursesCount = courses.filter((c) => c.is_published).length;
  const newEnquiriesCount = enquiries.filter((e) => e.status === 'new').length;

  return (
    <>
      <PageHeader
        eyebrow="Administrator Portal"
        title="HikeAxis Admin Control Panel"
        description={`Signed in as ${profile?.full_name || 'Administrator'}. Manage courses, 3-tier pricing, enrollments, batches, demo leads, and user roles.`}
        breadcrumbs={[{ label: 'Admin Control Panel' }]}
        actions={
          <>
            <Button variant="outline" size="sm" to="/student">
              Preview Student Portal
            </Button>
            <Button variant="outline" size="sm" onClick={loadAdminData}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </Button>
            <Button variant="ghost" size="sm" onClick={handleLogout}>
              <LogOut className="h-4 w-4" />
              Logout
            </Button>
          </>
        }
      />

      <section className="bg-brand-surface/50 py-10">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>Published Courses</span>
                <BookOpen className="h-4 w-4 text-brand-primary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-navy">
                {publishedCoursesCount}{' '}
                <span className="text-xs font-normal text-brand-muted">/ {courses.length} total</span>
              </p>
            </div>

            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>Active Enrollments</span>
                <GraduationCap className="h-4 w-4 text-brand-primary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-navy">{enrollments.length}</p>
            </div>

            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>New Demo / Enquiries</span>
                <Inbox className="h-4 w-4 text-brand-secondary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-primary">
                {newEnquiriesCount}{' '}
                <span className="text-xs font-normal text-brand-muted">/ {enquiries.length} total</span>
              </p>
            </div>

            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>Registered Users</span>
                <Users className="h-4 w-4 text-brand-primary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-navy">{users.length}</p>
            </div>
          </div>

          <div className="mt-8 flex flex-wrap gap-2 border-b border-slate-200 pb-4">
            {ADMIN_TABS.map((tab) => {
              const Icon = tab.icon;
              const isSelected = activeTab === tab.key;
              return (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => setActiveTab(tab.key)}
                  className={`inline-flex items-center gap-2 rounded-xl px-4 py-2.5 text-sm font-semibold transition-colors ${
                    isSelected
                      ? 'bg-brand-primary text-white shadow-xs'
                      : 'bg-white text-brand-navy hover:bg-brand-light'
                  }`}
                >
                  <Icon className="h-4 w-4" />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>

          <div className="mt-8">
            {activeTab === 'courses' && (
              <AdminCoursesTab
                categories={categories}
                courses={courses}
                onRefresh={loadAdminData}
              />
            )}

            {activeTab === 'pricing' && (
              <AdminSyllabusPricingTab courses={courses} onRefresh={loadAdminData} />
            )}

            {activeTab === 'enrollments' && (
              <AdminEnrollmentsTab
                courses={courses}
                users={users}
                enrollments={enrollments}
                payments={payments}
                onRefresh={loadAdminData}
              />
            )}

            {activeTab === 'operations' && (
              <AdminOperationsTab
                courses={courses}
                batches={batches}
                enquiries={enquiries}
                faqs={faqs}
                users={users}
                onRefresh={loadAdminData}
              />
            )}
          </div>
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/App.jsx" @'
import { useEffect, useState } from 'react';
import { BrowserRouter, Route, Routes, useLocation } from 'react-router-dom';
import { AuthProvider } from './context/AuthContext';
import ProtectedRoute from './components/auth/ProtectedRoute';
import MainLayout from './components/layout/MainLayout';
import DemoBookingModal from './components/common/DemoBookingModal';
import { useHomepageData } from './hooks/useHomepageData';
import HomePage from './pages/HomePage';
import AboutPage from './pages/AboutPage';
import CoursesPage from './pages/CoursesPage';
import CourseDetailsPage from './pages/CourseDetailsPage';
import EnrollPage from './pages/EnrollPage';
import BatchesPage from './pages/BatchesPage';
import PricingPage from './pages/PricingPage';
import ContactPage from './pages/ContactPage';
import FaqPage from './pages/FaqPage';
import CorporateTrainingPage from './pages/CorporateTrainingPage';
import CareersPage from './pages/CareersPage';
import LegalPage from './pages/LegalPage';
import RegisterPage from './pages/auth/RegisterPage';
import LoginPage from './pages/auth/LoginPage';
import ForgotPasswordPage from './pages/auth/ForgotPasswordPage';
import ResetPasswordPage from './pages/auth/ResetPasswordPage';
import StudentDashboardPage from './pages/student/StudentDashboardPage';
import PortalPreviewScaffold from './pages/portals/PortalPreviewScaffold';
import AdminDashboardPage from './pages/admin/AdminDashboardPage';
import NotFoundPage from './pages/NotFoundPage';

function ScrollToTop() {
  const { pathname } = useLocation();
  useEffect(() => {
    window.scrollTo(0, 0);
  }, [pathname]);
  return null;
}

function AppRoutes() {
  const homepageState = useHomepageData();
  const [demoModalOpen, setDemoModalOpen] = useState(false);

  const openDemoModal = () => setDemoModalOpen(true);
  const closeDemoModal = () => setDemoModalOpen(false);

  return (
    <>
      <ScrollToTop />
      <MainLayout
        settings={homepageState.data.settings}
        announcements={homepageState.data.announcements}
        onOpenDemoModal={openDemoModal}
      >
        <Routes>
          <Route
            path="/"
            element={
              <HomePage homepageState={homepageState} onOpenDemoModal={openDemoModal} />
            }
          />
          <Route path="/about" element={<AboutPage onOpenDemoModal={openDemoModal} />} />
          <Route path="/courses" element={<CoursesPage onOpenDemoModal={openDemoModal} />} />
          <Route
            path="/courses/:slug"
            element={<CourseDetailsPage onOpenDemoModal={openDemoModal} />}
          />
          <Route path="/enroll" element={<EnrollPage />} />
          <Route path="/batches" element={<BatchesPage onOpenDemoModal={openDemoModal} />} />
          <Route path="/pricing" element={<PricingPage onOpenDemoModal={openDemoModal} />} />
          <Route
            path="/contact"
            element={
              <ContactPage
                courses={homepageState.data.allPublishedCourses}
                settings={homepageState.data.settings}
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/faq"
            element={
              <FaqPage
                faqs={homepageState.data.faqs}
                loading={homepageState.loading}
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route path="/corporate-training" element={<CorporateTrainingPage />} />
          <Route path="/careers" element={<CareersPage />} />

          {/* Legal & Policy Pages */}
          <Route path="/privacy-policy" element={<LegalPage slug="privacy-policy" />} />
          <Route path="/terms-and-conditions" element={<LegalPage slug="terms-and-conditions" />} />
          <Route path="/refund-policy" element={<LegalPage slug="refund-policy" />} />
          <Route path="/payment-policy" element={<LegalPage slug="payment-policy" />} />
          <Route path="/enrollment-policy" element={<LegalPage slug="enrollment-policy" />} />
          <Route path="/code-of-conduct" element={<LegalPage slug="code-of-conduct" />} />

          {/* Authentication Routes */}
          <Route path="/register" element={<RegisterPage />} />
          <Route path="/login" element={<LoginPage />} />
          <Route path="/forgot-password" element={<ForgotPasswordPage />} />
          <Route path="/reset-password" element={<ResetPasswordPage />} />

          {/* Protected Role-Based Portals */}
          <Route
            path="/student/*"
            element={
              <ProtectedRoute allowedRoles={['student', 'admin']}>
                <StudentDashboardPage />
              </ProtectedRoute>
            }
          />

          <Route
            path="/trainer/*"
            element={
              <ProtectedRoute allowedRoles={['trainer', 'admin']}>
                <PortalPreviewScaffold
                  portalTitle="Trainer Dashboard"
                  roleName="Trainer"
                  nextPhaseLabel="Phase 5"
                  features={[
                    'Assigned Courses, Batches & Student Roster',
                    'Assignment Creation, Grading & Resubmission Requests',
                    'Quiz Builder, Attendance Marking & Class Notes',
                    'Batch Announcements & Student Progress Monitoring',
                  ]}
                />
              </ProtectedRoute>
            }
          />

          <Route
            path="/admin/*"
            element={
              <ProtectedRoute allowedRoles={['admin']}>
                <AdminDashboardPage />
              </ProtectedRoute>
            }
          />

          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </MainLayout>

      <DemoBookingModal
        isOpen={demoModalOpen}
        onClose={closeDemoModal}
        courses={homepageState.data.allPublishedCourses}
      />
    </>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <AppRoutes />
      </AuthProvider>
    </BrowserRouter>
  );
}
'@

Write-Host ""
Write-Host "Phase 4 Student Dashboard & Enrollment Checkout created successfully!" -ForegroundColor Cyan
