import { ArrowRight, Check, Minus } from 'lucide-react';
import { formatINR } from '../../lib/pricing';
import SectionHeading from '../common/SectionHeading';
import Button from '../common/Button';

const ROWS = [
  {
    feature: 'Batch Size',
    g58: '5 to 8 Learners',
    g34: '3 to 4 Learners',
    one: '1 Learner (Dedicated)',
  },
  {
    feature: 'Class Schedule',
    g58: 'Fixed Weekly Cohort',
    g34: 'Fixed Small Cohort',
    one: 'Flexible (Your Timings)',
  },
  {
    feature: '1-on-1 Doubt Resolution',
    g58: 'Group Q&A + LMS Feedback',
    g34: 'Extended Live Q&A',
    one: '100% Dedicated Attention',
  },
  {
    feature: 'Custom Pace & Project Focus',
    g58: false,
    g34: 'Semi-Custom Pacing',
    one: true,
  },
  {
    feature: 'Assignments, Quizzes & PDFs',
    g58: true,
    g34: true,
    one: true,
  },
  {
    feature: 'Completion Certificate',
    g58: true,
    g34: true,
    one: true,
  },
  {
    feature: 'Starting Program Fee',
    g58: `${formatINR(1999)} - ${formatINR(8999)}`,
    g34: `${formatINR(2999)} - ${formatINR(11999)}`,
    one: `${formatINR(4999)} - ${formatINR(19999)}`,
    highlight: true,
  },
];

function renderCell(val, highlight = false) {
  if (val === true) {
    return <Check className="mx-auto h-4 w-4 text-emerald-600" />;
  }
  if (val === false) {
    return <Minus className="mx-auto h-4 w-4 text-slate-300" />;
  }
  return (
    <span className={highlight ? 'font-extrabold text-brand-primary' : 'font-medium text-brand-navy'}>
      {val}
    </span>
  );
}

export default function TierComparisonMatrix() {
  return (
    <section className="border-t border-slate-200 bg-white py-16">
      <div className="mx-auto max-w-6xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Transparent Comparison"
          title="Compare Our 3 Training Tiers Side by Side"
          description="Every HikeAxis course is offered in three clear formats so you can balance budget, cohort interaction, and schedule flexibility."
          align="center"
        />

        <div className="overflow-x-auto rounded-2xl border border-slate-200 shadow-card">
          <table className="min-w-full divide-y divide-slate-200 text-center text-xs sm:text-sm">
            <thead>
              <tr className="bg-brand-primary text-white">
                <th className="px-5 py-4 text-left font-bold">Format Feature</th>
                <th className="px-5 py-4 font-bold">Group (5–10 Students)</th>
                <th className="bg-brand-secondary px-5 py-4 font-bold">Group (2–4 Students)</th>
                <th className="px-5 py-4 font-bold">One-to-One Training</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {ROWS.map((row) => (
                <tr key={row.feature} className={row.highlight ? 'bg-brand-surface' : 'hover:bg-slate-50'}>
                  <td className="px-5 py-3.5 text-left font-bold text-brand-navy">{row.feature}</td>
                  <td className="px-5 py-3.5">{renderCell(row.g58, row.highlight)}</td>
                  <td className="bg-brand-light/30 px-5 py-3.5">
                    {renderCell(row.g34, row.highlight)}
                  </td>
                  <td className="px-5 py-3.5">{renderCell(row.one, row.highlight)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>

        <div className="mt-6 text-center">
          <Button variant="primary" size="sm" to="/pricing">
            View Full Course-by-Course Fee Table
            <ArrowRight className="h-4 w-4" />
          </Button>
        </div>
      </div>
    </section>
  );
}