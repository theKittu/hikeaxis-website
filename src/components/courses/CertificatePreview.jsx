import { Award, CheckCircle2 } from 'lucide-react';

export default function CertificatePreview({
  courseTitle,
  imageSrc = '/images/certificate-sample.png',
  directorName = 'Kavita Raikwar',
  organizationName = 'HikeAxis',
}) {
  return (
    <section
      aria-label="Certificate of Completion Preview"
      className="rounded-2xl border border-slate-200 bg-brand-surface p-6 shadow-card"
    >
      <div className="grid items-center gap-6 md:grid-cols-12">
        <div className="space-y-3 md:col-span-5">
          <span className="inline-flex items-center gap-1.5 rounded-full bg-brand-light px-3 py-1 text-xs font-bold text-brand-primary">
            <Award className="h-3.5 w-3.5" />
            <span>Verified Credential</span>
          </span>

          <h3 className="text-xl font-bold text-brand-navy">
            Certificate of Completion
          </h3>

          <p className="text-sm leading-relaxed text-brand-muted">
            {courseTitle
              ? `Earn a ${organizationName} Certificate of Completion after completing ${courseTitle} and its practical assignments.`
              : `Earn a ${organizationName} Certificate of Completion after completing your program and practical assignments.`}
          </p>

          <ul className="space-y-2 pt-1 text-xs font-medium text-brand-navy">
            <li className="flex items-center gap-2">
              <CheckCircle2 className="h-4 w-4 shrink-0 text-emerald-600" />
              <span>Unique Certificate ID and completion date</span>
            </li>
            <li className="flex items-center gap-2">
              <CheckCircle2 className="h-4 w-4 shrink-0 text-emerald-600" />
              <span>Issued by {organizationName}, signed by Director {directorName}</span>
            </li>
            <li className="flex items-center gap-2">
              <CheckCircle2 className="h-4 w-4 shrink-0 text-emerald-600" />
              <span>Shareable on LinkedIn and resumes</span>
            </li>
          </ul>
        </div>

        <div className="md:col-span-7">
          <div className="overflow-hidden rounded-xl border border-slate-200 bg-white p-2 shadow-sm">
            <img
              src={imageSrc}
              alt={`${organizationName} Certificate of Completion sample`}
              className="h-auto w-full rounded-lg object-contain"
              loading="lazy"
            />
          </div>
        </div>
      </div>
    </section>
  );
}
