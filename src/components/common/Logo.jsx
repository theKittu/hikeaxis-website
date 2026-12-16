import { Link } from 'react-router-dom';

export default function Logo({ variant = 'light', showTagline = false }) {
  const isDarkBg = variant === 'dark';

  return (
    <Link
      to="/"
      className="inline-flex items-center gap-2.5 focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-secondary rounded-md"
      aria-label="HikeAxis Home"
    >
      <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-brand-primary text-white shadow-sm">
        <svg
          width="22"
          height="22"
          viewBox="0 0 24 24"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
          aria-hidden="true"
        >
          <path
            d="M4 18L9.5 6L13.5 13.5L16.5 9L20 18H4Z"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinejoin="round"
          />
          <path
            d="M15.5 5.5L19.5 5.5M19.5 5.5L19.5 9.5M19.5 5.5L14 11"
            stroke="#93C5FD"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
        </svg>
      </span>
      <span className="flex flex-col leading-none">
        <span
          className={`text-xl font-bold tracking-tight ${
            isDarkBg ? 'text-white' : 'text-brand-navy'
          }`}
        >
          Hike<span className={isDarkBg ? 'text-blue-300' : 'text-brand-secondary'}>Axis</span>
        </span>
        {showTagline && (
          <span
            className={`mt-0.5 text-[11px] font-medium tracking-wide ${
              isDarkBg ? 'text-blue-100/80' : 'text-brand-muted'
            }`}
          >
            Learn. Build. Grow.
          </span>
        )}
      </span>
    </Link>
  );
}