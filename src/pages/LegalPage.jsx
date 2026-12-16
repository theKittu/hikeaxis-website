import { useEffect, useState } from 'react';
import { AlertCircle } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import PageHeader from '../components/common/PageHeader';

const DEFAULT_LEGAL_DOCS = {
  'privacy-policy': {
    title: 'Privacy Policy',
    sections: [
      {
        heading: '1. Information We Collect',
        body: 'HikeAxis collects personal details you voluntarily provide during demo bookings, course enquiries, student registration, enrollment, and LMS usageâ€”including your full name, email address, phone number, enrolled courses, assignments, quiz attempts, attendance records, and payment transaction references.',
      },
      {
        heading: '2. How We Use Information',
        body: 'We use collected data strictly to deliver online training sessions, manage batch schedules, verify payments, provide LMS access, issue completion certificates, and respond to support or admissions requests.',
      },
      {
        heading: '3. Payment Security',
        body: 'Online payments are processed through Razorpay. HikeAxis does not store credit card, debit card, CVV, or net-banking credentials on its servers.',
      },
      {
        heading: '4. Data Protection & User Rights',
        body: 'Access to student records, private study materials, and personal profiles is restricted through role-based access controls and database security policies. You may contact HikeAxis to request correction or deletion of your personal account records in accordance with applicable Indian data protection laws.',
      },
    ],
  },
  'terms-and-conditions': {
    title: 'Terms and Conditions',
    sections: [
      {
        heading: '1. Acceptance of Terms',
        body: 'By accessing the HikeAxis website, registering for a student account, or enrolling in any training program, you agree to comply with these Terms and Conditions.',
      },
      {
        heading: '2. Account Responsibility',
        body: 'Student accounts are intended for individual use by the registered learner. Sharing login credentials, distributing proprietary course PDFs, or recording live sessions without written authorization is prohibited.',
      },
      {
        heading: '3. Course Content & Schedules',
        body: 'HikeAxis reserves the right to update module topics to reflect current industry tools and adjust batch schedules with prior notice to enrolled participants.',
      },
      {
        heading: '4. Governing Law',
        body: 'These terms shall be governed by and construed in accordance with the laws of India.',
      },
    ],
  },
  'refund-policy': {
    title: 'Refund and Cancellation Policy',
    sections: [
      {
        heading: '1. Pre-Enrollment Evaluation',
        body: 'Prospective learners are encouraged to attend a free demo session and review the full course syllabus before completing enrollment.',
      },
      {
        heading: '2. Cancellation Before Batch Commencement',
        body: 'Written cancellation requests submitted prior to the start of the first scheduled class are reviewed in accordance with the batch fee terms communicated at enrollment, after deducting any applicable payment gateway or administrative processing charges.',
      },
      {
        heading: '3. After Course Commencement',
        body: 'Once live sessions have commenced and LMS study materials have been accessed, fees are generally non-refundable unless a batch is cancelled by HikeAxis.',
      },
      {
        heading: '4. Batch Cancellation by HikeAxis',
        body: 'If HikeAxis cancels a scheduled batch due to unforeseen operational reasons, enrolled learners may opt for a transfer to an upcoming batch or a full refund of the paid course fee.',
      },
    ],
  },
  'payment-policy': {
    title: 'Payment Policy',
    sections: [
      {
        heading: '1. Accepted Payment Methods',
        body: 'All online course fees are processed securely via Razorpay using UPI, debit/credit cards, and net banking in Indian Rupees (INR).',
      },
      {
        heading: '2. Pricing, Discounts & Taxes',
        body: 'Displayed course fees reflect active Admin-configured pricing for the selected training mode (Group 5-8, Group 3-4, or One-to-One). Applicable taxes and final payable amounts are displayed clearly prior to payment confirmation.',
      },
      {
        heading: '3. Payment Verification & Receipts',
        body: 'Course enrollment is activated upon server-side payment verification. Digital payment receipts are recorded in your Student Dashboard under Payment History.',
      },
    ],
  },
  'enrollment-policy': {
    title: 'Enrollment Policy',
    sections: [
      {
        heading: '1. Registration & Seat Confirmation',
        body: 'Group batch seats are allocated on a confirmed payment basis up to the published batch capacity (3-4 or 5-8 learners). One-to-One enrollments are scheduled mutually with the assigned trainer.',
      },
      {
        heading: '2. Batch Transfers',
        body: 'Requests to shift between batches prior to batch start are subject to seat availability and Admin approval.',
      },
      {
        heading: '3. Certificate Eligibility',
        body: 'Course completion certificates are issued upon fulfilling minimum attendance, assignment, and assessment requirements defined for the enrolled program.',
      },
    ],
  },
  'code-of-conduct': {
    title: 'Student Code of Conduct',
    sections: [
      {
        heading: '1. Respectful Learning Environment',
        body: 'Learners are expected to maintain professional, respectful communication with trainers and fellow participants during live sessions and inside LMS forums or support channels.',
      },
      {
        heading: '2. Academic Integrity',
        body: 'Submitted assignments, project deliverables, and quiz responses must represent the learnerâ€™s own work.',
      },
      {
        heading: '3. Intellectual Property Respect',
        body: 'Course PDFs, presentations, assignments, and session materials provided inside the HikeAxis LMS are licensed strictly for personal educational use and may not be resold or publicly redistributed.',
      },
    ],
  },
};

