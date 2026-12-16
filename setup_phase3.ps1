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

Write-CodeFile "src/context/AuthContext.jsx" @'
import { createContext, useCallback, useContext, useEffect, useState } from 'react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';

const AuthContext = createContext(null);

export function AuthProvider({ children }) {
  const [session, setSession] = useState(null);
  const [user, setUser] = useState(null);
  const [profile, setProfile] = useState(null);
  const [roles, setRoles] = useState([]);
  const [loading, setLoading] = useState(true);

  const loadUserDetails = useCallback(async (authUser) => {
    if (!authUser || !supabase) {
      setProfile(null);
      setRoles([]);
      return { profile: null, roles: [] };
    }

    const [profileRes, rolesRes] = await Promise.all([
      supabase.from('profiles').select('*').eq('id', authUser.id).maybeSingle(),
      supabase.from('user_roles').select('role').eq('user_id', authUser.id),
    ]);

    const userProfile = profileRes.data || null;
    const userRoles = (rolesRes.data || []).map((r) => r.role);

    setProfile(userProfile);
    setRoles(userRoles);
    return { profile: userProfile, roles: userRoles };
  }, []);

  useEffect(() => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      return;
    }

    let isMounted = true;

    supabase.auth.getSession().then(async ({ data: { session: currentSession } }) => {
      if (!isMounted) return;
      setSession(currentSession);
      const currentUser = currentSession?.user || null;
      setUser(currentUser);
      if (currentUser) {
        await loadUserDetails(currentUser);
      }
      if (isMounted) setLoading(false);
    });

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange(async (_event, newSession) => {
      if (!isMounted) return;
      setSession(newSession);
      const newUser = newSession?.user || null;
      setUser(newUser);
      if (newUser) {
        await loadUserDetails(newUser);
      } else {
        setProfile(null);
        setRoles([]);
      }
      if (isMounted) setLoading(false);
    });

    return () => {
      isMounted = false;
      subscription.unsubscribe();
    };
  }, [loadUserDetails]);

  const getPrimaryDashboardPath = useCallback(
    (roleList = roles) => {
      if (roleList.includes('admin')) return '/admin';
      if (roleList.includes('trainer')) return '/trainer';
      return '/student';
    },
    [roles]
  );

  const signUpStudent = async ({ fullName, email, phone, password }) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }

    const { data, error } = await supabase.auth.signUp({
      email,
      password,
      options: {
        data: {
          full_name: fullName,
          phone,
        },
        emailRedirectTo: `${window.location.origin}/login`,
      },
    });

    return { data, error };
  };

  const signIn = async ({ email, password }) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }

    const { data, error } = await supabase.auth.signInWithPassword({
      email,
      password,
    });

    if (error) {
      return { data, error };
    }

    const details = await loadUserDetails(data.user);
    return { data, error: null, ...details };
  };

  const signOut = async () => {
    if (!supabase) return;
    await supabase.auth.signOut();
    setSession(null);
    setUser(null);
    setProfile(null);
    setRoles([]);
  };

  const requestPasswordReset = async (email) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }
    return supabase.auth.resetPasswordForEmail(email, {
      redirectTo: `${window.location.origin}/reset-password`,
    });
  };

  const updatePassword = async (newPassword) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }
    return supabase.auth.updateUser({ password: newPassword });
  };

  const resendVerificationEmail = async (email) => {
    if (!supabase) {
      return { error: { message: 'Supabase is not configured.' } };
    }
    return supabase.auth.resend({
      type: 'signup',
      email,
      options: {
        emailRedirectTo: `${window.location.origin}/login`,
      },
    });
  };

  const value = {
    session,
    user,
    profile,
    roles,
    loading,
    isAdmin: roles.includes('admin'),
    isTrainer: roles.includes('trainer'),
    isStudent: roles.includes('student'),
    getPrimaryDashboardPath,
    refreshProfile: () => loadUserDetails(user),
    signUpStudent,
    signIn,
    signOut,
    requestPasswordReset,
    updatePassword,
    resendVerificationEmail,
  };

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error('useAuth must be used inside AuthProvider');
  }
  return ctx;
}
'@

