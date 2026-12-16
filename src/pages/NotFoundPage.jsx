import { ArrowLeft } from 'lucide-react';
import Button from '../components/common/Button';

export default function NotFoundPage() {
  return (
    <section className="mx-auto max-w-xl px-4 py-24 text-center sm:px-6 lg:px-8">
      <p className="text-sm font-bold uppercase tracking-wider text-brand-secondary">404 Error</p>
      <h1 className="mt-2 text-3xl font-extrabold text-brand-navy sm:text-4xl">Page Not Found</h1>
      <p className="mt-3 text-base text-brand-muted">
        The page you are looking for does not exist or may have been moved.
      </p>
      <div className="mt-8 flex justify-center gap-3">
        <Button variant="primary" to="/">
          <ArrowLeft className="h-4 w-4" />
          Return Home
        </Button>
        <Button variant="outline" to="/courses">
          Explore Courses
        </Button>
      </div>
    </section>
  );
}