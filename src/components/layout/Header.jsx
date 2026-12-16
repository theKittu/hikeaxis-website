import { useState } from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import { BookOpen, CalendarCheck, LayoutDashboard, LogOut, Menu, X } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import Logo from '../common/Logo';
import Button from '../common/Button';

const NAV_ITEMS = [
  { label: 'Home', to: '/' },
  { label: 'About Us', to: '/about' },
  { label: 'Courses', to: '/courses' },  { label: 'Pricing', to: '/pricing' },
  { label: 'Contact Us', to: '/contact' },
];

export default function Header({ onOpenDemoModal }) {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const { user, profile, roles, getPrimaryDashboardPath, signOut } = useAuth();
  const navigate = useNavigate();

  const linkClass = ({ isActive }) =>
    `rounded-lg px-3 py-1.5 text-sm font-medium transition-all ${
      isActive
        ? 'bg-brand-light/80 text-brand-primary font-semibold'
        : 'text-brand-muted hover:bg-brand-surface hover:text-brand-primary'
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
    <>
      <header className="sticky top-0 z-40 border-b border-slate-200/80 bg-white/95 backdrop-blur-md">
        <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
          <Logo variant="light" />

          <nav className="hidden items-center gap-1.5 lg:flex" aria-label="Primary Navigation">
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
            <nav className="flex flex-col space-y-1.5" aria-label="Mobile Navigation">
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

      {/* Sticky Mobile Quick-Action Bar */}
      <div className="fixed inset-x-0 bottom-0 z-30 grid grid-cols-2 gap-2 border-t border-slate-200 bg-white/95 p-2.5 shadow-lg backdrop-blur lg:hidden">
        <Button variant="outline" size="sm" to="/courses" className="w-full">
          <BookOpen className="h-4 w-4" />
          Courses
        </Button>
        {onOpenDemoModal && (
          <Button variant="primary" size="sm" onClick={onOpenDemoModal} className="w-full">
            <CalendarCheck className="h-4 w-4" />
            Free Demo
          </Button>
        )}
      </div>
    </>
  );
}