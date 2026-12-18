import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { CheckCircle2, Clock, Loader2, Mail, MapPin, Phone, Send } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../../lib/supabase';
import Button from '../common/Button';
import SectionHeading from '../common/SectionHeading';

const enquirySchema = z.object({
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
  message: z.string().trim().min(10, 'Please share a brief message (at least 10 characters).'),
});

export default function ContactEnquirySection({ courses = [], settings = null }) {
  const [submitState, setSubmitState] = useState({ status: 'idle', message: '' });

  useEffect(() => {
    if (submitState.status !== 'success') return;
    const timer = setTimeout(() => {
      setSubmitState({ status: 'idle', message: '' });
    }, 5000); // 5000 ms = 5 seconds
    return () => clearTimeout(timer);
  }, [submitState.status]);

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm({
    resolver: zodResolver(enquirySchema),
    defaultValues: {
      full_name: '',
      email: '',
      phone: '',
      course_id: '',
      course_interest_text: '',
      training_preference: 'undecided',
      message: '',
    },
  });

  const onSubmit = async (values) => {
    if (!isSupabaseConfigured || !supabase) {
      setSubmitState({
        status: 'error',
        message: 'Supabase is not connected yet. Please add your keys to .env.',
      });
      return;
    }

    setSubmitState({ status: 'idle', message: '' });

    const selectedCourse = courses.find((c) => c.id === values.course_id);
    const courseLabel = selectedCourse?.title || values.course_interest_text || null;

    const { error } = await supabase.from('enquiries').insert([
      {
        enquiry_type: 'contact',
        full_name: values.full_name,
        email: values.email,
        phone: values.phone,
        course_id: values.course_id || null,
        course_interest_text: courseLabel,
        training_preference: values.training_preference,
        message: values.message,
        status: 'new',
      },
    ]);

    if (error) {
      setSubmitState({
        status: 'error',
        message: error.message || 'Unable to submit enquiry. Please try again.',
      });
      return;
    }

    const { error: emailErr } = await supabase.functions.invoke('send-form-email', {
      body: {
        name: values.full_name,
        email: values.email,
        phone: values.phone,
        course: courseLabel,
        trainingPreference: values.training_preference,
        message: values.message,
      },
    });

    if (emailErr) {
      console.error('Email notification failed:', emailErr);
    }

    reset();
    setSubmitState({
      status: 'success',
      message: emailErr
        ? 'Thank you for reaching out. Your enquiry has been recorded, though email confirmation could not be sent automatically.'
        : 'Thank you for reaching out. Your enquiry has been recorded and a confirmation email has been sent.',
    });
  };

  return (
    <section id="contact-enquiry" className="border-t border-slate-200 bg-brand-surface py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid gap-10 lg:grid-cols-12">
          <div className="lg:col-span-5">
            <SectionHeading
              eyebrow="Get in Touch"
              title="Contact & Course Enquiry"
              description="Have questions about course syllabi, batch timings, One-to-One coaching, or corporate training? Send us a message."
            />

            <div className="space-y-4 rounded-xl border border-slate-200 bg-white p-6 shadow-card">
              <h3 className="text-sm font-bold uppercase tracking-wider text-brand-primary">
                HikeAxis Admissions &amp; Support
              </h3>
              {settings?.support_email || settings?.support_phone || settings?.office_address ? (
                <ul className="space-y-3 text-sm text-brand-muted">
                  {settings.support_email && (
                    <li className="flex items-start gap-3">
                      <Mail className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <a href={`mailto:${settings.support_email}`} className="hover:text-brand-primary">
                        {settings.support_email}
                      </a>
                    </li>
                  )}
                  {settings.support_phone && (
                    <li className="flex items-start gap-3">
                      <Phone className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <a href={`tel:${settings.support_phone}`} className="hover:text-brand-primary">
                        {settings.support_phone}
                      </a>
                    </li>
                  )}
                  {settings.office_address && (
                    <li className="flex items-start gap-3">
                      <MapPin className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <span>{settings.office_address}</span>
                    </li>
                  )}
                  {settings.business_hours && (
                    <li className="flex items-start gap-3">
                      <Clock className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <span>{settings.business_hours}</span>
                    </li>
                  )}
                </ul>
              ) : (
                <p className="text-sm leading-relaxed text-brand-muted">
                  Submit the enquiry form with your preferred course and training mode. Official
                  contact details configured in the Admin Panel will appear here automatically.
                </p>
              )}
            </div>
          </div>

          <div className="lg:col-span-7">
            <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card sm:p-8">
              {submitState.status === 'success' && (
                <div className="mb-6 flex items-start gap-3 rounded-xl border border-emerald-200 bg-emerald-50 p-4 text-sm text-emerald-800">
                  <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-emerald-600" />
                  <p>{submitState.message}</p>
                </div>
              )}

              {submitState.status === 'error' && (
                <div className="mb-6 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
                  {submitState.message}
                </div>
              )}

              <form onSubmit={handleSubmit(onSubmit)} className="space-y-4" noValidate>
                <div className="grid gap-4 sm:grid-cols-2">
                  <div>
                    <label htmlFor="enq-name" className="block text-sm font-medium text-brand-navy">
                      Full Name <span className="text-red-600">*</span>
                    </label>
                    <input
                      id="enq-name"
                      type="text"
                      {...register('full_name')}
                      placeholder="Your full name"
                      className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    />
                    {errors.full_name && (
                      <p className="mt-1 text-xs text-red-600">{errors.full_name.message}</p>
                    )}
                  </div>

                  <div>
                    <label htmlFor="enq-email" className="block text-sm font-medium text-brand-navy">
                      Email Address <span className="text-red-600">*</span>
                    </label>
                    <input
                      id="enq-email"
                      type="email"
                      {...register('email')}
                      placeholder="you@example.com"
                      className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    />
                    {errors.email && (
                      <p className="mt-1 text-xs text-red-600">{errors.email.message}</p>
                    )}
                  </div>
                </div>

                <div className="grid gap-4 sm:grid-cols-2">
                  <div>
                    <label htmlFor="enq-phone" className="block text-sm font-medium text-brand-navy">
                      Phone Number <span className="text-red-600">*</span>
                    </label>
                    <input
                      id="enq-phone"
                      type="tel"
                      {...register('phone')}
                      placeholder="+91 98765 43210"
                      className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    />
                    {errors.phone && (
                      <p className="mt-1 text-xs text-red-600">{errors.phone.message}</p>
                    )}
                  </div>

                  <div>
                    <label htmlFor="enq-mode" className="block text-sm font-medium text-brand-navy">
                      Training Preference
                    </label>
                    <select
                      id="enq-mode"
                      {...register('training_preference')}
                      className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    >
                      <option value="undecided">Not decided yet</option>
                      <option value="one_to_one">One-to-One Training</option>
                      <option value="group_2_4">Group Training (3-4 Students)</option>
                      <option value="group_5_10">Group Training (5-8 Students)</option>
                    </select>
                  </div>
                </div>

                <div>
                  <label htmlFor="enq-course" className="block text-sm font-medium text-brand-navy">
                    Course Interested In
                  </label>
                  {courses.length > 0 ? (
                    <select
                      id="enq-course"
                      {...register('course_id')}
                      className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    >
                      <option value="">Select a course (Optional)</option>
                      {courses.map((course) => (
                        <option key={course.id} value={course.id}>
                          {course.title}
                        </option>
                      ))}
                    </select>
                  ) : (
                    <input
                      id="enq-course"
                      type="text"
                      {...register('course_interest_text')}
                      placeholder="Enter course or skill topic"
                      className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    />
                  )}
                </div>

                <div>
                  <label htmlFor="enq-message" className="block text-sm font-medium text-brand-navy">
                    Message <span className="text-red-600">*</span>
                  </label>
                  <textarea
                    id="enq-message"
                    rows={4}
                    {...register('message')}
                    placeholder="Tell us about your background, target skills, or questions..."
                    className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                  />
                  {errors.message && (
                    <p className="mt-1 text-xs text-red-600">{errors.message.message}</p>
                  )}
                </div>

                <Button type="submit" variant="primary" size="lg" disabled={isSubmitting} className="w-full sm:w-auto">
                  {isSubmitting ? (
                    <Loader2 className="h-4 w-4 animate-spin" />
                  ) : (
                    <Send className="h-4 w-4" />
                  )}
                  {isSubmitting ? 'Sending Enquiry...' : 'Submit Enquiry'}
                </Button>
              </form>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
