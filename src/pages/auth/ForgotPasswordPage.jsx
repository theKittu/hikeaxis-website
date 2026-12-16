import { useState } from 'react';
import { Link } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { ArrowLeft, CheckCircle2, KeyRound, Loader2 } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import Button from '../../components/common/Button';

const forgotSchema = z.object({
  email: z.string().trim().email('Please enter your registered email address.'),
});

export default function ForgotPasswordPage() {
  const { requestPasswordReset } = useAuth();
  const [sent, setSent] = useState(false);
  const [serverError, setServerError] = useState('');

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm({
    resolver: zodResolver(forgotSchema),
  });

  const onSubmit = async (values) => {
    setServerError('');
    const { error } = await requestPasswordReset(values.email);
    if (error) {
      setServerError(error.message || 'Unable to send reset link.');
      return;
    }
    setSent(true);
  };

  return (
    <section className="bg-brand-surface/70 py-14 sm:py-20">
      <div className="mx-auto max-w-md px-4 sm:px-6">
        <div className="rounded-2xl border border-slate-200 bg-white p-7 shadow-card sm:p-8">
          <div className="text-center">
            <div className="mx-auto flex h-11 w-11 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
              <KeyRound className="h-5 w-5" />
            </div>
            <h1 className="mt-3 text-2xl font-extrabold text-brand-navy">Reset Your Password</h1>
            <p className="mt-1.5 text-sm text-brand-muted">
              Enter your account email and we will send you a secure password reset link.
            </p>
          </div>

          {sent ? (
            <div className="mt-6 rounded-xl border border-emerald-200 bg-emerald-50 p-5 text-center">
              <CheckCircle2 className="mx-auto h-9 w-9 text-emerald-600" />
              <h2 className="mt-2.5 text-base font-bold text-emerald-950">Reset Email Sent</h2>
              <p className="mt-1 text-sm text-emerald-800">
                Check your email inbox and click the reset link to set a new password.
              </p>
              <div className="mt-5">
                <Button variant="primary" to="/login" className="w-full">
                  Return to Login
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
                <label htmlFor="forgot-email" className="block text-sm font-medium text-brand-navy">
                  Email Address
                </label>
                <input
                  id="forgot-email"
                  type="email"
                  {...register('email')}
                  placeholder="you@example.com"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                />
                {errors.email && (
                  <p className="mt-1 text-xs text-red-600">{errors.email.message}</p>
                )}
              </div>

              <Button type="submit" variant="primary" size="lg" disabled={isSubmitting} className="w-full">
                {isSubmitting && <Loader2 className="h-4 w-4 animate-spin" />}
                {isSubmitting ? 'Sending Link...' : 'Send Password Reset Link'}
              </Button>
            </form>
          )}

          <div className="mt-6 text-center">
            <Link
              to="/login"
              className="inline-flex items-center gap-1.5 text-sm font-semibold text-brand-primary hover:underline"
            >
              <ArrowLeft className="h-4 w-4" />
              Back to Login
            </Link>
          </div>
        </div>
      </div>
    </section>
  );
}