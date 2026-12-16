import { useEffect, useState } from 'react';
import { Briefcase, MapPin } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import PageHeader from '../components/common/PageHeader';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';
import { EmptyState } from '../components/common/StateViews';

export default function CareersPage() {
  const [openings, setOpenings] = useState([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function loadCareers() {
      if (!isSupabaseConfigured || !supabase) {
        setLoading(false);
        return;
      }
      const { data } = await supabase
        .from('career_openings')
        .select('*')
        .eq('is_published', true)
        .order('created_at', { ascending: false });
      setOpenings(data || []);
      setLoading(false);
    }
    loadCareers();
  }, []);

  return (
    <>
      <PageHeader
        eyebrow="Work With Us"
        title="Careers & Trainer Opportunities"
        description="Explore open instructor, curriculum, and operations roles published by the HikeAxis team."
        breadcrumbs={[{ label: 'Careers' }]}
      />

      <section className="bg-white py-14">
        <div className="mx-auto max-w-5xl px-4 sm:px-6 lg:px-8">
          {loading ? (
            <div className="h-40 rounded-2xl bg-slate-100 animate-pulse" />
          ) : openings.length > 0 ? (
            <div className="space-y-6">
              {openings.map((job) => (
                <div key={job.id} className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <div className="flex flex-wrap items-center justify-between gap-3">
                    <div>
                      <div className="flex flex-wrap items-center gap-2">
                        {job.department && <Badge variant="blue">{job.department}</Badge>}
                        <Badge variant="neutral">{job.employment_type}</Badge>
                      </div>
                      <h2 className="mt-2 text-xl font-bold text-brand-navy">{job.title}</h2>
                      <p className="mt-1 inline-flex items-center gap-1.5 text-xs text-brand-muted">
                        <MapPin className="h-3.5 w-3.5 text-brand-secondary" />
                        {job.location}
                      </p>
                    </div>
                    <Button variant="primary" size="sm" to="/contact">
                      Apply / Enquire
                    </Button>
                  </div>
                  <p className="mt-4 text-sm leading-relaxed text-brand-muted">{job.summary}</p>
                </div>
              ))}
            </div>
          ) : (
            <EmptyState
              icon={Briefcase}
              title="No active job openings published right now"
              description="Openings added in the HikeAxis Admin Dashboard appear here automatically. Experienced IT practitioners interested in part-time mentoring can share their profile via our Contact page."
              action={
                <Button variant="primary" size="sm" to="/contact">
                  Share Trainer Profile
                </Button>
              }
            />
          )}
        </div>
      </section>
    </>
  );
}