import { useEffect, useState } from 'react';
import { Briefcase, CheckCircle2, FileText, Loader2, MessageCircle, Plus, Save, Trash2 } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

const LEGAL_SLUGS = [
  { slug: 'privacy-policy', defaultTitle: 'Privacy Policy' },
  { slug: 'terms-and-conditions', defaultTitle: 'Terms and Conditions' },
  { slug: 'refund-policy', defaultTitle: 'Refund and Cancellation Policy' },
  { slug: 'payment-policy', defaultTitle: 'Payment Policy' },
  { slug: 'enrollment-policy', defaultTitle: 'Enrollment Policy' },
  { slug: 'code-of-conduct', defaultTitle: 'Student Code of Conduct' },
];

export default function AdminCmsTab() {
  const [settingsId, setSettingsId] = useState(null);
  const [whatsappNumber, setWhatsappNumber] = useState('');
  const [contactEmail, setContactEmail] = useState('');
  const [savingSettings, setSavingSettings] = useState(false);

  const [selectedSlug, setSelectedSlug] = useState('privacy-policy');
  const [policyTitle, setPolicyTitle] = useState('Privacy Policy');
  const [lastUpdatedLabel, setLastUpdatedLabel] = useState('December 2026');
  const [policyContent, setPolicyContent] = useState('');
  const [savingPolicy, setSavingPolicy] = useState(false);

  const [openings, setOpenings] = useState([]);
  const [jobForm, setJobForm] = useState({
    title: '',
    department: 'Training & Delivery',
    employment_type: 'Remote / Part-Time',
    location: 'Remote (India)',
    summary: '',
  });

  const [feedback, setFeedback] = useState('');

  const loadSettings = async () => {
    const { data } = await supabase.from('website_settings').select('*').limit(1).maybeSingle();
    if (data) {
      setSettingsId(data.id);
      setWhatsappNumber(data.whatsapp_number || '');
      setContactEmail(data.contact_email || '');
    }
  };

  const loadLegalPage = async (slug) => {
    const meta = LEGAL_SLUGS.find((s) => s.slug === slug);
    const { data } = await supabase
      .from('legal_pages')
      .select('*')
      .eq('slug', slug)
      .maybeSingle();

    if (data) {
      setPolicyTitle(data.title);
      setLastUpdatedLabel(data.last_updated_label || 'December 2026');
      setPolicyContent(data.content_markdown || '');
    } else {
      setPolicyTitle(meta?.defaultTitle || 'Policy Document');
      setLastUpdatedLabel('December 2026');
      setPolicyContent('');
    }
  };

  const loadCareers = async () => {
    const { data } = await supabase
      .from('career_openings')
      .select('*')
      .order('created_at', { ascending: false });
    setOpenings(data || []);
  };

  useEffect(() => {
    loadSettings();
    loadCareers();
  }, []);

  useEffect(() => {
    loadLegalPage(selectedSlug);
  }, [selectedSlug]);

  const handleSaveSettings = async (e) => {
    e.preventDefault();
    setSavingSettings(true);
    const payload = {
      whatsapp_number: whatsappNumber.trim() || null,
      contact_email: contactEmail.trim() || null,
    };

    const res = settingsId
      ? await supabase.from('website_settings').update(payload).eq('id', settingsId)
      : await supabase.from('website_settings').insert([payload]);

    setSavingSettings(false);
    if (res.error) {
      setFeedback(`Error: ${res.error.message}`);
    } else {
      setFeedback('Institute WhatsApp & Contact settings saved. The floating WhatsApp button is now active.');
      loadSettings();
    }
  };

  const handleSavePolicy = async (e) => {
    e.preventDefault();
    if (!policyContent.trim()) {
      setFeedback('Enter policy text before saving.');
      return;
    }

    setSavingPolicy(true);
    const { error } = await supabase.from('legal_pages').upsert(
      [
        {
          slug: selectedSlug,
          title: policyTitle.trim(),
          last_updated_label: lastUpdatedLabel.trim(),
          content_markdown: policyContent.trim(),
          is_published: true,
        },
      ],
      { onConflict: 'slug' }
    );

    setSavingPolicy(false);
    if (error) {
      setFeedback(`Error: ${error.message}`);
    } else {
      setFeedback(`Saved "${policyTitle}" to live website.`);
    }
  };

  const handleAddJob = async (e) => {
    e.preventDefault();
    if (!jobForm.title.trim() || !jobForm.summary.trim()) return;

    const { error } = await supabase.from('career_openings').insert([
      {
        title: jobForm.title.trim(),
        department: jobForm.department.trim() || null,
        employment_type: jobForm.employment_type.trim(),
        location: jobForm.location.trim(),
        summary: jobForm.summary.trim(),
        is_published: true,
      },
    ]);

    if (!error) {
      setJobForm({
        title: '',
        department: 'Training & Delivery',
        employment_type: 'Remote / Part-Time',
        location: 'Remote (India)',
        summary: '',
      });
      setFeedback('Career opening published to /careers.');
      loadCareers();
    }
  };

  const handleDeleteJob = async (id) => {
    await supabase.from('career_openings').delete().eq('id', id);
    loadCareers();
  };

  return (
    <div className="space-y-8">
      {feedback && (
        <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">
          <CheckCircle2 className="h-4 w-4" />
          <span>{feedback}</span>
        </div>
      )}

      {/* Institute WhatsApp & Admissions Contact Settings */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <div className="flex items-center gap-2">
          <MessageCircle className="h-5 w-5 text-emerald-600" />
          <h2 className="text-lg font-bold text-brand-navy">
            WhatsApp Admissions Button &amp; Official Contact
          </h2>
        </div>
        <p className="mt-1 text-xs text-brand-muted">
          Enter your WhatsApp number with country code (e.g., 919876543210) to enable the floating WhatsApp Admissions button across all public pages.
        </p>

        <form onSubmit={handleSaveSettings} className="mt-4 grid gap-4 sm:grid-cols-3 sm:items-end">
          <div>
            <label className="block text-xs font-semibold text-brand-navy">
              WhatsApp Number (With Country Code)
            </label>
            <input
              type="text"
              value={whatsappNumber}
              onChange={(e) => setWhatsappNumber(e.target.value)}
              placeholder="919876543210"
              className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
          </div>

          <div>
            <label className="block text-xs font-semibold text-brand-navy">
              Admissions Support Email
            </label>
            <input
              type="email"
              value={contactEmail}
              onChange={(e) => setContactEmail(e.target.value)}
              placeholder="admissions@hikeaxis.com"
              className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
          </div>

          <div>
            <Button type="submit" variant="primary" size="sm" disabled={savingSettings}>
              {savingSettings ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}
              Save Contact Settings
            </Button>
          </div>
        </form>
      </div>

      {/* Legal & Policy Editor */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <div className="flex items-center gap-2">
          <FileText className="h-5 w-5 text-brand-primary" />
          <h2 className="text-lg font-bold text-brand-navy">Legal &amp; Policy Pages Editor</h2>
        </div>

        <form onSubmit={handleSavePolicy} className="mt-5 space-y-4">
          <div className="grid gap-4 sm:grid-cols-3">
            <div>
              <label className="block text-xs font-semibold text-brand-navy">Policy Page</label>
              <select
                value={selectedSlug}
                onChange={(e) => setSelectedSlug(e.target.value)}
                className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-semibold"
              >
                {LEGAL_SLUGS.map((item) => (
                  <option key={item.slug} value={item.slug}>
                    {item.defaultTitle} (/{item.slug})
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="block text-xs font-semibold text-brand-navy">Page Heading</label>
              <input
                type="text"
                value={policyTitle}
                onChange={(e) => setPolicyTitle(e.target.value)}
                className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
              />
            </div>

            <div>
              <label className="block text-xs font-semibold text-brand-navy">Last Updated Label</label>
              <input
                type="text"
                value={lastUpdatedLabel}
                onChange={(e) => setLastUpdatedLabel(e.target.value)}
                className="mt-1 block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold text-brand-navy">Policy Content</label>
            <textarea
              rows={6}
              value={policyContent}
              onChange={(e) => setPolicyContent(e.target.value)}
              placeholder="Write or paste your custom policy clauses here..."
              className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-xs leading-relaxed"
            />
          </div>

          <Button type="submit" variant="primary" size="sm" disabled={savingPolicy}>
            {savingPolicy ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}
            Publish Policy Page
          </Button>
        </form>
      </div>

      {/* Careers & Trainer Openings Manager */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <div className="flex items-center gap-2">
          <Briefcase className="h-5 w-5 text-brand-primary" />
          <h2 className="text-lg font-bold text-brand-navy">
            Careers &amp; Trainer Openings ({openings.length})
          </h2>
        </div>

        <form onSubmit={handleAddJob} className="mt-4 space-y-3">
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <input
              type="text"
              required
              value={jobForm.title}
              onChange={(e) => setJobForm({ ...jobForm, title: e.target.value })}
              placeholder="Role Title (e.g., AWS & DevOps Instructor)"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <input
              type="text"
              value={jobForm.department}
              onChange={(e) => setJobForm({ ...jobForm, department: e.target.value })}
              placeholder="Department"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <input
              type="text"
              value={jobForm.employment_type}
              onChange={(e) => setJobForm({ ...jobForm, employment_type: e.target.value })}
              placeholder="Type (e.g., Remote / Part-Time)"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <input
              type="text"
              value={jobForm.location}
              onChange={(e) => setJobForm({ ...jobForm, location: e.target.value })}
              placeholder="Location"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
          </div>

          <textarea
            rows={2}
            required
            value={jobForm.summary}
            onChange={(e) => setJobForm({ ...jobForm, summary: e.target.value })}
            placeholder="Role summary, required hands-on experience, and session schedule expectations..."
            className="block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
          />

          <Button type="submit" variant="secondary" size="sm">
            <Plus className="h-4 w-4" />
            Publish Opening
          </Button>
        </form>

        {openings.length > 0 && (
          <div className="mt-5 divide-y divide-slate-100 text-xs">
            {openings.map((job) => (
              <div key={job.id} className="flex items-center justify-between py-3">
                <div>
                  <strong className="text-brand-navy">{job.title}</strong>
                  <div className="mt-1 flex gap-2">
                    <Badge variant="blue">{job.employment_type}</Badge>
                    <span className="text-brand-muted">{job.location}</span>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => handleDeleteJob(job.id)}
                  className="text-red-600 hover:underline"
                >
                  <Trash2 className="h-4 w-4" />
                </button>
              </div>
            ))}
          </div>
        )}
      </div>
    </div>
  );
}