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

Write-CodeFile "src/lib/supabase.js" @'
import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseKey =
  import.meta.env.VITE_SUPABASE_ANON_KEY || import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

const hasRealUrl = Boolean(supabaseUrl && !supabaseUrl.includes('your-project-ref'));
const hasRealKey = Boolean(supabaseKey && !supabaseKey.includes('your-supabase-anon-key'));

export const isSupabaseConfigured = hasRealUrl && hasRealKey;

export const supabase = isSupabaseConfigured
  ? createClient(supabaseUrl, supabaseKey, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true,
      },
    })
  : null;
'@

Write-CodeFile "src/lib/pricing.js" @'
export const TRAINING_MODE_LABELS = {
  group_5_8: 'Group Training (5-8 Students)',
  group_3_4: 'Group Training (3-4 Students)',
  one_to_one: 'One-to-One Training',
};

export const TRAINING_MODE_SHORT_LABELS = {
  group_5_8: 'Group (5-8)',
  group_3_4: 'Group (3-4)',
  one_to_one: 'One-to-One',
};

export function formatINR(amount) {
  if (amount === null || amount === undefined || Number.isNaN(Number(amount))) {
    return null;
  }
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: 'INR',
    maximumFractionDigits: 0,
  }).format(Number(amount));
}

export function calculateEffectivePrice(pricingRecord, referenceDate = new Date()) {
  if (!pricingRecord) return null;

  const originalPrice = Number(pricingRecord.original_price);
  const discountedPrice =
    pricingRecord.discounted_price !== null && pricingRecord.discounted_price !== undefined
      ? Number(pricingRecord.discounted_price)
      : null;

  if (Number.isNaN(originalPrice) || originalPrice < 0) {
    return null;
  }

  const now = referenceDate.getTime();
  const startMs = pricingRecord.offer_start_date
    ? new Date(pricingRecord.offer_start_date).getTime()
    : null;
  const endMs = pricingRecord.offer_end_date
    ? new Date(pricingRecord.offer_end_date).getTime()
    : null;

  const withinWindow =
    (startMs === null || now >= startMs) && (endMs === null || now <= endMs);

  const hasValidDiscount =
    Boolean(pricingRecord.is_discount_enabled) &&
    discountedPrice !== null &&
    !Number.isNaN(discountedPrice) &&
    discountedPrice >= 0 &&
    discountedPrice < originalPrice &&
    withinWindow;

  if (!hasValidDiscount) {
    return {
      id: pricingRecord.id,
      trainingMode: pricingRecord.training_mode,
      trainingModeLabel: TRAINING_MODE_LABELS[pricingRecord.training_mode] || pricingRecord.training_mode,
      originalPrice,
      effectivePrice: originalPrice,
      discountedPrice: null,
      discountAmount: 0,
      discountPercentage: 0,
      isDiscountActive: false,
      offerEndDate: null,
      offerStatus: 'Regular Price',
      installmentAvailable: Boolean(pricingRecord.installment_available),
    };
  }

  const discountAmount = originalPrice - discountedPrice;
  const discountPercentage =
    originalPrice > 0 ? Math.round((discountAmount / originalPrice) * 100) : 0;

  return {
    id: pricingRecord.id,
    trainingMode: pricingRecord.training_mode,
    trainingModeLabel: TRAINING_MODE_LABELS[pricingRecord.training_mode] || pricingRecord.training_mode,
    originalPrice,
    effectivePrice: discountedPrice,
    discountedPrice,
    discountAmount,
    discountPercentage,
    isDiscountActive: true,
    offerEndDate: pricingRecord.offer_end_date || null,
    offerStatus: `${discountPercentage}% OFF`,
    installmentAvailable: Boolean(pricingRecord.installment_available),
  };
}

export function getStartingCoursePrice(pricingList = []) {
  if (!Array.isArray(pricingList) || pricingList.length === 0) return null;

  const computed = pricingList
    .filter((item) => item.is_active && item.show_price)
    .map((item) => calculateEffectivePrice(item))
    .filter(Boolean);

  if (computed.length === 0) return null;

  return computed.reduce((lowest, current) =>
    current.effectivePrice < lowest.effectivePrice ? current : lowest
  );
}

export function formatOfferDate(dateString) {
  if (!dateString) return null;
  const date = new Date(dateString);
  if (Number.isNaN(date.getTime())) return null;
  return new Intl.DateTimeFormat('en-IN', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  }).format(date);
}
'@

Write-CodeFile "src/components/common/DemoBookingModal.jsx" @'
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { CheckCircle2, Loader2, X } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../../lib/supabase';
import Button from './Button';

const demoSchema = z.object({
  full_name: z.string().trim().min(2, 'Please enter your full name.'),
  email: z.string().trim().email('Please enter a valid email address.'),
  phone: z
    .string()
    .trim()
    .min(10, 'Please enter a valid phone number.')
    .max(18, 'Phone number is too long.'),
  course_id: z.string().optional(),
  course_interest_text: z.string().trim().optional(),
  training_preference: z.enum(['one_to_one', 'group_3_4', 'group_5_8', 'undecided']),
  message: z.string().trim().max(1000, 'Message must be under 1000 characters.').optional(),
});

export default function DemoBookingModal({ isOpen, onClose, courses = [], defaultCourseId = '' }) {
  const [submitState, setSubmitState] = useState({ status: 'idle', message: '' });

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm({
    resolver: zodResolver(demoSchema),
    defaultValues: {
      full_name: '',
      email: '',
      phone: '',
      course_id: defaultCourseId,
      course_interest_text: '',
      training_preference: 'undecided',
      message: '',
    },
  });

  useEffect(() => {
    if (isOpen) {
      reset({
        full_name: '',
        email: '',
        phone: '',
        course_id: defaultCourseId || '',
        course_interest_text: '',
        training_preference: 'undecided',
        message: '',
      });
      setSubmitState({ status: 'idle', message: '' });
    }
  }, [isOpen, defaultCourseId, reset]);

  useEffect(() => {
    if (!isOpen) return;
    const handleEsc = (e) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', handleEsc);
    return () => window.removeEventListener('keydown', handleEsc);
  }, [isOpen, onClose]);

  if (!isOpen) return null;

  const onSubmit = async (values) => {
    if (!isSupabaseConfigured || !supabase) {
      setSubmitState({
        status: 'error',
        message: 'Database connection is not configured yet. Please add your Supabase keys to .env.',
      });
      return;
    }

    setSubmitState({ status: 'idle', message: '' });

    const selectedCourse = courses.find((c) => c.id === values.course_id);
    const payload = {
      enquiry_type: 'demo_booking',
      full_name: values.full_name,
      email: values.email,
      phone: values.phone,
      course_id: values.course_id || null,
      course_interest_text: selectedCourse?.title || values.course_interest_text || null,
      training_preference: values.training_preference,
      message: values.message || null,
      status: 'new',
    };

    const { error } = await supabase.from('enquiries').insert([payload]);

    if (error) {
      setSubmitState({
        status: 'error',
        message: error.message || 'Could not submit your demo request. Please try again.',
      });
      return;
    }

    setSubmitState({
      status: 'success',
      message: 'Your free demo request has been received. Our team will reach out with available time slots.',
    });
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-brand-navy/60 p-4 backdrop-blur-sm"
      role="dialog"
      aria-modal="true"
      aria-labelledby="demo-modal-title"
      onClick={onClose}
    >
      <div
        className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-xl sm:p-8"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-start justify-between gap-4">
          <div>
            <h2 id="demo-modal-title" className="text-xl font-bold text-brand-navy">
              Book a Free Demo Session
            </h2>
            <p className="mt-1 text-sm text-brand-muted">
              Experience our teaching methodology, curriculum structure, and live Q&amp;A before enrolling.
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-1.5 text-brand-muted hover:bg-brand-surface hover:text-brand-navy focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-secondary"
            aria-label="Close modal"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        {submitState.status === 'success' ? (
          <div className="mt-6 rounded-xl border border-emerald-200 bg-emerald-50 p-6 text-center">
            <CheckCircle2 className="mx-auto h-10 w-10 text-emerald-600" />
            <h3 className="mt-3 text-base font-semibold text-emerald-900">Demo Request Submitted</h3>
            <p className="mt-1.5 text-sm text-emerald-800">{submitState.message}</p>
            <div className="mt-5">
              <Button variant="primary" onClick={onClose}>
                Done
              </Button>
            </div>
          </div>
        ) : (
          <form onSubmit={handleSubmit(onSubmit)} className="mt-6 space-y-4" noValidate>
            {submitState.status === 'error' && (
              <div className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
                {submitState.message}
              </div>
            )}

            <div>
              <label htmlFor="demo-name" className="block text-sm font-medium text-brand-navy">
                Full Name <span className="text-red-600">*</span>
              </label>
              <input
                id="demo-name"
                type="text"
                {...register('full_name')}
                placeholder="Enter your full name"
                className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
              />
              {errors.full_name && (
                <p className="mt-1 text-xs text-red-600">{errors.full_name.message}</p>
              )}
            </div>

            <div className="grid gap-4 sm:grid-cols-2">
              <div>
                <label htmlFor="demo-email" className="block text-sm font-medium text-brand-navy">
                  Email Address <span className="text-red-600">*</span>
                </label>
                <input
                  id="demo-email"
                  type="email"
                  {...register('email')}
                  placeholder="you@example.com"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                />
                {errors.email && (
                  <p className="mt-1 text-xs text-red-600">{errors.email.message}</p>
                )}
              </div>

              <div>
                <label htmlFor="demo-phone" className="block text-sm font-medium text-brand-navy">
                  Phone Number <span className="text-red-600">*</span>
                </label>
                <input
                  id="demo-phone"
                  type="tel"
                  {...register('phone')}
                  placeholder="+91 98765 43210"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                />
                {errors.phone && (
                  <p className="mt-1 text-xs text-red-600">{errors.phone.message}</p>
                )}
              </div>
            </div>

            <div className="grid gap-4 sm:grid-cols-2">
              <div>
                <label htmlFor="demo-course" className="block text-sm font-medium text-brand-navy">
                  Course Interested In
                </label>
                {courses.length > 0 ? (
                  <select
                    id="demo-course"
                    {...register('course_id')}
                    className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                  >
                    <option value="">Select a course</option>
                    {courses.map((course) => (
                      <option key={course.id} value={course.id}>
                        {course.title}
                      </option>
                    ))}
                  </select>
                ) : (
                  <input
                    id="demo-course"
                    type="text"
                    {...register('course_interest_text')}
                    placeholder="e.g., IT Project Management, AWS, Jira"
                    className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                  />
                )}
              </div>

              <div>
                <label htmlFor="demo-mode" className="block text-sm font-medium text-brand-navy">
                  Training Preference
                </label>
                <select
                  id="demo-mode"
                  {...register('training_preference')}
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                >
                  <option value="undecided">Not decided yet</option>
                  <option value="one_to_one">One-to-One Training</option>
                  <option value="group_3_4">Group Training (3-4 Students)</option>
                  <option value="group_5_8">Group Training (5-8 Students)</option>
                </select>
              </div>
            </div>

            <div>
              <label htmlFor="demo-message" className="block text-sm font-medium text-brand-navy">
                Preferred Timing or Questions (Optional)
              </label>
              <textarea
                id="demo-message"
                rows={3}
                {...register('message')}
                placeholder="Share your preferred days/time slots or learning goals..."
                className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
              />
              {errors.message && (
                <p className="mt-1 text-xs text-red-600">{errors.message.message}</p>
              )}
            </div>

            <div className="flex items-center justify-end gap-3 pt-2">
              <Button variant="ghost" onClick={onClose}>
                Cancel
              </Button>
              <Button type="submit" variant="primary" disabled={isSubmitting}>
                {isSubmitting && <Loader2 className="h-4 w-4 animate-spin" />}
                {isSubmitting ? 'Submitting...' : 'Request Free Demo'}
              </Button>
            </div>
          </form>
        )}
      </div>
    </div>
  );
}
'@

