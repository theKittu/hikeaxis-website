import { useState } from 'react';
import { CalendarCheck, Search } from 'lucide-react';
import PageHeader from '../components/common/PageHeader';
import Button from '../components/common/Button';
import FaqSection from '../components/home/FaqSection';

export default function FaqPage({ faqs = [], loading, onOpenDemoModal }) {
  const [query, setQuery] = useState('');

  const filtered = query.trim()
    ? faqs.filter(
        (f) =>
          f.question.toLowerCase().includes(query.toLowerCase()) ||
          f.answer.toLowerCase().includes(query.toLowerCase())
      )
    : faqs;

  return (
    <>
      <PageHeader
        eyebrow="Help Center"
        title="Frequently Asked Questions"
        description="Answers to common questions about HikeAxis training programs, batches, demo sessions, payments, and certificates."
        breadcrumbs={[{ label: 'FAQs' }]}
        actions={
          <Button variant="primary" onClick={onOpenDemoModal}>
            <CalendarCheck className="h-4 w-4" />
            Book a Free Demo
          </Button>
        }
      />

      {faqs.length > 0 && (
        <div className="mx-auto max-w-4xl px-4 pt-10 sm:px-6 lg:px-8">
          <div className="relative">
            <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-brand-muted" />
            <input
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="Search questions..."
              className="block w-full rounded-xl border border-slate-300 bg-white py-2.5 pl-10 pr-4 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
            />
          </div>
        </div>
      )}

      <FaqSection faqs={filtered} loading={loading} />
    </>
  );
}