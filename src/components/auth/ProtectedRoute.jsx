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