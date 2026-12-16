import Badge from './Badge';

export default function SectionHeading({
  eyebrow,
  title,
  description,
  align = 'left',
  action = null,
}) {
  const isCentered = align === 'center';

  return (
    <div
      className={`mb-10 flex flex-col gap-4 ${
        isCentered ? 'items-center text-center max-w-2xl mx-auto' : 'sm:flex-row sm:items-end sm:justify-between'
      }`}
    >
      <div className={isCentered ? '' : 'max-w-2xl'}>
        {eyebrow && (
          <div className="mb-3">
            <Badge variant="blue">{eyebrow}</Badge>
          </div>
        )}
        <h2 className="text-2xl font-bold tracking-tight text-brand-navy sm:text-3xl">
          {title}
        </h2>
        {description && (
          <p className="mt-2.5 text-base leading-relaxed text-brand-muted">
            {description}
          </p>
        )}
      </div>
      {action && !isCentered && <div className="shrink-0">{action}</div>}
    </div>
  );
}