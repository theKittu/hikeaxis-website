import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Megaphone, X } from 'lucide-react';

export default function AnnouncementBar({ announcements = [] }) {
  const [dismissed, setDismissed] = useState(false);

  if (dismissed || !announcements || announcements.length === 0) {
    return null;
  }

  const active = announcements[0];

  return (
    <div className="bg-brand-primary text-white">
      <div className="mx-auto flex max-w-7xl items-center justify-between gap-4 px-4 py-2 text-xs sm:px-6 sm:text-sm lg:px-8">
        <div className="flex items-center gap-2.5">
          <Megaphone className="h-4 w-4 shrink-0 text-blue-200" aria-hidden="true" />
          <p className="font-medium">
            <span className="font-semibold">{active.title}:</span> {active.message}{' '}
            {active.link_url && (
              <Link
                to={active.link_url}
                className="ml-1 font-semibold text-blue-200 underline underline-offset-2 hover:text-white"
              >
                {active.link_text || 'Learn more'}
              </Link>
            )}
          </p>
        </div>
        <button
          type="button"
          onClick={() => setDismissed(true)}
          className="rounded p-1 text-blue-200 hover:bg-white/10 hover:text-white"
          aria-label="Dismiss announcement"
        >
          <X className="h-4 w-4" />
        </button>
      </div>
    </div>
  );
}