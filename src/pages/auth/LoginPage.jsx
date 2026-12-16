import { useState } from 'react';
import { useNavigate, useSearchParams } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';

export default function LoginPage() {
  const { signIn, signUpStudent, getPrimaryDashboardPath, loading: authLoading } = useAuth();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const redirectParam = searchParams.get('redirect') || '';

  const [isRegister, setIsRegister] = useState(false);
  const [fullName, setFullName] = useState('');
  const [phone, setPhone] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState('');
  const [info, setInfo] = useState('');

  async function handleSubmit(e) {
    e.preventDefault();
    setError('');
    setInfo('');
    setSubmitting(true);

    try {
      if (isRegister) {
        const { data, error: signErr } = await signUpStudent({
          fullName: fullName.trim(),
          email: email.trim(),
          phone: phone.trim(),
          password,
        });
        if (signErr) {
          setError(signErr.message || 'Unable to create account.');
          return;
        }
        if (data?.session) {
          navigate(redirectParam || '/student');
        } else {
          setInfo('Account created! Please verify your email or sign in to continue.');
          setIsRegister(false);
        }
      } else {
        const res = await signIn({ email: email.trim(), password });
        if (res.error) {
          setError(res.error.message || 'Invalid email or password.');
          return;
        }
        const target = redirectParam || getPrimaryDashboardPath(res.roles || []);
        navigate(target);
      }
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <div className="flex min-h-[75vh] items-center justify-center bg-brand-surface/40 px-4 py-12 text-brand-navy">
      <div className="w-full max-w-md rounded-2xl border border-slate-200 bg-white p-8 shadow-card">
        <h1 className="text-2xl font-extrabold text-brand-navy">
          {isRegister ? 'Create Student Account' : 'Sign In to HikeAxis'}
        </h1>
        <p className="mt-1 text-xs text-brand-muted">
          Access your HikeAxis portal, enrolled courses, batches, and syllabus materials.
        </p>

        {error && (
          <div className="mt-4 rounded-xl bg-rose-50 p-3 text-xs font-semibold text-rose-700">
            {error}
          </div>
        )}

        {info && (
          <div className="mt-4 rounded-xl bg-emerald-50 p-3 text-xs font-semibold text-emerald-800">
            {info}
          </div>
        )}

        <form onSubmit={handleSubmit} className="mt-5 space-y-3.5">
          {isRegister && (
            <>
              <input
                type="text"
                required
                placeholder="Full Name *"
                value={fullName}
                onChange={(e) => setFullName(e.target.value)}
                className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-xs"
              />
              <input
                type="tel"
                placeholder="Phone Number (Optional)"
                value={phone}
                onChange={(e) => setPhone(e.target.value)}
                className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-xs"
              />
            </>
          )}
          <input
            type="email"
            required
            placeholder="Email Address *"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-xs"
          />
          <input
            type="password"
            required
            minLength={6}
            placeholder="Password *"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-xs"
          />
          <button
            type="submit"
            disabled={submitting || authLoading}
            className="w-full rounded-xl bg-brand-primary py-3 text-xs font-bold text-white hover:bg-brand-navy disabled:opacity-50"
          >
            {submitting
              ? 'Please wait...'
              : isRegister
              ? 'Register & Continue'
              : 'Sign In'}
          </button>
        </form>

        <button
          type="button"
          onClick={() => {
            setError('');
            setInfo('');
            setIsRegister((r) => !r);
          }}
          className="mt-4 w-full text-center text-xs font-bold text-brand-primary hover:underline"
        >
          {isRegister ? 'Already have an account? Sign In' : 'New student? Create an account'}
        </button>
      </div>
    </div>
  );
}