Write-CodeFile "src/components/auth/ProtectedRoute.jsx" @'
import { Navigate, useLocation } from 'react-router-dom';
import { Loader2, ShieldAlert } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import Button from '../common/Button';

export default function ProtectedRoute({ allowedRoles = [], children }) {
  const { user, profile, roles, loading, getPrimaryDashboardPath, signOut } = useAuth();
  const location = useLocation();

  if (loading) {
    return (
      <div className="flex min-h-[60vh] flex-col items-center justify-center gap-3 text-brand-muted">
        <Loader2 className="h-8 w-8 animate-spin text-brand-primary" />
        <p className="text-sm font-medium">Verifying portal access...</p>
      </div>
    );
  }

  if (!user) {
    const redirectParam = encodeURIComponent(location.pathname + location.search);
    return <Navigate to={`/login?redirect=${redirectParam}`} replace />;
  }

  if (profile && profile.status !== 'active') {
    return (
      <section className="mx-auto max-w-lg px-4 py-20 text-center">
        <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-red-100 text-red-600">
          <ShieldAlert className="h-6 w-6" />
        </div>
        <h1 className="mt-4 text-2xl font-bold text-brand-navy">Account Inactive</h1>
        <p className="mt-2 text-sm text-brand-muted">
          Your HikeAxis account status is currently set to <strong>{profile.status}</strong>. Please contact HikeAxis support for assistance.
        </p>
        <div className="mt-6 flex justify-center gap-3">
          <Button variant="outline" to="/contact">
            Contact Support
          </Button>
          <Button variant="primary" onClick={signOut}>
            Sign Out
          </Button>
        </div>
      </section>
    );
  }

  if (allowedRoles.length > 0) {
    const hasPermission = allowedRoles.some((r) => roles.includes(r));
    if (!hasPermission) {
      return (
        <section className="mx-auto max-w-lg px-4 py-20 text-center">
          <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-amber-100 text-amber-700">
            <ShieldAlert className="h-6 w-6" />
          </div>
          <h1 className="mt-4 text-2xl font-bold text-brand-navy">Access Restricted</h1>
          <p className="mt-2 text-sm text-brand-muted">
            Your account does not have permission to view this portal section.
          </p>
          <div className="mt-6 flex justify-center gap-3">
            <Button variant="primary" to={getPrimaryDashboardPath()}>
              Go to My Dashboard
            </Button>
            <Button variant="outline" to="/">
              Return Home
            </Button>
          </div>
        </section>
      );
    }
  }

  return children;
}
'@

Write-CodeFile "src/components/layout/Header.jsx" @'
import { useState } from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import { LayoutDashboard, LogOut, Menu, X } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import Logo from '../common/Logo';
import Button from '../common/Button';

const NAV_ITEMS = [
  { label: 'Home', to: '/' },
  { label: 'About Us', to: '/about' },
  { label: 'Courses', to: '/courses' },
  { label: 'Batches', to: '/batches' },
  { label: 'Pricing', to: '/pricing' },
  { label: 'Contact Us', to: '/contact' },
];

