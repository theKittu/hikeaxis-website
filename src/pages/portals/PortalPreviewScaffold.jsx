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

  const displayRoles = Array.isArray(roles) && roles.length > 0 ? roles : ['student'];

  return (
    <>
      <PageHeader
        eyebrow={roleName + ' Portal'}
        title={portalTitle}
        description={'Authenticated session active for ' + (profile?.full_name || user?.email || 'HikeAxis Member') + '.'}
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
                  <div className="flex flex-wrap gap-1.5">
                    {displayRoles.map((r) => (
                      <Badge key={r} variant="blue">
                        {String(r).toUpperCase()}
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
                  Route Protection Active{nextPhaseLabel ? ' (' + nextPhaseLabel + ')' : ''}
                </h2>
              </div>
              <p className="mt-2 text-xs leading-relaxed text-brand-muted">
                Authentication and role-based access rules are active for this portal view:
              </p>
              <ul className="mt-4 space-y-2">
                {features.map((feat, idx) => (
                  <li key={feat + '-' + idx} className="flex items-center gap-2 text-xs font-medium text-brand-navy">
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
