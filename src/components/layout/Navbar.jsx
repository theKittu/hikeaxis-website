import { useEffect, useState } from 'react';
import { Link, NavLink, useNavigate } from 'react-router-dom';
import { LayoutGrid, LogOut, Menu, X } from 'lucide-react';
import { supabase } from '../../lib/supabase';

const NAV_ITEMS = [
  { label: 'Home', to: '/' },
  { label: 'About Us', to: '/about' },
  { label: 'Courses', to: '/courses' },  { label: 'Pricing', to: '/pricing' },
  { label: 'Contact Us', to: '/contact' },
];

export default function Navbar() {
  const navigate = useNavigate();
  const [mobileOpen, setMobileOpen] = useState(false);
  const [user, setUser] = useState(null);

  useEffect(() => {
    if (!supabase) return undefined;
    supabase.auth.getUser().then(({ data }) => setUser(data?.user || null));
    const { data: sub } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user || null);
    });
    return () => sub?.subscription?.unsubscribe();
  }, []);

  async function handleLogout() {
    if (supabase) await supabase.auth.signOut();
    navigate('/');
  }

  return (
    <header className="sticky top-0 z-40 border-b border-slate-200 bg-white/95 backdrop-blur">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        {/* Brand Logo */}
        <Link to="/" className="flex items-center gap-2.5">
          <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-brand-navy text-sm font-black text-white">
            H
          </div>
          <span className="text-lg font-extrabold tracking-tight text-brand-navy">HikeAxis</span>
        </Link>

        {/* Center Navigation */}
        <nav className="hidden items-center gap-7 md:flex">
          {NAV_ITEMS.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              className={({ isActive }) =>
                `text-xs font-semibold transition-colors ${
                  isActive ? 'text-brand-primary' : 'text-brand-muted hover:text-brand-navy'
                }`
              }
            >
              {item.label}
            </NavLink>
          ))}
        </nav>

        {/* Right Controls */}
        <div className="hidden items-center gap-2.5 md:flex">
          <Link
            to="/admin"
            className="inline-flex items-center gap-1.5 rounded-lg bg-brand-navy px-3.5 py-2 text-xs font-bold text-white transition-colors hover:bg-brand-primary"
          >
            <LayoutGrid className="h-3.5 w-3.5" />
            <span>Admin Portal</span>
          </Link>

          {user ? (
            <button
              type="button"
              onClick={handleLogout}
              className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3.5 py-2 text-xs font-bold text-brand-navy transition-colors hover:bg-brand-surface"
            >
              <LogOut className="h-3.5 w-3.5" />
              <span>Logout</span>
            </button>
          ) : (
            <Link
              to="/login"
              className="rounded-lg border border-slate-300 bg-white px-3.5 py-2 text-xs font-bold text-brand-navy transition-colors hover:bg-brand-surface"
            >
              Login
            </Link>
          )}
        </div>

        {/* Mobile Toggle */}
        <button
          type="button"
          onClick={() => setMobileOpen((o) => !o)}
          className="rounded-lg border border-slate-200 p-2 text-brand-navy md:hidden"
        >
          {mobileOpen ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
        </button>
      </div>

      {mobileOpen && (
        <div className="space-y-2 border-t border-slate-200 bg-white px-4 py-4 md:hidden">
          {NAV_ITEMS.map((item) => (
            <Link
              key={item.to}
              to={item.to}
              onClick={() => setMobileOpen(false)}
              className="block py-1.5 text-sm font-semibold text-brand-navy"
            >
              {item.label}
            </Link>
          ))}
          <Link
            to="/admin"
            onClick={() => setMobileOpen(false)}
            className="mt-2 block rounded-lg bg-brand-navy py-2 text-center text-xs font-bold text-white"
          >
            Admin Portal
          </Link>
        </div>
      )}
    </header>
  );
}