export default function LegalPage({ slug }) {
  const fallback = DEFAULT_LEGAL_DOCS[slug] || { title: 'Policy Document', sections: [] };
  const [dbDoc, setDbDoc] = useState(null);

  useEffect(() => {
    let active = true;
    async function loadLegal() {
      setDbDoc(null);
      if (!isSupabaseConfigured || !supabase) return;
      const { data } = await supabase
        .from('legal_pages')
        .select('*')
        .eq('slug', slug)
        .eq('is_published', true)
        .maybeSingle();
      if (active && data) {
        setDbDoc(data);
      }
    }
    loadLegal();
    return () => {
      active = false;
    };
  }, [slug]);

  const title = dbDoc?.title || fallback.title;

  return (
    <>
      <PageHeader
        eyebrow="HikeAxis Policy"
        title={title}
        description={
          dbDoc?.last_updated_label
            ? `Last updated: ${dbDoc.last_updated_label}`
            : 'Editable policy draft managed through the HikeAxis Admin Panel.'
        }
        breadcrumbs={[{ label: title }]}
      />

      <section className="bg-white py-14">
        <div className="mx-auto max-w-4xl px-4 sm:px-6 lg:px-8">
          <div className="mb-8 flex items-start gap-3 rounded-xl border border-amber-200 bg-amber-50 p-4 text-xs text-amber-900">
            <AlertCircle className="mt-0.5 h-4 w-4 shrink-0 text-amber-600" />
            <p>
              <strong>Draft Notice:</strong> This policy document is provided as an editable template
              for HikeAxis and should be reviewed by legal counsel for compliance with applicable
              Indian laws prior to commercial production launch.
            </p>
          </div>

          {dbDoc?.content_markdown ? (
            <div className="whitespace-pre-line rounded-2xl border border-slate-200 bg-white p-6 text-sm leading-relaxed text-brand-navy shadow-card sm:p-8">
              {dbDoc.content_markdown}
            </div>
          ) : (
            <div className="space-y-6 rounded-2xl border border-slate-200 bg-white p-6 shadow-card sm:p-8">
              {fallback.sections.map((sec) => (
                <div key={sec.heading}>
                  <h2 className="text-lg font-bold text-brand-navy">{sec.heading}</h2>
                  <p className="mt-2 text-sm leading-relaxed text-brand-muted">{sec.body}</p>
                </div>
              ))}
            </div>
          )}
        </div>
      </section>
    </>
  );
}