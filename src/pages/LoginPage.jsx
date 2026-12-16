import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { supabase } from '../lib/supabase';

export default function LoginPage() {
  const navigate = useNavigate();
  const [isRegister, setIsRegister] = useState(false);
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');

  async function handleSubmit(e) {
    e.preventDefault();
    setError('');
    if (!supabase) return;

    if (isRegister) {
      const { error: signErr } = await supabase.auth.signUp({
        email,
        password,
        options: { data: { full_name: fullName } },
      });
      if (signErr) {
        setError(signErr.message);
        return;
      }
      navigate('/dashboard');
    } else {
      const { error: authErr } = await supabase.auth.signInWithPassword({ email, password });
      if (authErr) {
        setError(authErr.message);
        return;
      }
      navigate('/dashboard');
    }
  }

  return (
    <div className="flex min-h-[75vh] items-center justify-center bg-brand-surface/40 px-4 py-12 text-brand-navy">
      <div className="w-full max-w-md rounded-2xl border border-slate-200 bg-white p-8 shadow-card">
        <h1 className="text-2xl font-extrabold text-brand-navy">
          {isRegister ? 'Create Student Account' : 'Sign In to HikeAxis'}
        </h1>
        <p className="mt-1 text-xs text-brand-muted">
          Access your Student Portal, enrolled courses, and view-only syllabus PDFs.
        </p>

        {error && (
          <div className="mt-4 rounded-xl bg-rose-50 p-3 text-xs font-semibold text-rose-700">
            {error}
          </div>
        )}

        <form onSubmit={handleSubmit} className="mt-5 space-y-3.5">
          {isRegister && (
            <input
              type="text"
              required
              placeholder="Full Name *"
              value={fullName}
              onChange={(e) => setFullName(e.target.value)}
              className="w-full rounded-xl border border-slate-300 px-3.5 py-2.5 text-xs"
            />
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
            className="w-full rounded-xl bg-brand-primary py-3 text-xs font-bold text-white hover:bg-brand-navy"
          >
            {isRegister ? 'Register & Continue' : 'Sign In'}
          </button>
        </form>

        <button
          type="button"
          onClick={() => setIsRegister((r) => !r)}
          className="mt-4 w-full text-center text-xs font-bold text-brand-primary hover:underline"
        >
          {isRegister ? 'Already have an account? Sign In' : 'New student? Create an account'}
        </button>
      </div>
    </div>
  );
}