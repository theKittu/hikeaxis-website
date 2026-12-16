import { Link } from 'react-router-dom';

const VARIANT_CLASSES = {
  primary:
    'bg-brand-primary text-white hover:bg-brand-secondary focus-visible:ring-brand-secondary shadow-sm',
  secondary:
    'bg-brand-secondary text-white hover:bg-brand-primary focus-visible:ring-brand-primary shadow-sm',
  outline:
    'border border-brand-primary text-brand-primary bg-white hover:bg-brand-light focus-visible:ring-brand-secondary',
  ghost:
    'text-brand-navy hover:bg-brand-light hover:text-brand-primary focus-visible:ring-brand-secondary',
  white:
    'bg-white text-brand-primary hover:bg-brand-light focus-visible:ring-white shadow-sm',
};

const SIZE_CLASSES = {
  sm: 'px-3.5 py-2 text-sm',
  md: 'px-5 py-2.5 text-sm',
  lg: 'px-6 py-3 text-base',
};

export default function Button({
  children,
  to,
  href,
  variant = 'primary',
  size = 'md',
  className = '',
  type = 'button',
  disabled = false,
  ...props
}) {
  const baseClasses =
    'inline-flex items-center justify-center gap-2 rounded-lg font-semibold transition-colors duration-150 focus:outline-none focus-visible:ring-2 focus-visible:ring-offset-2 disabled:opacity-60 disabled:cursor-not-allowed';
  const combined = `${baseClasses} ${VARIANT_CLASSES[variant] || VARIANT_CLASSES.primary} ${
    SIZE_CLASSES[size] || SIZE_CLASSES.md
  } ${className}`;

  if (to) {
    return (
      <Link to={to} className={combined} {...props}>
        {children}
      </Link>
    );
  }

  if (href) {
    return (
      <a href={href} className={combined} {...props}>
        {children}
      </a>
    );
  }

  return (
    <button type={type} disabled={disabled} className={combined} {...props}>
      {children}
    </button>
  );
}