Write-CodeFile "src/components/home/TrainingModesSection.jsx" @'
import { ArrowRight, Check, User, Users } from 'lucide-react';
import Button from '../common/Button';
import SectionHeading from '../common/SectionHeading';

const DEFAULT_ONE_TO_ONE = [
  'Dedicated trainer with 100% individual attention',
  'Flexible session schedule aligned with your availability',
  'Customized pacing for beginners or experienced professionals',
  'Direct feedback on assignments, tools, and project deliverables',
];

const DEFAULT_GROUP = [
  'Structured cohort sizes: Group (3-4) and Group (5-8) students',
  'Interactive live discussions and collaborative problem-solving',
  'Fixed weekly class calendar for consistent accountability',
  'Cost-effective training without sacrificing trainer access',
];

export default function TrainingModesSection({ oneToOneSection, groupSection, onOpenDemoModal }) {
  const oneToOnePoints = oneToOneSection?.content?.points || DEFAULT_ONE_TO_ONE;
  const groupPoints = groupSection?.content?.points || DEFAULT_GROUP;

  return (
    <section className="border-y border-slate-200 bg-brand-surface py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Flexible Learning Formats"
          title="Choose the Training Mode That Fits You"
          description="Every HikeAxis program is available in structured Group batches and personalized One-to-One coaching."
          align="center"
        />

        <div className="grid gap-8 lg:grid-cols-2">
          <div className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-white p-7 shadow-card sm:p-8">
            <div>
              <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
                <User className="h-6 w-6" />
              </div>
              <h3 className="mt-5 text-xl font-bold text-brand-navy">
                {oneToOneSection?.title || 'One-to-One Training'}
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                {oneToOneSection?.subtitle ||
                  'Ideal for working professionals and focused learners who want personalized mentorship, flexible timings, and targeted project support.'}
              </p>

              <ul className="mt-6 space-y-3">
                {oneToOnePoints.map((point, idx) => (
                  <li key={idx} className="flex items-start gap-2.5 text-sm text-brand-navy">
                    <Check className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </div>

            <div className="mt-8 flex flex-wrap gap-3 border-t border-slate-100 pt-6">
              <Button variant="primary" size="sm" to="/pricing">
                View One-to-One Pricing
                <ArrowRight className="h-4 w-4" />
              </Button>
              <Button variant="outline" size="sm" onClick={onOpenDemoModal}>
                Book a Free Demo
              </Button>
            </div>
          </div>

          <div className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-white p-7 shadow-card sm:p-8">
            <div>
              <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
                <Users className="h-6 w-6" />
              </div>
              <h3 className="mt-5 text-xl font-bold text-brand-navy">
                {groupSection?.title || 'Group Training'}
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                {groupSection?.subtitle ||
                  'Designed for collaborative learning in intentionally small batches of 3-4 or 5-8 learners with scheduled milestones and peer discussions.'}
              </p>

              <ul className="mt-6 space-y-3">
                {groupPoints.map((point, idx) => (
                  <li key={idx} className="flex items-start gap-2.5 text-sm text-brand-navy">
                    <Check className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </div>

            <div className="mt-8 flex flex-wrap gap-3 border-t border-slate-100 pt-6">
              <Button variant="primary" size="sm" to="/batches">
                Explore Group Batches
                <ArrowRight className="h-4 w-4" />
              </Button>
              <Button variant="outline" size="sm" to="/pricing">
                Compare Group Tiers
              </Button>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/common/PageHeader.jsx" @'
import { Link } from 'react-router-dom';
import { ChevronRight } from 'lucide-react';
import Badge from './Badge';

export default function PageHeader({ eyebrow, title, description, breadcrumbs = [], actions = null }) {
  return (
    <section className="border-b border-slate-200 bg-gradient-to-b from-brand-light/70 to-white py-12 sm:py-16">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        {breadcrumbs.length > 0 && (
          <nav aria-label="Breadcrumb" className="mb-4 flex flex-wrap items-center gap-1.5 text-xs font-medium text-brand-muted">
            <Link to="/" className="hover:text-brand-primary">
              Home
            </Link>
            {breadcrumbs.map((crumb, idx) => (
              <span key={idx} className="inline-flex items-center gap-1.5">
                <ChevronRight className="h-3.5 w-3.5 text-slate-400" />
                {crumb.to ? (
                  <Link to={crumb.to} className="hover:text-brand-primary">
                    {crumb.label}
                  </Link>
                ) : (
                  <span className="text-brand-navy font-semibold">{crumb.label}</span>
                )}
              </span>
            ))}
          </nav>
        )}

        <div className="flex flex-col justify-between gap-6 lg:flex-row lg:items-end">
          <div className="max-w-3xl">
            {eyebrow && (
              <div className="mb-3">
                <Badge variant="blue">{eyebrow}</Badge>
              </div>
            )}
            <h1 className="text-3xl font-extrabold tracking-tight text-brand-navy sm:text-4xl">
              {title}
            </h1>
            {description && (
              <p className="mt-3 text-base leading-relaxed text-brand-muted sm:text-lg">
                {description}
              </p>
            )}
          </div>
          {actions && <div className="flex flex-wrap gap-3 shrink-0">{actions}</div>}
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/courses/PublicPdfModal.jsx" @'
import { useEffect } from 'react';
import { Download, ExternalLink, FileText, X } from 'lucide-react';
import Button from '../common/Button';

export default function PublicPdfModal({ isOpen, onClose, documentItem }) {
  useEffect(() => {
    if (!isOpen) return;
    const onEsc = (e) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onEsc);
    return () => window.removeEventListener('keydown', onEsc);
  }, [isOpen, onClose]);

  if (!isOpen || !documentItem) return null;

  const pdfUrl = documentItem.file_url || '';
  const viewerSrc = documentItem.allow_download
    ? pdfUrl
    : `${pdfUrl}${pdfUrl.includes('#') ? '&' : '#'}toolbar=0&navpanes=0`;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-brand-navy/75 p-3 sm:p-6 backdrop-blur-sm"
      role="dialog"
      aria-modal="true"
      aria-labelledby="pdf-viewer-title"
      onClick={onClose}
    >
      <div
        className="flex h-[90vh] w-full max-w-5xl flex-col overflow-hidden rounded-2xl bg-white shadow-2xl"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-200 bg-brand-surface px-4 py-3 sm:px-6">
          <div className="flex items-center gap-2.5 min-w-0">
            <FileText className="h-5 w-5 shrink-0 text-brand-primary" />
            <div className="truncate">
              <h2 id="pdf-viewer-title" className="truncate text-sm font-bold text-brand-navy sm:text-base">
                {documentItem.title}
              </h2>
              {documentItem.version_label && (
                <p className="text-xs text-brand-muted">Version {documentItem.version_label}</p>
              )}
            </div>
          </div>

          <div className="flex items-center gap-2">
            {pdfUrl && documentItem.allow_download && (
              <a
                href={pdfUrl}
                download
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-1.5 rounded-lg bg-brand-primary px-3 py-1.5 text-xs font-semibold text-white hover:bg-brand-secondary"
              >
                <Download className="h-3.5 w-3.5" />
                Download PDF
              </a>
            )}
            {pdfUrl && (
              <a
                href={pdfUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold text-brand-navy hover:bg-brand-light"
              >
                <ExternalLink className="h-3.5 w-3.5" />
                New Tab
              </a>
            )}
            <button
              type="button"
              onClick={onClose}
              className="rounded-lg p-1.5 text-brand-muted hover:bg-slate-200 hover:text-brand-navy"
              aria-label="Close PDF preview"
            >
              <X className="h-5 w-5" />
            </button>
          </div>
        </div>

        <div className="flex-1 bg-slate-100">
          {pdfUrl ? (
            <iframe
              src={viewerSrc}
              title={documentItem.title}
              className="h-full w-full border-0"
            />
          ) : (
            <div className="flex h-full flex-col items-center justify-center p-8 text-center">
              <FileText className="h-12 w-12 text-brand-secondary" />
              <h3 className="mt-3 text-base font-bold text-brand-navy">PDF Preview Pending Upload</h3>
              <p className="mt-1 max-w-md text-sm text-brand-muted">
                The syllabus document entry exists, and the PDF file will appear here as soon as Admin uploads it in Phase 8.
              </p>
              <Button variant="primary" size="sm" onClick={onClose} className="mt-4">
                Close Window
              </Button>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
'@

Write-CodeFile "src/pages/AboutPage.jsx" @'
import { ArrowRight, BookOpenCheck, CalendarCheck, Compass, Eye, FolderKanban, Layers, Target, Users } from 'lucide-react';
import PageHeader from '../components/common/PageHeader';
import SectionHeading from '../components/common/SectionHeading';
import Button from '../components/common/Button';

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
              <h2 className="text-2xl font-bold text-brand-navy sm:text-3xl">
                Who We Are
              </h2>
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
                  depth, attentive mentorship, and honest outcomes—guided by our core motto: Learn.
                  Build. Grow.
                </p>
              </div>
            </div>
          </div>
        </div>
      </section>

      {/* Training Philosophy */}
      <section className="border-y border-slate-200 bg-brand-surface py-16">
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
                <div key={pillar.title} className="rounded-xl border border-slate-200 bg-white p-6 shadow-card">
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

          {/* CTA Banner */}
          <div className="mt-14 flex flex-col items-start justify-between gap-6 rounded-2xl bg-brand-primary p-8 text-white sm:flex-row sm:items-center">
            <div>
              <h3 className="text-xl font-bold">Ready to explore our training programs?</h3>
              <p className="mt-1 text-sm text-blue-100">
                Compare One-to-One and Group batch options or schedule a free demo session with our team.
              </p>
            </div>
            <div className="flex flex-wrap gap-3">
              <Button variant="white" to="/courses">
                View All Courses
              </Button>
              <Button
                variant="outline"
                onClick={onOpenDemoModal}
                className="border-white/40 bg-transparent text-white hover:bg-white/10"
              >
                Book Free Demo
              </Button>
            </div>
          </div>
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/pages/CoursesPage.jsx" @'
import { useEffect, useMemo, useState } from 'react';
import { BookOpen, RotateCcw, Search, SlidersHorizontal } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import { getStartingCoursePrice } from '../lib/pricing';
import PageHeader from '../components/common/PageHeader';
import CourseCard from '../components/courses/CourseCard';
import Button from '../components/common/Button';
import { EmptyState, ErrorBanner, LoadingCardsSkeleton } from '../components/common/StateViews';

export default function CoursesPage({ onOpenDemoModal }) {
  const [courses, setCourses] = useState([]);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  // Filters
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [selectedLevel, setSelectedLevel] = useState('all');
  const [selectedDuration, setSelectedDuration] = useState('all');
  const [selectedMode, setSelectedMode] = useState('all');
  const [priceRange, setPriceRange] = useState('all');
  const [sortBy, setSortBy] = useState('default');

  const fetchCatalog = async () => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      setError('Database connection is not configured.');
      return;
    }

    setLoading(true);
    setError(null);

    try {
      const [catRes, courseRes] = await Promise.all([
        supabase
          .from('course_categories')
          .select('id, name, slug')
          .eq('is_active', true)
          .order('display_order', { ascending: true }),
        supabase
          .from('courses')
          .select(`
            id,
            title,
            slug,
            short_description,
            duration_label,
            duration_weeks,
            level,
            image_url,
            is_featured,
            display_order,
            category_id,
            category:course_categories(id, name, slug),
            pricing:course_pricing(
              id,
              training_mode,
              original_price,
              discounted_price,
              is_discount_enabled,
              offer_start_date,
              offer_end_date,
              show_price,
              is_active
            )
          `)
          .eq('is_published', true)
          .eq('is_active', true)
          .order('display_order', { ascending: true }),
      ]);

      if (catRes.error) throw catRes.error;
      if (courseRes.error) throw courseRes.error;

      setCategories(catRes.data || []);
      setCourses(courseRes.data || []);
    } catch (err) {
      setError(err?.message || 'Unable to load courses right now.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCatalog();
  }, []);

  const durationOptions = useMemo(() => {
    const labels = new Set(courses.map((c) => c.duration_label).filter(Boolean));
    return Array.from(labels);
  }, [courses]);

  const filteredCourses = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();

    const list = courses.filter((course) => {
      if (q) {
        const hay = `${course.title} ${course.short_description} ${course.category?.name || ''}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }

      if (selectedCategory !== 'all' && course.category_id !== selectedCategory) {
        return false;
      }

      if (selectedLevel !== 'all' && course.level !== selectedLevel) {
        return false;
      }

      if (selectedDuration !== 'all' && course.duration_label !== selectedDuration) {
        return false;
      }

      if (selectedMode !== 'all') {
        const hasMode = (course.pricing || []).some(
          (p) => p.is_active && p.training_mode === selectedMode
        );
        if (!hasMode) return false;
      }

      if (priceRange !== 'all') {
        const start = getStartingCoursePrice(course.pricing || []);
        if (!start) return false;
        const price = start.effectivePrice;
        if (priceRange === 'under_5000' && price >= 5000) return false;
        if (priceRange === '5000_10000' && (price < 5000 || price > 10000)) return false;
        if (priceRange === '10000_20000' && (price <= 10000 || price > 20000)) return false;
        if (priceRange === 'above_20000' && price <= 20000) return false;
      }

      return true;
    });

    if (sortBy === 'price_asc' || sortBy === 'price_desc') {
      return [...list].sort((a, b) => {
        const pa = getStartingCoursePrice(a.pricing || [])?.effectivePrice ?? Number.MAX_SAFE_INTEGER;
        const pb = getStartingCoursePrice(b.pricing || [])?.effectivePrice ?? Number.MAX_SAFE_INTEGER;
        return sortBy === 'price_asc' ? pa - pb : pb - pa;
      });
    }

    return list;
  }, [
    courses,
    searchQuery,
    selectedCategory,
    selectedLevel,
    selectedDuration,
    selectedMode,
    priceRange,
    sortBy,
  ]);

  const hasActiveFilters =
    searchQuery !== '' ||
    selectedCategory !== 'all' ||
    selectedLevel !== 'all' ||
    selectedDuration !== 'all' ||
    selectedMode !== 'all' ||
    priceRange !== 'all' ||
    sortBy !== 'default';

  const resetFilters = () => {
    setSearchQuery('');
    setSelectedCategory('all');
    setSelectedLevel('all');
    setSelectedDuration('all');
    setSelectedMode('all');
    setPriceRange('all');
    setSortBy('default');
  };

  return (
    <>
      <PageHeader
        eyebrow="Course Catalog"
        title="Online IT Training Courses"
        description="Browse published HikeAxis programs with transparent pricing across Group and One-to-One training modes."
        breadcrumbs={[{ label: 'Courses' }]}
      />

      <section className="bg-white py-12">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          {error && (
            <div className="mb-8">
              <ErrorBanner message={error} onRetry={fetchCatalog} />
            </div>
          )}

          {/* Search & Filters Bar */}
          <div className="rounded-2xl border border-slate-200 bg-brand-surface p-5 shadow-card">
            <div className="flex flex-col gap-4 lg:flex-row lg:items-center">
              <div className="relative flex-1">
                <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-brand-muted" />
                <input
                  type="search"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="Search courses by name, skill, or topic..."
                  aria-label="Search courses"
                  className="block w-full rounded-lg border border-slate-300 bg-white py-2.5 pl-10 pr-4 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                />
              </div>

              <div className="flex items-center gap-2 text-xs font-semibold text-brand-navy">
                <SlidersHorizontal className="h-4 w-4 text-brand-secondary" />
                <span>Filter &amp; Sort:</span>
              </div>
            </div>

            <div className="mt-4 grid gap-3 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-6">
              <select
                value={selectedCategory}
                onChange={(e) => setSelectedCategory(e.target.value)}
                aria-label="Filter by category"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">All Categories</option>
                {categories.map((cat) => (
                  <option key={cat.id} value={cat.id}>
                    {cat.name}
                  </option>
                ))}
              </select>

              <select
                value={selectedLevel}
                onChange={(e) => setSelectedLevel(e.target.value)}
                aria-label="Filter by level"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">All Levels</option>
                <option value="Beginner">Beginner</option>
                <option value="Intermediate">Intermediate</option>
                <option value="Advanced">Advanced</option>
                <option value="All Levels">All Levels (General)</option>
              </select>

              <select
                value={selectedDuration}
                onChange={(e) => setSelectedDuration(e.target.value)}
                aria-label="Filter by duration"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">Any Duration</option>
                {durationOptions.map((dur) => (
                  <option key={dur} value={dur}>
                    {dur}
                  </option>
                ))}
              </select>

              <select
                value={selectedMode}
                onChange={(e) => setSelectedMode(e.target.value)}
                aria-label="Filter by training mode"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">All Training Modes</option>
                <option value="one_to_one">One-to-One Training</option>
                <option value="group_3_4">Group (3-4 Students)</option>
                <option value="group_5_8">Group (5-8 Students)</option>
              </select>

              <select
                value={priceRange}
                onChange={(e) => setPriceRange(e.target.value)}
                aria-label="Filter by price range"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">Any Price Range</option>
                <option value="under_5000">Under INR 5,000</option>
                <option value="5000_10000">INR 5,000 - INR 10,000</option>
                <option value="10000_20000">INR 10,001 - INR 20,000</option>
                <option value="above_20000">Above INR 20,000</option>
              </select>

              <select
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value)}
                aria-label="Sort courses"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="default">Sort: Featured Order</option>
                <option value="price_asc">Price: Low to High</option>
                <option value="price_desc">Price: High to Low</option>
              </select>
            </div>

            {hasActiveFilters && (
              <div className="mt-3 flex items-center justify-between border-t border-slate-200 pt-3 text-xs">
                <span className="text-brand-muted">
                  Showing <strong className="text-brand-navy">{filteredCourses.length}</strong> of{' '}
                  {courses.length} published courses
                </span>
                <button
                  type="button"
                  onClick={resetFilters}
                  className="inline-flex items-center gap-1 font-semibold text-brand-primary hover:text-brand-secondary"
                >
                  <RotateCcw className="h-3.5 w-3.5" />
                  Reset Filters
                </button>
              </div>
            )}
          </div>

          {/* Courses Grid */}
          <div className="mt-10">
            {loading ? (
              <LoadingCardsSkeleton count={6} />
            ) : filteredCourses.length > 0 ? (
              <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
                {filteredCourses.map((course) => (
                  <CourseCard key={course.id} course={course} />
                ))}
              </div>
            ) : courses.length > 0 ? (
              <EmptyState
                icon={Search}
                title="No courses match your selected filters"
                description="Try clearing one or more filters or searching with a broader keyword."
                action={
                  <Button variant="outline" size="sm" onClick={resetFilters}>
                    Clear All Filters
                  </Button>
                }
              />
            ) : (
              <EmptyState
                icon={BookOpen}
                title="No published courses available yet"
                description="Courses created and published in the HikeAxis Admin Dashboard will automatically appear here."
                action={
                  <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                    Request Course Information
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
'@

Write-CodeFile "src/pages/CourseDetailsPage.jsx" @'
import { useEffect, useState } from 'react';
import { useParams, useSearchParams } from 'react-router-dom';
import {
  ArrowLeft,
  ArrowRight,
  Award,
  BookOpen,
  Calendar,
  CalendarCheck,
  CheckCircle2,
  ChevronDown,
  ClipboardCheck,
  Clock,
  Download,
  Eye,
  FileText,
  FolderKanban,
  Layers,
  Tag,
  UserCheck,
  Wrench,
} from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import {
  TRAINING_MODE_LABELS,
  TRAINING_MODE_SHORT_LABELS,
  calculateEffectivePrice,
  formatINR,
  formatOfferDate,
} from '../lib/pricing';
import PageHeader from '../components/common/PageHeader';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';
import CourseCard from '../components/courses/CourseCard';
import PublicPdfModal from '../components/courses/PublicPdfModal';
import { EmptyState, ErrorBanner } from '../components/common/StateViews';

const MODE_ORDER = ['group_5_8', 'group_3_4', 'one_to_one'];

function toArray(val) {
  if (Array.isArray(val)) return val;
  return [];
}

export default function CourseDetailsPage({ onOpenDemoModal }) {
  const { slug } = useParams();
  const [searchParams] = useSearchParams();
  const preselectedBatchId = searchParams.get('batch') || '';

  const [course, setCourse] = useState(null);
  const [modules, setModules] = useState([]);
  const [batches, setBatches] = useState([]);
  const [faqs, setFaqs] = useState([]);
  const [publicPdf, setPublicPdf] = useState(null);
  const [relatedCourses, setRelatedCourses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const [selectedMode, setSelectedMode] = useState('group_5_8');
  const [openModuleId, setOpenModuleId] = useState(null);
  const [pdfModalOpen, setPdfModalOpen] = useState(false);

  const fetchCourseDetails = async () => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      setError('Database connection is not configured.');
      return;
    }

    setLoading(true);
    setError(null);

    try {
      const { data: courseData, error: courseErr } = await supabase
        .from('courses')
        .select(`
          *,
          category:course_categories(id, name, slug),
          pricing:course_pricing(*)
        `)
        .eq('slug', slug)
        .eq('is_published', true)
        .eq('is_active', true)
        .maybeSingle();

      if (courseErr) throw courseErr;

      if (!courseData) {
        setCourse(null);
        setLoading(false);
        return;
      }

      setCourse(courseData);

      const activePricing = (courseData.pricing || []).filter((p) => p.is_active && p.show_price);
      if (activePricing.length > 0) {
        const ordered = MODE_ORDER.find((m) => activePricing.some((p) => p.training_mode === m));
        setSelectedMode(ordered || activePricing[0].training_mode);
      }

      const [modRes, batchRes, faqRes, docRes, relRes] = await Promise.all([
        supabase
          .from('course_modules')
          .select(`
            id,
            title,
            description,
            display_order,
            lessons:course_lessons(id, title, summary, duration_minutes, display_order)
          `)
          .eq('course_id', courseData.id)
          .order('display_order', { ascending: true }),
        supabase
          .from('batches')
          .select('*')
          .eq('course_id', courseData.id)
          .eq('is_published', true)
          .in('status', ['upcoming', 'ongoing'])
          .order('start_date', { ascending: true }),
        supabase
          .from('faqs')
          .select('*')
          .eq('course_id', courseData.id)
          .eq('is_published', true)
          .order('display_order', { ascending: true }),
        supabase
          .from('course_documents')
          .select('*')
          .eq('course_id', courseData.id)
          .eq('visibility', 'public')
          .eq('is_published', true)
          .order('created_at', { ascending: false })
          .limit(1),
        supabase
          .from('courses')
          .select(`
            id,
            title,
            slug,
            short_description,
            duration_label,
            level,
            image_url,
            category:course_categories(id, name, slug),
            pricing:course_pricing(*)
          `)
          .eq('is_published', true)
          .eq('is_active', true)
          .neq('id', courseData.id)
          .limit(3),
      ]);

      const sortedModules = (modRes.data || []).map((m) => ({
        ...m,
        lessons: (m.lessons || []).sort((a, b) => a.display_order - b.display_order),
      }));

      setModules(sortedModules);
      if (sortedModules.length > 0) {
        setOpenModuleId(sortedModules[0].id);
      }
      setBatches(batchRes.data || []);
      setFaqs(faqRes.data || []);
      setPublicPdf((docRes.data || [])[0] || null);
      setRelatedCourses(relRes.data || []);
    } catch (err) {
      setError(err?.message || 'Unable to load course details.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCourseDetails();
  }, [slug]);

  if (loading) {
    return (
      <div className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8 animate-pulse">
        <div className="h-6 w-48 rounded bg-slate-200" />
        <div className="mt-4 h-10 w-2/3 rounded bg-slate-200" />
        <div className="mt-3 h-5 w-1/2 rounded bg-slate-100" />
        <div className="mt-10 grid gap-8 lg:grid-cols-12">
          <div className="h-96 rounded-2xl bg-slate-100 lg:col-span-8" />
          <div className="h-96 rounded-2xl bg-slate-100 lg:col-span-4" />
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="mx-auto max-w-4xl px-4 py-16 sm:px-6 lg:px-8">
        <ErrorBanner message={error} onRetry={fetchCourseDetails} />
      </div>
    );
  }

  if (!course) {
    return (
      <section className="mx-auto max-w-xl px-4 py-24 text-center sm:px-6 lg:px-8">
        <h1 className="text-2xl font-bold text-brand-navy">Course Not Found</h1>
        <p className="mt-2 text-sm text-brand-muted">
          This course may not be published yet or the link may have changed.
        </p>
        <div className="mt-6">
          <Button variant="primary" to="/courses">
            <ArrowLeft className="h-4 w-4" />
            Browse All Courses
          </Button>
        </div>
      </section>
    );
  }

  const pricingTiers = MODE_ORDER.map((mode) => {
    const raw = (course.pricing || []).find(
      (p) => p.training_mode === mode && p.is_active && p.show_price
    );
    return raw ? calculateEffectivePrice(raw) : null;
  }).filter(Boolean);

  const activeTier =
    pricingTiers.find((t) => t.trainingMode === selectedMode) || pricingTiers[0] || null;

  const objectives = toArray(course.learning_objectives);
  const skills = toArray(course.skills_learned);
  const tools = toArray(course.tools_technologies);
  const projects = toArray(course.practical_projects);

  return (
    <>
      <PageHeader
        eyebrow={course.category?.name || 'IT Training Program'}
        title={course.title}
        description={course.short_description}
        breadcrumbs={[
          { label: 'Courses', to: '/courses' },
          { label: course.title },
        ]}
      />

      <section className="bg-white py-12">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-10 lg:grid-cols-12">
            {/* Left Main Curriculum & Details Column */}
            <div className="space-y-10 lg:col-span-8">
              {/* Quick Facts Strip */}
              <div className="grid gap-4 rounded-2xl border border-slate-200 bg-brand-surface p-5 sm:grid-cols-3">
                <div className="flex items-center gap-3">
                  <Clock className="h-5 w-5 text-brand-primary" />
                  <div>
                    <span className="block text-xs text-brand-muted">Duration</span>
                    <span className="text-sm font-bold text-brand-navy">{course.duration_label}</span>
                  </div>
                </div>
                <div className="flex items-center gap-3">
                  <Award className="h-5 w-5 text-brand-primary" />
                  <div>
                    <span className="block text-xs text-brand-muted">Course Level</span>
                    <span className="text-sm font-bold text-brand-navy">{course.level}</span>
                  </div>
                </div>
                <div className="flex items-center gap-3">
                  <Layers className="h-5 w-5 text-brand-primary" />
                  <div>
                    <span className="block text-xs text-brand-muted">Training Modes</span>
                    <span className="text-sm font-bold text-brand-navy">
                      {pricingTiers.length > 0
                        ? pricingTiers.map((t) => TRAINING_MODE_SHORT_LABELS[t.trainingMode]).join(', ')
                        : 'One-to-One & Group'}
                    </span>
                  </div>
                </div>
              </div>

              {/* Detailed Overview */}
              {course.detailed_overview && (
                <div>
                  <h2 className="text-xl font-bold text-brand-navy">Course Overview</h2>
                  <div className="mt-3 whitespace-pre-line text-sm leading-relaxed text-brand-muted sm:text-base">
                    {course.detailed_overview}
                  </div>
                </div>
              )}

              {/* Learning Objectives */}
              {objectives.length > 0 && (
                <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <h2 className="text-lg font-bold text-brand-navy">Learning Objectives</h2>
                  <ul className="mt-4 grid gap-3 sm:grid-cols-2">
                    {objectives.map((obj, idx) => (
                      <li key={idx} className="flex items-start gap-2.5 text-sm text-brand-navy">
                        <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                        <span>{obj}</span>
                      </li>
                    ))}
                  </ul>
                </div>
              )}

              {/* Skills & Tools */}
              {(skills.length > 0 || tools.length > 0) && (
                <div className="grid gap-6 sm:grid-cols-2">
                  {skills.length > 0 && (
                    <div className="rounded-2xl border border-slate-200 bg-brand-surface/60 p-6">
                      <h3 className="flex items-center gap-2 text-base font-bold text-brand-navy">
                        <BookOpen className="h-4 w-4 text-brand-primary" />
                        Skills You Will Learn
                      </h3>
                      <div className="mt-4 flex flex-wrap gap-2">
                        {skills.map((skill, idx) => (
                          <Badge key={idx} variant="blue">
                            {skill}
                          </Badge>
                        ))}
                      </div>
                    </div>
                  )}

                  {tools.length > 0 && (
                    <div className="rounded-2xl border border-slate-200 bg-brand-surface/60 p-6">
                      <h3 className="flex items-center gap-2 text-base font-bold text-brand-navy">
                        <Wrench className="h-4 w-4 text-brand-primary" />
                        Tools &amp; Technologies
                      </h3>
                      <div className="mt-4 flex flex-wrap gap-2">
                        {tools.map((tool, idx) => (
                          <Badge key={idx} variant="neutral">
                            {tool}
                          </Badge>
                        ))}
                      </div>
                    </div>
                  )}
                </div>
              )}

              {/* Course Modules & Lessons */}
              <div>
                <h2 className="text-xl font-bold text-brand-navy">Course Modules &amp; Syllabus</h2>
                {modules.length > 0 ? (
                  <div className="mt-4 divide-y divide-slate-200 rounded-2xl border border-slate-200 bg-white shadow-card">
                    {modules.map((mod, index) => {
                      const isOpen = openModuleId === mod.id;
                      return (
                        <div key={mod.id} className="p-5">
                          <button
                            type="button"
                            onClick={() => setOpenModuleId(isOpen ? null : mod.id)}
                            className="flex w-full items-center justify-between gap-4 text-left"
                            aria-expanded={isOpen}
                          >
                            <div>
                              <span className="text-xs font-semibold uppercase tracking-wider text-brand-secondary">
                                Module {index + 1}
                              </span>
                              <h3 className="mt-0.5 text-base font-bold text-brand-navy">
                                {mod.title}
                              </h3>
                            </div>
                            <ChevronDown
                              className={`h-5 w-5 shrink-0 text-brand-secondary transition-transform ${
                                isOpen ? 'rotate-180' : ''
                              }`}
                            />
                          </button>

                          {isOpen && (
                            <div className="mt-4 border-t border-slate-100 pt-4">
                              {mod.description && (
                                <p className="mb-3 text-sm text-brand-muted">{mod.description}</p>
                              )}
                              {mod.lessons.length > 0 ? (
                                <ul className="space-y-2.5">
                                  {mod.lessons.map((lesson, lIdx) => (
                                    <li
                                      key={lesson.id}
                                      className="flex items-start justify-between gap-3 rounded-lg bg-brand-surface px-3.5 py-2.5 text-sm"
                                    >
                                      <div>
                                        <span className="font-semibold text-brand-navy">
                                          {index + 1}.{lIdx + 1} {lesson.title}
                                        </span>
                                        {lesson.summary && (
                                          <p className="mt-0.5 text-xs text-brand-muted">
                                            {lesson.summary}
                                          </p>
                                        )}
                                      </div>
                                      {lesson.duration_minutes && (
                                        <span className="shrink-0 text-xs font-medium text-brand-muted">
                                          {lesson.duration_minutes} mins
                                        </span>
                                      )}
                                    </li>
                                  ))}
                                </ul>
                              ) : (
                                <p className="text-xs text-brand-muted">
                                  Lesson topics are covered in live instructor sessions and the course PDF.
                                </p>
                              )}
                            </div>
                          )}
                        </div>
                      );
                    })}
                  </div>
                ) : (
                  <div className="mt-4">
                    <EmptyState
                      icon={BookOpen}
                      title="Detailed module breakdown coming soon"
                      description="Contact our team or book a free demo to walk through the complete syllabus."
                    />
                  </div>
                )}
              </div>

              {/* Assignments, Practical Projects, Assessment & Prerequisites */}
              {(course.assignments_summary ||
                projects.length > 0 ||
                course.assessment_method ||
                course.prerequisites) && (
                <div className="grid gap-6 sm:grid-cols-2">
                  {course.assignments_summary && (
                    <div className="rounded-xl border border-slate-200 p-5">
                      <h3 className="flex items-center gap-2 text-base font-bold text-brand-navy">
                        <ClipboardCheck className="h-4 w-4 text-brand-primary" />
                        Assignments
                      </h3>
                      <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                        {course.assignments_summary}
                      </p>
                    </div>
                  )}

                  {projects.length > 0 && (
                    <div className="rounded-xl border border-slate-200 p-5">
                      <h3 className="flex items-center gap-2 text-base font-bold text-brand-navy">
                        <FolderKanban className="h-4 w-4 text-brand-primary" />
                        Practical Projects
                      </h3>
                      <ul className="mt-2 space-y-1.5 text-sm text-brand-muted">
                        {projects.map((proj, idx) => (
                          <li key={idx} className="flex items-start gap-2">
                            <span className="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-brand-secondary" />
                            <span>{proj}</span>
                          </li>
                        ))}
                      </ul>
                    </div>
                  )}

                  {course.assessment_method && (
                    <div className="rounded-xl border border-slate-200 p-5">
                      <h3 className="text-base font-bold text-brand-navy">Assessment Method</h3>
                      <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                        {course.assessment_method}
                      </p>
                    </div>
                  )}

                  {course.prerequisites && (
                    <div className="rounded-xl border border-slate-200 p-5">
                      <h3 className="text-base font-bold text-brand-navy">Prerequisites</h3>
                      <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                        {course.prerequisites}
                      </p>
                    </div>
                  )}
                </div>
              )}

              {/* Trainer Information (Only rendered if set by Admin) */}
              {course.trainer_name && (
                <div className="rounded-2xl border border-slate-200 bg-brand-surface p-6">
                  <div className="flex items-center gap-3">
                    <span className="flex h-11 w-11 items-center justify-center rounded-full bg-brand-primary text-white">
                      <UserCheck className="h-5 w-5" />
                    </span>
                    <div>
                      <span className="text-xs font-semibold uppercase tracking-wider text-brand-secondary">
                        Course Instructor
                      </span>
                      <h3 className="text-lg font-bold text-brand-navy">{course.trainer_name}</h3>
                    </div>
                  </div>
                  {course.trainer_bio && (
                    <p className="mt-3 text-sm leading-relaxed text-brand-muted">
                      {course.trainer_bio}
                    </p>
                  )}
                </div>
              )}

              {/* Upcoming Batches for this Course */}
              <div>
                <h2 className="text-xl font-bold text-brand-navy">Upcoming Batches</h2>
                {batches.length > 0 ? (
                  <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
                    <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
                      <thead className="bg-brand-surface text-xs font-semibold uppercase text-brand-navy">
                        <tr>
                          <th className="px-4 py-3">Batch</th>
                          <th className="px-4 py-3">Mode</th>
                          <th className="px-4 py-3">Start Date</th>
                          <th className="px-4 py-3">Schedule</th>
                          <th className="px-4 py-3">Seats</th>
                        </tr>
                      </thead>
                      <tbody className="divide-y divide-slate-200 bg-white">
                        {batches.map((b) => {
                          const seatsLeft = Math.max(0, b.capacity - b.enrolled_count);
                          return (
                            <tr
                              key={b.id}
                              className={preselectedBatchId === b.id ? 'bg-brand-light/60' : ''}
                            >
                              <td className="px-4 py-3 font-semibold text-brand-navy">
                                {b.batch_name}
                              </td>
                              <td className="px-4 py-3 text-brand-muted">
                                {TRAINING_MODE_SHORT_LABELS[b.training_mode] || b.training_mode}
                              </td>
                              <td className="px-4 py-3 text-brand-navy">{b.start_date}</td>
                              <td className="px-4 py-3 text-brand-muted">{b.schedule_text}</td>
                              <td className="px-4 py-3 font-medium text-brand-primary">
                                {seatsLeft > 0 ? `${seatsLeft} available` : 'Full'}
                              </td>
                            </tr>
                          );
                        })}
                      </tbody>
                    </table>
                  </div>
                ) : (
                  <p className="mt-2 text-sm text-brand-muted">
                    Flexible One-to-One starts anytime, and new Group batch dates can be requested via Book Free Demo.
                  </p>
                )}
              </div>

              {/* Course FAQs */}
              {faqs.length > 0 && (
                <div>
                  <h2 className="text-xl font-bold text-brand-navy">Course FAQs</h2>
                  <div className="mt-4 divide-y divide-slate-200 rounded-xl border border-slate-200 bg-white">
                    {faqs.map((f) => (
                      <div key={f.id} className="p-5">
                        <h3 className="text-sm font-bold text-brand-navy">{f.question}</h3>
                        <p className="mt-1.5 text-sm text-brand-muted">{f.answer}</p>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </div>

            {/* Right Sticky Pricing & Action Card */}
            <aside className="lg:col-span-4">
              <div className="sticky top-24 space-y-6 rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                <div>
                  <h2 className="text-lg font-bold text-brand-navy">Course Pricing &amp; Modes</h2>
                  <p className="mt-1 text-xs text-brand-muted">
                    Select your preferred training mode to view fees and enroll.
                  </p>
                </div>

                {pricingTiers.length > 0 ? (
                  <>
                    {/* Mode Selector Tabs */}
                    <div className="space-y-2.5">
                      {pricingTiers.map((tier) => {
                        const isSelected = activeTier?.trainingMode === tier.trainingMode;
                        return (
                          <button
                            key={tier.trainingMode}
                            type="button"
                            onClick={() => setSelectedMode(tier.trainingMode)}
                            className={`flex w-full items-center justify-between rounded-xl border p-3.5 text-left transition-colors ${
                              isSelected
                                ? 'border-brand-primary bg-brand-light/70'
                                : 'border-slate-200 bg-white hover:bg-brand-surface'
                            }`}
                          >
                            <div>
                              <span className="block text-sm font-bold text-brand-navy">
                                {tier.trainingModeLabel}
                              </span>
                              {tier.isDiscountActive && (
                                <span className="mt-0.5 inline-flex items-center gap-1 text-xs font-semibold text-emerald-700">
                                  <Tag className="h-3 w-3" />
                                  {tier.discountPercentage}% OFF
                                </span>
                              )}
                            </div>

                            <div className="text-right">
                              <span className="block text-base font-extrabold text-brand-primary">
                                {formatINR(tier.effectivePrice)}
                              </span>
                              {tier.isDiscountActive && (
                                <span className="text-xs text-brand-muted line-through">
                                  {formatINR(tier.originalPrice)}
                                </span>
                              )}
                            </div>
                          </button>
                        );
                      })}
                    </div>

                    {/* Selected Tier Breakdown */}
                    {activeTier && (
                      <div className="rounded-xl bg-brand-surface p-4">
                        <div className="flex items-baseline justify-between">
                          <span className="text-xs font-medium text-brand-muted">Selected Fee</span>
                          {activeTier.isDiscountActive && (
                            <Badge variant="green">
                              Save {formatINR(activeTier.discountAmount)} ({activeTier.discountPercentage}% OFF)
                            </Badge>
                          )}
                        </div>
                        <div className="mt-1 flex items-baseline gap-2.5">
                          <span className="text-2xl font-extrabold text-brand-primary">
                            {formatINR(activeTier.effectivePrice)}
                          </span>
                          {activeTier.isDiscountActive && (
                            <span className="text-sm text-brand-muted line-through">
                              {formatINR(activeTier.originalPrice)}
                            </span>
                          )}
                        </div>
                        {activeTier.isDiscountActive && activeTier.offerEndDate && (
                          <p className="mt-1 text-xs font-medium text-brand-secondary">
                            Offer valid until {formatOfferDate(activeTier.offerEndDate)}
                          </p>
                        )}
                        <p className="mt-2 text-[11px] text-brand-muted">
                          Applicable taxes will be displayed clearly before payment.
                        </p>
                      </div>
                    )}
                  </>
                ) : (
                  <div className="rounded-xl bg-brand-surface p-4 text-sm text-brand-muted">
                    Pricing tiers for this course are managed in the Admin Dashboard. Contact our team for current batch fees.
                  </div>
                )}

                {/* Action Buttons */}
                <div className="space-y-2.5">
                  <Button
                    variant="primary"
                    size="lg"
                    to={`/register?course=${course.slug}&mode=${selectedMode}`}
                    className="w-full"
                  >
                    Enroll Now
                    <ArrowRight className="h-4 w-4" />
                  </Button>

                  <Button
                    variant="outline"
                    size="md"
                    onClick={onOpenDemoModal}
                    className="w-full"
                  >
                    <CalendarCheck className="h-4 w-4" />
                    Book Free Demo
                  </Button>

                  {publicPdf && (
                    <div className="grid grid-cols-2 gap-2 pt-2 border-t border-slate-100">
                      <Button
                        variant="ghost"
                        size="sm"
                        onClick={() => setPdfModalOpen(true)}
                        className="border border-slate-200"
                      >
                        <Eye className="h-3.5 w-3.5" />
                        View Full PDF
                      </Button>

                      {publicPdf.allow_download && publicPdf.file_url ? (
                        <a
                          href={publicPdf.file_url}
                          download
                          target="_blank"
                          rel="noopener noreferrer"
                          className="inline-flex items-center justify-center gap-1.5 rounded-lg border border-slate-200 px-3 py-2 text-xs font-semibold text-brand-navy hover:bg-brand-light"
                        >
                          <Download className="h-3.5 w-3.5" />
                          Download PDF
                        </a>
                      ) : (
                        <Button
                          variant="ghost"
                          size="sm"
                          onClick={() => setPdfModalOpen(true)}
                          className="border border-slate-200"
                        >
                          <FileText className="h-3.5 w-3.5" />
                          Syllabus Info
                        </Button>
                      )}
                    </div>
                  )}
                </div>
              </div>
            </aside>
          </div>

          {/* Related Courses */}
          {relatedCourses.length > 0 && (
            <div className="mt-16 border-t border-slate-200 pt-14">
              <h2 className="text-2xl font-bold text-brand-navy">Related Courses</h2>
              <div className="mt-6 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
                {relatedCourses.map((rel) => (
                  <CourseCard key={rel.id} course={rel} />
                ))}
              </div>
            </div>
          )}
        </div>
      </section>

      <PublicPdfModal
        isOpen={pdfModalOpen}
        onClose={() => setPdfModalOpen(false)}
        documentItem={publicPdf}
      />
    </>
  );
}
'@

Write-CodeFile "src/pages/BatchesPage.jsx" @'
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
        training_mode,
        start_date,
        end_date,
        schedule_text,
        capacity,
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

          {/* Status Tabs & Mode Filter */}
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
              <option value="group_5_8">Group Training (5-8)</option>
              <option value="group_3_4">Group Training (3-4)</option>
              <option value="one_to_one">One-to-One Training</option>
            </select>
          </div>

          {/* Batches Grid */}
          <div className="mt-8">
            {loading ? (
              <LoadingCardsSkeleton count={3} />
            ) : visibleBatches.length > 0 ? (
              <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
                {visibleBatches.map((batch) => {
                  const seatsLeft = Math.max(0, batch.capacity - batch.enrolled_count);
                  const fee = getFee(batch);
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
                            {TRAINING_MODE_SHORT_LABELS[batch.training_mode] || batch.training_mode}
                          </span>
                        </div>

                        <h2 className="mt-3 text-lg font-bold text-brand-navy">
                          {batch.course?.title || batch.batch_name}
                        </h2>
                        <p className="text-xs font-semibold text-brand-secondary">{batch.batch_name}</p>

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
                              <strong className="text-brand-navy">Schedule:</strong> {batch.schedule_text}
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
                                {seatsLeft > 0 ? `${seatsLeft} of ${batch.capacity}` : 'Batch Full'}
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
                        {batch.course?.slug && batch.status === 'upcoming' && seatsLeft > 0 ? (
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
'@

Write-CodeFile "src/pages/PricingPage.jsx" @'
import { useEffect, useState } from 'react';
import { ArrowRight, CalendarCheck, Check, Tag, User, Users } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import { calculateEffectivePrice, formatINR, formatOfferDate } from '../lib/pricing';
import PageHeader from '../components/common/PageHeader';
import SectionHeading from '../components/common/SectionHeading';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';
import { EmptyState, ErrorBanner } from '../components/common/StateViews';

const MODE_CARDS = [
  {
    key: 'group_5_8',
    icon: Users,
    title: 'Group Training (5-8 Students)',
    subtitle: 'Collaborative cohort learning at an accessible fee.',
    features: [
      'Live instructor-led sessions in batches of 5 to 8 learners',
      'Fixed weekly class schedule',
      'Full access to LMS modules, assignments, quizzes & PDFs',
      'Course completion certificate upon meeting criteria',
    ],
  },
  {
    key: 'group_3_4',
    icon: Users,
    title: 'Group Training (3-4 Students)',
    subtitle: 'Extra-small cohort for deeper Q&A and faster feedback.',
    features: [
      'Strictly capped at 3 to 4 participants per batch',
      'More individual doubt-clearing time during every session',
      'Full access to LMS modules, assignments, quizzes & PDFs',
      'Course completion certificate upon meeting criteria',
    ],
  },
  {
    key: 'one_to_one',
    icon: User,
    title: 'One-to-One Training',
    subtitle: 'Dedicated 1-on-1 mentorship tailored to your pace and schedule.',
    features: [
      '100% dedicated trainer focus on your learning goals',
      'Flexible session timings coordinated with your schedule',
      'Personalized pacing and project walkthroughs',
      'Full LMS access and completion certificate',
    ],
  },
];

export default function PricingPage({ onOpenDemoModal }) {
  const [courses, setCourses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchPricing = async () => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      setError('Database connection is not configured.');
      return;
    }

    setLoading(true);
    setError(null);

    const { data, error: fetchErr } = await supabase
      .from('courses')
      .select(`
        id,
        title,
        slug,
        duration_label,
        level,
        pricing:course_pricing(*)
      `)
      .eq('is_published', true)
      .eq('is_active', true)
      .order('display_order', { ascending: true });

    if (fetchErr) {
      setError(fetchErr.message);
    } else {
      setCourses(data || []);
    }
    setLoading(false);
  };

  useEffect(() => {
    fetchPricing();
  }, []);

  const renderPriceCell = (pricingList, mode) => {
    const raw = (pricingList || []).find(
      (p) => p.training_mode === mode && p.is_active && p.show_price
    );
    if (!raw) {
      return <span className="text-xs text-brand-muted">Not offered</span>;
    }
    const calc = calculateEffectivePrice(raw);
    if (!calc) return <span className="text-xs text-brand-muted">-</span>;

    return (
      <div>
        <div className="flex items-center gap-2">
          <span className="text-sm font-bold text-brand-primary">
            {formatINR(calc.effectivePrice)}
          </span>
          {calc.isDiscountActive && (
            <Badge variant="green">{calc.discountPercentage}% OFF</Badge>
          )}
        </div>
        {calc.isDiscountActive && (
          <div className="mt-0.5 text-xs text-brand-muted">
            <span className="line-through">{formatINR(calc.originalPrice)}</span>
            {calc.offerEndDate && (
              <span className="ml-1.5 text-[11px] text-brand-secondary">
                till {formatOfferDate(calc.offerEndDate)}
              </span>
            )}
          </div>
        )}
      </div>
    );
  };

  return (
    <>
      <PageHeader
        eyebrow="Transparent Fees"
        title="Training Modes & Course Pricing"
        description="Compare Group (5-8), Group (3-4), and One-to-One training options across all published HikeAxis programs."
        breadcrumbs={[{ label: 'Pricing' }]}
        actions={
          <Button variant="primary" onClick={onOpenDemoModal}>
            <CalendarCheck className="h-4 w-4" />
            Book a Free Demo
          </Button>
        }
      />

      {/* Mode Cards */}
      <section className="bg-white py-14">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-6 lg:grid-cols-3">
            {MODE_CARDS.map((card) => {
              const Icon = card.icon;
              return (
                <div
                  key={card.key}
                  className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-white p-6 shadow-card"
                >
                  <div>
                    <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
                      <Icon className="h-5 w-5" />
                    </div>
                    <h2 className="mt-4 text-lg font-bold text-brand-navy">{card.title}</h2>
                    <p className="mt-1 text-xs text-brand-muted">{card.subtitle}</p>
                    <ul className="mt-5 space-y-2.5 border-t border-slate-100 pt-4">
                      {card.features.map((feat, idx) => (
                        <li key={idx} className="flex items-start gap-2 text-xs text-brand-navy">
                          <Check className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                          <span>{feat}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                </div>
              );
            })}
          </div>

          {/* Live Course Pricing Matrix */}
          <div className="mt-16">
            <SectionHeading
              eyebrow="Live Catalog Fees"
              title="Course-Wise Fee Comparison"
              description="Prices and active discounts update automatically from our Admin Pricing system. Applicable taxes are shown clearly prior to checkout."
            />

            {error && (
              <div className="mb-6">
                <ErrorBanner message={error} onRetry={fetchPricing} />
              </div>
            )}

            {loading ? (
              <div className="h-48 rounded-2xl bg-slate-100 animate-pulse" />
            ) : courses.length > 0 ? (
              <div className="overflow-x-auto rounded-2xl border border-slate-200 shadow-card">
                <table className="min-w-full divide-y divide-slate-200 text-left text-sm">
                  <thead className="bg-brand-primary text-xs font-semibold uppercase tracking-wider text-white">
                    <tr>
                      <th className="px-5 py-4">Course</th>
                      <th className="px-5 py-4">Duration</th>
                      <th className="px-5 py-4">Group (5-8)</th>
                      <th className="px-5 py-4">Group (3-4)</th>
                      <th className="px-5 py-4">One-to-One</th>
                      <th className="px-5 py-4 text-right">Action</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-200 bg-white">
                    {courses.map((course) => (
                      <tr key={course.id} className="hover:bg-brand-surface/60">
                        <td className="px-5 py-4">
                          <span className="font-bold text-brand-navy">{course.title}</span>
                          <span className="block text-xs text-brand-muted">{course.level}</span>
                        </td>
                        <td className="px-5 py-4 text-xs font-medium text-brand-navy">
                          {course.duration_label}
                        </td>
                        <td className="px-5 py-4">{renderPriceCell(course.pricing, 'group_5_8')}</td>
                        <td className="px-5 py-4">{renderPriceCell(course.pricing, 'group_3_4')}</td>
                        <td className="px-5 py-4">{renderPriceCell(course.pricing, 'one_to_one')}</td>
                        <td className="px-5 py-4 text-right">
                          <Button variant="outline" size="sm" to={`/courses/${course.slug}`}>
                            Select Mode
                            <ArrowRight className="h-3.5 w-3.5" />
                          </Button>
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            ) : (
              <EmptyState
                icon={Tag}
                title="Course pricing will appear here once courses are published"
                description="When Admin adds and publishes courses with pricing tiers, they appear in this comparison table automatically."
                action={
                  <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                    Enquire About Fees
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
'@

Write-CodeFile "src/pages/ContactPage.jsx" @'
import { CalendarCheck } from 'lucide-react';
import PageHeader from '../components/common/PageHeader';
import Button from '../components/common/Button';
import ContactEnquirySection from '../components/home/ContactEnquirySection';

export default function ContactPage({ courses = [], settings = null, onOpenDemoModal }) {
  return (
    <>
      <PageHeader
        eyebrow="Contact & Admissions"
        title="Contact HikeAxis"
        description="Reach out for course counseling, batch timings, One-to-One coaching, or corporate training enquiries."
        breadcrumbs={[{ label: 'Contact Us' }]}
        actions={
          <Button variant="primary" onClick={onOpenDemoModal}>
            <CalendarCheck className="h-4 w-4" />
            Book a Free Demo
          </Button>
        }
      />
      <ContactEnquirySection courses={courses} settings={settings} />
    </>
  );
}
'@

Write-CodeFile "src/pages/FaqPage.jsx" @'
import { useState } from 'react';
import { CalendarCheck, Search } from 'lucide-react';
import PageHeader from '../components/common/PageHeader';
import Button from '../components/common/Button';
import FaqSection from '../components/home/FaqSection';

export default function FaqPage({ faqs = [], loading, onOpenDemoModal }) {
  const [query, setQuery] = useState('');

  const filtered = query.trim()
    ? faqs.filter(
        (f) =>
          f.question.toLowerCase().includes(query.toLowerCase()) ||
          f.answer.toLowerCase().includes(query.toLowerCase())
      )
    : faqs;

  return (
    <>
      <PageHeader
        eyebrow="Help Center"
        title="Frequently Asked Questions"
        description="Answers to common questions about HikeAxis training programs, batches, demo sessions, payments, and certificates."
        breadcrumbs={[{ label: 'FAQs' }]}
        actions={
          <Button variant="primary" onClick={onOpenDemoModal}>
            <CalendarCheck className="h-4 w-4" />
            Book a Free Demo
          </Button>
        }
      />

      {faqs.length > 0 && (
        <div className="mx-auto max-w-4xl px-4 pt-10 sm:px-6 lg:px-8">
          <div className="relative">
            <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-brand-muted" />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search questions..."
              className="block w-full rounded-xl border border-slate-300 bg-white py-2.5 pl-10 pr-4 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
            />
          </div>
        </div>
      )}

      <FaqSection faqs={filtered} loading={loading} />
    </>
  );
}
'@

Write-CodeFile "src/pages/CorporateTrainingPage.jsx" @'
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Building2, CheckCircle2, Loader2, Send, ShieldCheck, Users } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import PageHeader from '../components/common/PageHeader';
import Button from '../components/common/Button';

const corpSchema = z.object({
  full_name: z.string().trim().min(2, 'Please enter your name.'),
  email: z.string().trim().email('Please enter a valid work email.'),
  phone: z.string().trim().min(10, 'Please enter a valid phone number.'),
  company_name: z.string().trim().min(2, 'Please enter your organization name.'),
  team_size: z.string().trim().min(1, 'Please indicate estimated team size.'),
  course_interest_text: z.string().trim().min(2, 'Please specify required skills or technologies.'),
  message: z.string().trim().min(10, 'Please share brief training objectives.'),
});

export default function CorporateTrainingPage() {
  const [status, setStatus] = useState({ type: 'idle', message: '' });

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm({
    resolver: zodResolver(corpSchema),
  });

  const onSubmit = async (values) => {
    if (!isSupabaseConfigured || !supabase) {
      setStatus({ type: 'error', message: 'Database connection is not configured.' });
      return;
    }

    const { error } = await supabase.from('enquiries').insert([
      {
        enquiry_type: 'corporate',
        full_name: `${values.full_name} (${values.company_name})`,
        email: values.email,
        phone: values.phone,
        course_interest_text: `${values.course_interest_text} | Team Size: ${values.team_size}`,
        training_preference: 'group_5_8',
        message: values.message,
        status: 'new',
      },
    ]);

    if (error) {
      setStatus({ type: 'error', message: error.message });
      return;
    }

    reset();
    setStatus({
      type: 'success',
      message: 'Your corporate training enquiry has been submitted. Our team will contact you to discuss curriculum customization and schedules.',
    });
  };

  return (
    <>
      <PageHeader
        eyebrow="For Teams & Organizations"
        title="Corporate IT Training"
        description="Structured, instructor-led online upskilling programs tailored for engineering, project management, cloud, and operations teams."
        breadcrumbs={[{ label: 'Corporate Training' }]}
      />

      <section className="bg-white py-14">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-10 lg:grid-cols-12">
            <div className="space-y-6 lg:col-span-5">
              <h2 className="text-2xl font-bold text-brand-navy">
                Practical Upskilling for Modern IT Teams
              </h2>
              <p className="text-sm leading-relaxed text-brand-muted">
                HikeAxis delivers live online cohort training aligned with your organization&apos;s
                tools, delivery methodologies, and project milestones.
              </p>

              <div className="space-y-4">
                <div className="flex items-start gap-3 rounded-xl border border-slate-200 bg-brand-surface p-4">
                  <Building2 className="mt-0.5 h-5 w-5 shrink-0 text-brand-primary" />
                  <div>
                    <h3 className="text-sm font-bold text-brand-navy">Role-Aligned Syllabi</h3>
                    <p className="mt-1 text-xs text-brand-muted">
                      Modules mapped to your team&apos;s current skill baseline and project stack.
                    </p>
                  </div>
                </div>

                <div className="flex items-start gap-3 rounded-xl border border-slate-200 bg-brand-surface p-4">
                  <Users className="mt-0.5 h-5 w-5 shrink-0 text-brand-primary" />
                  <div>
                    <h3 className="text-sm font-bold text-brand-navy">Dedicated Live Cohorts</h3>
                    <p className="mt-1 text-xs text-brand-muted">
                      Interactive small-group delivery with hands-on exercises and trainer reviews.
                    </p>
                  </div>
                </div>

                <div className="flex items-start gap-3 rounded-xl border border-slate-200 bg-brand-surface p-4">
                  <ShieldCheck className="mt-0.5 h-5 w-5 shrink-0 text-brand-primary" />
                  <div>
                    <h3 className="text-sm font-bold text-brand-navy">Attendance &amp; Assessment Tracking</h3>
                    <p className="mt-1 text-xs text-brand-muted">
                      Structured LMS tracking for participation, quiz scores, and completion records.
                    </p>
                  </div>
                </div>
              </div>
            </div>

            <div className="lg:col-span-7">
              <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card sm:p-8">
                <h3 className="text-lg font-bold text-brand-navy">Request a Corporate Training Proposal</h3>

                {status.type === 'success' && (
                  <div className="mt-4 flex items-start gap-2.5 rounded-xl border border-emerald-200 bg-emerald-50 p-4 text-sm text-emerald-800">
                    <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-emerald-600" />
                    <p>{status.message}</p>
                  </div>
                )}

                {status.type === 'error' && (
                  <div className="mt-4 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
                    {status.message}
                  </div>
                )}

                <form onSubmit={handleSubmit(onSubmit)} className="mt-5 space-y-4" noValidate>
                  <div className="grid gap-4 sm:grid-cols-2">
                    <div>
                      <label className="block text-sm font-medium text-brand-navy">Contact Person *</label>
                      <input
                        type="text"
                        {...register('full_name')}
                        placeholder="Full name"
                        className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm"
                      />
                      {errors.full_name && <p className="mt-1 text-xs text-red-600">{errors.full_name.message}</p>}
                    </div>
                    <div>
                      <label className="block text-sm font-medium text-brand-navy">Organization Name *</label>
                      <input
                        type="text"
                        {...register('company_name')}
                        placeholder="Company / Institution"
                        className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm"
                      />
                      {errors.company_name && <p className="mt-1 text-xs text-red-600">{errors.company_name.message}</p>}
                    </div>
                  </div>

                  <div className="grid gap-4 sm:grid-cols-2">
                    <div>
                      <label className="block text-sm font-medium text-brand-navy">Work Email *</label>
                      <input
                        type="email"
                        {...register('email')}
                        placeholder="name@company.com"
                        className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm"
                      />
                      {errors.email && <p className="mt-1 text-xs text-red-600">{errors.email.message}</p>}
                    </div>
                    <div>
                      <label className="block text-sm font-medium text-brand-navy">Phone Number *</label>
                      <input
                        type="tel"
                        {...register('phone')}
                        placeholder="+91 98765 43210"
                        className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm"
                      />
                      {errors.phone && <p className="mt-1 text-xs text-red-600">{errors.phone.message}</p>}
                    </div>
                  </div>

                  <div className="grid gap-4 sm:grid-cols-2">
                    <div>
                      <label className="block text-sm font-medium text-brand-navy">Estimated Team Size *</label>
                      <input
                        type="text"
                        {...register('team_size')}
                        placeholder="e.g., 10-15 participants"
                        className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm"
                      />
                      {errors.team_size && <p className="mt-1 text-xs text-red-600">{errors.team_size.message}</p>}
                    </div>
                    <div>
                      <label className="block text-sm font-medium text-brand-navy">Training Topics / Tools *</label>
                      <input
                        type="text"
                        {...register('course_interest_text')}
                        placeholder="e.g., Agile, Jira, AWS, React"
                        className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm"
                      />
                      {errors.course_interest_text && (
                        <p className="mt-1 text-xs text-red-600">{errors.course_interest_text.message}</p>
                      )}
                    </div>
                  </div>

                  <div>
                    <label className="block text-sm font-medium text-brand-navy">Training Objectives &amp; Timeline *</label>
                    <textarea
                      rows={4}
                      {...register('message')}
                      placeholder="Describe skill goals, preferred schedule, and target start date..."
                      className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm"
                    />
                    {errors.message && <p className="mt-1 text-xs text-red-600">{errors.message.message}</p>}
                  </div>

                  <Button type="submit" variant="primary" size="lg" disabled={isSubmitting}>
                    {isSubmitting ? <Loader2 className="h-4 w-4 animate-spin" /> : <Send className="h-4 w-4" />}
                    {isSubmitting ? 'Submitting...' : 'Submit Corporate Enquiry'}
                  </Button>
                </form>
              </div>
            </div>
          </div>
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/pages/CareersPage.jsx" @'
import { useEffect, useState } from 'react';
import { Briefcase, MapPin } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import PageHeader from '../components/common/PageHeader';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';
import { EmptyState } from '../components/common/StateViews';

export default function CareersPage() {
  const [openings, setOpenings] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function loadCareers() {
      if (!isSupabaseConfigured || !supabase) {
        setLoading(false);
        return;
      }
      const { data } = await supabase
        .from('career_openings')
        .select('*')
        .eq('is_published', true)
        .order('created_at', { ascending: false });
      setOpenings(data || []);
      setLoading(false);
    }
    loadCareers();
  }, []);

  return (
    <>
      <PageHeader
        eyebrow="Work With Us"
        title="Careers & Trainer Opportunities"
        description="Explore open instructor, curriculum, and operations roles published by the HikeAxis team."
        breadcrumbs={[{ label: 'Careers' }]}
      />

      <section className="bg-white py-14">
        <div className="mx-auto max-w-5xl px-4 sm:px-6 lg:px-8">
          {loading ? (
            <div className="h-40 rounded-2xl bg-slate-100 animate-pulse" />
          ) : openings.length > 0 ? (
            <div className="space-y-6">
              {openings.map((job) => (
                <div key={job.id} className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <div className="flex flex-wrap items-center justify-between gap-3">
                    <div>
                      <div className="flex flex-wrap items-center gap-2">
                        {job.department && <Badge variant="blue">{job.department}</Badge>}
                        <Badge variant="neutral">{job.employment_type}</Badge>
                      </div>
                      <h2 className="mt-2 text-xl font-bold text-brand-navy">{job.title}</h2>
                      <p className="mt-1 inline-flex items-center gap-1.5 text-xs text-brand-muted">
                        <MapPin className="h-3.5 w-3.5 text-brand-secondary" />
                        {job.location}
                      </p>
                    </div>
                    <Button variant="primary" size="sm" to="/contact">
                      Apply / Enquire
                    </Button>
                  </div>
                  <p className="mt-4 text-sm leading-relaxed text-brand-muted">{job.summary}</p>
                </div>
              ))}
            </div>
          ) : (
            <EmptyState
              icon={Briefcase}
              title="No active job openings published right now"
              description="Openings added in the HikeAxis Admin Dashboard appear here automatically. Experienced IT practitioners interested in part-time mentoring can share their profile via our Contact page."
              action={
                <Button variant="primary" size="sm" to="/contact">
                  Share Trainer Profile
                </Button>
              }
            />
          )}
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/pages/LegalPage.jsx" @'
import { useEffect, useState } from 'react';
import { AlertCircle } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import PageHeader from '../components/common/PageHeader';

const DEFAULT_LEGAL_DOCS = {
  'privacy-policy': {
    title: 'Privacy Policy',
    sections: [
      {
        heading: '1. Information We Collect',
        body: 'HikeAxis collects personal details you voluntarily provide during demo bookings, course enquiries, student registration, enrollment, and LMS usage—including your full name, email address, phone number, enrolled courses, assignments, quiz attempts, attendance records, and payment transaction references.',
      },
      {
        heading: '2. How We Use Information',
        body: 'We use collected data strictly to deliver online training sessions, manage batch schedules, verify payments, provide LMS access, issue completion certificates, and respond to support or admissions requests.',
      },
      {
        heading: '3. Payment Security',
        body: 'Online payments are processed through Razorpay. HikeAxis does not store credit card, debit card, CVV, or net-banking credentials on its servers.',
      },
      {
        heading: '4. Data Protection & User Rights',
        body: 'Access to student records, private study materials, and personal profiles is restricted through role-based access controls and database security policies. You may contact HikeAxis to request correction or deletion of your personal account records in accordance with applicable Indian data protection laws.',
      },
    ],
  },
  'terms-and-conditions': {
    title: 'Terms and Conditions',
    sections: [
      {
        heading: '1. Acceptance of Terms',
        body: 'By accessing the HikeAxis website, registering for a student account, or enrolling in any training program, you agree to comply with these Terms and Conditions.',
      },
      {
        heading: '2. Account Responsibility',
        body: 'Student accounts are intended for individual use by the registered learner. Sharing login credentials, distributing proprietary course PDFs, or recording live sessions without written authorization is prohibited.',
      },
      {
        heading: '3. Course Content & Schedules',
        body: 'HikeAxis reserves the right to update module topics to reflect current industry tools and adjust batch schedules with prior notice to enrolled participants.',
      },
      {
        heading: '4. Governing Law',
        body: 'These terms shall be governed by and construed in accordance with the laws of India.',
      },
    ],
  },
  'refund-policy': {
    title: 'Refund and Cancellation Policy',
    sections: [
      {
        heading: '1. Pre-Enrollment Evaluation',
        body: 'Prospective learners are encouraged to attend a free demo session and review the full course syllabus before completing enrollment.',
      },
      {
        heading: '2. Cancellation Before Batch Commencement',
        body: 'Written cancellation requests submitted prior to the start of the first scheduled class are reviewed in accordance with the batch fee terms communicated at enrollment, after deducting any applicable payment gateway or administrative processing charges.',
      },
      {
        heading: '3. After Course Commencement',
        body: 'Once live sessions have commenced and LMS study materials have been accessed, fees are generally non-refundable unless a batch is cancelled by HikeAxis.',
      },
      {
        heading: '4. Batch Cancellation by HikeAxis',
        body: 'If HikeAxis cancels a scheduled batch due to unforeseen operational reasons, enrolled learners may opt for a transfer to an upcoming batch or a full refund of the paid course fee.',
      },
    ],
  },
  'payment-policy': {
    title: 'Payment Policy',
    sections: [
      {
        heading: '1. Accepted Payment Methods',
        body: 'All online course fees are processed securely via Razorpay using UPI, debit/credit cards, and net banking in Indian Rupees (INR).',
      },
      {
        heading: '2. Pricing, Discounts & Taxes',
        body: 'Displayed course fees reflect active Admin-configured pricing for the selected training mode (Group 5-8, Group 3-4, or One-to-One). Applicable taxes and final payable amounts are displayed clearly prior to payment confirmation.',
      },
      {
        heading: '3. Payment Verification & Receipts',
        body: 'Course enrollment is activated upon server-side payment verification. Digital payment receipts are recorded in your Student Dashboard under Payment History.',
      },
    ],
  },
  'enrollment-policy': {
    title: 'Enrollment Policy',
    sections: [
      {
        heading: '1. Registration & Seat Confirmation',
        body: 'Group batch seats are allocated on a confirmed payment basis up to the published batch capacity (3-4 or 5-8 learners). One-to-One enrollments are scheduled mutually with the assigned trainer.',
      },
      {
        heading: '2. Batch Transfers',
        body: 'Requests to shift between batches prior to batch start are subject to seat availability and Admin approval.',
      },
      {
        heading: '3. Certificate Eligibility',
        body: 'Course completion certificates are issued upon fulfilling minimum attendance, assignment, and assessment requirements defined for the enrolled program.',
      },
    ],
  },
  'code-of-conduct': {
    title: 'Student Code of Conduct',
    sections: [
      {
        heading: '1. Respectful Learning Environment',
        body: 'Learners are expected to maintain professional, respectful communication with trainers and fellow participants during live sessions and inside LMS forums or support channels.',
      },
      {
        heading: '2. Academic Integrity',
        body: 'Submitted assignments, project deliverables, and quiz responses must represent the learner’s own work.',
      },
      {
        heading: '3. Intellectual Property Respect',
        body: 'Course PDFs, presentations, assignments, and session materials provided inside the HikeAxis LMS are licensed strictly for personal educational use and may not be resold or publicly redistributed.',
      },
    ],
  },
};

export default function LegalPage({ slug }) {
  const fallback = DEFAULT_LEGAL_DOCS[slug] || { title: 'Policy Document', sections: [] };
  const [dbDoc, setDbDoc] = useState(null);

  useEffect(() => {
    let active = true;
    async function loadLegal() {
      setDbDoc(null);
      if (!isSupabaseConfigured || !supabase) return;
      const { data } = await supabase
        .from('legal_pages')
        .select('*')
        .eq('slug', slug)
        .eq('is_published', true)
        .maybeSingle();
      if (active && data) {
        setDbDoc(data);
      }
    }
    loadLegal();
    return () => {
      active = false;
    };
  }, [slug]);

  const title = dbDoc?.title || fallback.title;

  return (
    <>
      <PageHeader
        eyebrow="HikeAxis Policy"
        title={title}
        description={
          dbDoc?.last_updated_label
            ? `Last updated: ${dbDoc.last_updated_label}`
            : 'Editable policy draft managed through the HikeAxis Admin Panel.'
        }
        breadcrumbs={[{ label: title }]}
      />

      <section className="bg-white py-14">
        <div className="mx-auto max-w-4xl px-4 sm:px-6 lg:px-8">
          <div className="mb-8 flex items-start gap-3 rounded-xl border border-amber-200 bg-amber-50 p-4 text-xs text-amber-900">
            <AlertCircle className="mt-0.5 h-4 w-4 shrink-0 text-amber-600" />
            <p>
              <strong>Draft Notice:</strong> This policy document is provided as an editable template
              for HikeAxis and should be reviewed by legal counsel for compliance with applicable
              Indian laws prior to commercial production launch.
            </p>
          </div>

          {dbDoc?.content_markdown ? (
            <div className="whitespace-pre-line rounded-2xl border border-slate-200 bg-white p-6 text-sm leading-relaxed text-brand-navy shadow-card sm:p-8">
              {dbDoc.content_markdown}
            </div>
          ) : (
            <div className="space-y-6 rounded-2xl border border-slate-200 bg-white p-6 shadow-card sm:p-8">
              {fallback.sections.map((sec) => (
                <div key={sec.heading}>
                  <h2 className="text-lg font-bold text-brand-navy">{sec.heading}</h2>
                  <p className="mt-2 text-sm leading-relaxed text-brand-muted">{sec.body}</p>
                </div>
              ))}
            </div>
          )}
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/App.jsx" @'
import { useEffect, useState } from 'react';
import { BrowserRouter, Route, Routes, useLocation } from 'react-router-dom';
import MainLayout from './components/layout/MainLayout';
import DemoBookingModal from './components/common/DemoBookingModal';
import { useHomepageData } from './hooks/useHomepageData';
import HomePage from './pages/HomePage';
import AboutPage from './pages/AboutPage';
import CoursesPage from './pages/CoursesPage';
import CourseDetailsPage from './pages/CourseDetailsPage';
import BatchesPage from './pages/BatchesPage';
import PricingPage from './pages/PricingPage';
import ContactPage from './pages/ContactPage';
import FaqPage from './pages/FaqPage';
import CorporateTrainingPage from './pages/CorporateTrainingPage';
import CareersPage from './pages/CareersPage';
import LegalPage from './pages/LegalPage';
import PhaseRoutePlaceholder from './pages/PhaseRoutePlaceholder';
import NotFoundPage from './pages/NotFoundPage';

function ScrollToTop() {
  const { pathname } = useLocation();
  useEffect(() => {
    window.scrollTo(0, 0);
  }, [pathname]);
  return null;
}

export default function App() {
  const homepageState = useHomepageData();
  const [demoModalOpen, setDemoModalOpen] = useState(false);

  const openDemoModal = () => setDemoModalOpen(true);
  const closeDemoModal = () => setDemoModalOpen(false);

  return (
    <BrowserRouter>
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

          {/* Phase 3 Auth Routes */}
          <Route
            path="/login"
            element={
              <PhaseRoutePlaceholder
                title="Portal Login"
                phase="Phase 3"
                description="Supabase Authentication for Students, Trainers, and Admins will be built in Phase 3."
              />
            }
          />
          <Route
            path="/register"
            element={
              <PhaseRoutePlaceholder
                title="Student Registration"
                phase="Phase 3"
                description="Secure student self-registration with email verification will be built in Phase 3."
              />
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
    </BrowserRouter>
  );
}
'@

Write-Host ""
Write-Host "Phase 2 pages and components created successfully!" -ForegroundColor Cyan
