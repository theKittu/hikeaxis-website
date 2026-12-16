import { CalendarCheck } from 'lucide-react';
import PageHeader from '../components/common/PageHeader';
import Button from '../components/common/Button';
import ContactEnquirySection from '../components/home/ContactEnquirySection';

export default function ContactPage({ courses = [], settings = null, onOpenDemoModal }) {
  return (
    <>
      <PageHeader
        eyebrow="Contact & Admissions"
        title="Contact HikeAxis"
        description="Reach out for course counseling, batch timings, One-to-One coaching, or corporate training enquiries."
        breadcrumbs={[{ label: 'Contact Us' }]}
        actions={
          <Button variant="primary" onClick={onOpenDemoModal}>
            <CalendarCheck className="h-4 w-4" />
            Book a Free Demo
          </Button>
        }
      />
      <ContactEnquirySection courses={courses} settings={settings} />
    </>
  );
}