export default function Header({ onOpenDemoModal }) {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const { user, profile, roles, getPrimaryDashboardPath, signOut } = useAuth();
  const navigate = useNavigate();

  const linkClass = ({ isActive }) =>
    `text-sm font-medium transition-colors ${
      isActive ? 'text-brand-primary font-semibold' : 'text-brand-muted hover:text-brand-primary'
    }`;

  const handleLogout = async () => {
    setMobileMenuOpen(false);
    await signOut();
    navigate('/');
  };

  const dashboardPath = getPrimaryDashboardPath();
  const roleLabel = roles.includes('admin')
    ? 'Admin Portal'
    : roles.includes('trainer')
    ? 'Trainer Portal'
    : 'Student Dashboard';

  return (
    <header className="sticky top-0 z-40 border-b border-slate-200/80 bg-white/95 backdrop-blur">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        <Logo variant="light" />

        <nav className="hidden items-center gap-7 lg:flex" aria-label="Primary Navigation">
          {NAV_ITEMS.map((item) => (
            <NavLink key={item.to} to={item.to} end={item.to === '/'} className={linkClass}>
              {item.label}
            </NavLink>
          ))}
        </nav>

        <div className="hidden items-center gap-2.5 lg:flex">
          {user ? (
            <>
              <Button variant="primary" size="sm" to={dashboardPath}>
                <LayoutDashboard className="h-4 w-4" />
                {roleLabel}
              </Button>
              <Button variant="outline" size="sm" onClick={handleLogout} title={profile?.email || user.email}>
                <LogOut className="h-4 w-4" />
                Logout
              </Button>
            </>
          ) : (
            <>
              <Button variant="ghost" size="sm" to="/login">
                Login
              </Button>
              <Button variant="outline" size="sm" to="/register">
                Register
              </Button>
              {onOpenDemoModal && (
                <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                  Book Free Demo
                </Button>
              )}
            </>
          )}
        </div>

        <button
          type="button"
          onClick={() => setMobileMenuOpen((prev) => !prev)}
          className="inline-flex items-center justify-center rounded-lg p-2 text-brand-navy hover:bg-brand-surface focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-secondary lg:hidden"
          aria-expanded={mobileMenuOpen}
          aria-label="Toggle navigation menu"
        >
          {mobileMenuOpen ? <X className="h-6 w-6" /> : <Menu className="h-6 w-6" />}
        </button>
      </div>

      {mobileMenuOpen && (
        <div className="border-t border-slate-200 bg-white px-4 pb-6 pt-4 shadow-lg lg:hidden">
          <nav className="flex flex-col space-y-2" aria-label="Mobile Navigation">
            {NAV_ITEMS.map((item) => (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.to === '/'}
                onClick={() => setMobileMenuOpen(false)}
                className={({ isActive }) =>
                  `rounded-lg px-3 py-2.5 text-sm font-medium ${
                    isActive
                      ? 'bg-brand-light text-brand-primary font-semibold'
                      : 'text-brand-navy hover:bg-brand-surface'
                  }`
                }
              >
                {item.label}
              </NavLink>
            ))}
          </nav>

          <div className="mt-4 flex flex-col gap-2.5 border-t border-slate-100 pt-4">
            {user ? (
              <>
                <div className="px-2 text-xs text-brand-muted">
                  Signed in as <strong className="text-brand-navy">{profile?.full_name || user.email}</strong>
                </div>
                <Button
                  variant="primary"
                  to={dashboardPath}
                  onClick={() => setMobileMenuOpen(false)}
                  className="w-full"
                >
                  <LayoutDashboard className="h-4 w-4" />
                  {roleLabel}
                </Button>
                <Button variant="outline" onClick={handleLogout} className="w-full">
                  <LogOut className="h-4 w-4" />
                  Logout
                </Button>
              </>
            ) : (
              <>
                <Button
                  variant="outline"
                  to="/login"
                  onClick={() => setMobileMenuOpen(false)}
                  className="w-full"
                >
                  Login
                </Button>
                <Button
                  variant="secondary"
                  to="/register"
                  onClick={() => setMobileMenuOpen(false)}
                  className="w-full"
                >
                  Register as Student
                </Button>
                {onOpenDemoModal && (
                  <Button
                    variant="primary"
                    onClick={() => {
                      setMobileMenuOpen(false);
                      onOpenDemoModal();
                    }}
                    className="w-full"
                  >
                    Book a Free Demo
                  </Button>
                )}
              </>
            )}
          </div>
        </div>
      )}
    </header>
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
              {modeParam ? ` (${modeParam})` : ''}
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
'@

Write-CodeFile "src/pages/auth/LoginPage.jsx" @'
import { useState } from 'react';
import { Link, Navigate, useNavigate, useSearchParams } from 'react-router-dom';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { Eye, EyeOff, GraduationCap, Loader2, LogIn, ShieldCheck, UserCog } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import Button from '../../components/common/Button';

const loginSchema = z.object({
  email: z.string().trim().email('Please enter a valid email address.'),
  password: z.string().min(1, 'Please enter your password.'),
});

const PORTAL_TABS = [
  { key: 'student', label: 'Student', icon: GraduationCap, path: '/student' },
  { key: 'trainer', label: 'Trainer', icon: UserCog, path: '/trainer' },
  { key: 'admin', label: 'Admin', icon: ShieldCheck, path: '/admin' },
];

export default function LoginPage() {
  const { user, signIn, signOut, getPrimaryDashboardPath } = useAuth();
  const navigate = useNavigate();
  const [searchParams] = useSearchParams();
  const redirectParam = searchParams.get('redirect');

  const [selectedPortal, setSelectedPortal] = useState('student');
  const [showPassword, setShowPassword] = useState(false);
  const [serverError, setServerError] = useState('');

  const {
    register,
    handleSubmit,
    formState: { errors, isSubmitting },
  } = useForm({
    resolver: zodResolver(loginSchema),
  });

  if (user) {
    return <Navigate to={redirectParam || getPrimaryDashboardPath()} replace />;
  }

  const onSubmit = async (values) => {
    setServerError('');

    const { error, roles = [] } = await signIn({
      email: values.email,
      password: values.password,
    });

    if (error) {
      setServerError(error.message || 'Invalid email or password.');
      return;
    }

    if (selectedPortal === 'admin' && !roles.includes('admin')) {
      await signOut();
      setServerError('This account does not have Admin privileges. Please select the Student or Trainer tab.');
      return;
    }

    if (selectedPortal === 'trainer' && !roles.includes('trainer') && !roles.includes('admin')) {
      await signOut();
      setServerError('This account does not have Trainer access. Please use the Student login tab.');
      return;
    }

    const portalTarget =
      PORTAL_TABS.find((t) => t.key === selectedPortal)?.path || getPrimaryDashboardPath(roles);

    navigate(redirectParam || portalTarget, { replace: true });
  };

  return (
    <section className="bg-brand-surface/70 py-14 sm:py-20">
      <div className="mx-auto max-w-md px-4 sm:px-6">
        <div className="rounded-2xl border border-slate-200 bg-white p-7 shadow-card sm:p-8">
          <div className="text-center">
            <h1 className="text-2xl font-extrabold text-brand-navy">Sign In to HikeAxis</h1>
            <p className="mt-1.5 text-sm text-brand-muted">
              Select your portal and enter your registered credentials.
            </p>
          </div>

          {/* Portal Selector Tabs */}
          <div className="mt-6 grid grid-cols-3 gap-1.5 rounded-xl bg-brand-surface p-1">
            {PORTAL_TABS.map((tab) => {
              const Icon = tab.icon;
              const isSelected = selectedPortal === tab.key;
              return (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => {
                    setSelectedPortal(tab.key);
                    setServerError('');
                  }}
                  className={`flex items-center justify-center gap-1.5 rounded-lg py-2 text-xs font-semibold transition-colors ${
                    isSelected
                      ? 'bg-brand-primary text-white shadow-xs'
                      : 'text-brand-muted hover:text-brand-navy'
                  }`}
                >
                  <Icon className="h-3.5 w-3.5" />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>

          <form onSubmit={handleSubmit(onSubmit)} className="mt-6 space-y-4" noValidate>
            {serverError && (
              <div className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
                {serverError}
              </div>
            )}

            <div>
              <label htmlFor="login-email" className="block text-sm font-medium text-brand-navy">
                Email Address
              </label>
              <input
                id="login-email"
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
              <div className="flex items-center justify-between">
                <label htmlFor="login-password" className="block text-sm font-medium text-brand-navy">
                  Password
                </label>
                <Link
                  to="/forgot-password"
                  className="text-xs font-semibold text-brand-primary hover:underline"
                >
                  Forgot password?
                </Link>
              </div>
              <div className="relative mt-1">
                <input
                  id="login-password"
                  type={showPassword ? 'text' : 'password'}
                  autoComplete="current-password"
                  {...register('password')}
                  placeholder="Enter your password"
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

            <Button type="submit" variant="primary" size="lg" disabled={isSubmitting} className="w-full">
              {isSubmitting ? (
                <Loader2 className="h-4 w-4 animate-spin" />
              ) : (
                <LogIn className="h-4 w-4" />
              )}
              {isSubmitting
                ? 'Signing In...'
                : `Sign In to ${PORTAL_TABS.find((t) => t.key === selectedPortal)?.label} Portal`}
            </Button>
          </form>

          {selectedPortal === 'student' && (
            <p className="mt-6 text-center text-sm text-brand-muted">
              New to HikeAxis?{' '}
              <Link to="/register" className="font-semibold text-brand-primary hover:underline">
                Create a Student Account
              </Link>
            </p>
          )}
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/pages/auth/ForgotPasswordPage.jsx" @'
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
'@

Write-CodeFile "src/pages/auth/ResetPasswordPage.jsx" @'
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
'@

Write-CodeFile "src/pages/portals/PortalPreviewScaffold.jsx" @'
import { CheckCircle2, LogOut, ShieldCheck, User } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import PageHeader from '../../components/common/PageHeader';
import Badge from '../../components/common/Badge';
import Button from '../../components/common/Button';

export default function PortalPreviewScaffold({ portalTitle, roleName, nextPhaseLabel, features = [] }) {
  const { user, profile, roles, signOut } = useAuth();
  const navigate = useNavigate();

  const handleLogout = async () => {
    await signOut();
    navigate('/');
  };

  return (
    <>
      <PageHeader
        eyebrow={`${roleName} Portal`}
        title={portalTitle}
        description={`Authenticated session active for ${profile?.full_name || user?.email}.`}
        breadcrumbs={[{ label: portalTitle }]}
        actions={
          <Button variant="outline" onClick={handleLogout}>
            <LogOut className="h-4 w-4" />
            Logout
          </Button>
        }
      />

      <section className="bg-white py-12">
        <div className="mx-auto max-w-5xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-6 md:grid-cols-2">
            <div className="rounded-2xl border border-slate-200 bg-brand-surface p-6 shadow-card">
              <div className="flex items-center gap-3">
                <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-brand-primary text-white">
                  <User className="h-5 w-5" />
                </span>
                <div>
                  <h2 className="text-lg font-bold text-brand-navy">
                    {profile?.full_name || 'Authenticated User'}
                  </h2>
                  <p className="text-xs text-brand-muted">{user?.email}</p>
                </div>
              </div>

              <div className="mt-5 space-y-2 border-t border-slate-200 pt-4 text-sm">
                <div className="flex items-center justify-between">
                  <span className="text-brand-muted">Verified Roles:</span>
                  <div className="flex gap-1.5">
                    {roles.map((r) => (
                      <Badge key={r} variant="blue">
                        {r.toUpperCase()}
                      </Badge>
                    ))}
                  </div>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-brand-muted">Account Status:</span>
                  <Badge variant="green">{profile?.status || 'active'}</Badge>
                </div>
              </div>
            </div>

            <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
              <div className="flex items-center gap-2 text-brand-primary">
                <ShieldCheck className="h-5 w-5" />
                <h2 className="text-base font-bold text-brand-navy">
                  Route Protection Active ({nextPhaseLabel})
                </h2>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-brand-muted">
                Authentication and Row Level Security are live. The full interactive modules for this dashboard will be installed in {nextPhaseLabel}:
              </p>
              <ul className="mt-4 space-y-2">
                {features.map((feat, idx) => (
                  <li key={idx} className="flex items-center gap-2 text-xs font-medium text-brand-navy">
                    <CheckCircle2 className="h-4 w-4 shrink-0 text-brand-secondary" />
                    <span>{feat}</span>
                  </li>
                ))}
              </ul>
            </div>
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
import PortalPreviewScaffold from './pages/portals/PortalPreviewScaffold';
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
                <PortalPreviewScaffold
                  portalTitle="Student Dashboard"
                  roleName="Student"
                  nextPhaseLabel="Phase 4"
                  features={[
                    'Enrolled Courses, Modules & Study Materials',
                    'Assignments Upload, Feedback & Marks',
                    'Timed Quizzes & Assessment History',
                    'Attendance Tracking, Certificates & Payment Receipts',
                  ]}
                />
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
                <PortalPreviewScaffold
                  portalTitle="Admin Control Panel"
                  roleName="Administrator"
                  nextPhaseLabel="Phase 6 & 7"
                  features={[
                    'Add, Edit & Publish Courses, Modules & PDFs without code',
                    '3-Tier Pricing, Automatic Discounts & Coupon Management',
                    'Batch, Student, Trainer & Enquiry Management',
                    'Verified Razorpay Payments, Reports & Website CMS',
                  ]}
                />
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
Write-Host "Phase 3 Authentication & Role-Based Security files created successfully!" -ForegroundColor Cyan
