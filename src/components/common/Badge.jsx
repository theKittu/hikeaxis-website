const STYLES = {
  blue: 'bg-brand-light text-brand-primary border border-blue-200/80',
  green: 'bg-emerald-50 text-emerald-700 border border-emerald-200',
  amber: 'bg-amber-50 text-amber-800 border border-amber-200',
  navy: 'bg-brand-primary text-white border border-brand-primary',
  neutral: 'bg-brand-surface text-brand-muted border border-slate-200',
};

export default function Badge({ children, variant = 'blue', className = '' }) {
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-semibold ${
        STYLES[variant] || STYLES.blue
      } ${className}`}
    >
      {children}
    </span>
  );
}