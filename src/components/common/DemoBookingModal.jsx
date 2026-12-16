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
  training_preference: z.enum(['one_to_one', 'group_2_4', 'group_5_10', 'undecided']),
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
                  <option value="group_2_4">Group Training (2–4 Students)</option>
                  <option value="group_5_10">Group Training (5–10 Students)</option>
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