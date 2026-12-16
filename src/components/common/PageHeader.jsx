import { Link } from 'react-router-dom';
import { ChevronRight } from 'lucide-react';
import Badge from './Badge';

export default function PageHeader({ eyebrow, title, description, breadcrumbs = [], actions = null }) {
  return (
    <section className="relative overflow-hidden border-b border-slate-200 bg-gradient-to-br from-brand-light/90 via-white to-blue-50/70 py-12 sm:py-16">
      <div
        className="pointer-events-none absolute inset-0 opacity-35"
        style={{
          backgroundImage: 'radial-gradient(#93C5FD 1px, transparent 1px)',
          backgroundSize: '20px 20px',
        }}
      />
      <div className="relative mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        {breadcrumbs.length > 0 && (
          <nav aria-label="Breadcrumb" className="mb-4 flex flex-wrap items-center gap-1.5 text-xs font-medium text-brand-muted">
            <Link to="/" className="hover:text-brand-primary">
              Home
            </Link>
            {breadcrumbs.map((crumb, idx) => (
              <span key={idx} className="inline-flex items-center gap-1.5">
                <ChevronRight className="h-3.5 w-3.5 text-slate-400" />
                {crumb.to ? (
                  <Link to={crumb.to} className="hover:text-brand-primary">
                    {crumb.label}
                  </Link>
                ) : (
                  <span className="text-brand-navy font-semibold">{crumb.label}</span>
                )}
              </span>
            ))}
          </nav>
        )}

        <div className="flex flex-col justify-between gap-6 lg:flex-row lg:items-end">
          <div className="max-w-3xl">
            {eyebrow && (
              <div className="mb-3">
                <Badge variant="blue">{eyebrow}</Badge>
              </div>
            )}
            <h1 className="text-3xl font-extrabold tracking-tight text-brand-navy sm:text-4xl">
              {title}
            </h1>
            {description && (
              <p className="mt-3 text-base leading-relaxed text-brand-muted sm:text-lg">
                {description}
              </p>
            )}
          </div>
          {actions && <div className="flex flex-wrap gap-3 shrink-0">{actions}</div>}
        </div>
      </div>
    </section>
  );
}