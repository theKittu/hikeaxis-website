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
        training_preference: 'group_5_10',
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