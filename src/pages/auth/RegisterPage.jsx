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
    return <Navigate to={getPrimaryDashboardPath()} replace />;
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

          {courseSlug && (
            <div className="mt-4 rounded-lg border border-blue-200 bg-brand-light/70 px-3.5 py-2.5 text-xs text-brand-primary">
              Continuing enrollment for course: <strong>{courseSlug}</strong>
              {modeParam ? ' (' + modeParam + ')' : ''}
            </div>
          )}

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
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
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
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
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
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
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
                    className="block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 pr-10 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword((p) => !p)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 text-brand-muted hover:text-brand-navy"
                    aria-label={showPassword ? 'Hide password' : 'Show password'}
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
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                />
                {errors.confirm_password && (
                  <p className="mt-1 text-xs text-red-600">{errors.confirm_password.message}</p>
                )}
              </div>

              <div className="flex items-start gap-2 rounded-lg bg-brand-surface p-3 text-xs text-brand-muted">
                <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                <span>
                  Public registration creates a <strong>Student</strong> account. Trainer and Admin accounts are provisioned securely by HikeAxis administration.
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
            <Link to="/login" className="font-semibold text-brand-primary hover:underline">
              Sign in here
            </Link>
          </p>
        </div>
      </div>
    </section>
  );
}
