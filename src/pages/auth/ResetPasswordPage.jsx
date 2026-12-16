import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { CheckCircle2, Loader2, LockKeyhole } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import Button from '../../components/common/Button';

const resetSchema = z
  .object({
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

export default function ResetPasswordPage() {
  const { updatePassword } = useAuth();
  const navigate = useNavigate();
  const [serverError, setServerError] = useState('');
  const [done, setDone] = useState(false);

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm({
    resolver: zodResolver(resetSchema),
  });

  const onSubmit = async (values) => {
    setServerError('');
    const { error } = await updatePassword(values.password);
    if (error) {
      setServerError(error.message || 'Unable to update password. Please request a fresh reset link.');
      return;
    }
    setDone(true);
  };

  return (
    <section className="bg-brand-surface/70 py-14 sm:py-20">
      <div className="mx-auto max-w-md px-4 sm:px-6">
        <div className="rounded-2xl border border-slate-200 bg-white p-7 shadow-card sm:p-8">
          <div className="text-center">
            <div className="mx-auto flex h-11 w-11 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
              <LockKeyhole className="h-5 w-5" />
            </div>
            <h1 className="mt-3 text-2xl font-extrabold text-brand-navy">Set New Password</h1>
            <p className="mt-1.5 text-sm text-brand-muted">
              Choose a strong new password for your HikeAxis account.
            </p>
          </div>

          {done ? (
            <div className="mt-6 rounded-xl border border-emerald-200 bg-emerald-50 p-5 text-center">
              <CheckCircle2 className="mx-auto h-9 w-9 text-emerald-600" />
              <h2 className="mt-2.5 text-base font-bold text-emerald-950">Password Updated</h2>
              <p className="mt-1 text-sm text-emerald-800">
                Your password has been changed successfully.
              </p>
              <div className="mt-5">
                <Button variant="primary" onClick={() => navigate('/login')} className="w-full">
                  Continue to Portal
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
                <label className="block text-sm font-medium text-brand-navy">New Password</label>
                <input
                  type="password"
                  {...register('password')}
                  placeholder="At least 8 characters with letters & numbers"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy"
                />
                {errors.password && (
                  <p className="mt-1 text-xs text-red-600">{errors.password.message}</p>
                )}
              </div>

              <div>
                <label className="block text-sm font-medium text-brand-navy">Confirm New Password</label>
                <input
                  type="password"
                  {...register('confirm_password')}
                  placeholder="Re-enter new password"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy"
                />
                {errors.confirm_password && (
                  <p className="mt-1 text-xs text-red-600">{errors.confirm_password.message}</p>
                )}
              </div>

              <Button type="submit" variant="primary" size="lg" disabled={isSubmitting} className="w-full">
                {isSubmitting && <Loader2 className="h-4 w-4 animate-spin" />}
                {isSubmitting ? 'Saving...' : 'Update Password'}
              </Button>
            </form>
          )}
        </div>
      </div>
    </section>
  );
}