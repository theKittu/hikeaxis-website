import { Link } from 'react-router-dom';
import { Mail } from 'lucide-react';
import Logo from '../common/Logo';

const LEGAL_LINKS = [
  { label: 'Privacy Policy', to: '/privacy-policy' },
  { label: 'Terms & Conditions', to: '/terms-and-conditions' },
  { label: 'Refund & Cancellation Policy', to: '/refund-policy' },
  { label: 'Payment Policy', to: '/payment-policy' },
  { label: 'Enrollment Policy', to: '/enrollment-policy' },
  { label: 'Student Code of Conduct', to: '/code-of-conduct' },
];

export default function Footer({ settings }) {
  const emailAddress = settings?.contact_email || 'admissions@hikeaxis.com';
  const instagramUrl = settings?.instagram_url || 'https://instagram.com';
  const facebookUrl = settings?.facebook_url || 'https://facebook.com';
  const twitterUrl = settings?.twitter_url || 'https://x.com';

  const socialItems = [
    {
      name: 'Instagram',
      href: instagramUrl,
      external: true,
      icon: (
        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="none" stroke="currentColor" strokeWidth="2">
          <rect x="2" y="2" width="20" height="20" rx="5" ry="5" />
          <path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z" />
          <line x1="17.5" y1="6.5" x2="17.51" y2="6.5" />
        </svg>
      ),
    },
    {
      name: 'Email',
      href: `mailto:${emailAddress}`,
      external: false,
      icon: <Mail className="h-4 w-4" />,
    },
    {
      name: 'Facebook',
      href: facebookUrl,
      external: true,
      icon: (
        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="currentColor">
          <path d="M13.5 22v-8.2h2.8l.4-3.2h-3.2V8.5c0-.9.3-1.6 1.6-1.6h1.7V4.1c-.3 0-1.3-.1-2.5-.1-2.5 0-4.1 1.5-4.1 4.2v2.4H7.5v3.2h2.7V22h3.3z" />
        </svg>
      ),
    },
    {
      name: 'Twitter',
      href: twitterUrl,
      external: true,
      icon: (
        <svg viewBox="0 0 24 24" className="h-4 w-4" fill="currentColor">
          <path d="M18.244 2.25h3.308l-7.227 8.26 8.502 11.24H16.17l-5.214-6.817L4.99 21.75H1.68l7.73-8.835L1.254 2.25H8.08l4.713 6.231zm-1.161 17.52h1.833L7.084 4.126H5.117z" />
        </svg>
      ),
    },
  ];

  return (
    <footer className="border-t border-slate-200 bg-brand-navy text-slate-300">
      <div className="mx-auto max-w-7xl px-4 py-14 sm:px-6 lg:px-8">
        <div className="grid gap-10 md:grid-cols-2 lg:grid-cols-4">
          <div>
            <Logo variant="dark" />
            <p className="mt-4 text-sm leading-relaxed text-slate-300">
              Online IT training institute and learning management platform offering One-to-One
              coaching and structured Group batches focused on practical skills and real-world
              projects.
            </p>

            {/* Social Media Icons: Instagram, Email, Facebook, Twitter */}
            <div className="mt-5 flex items-center gap-2.5">
              {socialItems.map((item) => (
                <a
                  key={item.name}
                  href={item.href}
                  target={item.external ? '_blank' : undefined}
                  rel={item.external ? 'noopener noreferrer' : undefined}
                  aria-label={item.name}
                  title={item.name}
                  className="flex h-9 w-9 items-center justify-center rounded-lg border border-slate-700 bg-slate-800/80 text-slate-200 transition-all hover:-translate-y-0.5 hover:border-amber-400 hover:bg-amber-500 hover:text-slate-950"
                >
                  {item.icon}
                </a>
              ))}
            </div>
          </div>

          <div>
            <h3 className="text-xs font-semibold uppercase tracking-wider text-white">Training</h3>
            <ul className="mt-4 space-y-2.5 text-sm">
              <li>
                <Link to="/" className="hover:text-white">
                  Home
                </Link>
              </li>
              <li>
                <Link to="/about" className="hover:text-white">
                  About Us
                </Link>
              </li>
              <li>
                <Link to="/courses" className="hover:text-white">
                  Courses
                </Link>
              </li>
              <li>
                <Link to="/batches" className="hover:text-white">
                  Upcoming Batches
                </Link>
              </li>
              <li>
                <Link to="/pricing" className="hover:text-white">
                  Pricing
                </Link>
              </li>
            </ul>
          </div>

          <div>
            <h3 className="text-xs font-semibold uppercase tracking-wider text-white">Resources</h3>
            <ul className="mt-4 space-y-2.5 text-sm">
              <li>
                <Link to="/corporate-training" className="hover:text-white">
                  Corporate Training
                </Link>
              </li>
              <li>
                <Link to="/careers" className="hover:text-white">
                  Careers
                </Link>
              </li>
              <li>
                <Link to="/faq" className="hover:text-white">
                  FAQs
                </Link>
              </li>
              <li>
                <Link to="/contact" className="hover:text-white">
                  Contact Us
                </Link>
              </li>
              <li>
                <Link to="/login" className="hover:text-white">
                  Student Login
                </Link>
              </li>
            </ul>
          </div>

          <div>
            <h3 className="text-xs font-semibold uppercase tracking-wider text-white">Contact</h3>
            <p className="mt-4 text-sm leading-relaxed text-slate-300">
              Use our{' '}
              <Link to="/contact" className="text-sky-300 underline hover:text-white">
                Contact &amp; Enquiry form
              </Link>{' '}
              to reach the HikeAxis admissions team, or email us directly at{' '}
              <a
                href={`mailto:${emailAddress}`}
                className="text-sky-300 underline hover:text-white"
              >
                {emailAddress}
              </a>
              .
            </p>
          </div>
        </div>

        <div className="mt-12 border-t border-slate-800 pt-8">
          <div className="flex flex-wrap gap-x-6 gap-y-2 text-xs text-slate-400">
            {LEGAL_LINKS.map((link) => (
              <Link key={link.to} to={link.to} className="hover:text-white">
                {link.label}
              </Link>
            ))}
          </div>
          <div className="mt-6 flex flex-col justify-between gap-2 text-xs text-slate-400 sm:flex-row">
            <p>&copy; {new Date().getFullYear()} HikeAxis. All rights reserved.</p>
            <p>Learn. Build. Grow.</p>
          </div>
        </div>
      </div>
    </footer>
  );
}