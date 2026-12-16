import { ArrowLeft, CalendarCheck } from 'lucide-react';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';

export default function PhaseRoutePlaceholder({ title, phase, description, onOpenDemoModal }) {
  return (
    <section className="mx-auto max-w-3xl px-4 py-20 text-center sm:px-6 lg:px-8">
      <Badge variant="blue">Scheduled for {phase}</Badge>
      <h1 className="mt-4 text-3xl font-bold tracking-tight text-brand-navy">{title}</h1>
      <p className="mt-3 text-base text-brand-muted">{description}</p>
      <div className="mt-8 flex flex-wrap justify-center gap-3">
        <Button variant="outline" to="/">
          <ArrowLeft className="h-4 w-4" />
          Back to Homepage
        </Button>
        {onOpenDemoModal && (
          <Button variant="primary" onClick={onOpenDemoModal}>
            <CalendarCheck className="h-4 w-4" />
            Book a Free Demo
          </Button>
        )}
      </div>
    </section>
  );
}