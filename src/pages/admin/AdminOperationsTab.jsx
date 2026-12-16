import { useState } from 'react';
import { CheckCircle2, Plus, ShieldCheck, Trash2 } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { TRAINING_MODE_SHORT_LABELS } from '../../lib/pricing';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

export default function AdminOperationsTab({
  courses,
  batches,
  enquiries,
  faqs,
  users,
  onRefresh,
}) {
  const [batchForm, setBatchForm] = useState({
    course_id: courses[0]?.id || '',
    batch_name: '',
    training_mode: 'group_5_10',
    start_date: '',
    end_date: '',
    schedule_text: 'Sat & Sun, 10:00 AM - 12:00 PM IST',
    capacity: 8,
    trainer_display_name: '',
    status: 'upcoming',
    is_published: true,
  });

  const [faqQuestion, setFaqQuestion] = useState('');
  const [faqAnswer, setFaqAnswer] = useState('');
  const [message, setMessage] = useState('');

  const handleCreateBatch = async (e) => {
    e.preventDefault();
    const courseId = batchForm.course_id || courses[0]?.id;
    if (!courseId || !batchForm.batch_name.trim() || !batchForm.start_date) return;

    const { error } = await supabase.from('batches').insert([
      {
        course_id: courseId,
        batch_name: batchForm.batch_name.trim(),
        training_mode: batchForm.training_mode,
        start_date: batchForm.start_date,
        end_date: batchForm.end_date || null,
        schedule_text: batchForm.schedule_text.trim(),
        capacity: Number(batchForm.capacity) || 8,
        enrolled_count: 0,
        trainer_display_name: batchForm.trainer_display_name.trim() || null,
        status: batchForm.status,
        is_published: batchForm.is_published,
      },
    ]);

    if (error) {
      setMessage(`Error: ${error.message}`);
      return;
    }

    setBatchForm((prev) => ({ ...prev, batch_name: '' }));
    setMessage('Batch schedule published.');
    onRefresh();
  };

  const handleDeleteBatch = async (id) => {
    await supabase.from('batches').delete().eq('id', id);
    onRefresh();
  };

  const handleEnquiryStatus = async (id, status) => {
    await supabase.from('enquiries').update({ status }).eq('id', id);
    onRefresh();
  };

  const handleAddFaq = async (e) => {
    e.preventDefault();
    if (!faqQuestion.trim() || !faqAnswer.trim()) return;
    await supabase.from('faqs').insert([
      {
        question: faqQuestion.trim(),
        answer: faqAnswer.trim(),
        display_order: faqs.length + 1,
        is_published: true,
      },
    ]);
    setFaqQuestion('');
    setFaqAnswer('');
    onRefresh();
  };

  const toggleUserRole = async (userId, role, hasRole) => {
    if (hasRole) {
      await supabase.from('user_roles').delete().eq('user_id', userId).eq('role', role);
    } else {
      await supabase.from('user_roles').insert([{ user_id: userId, role }]);
    }
    onRefresh();
  };

  return (
    <div className="space-y-8">
      {message && (
        <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">
          <CheckCircle2 className="h-4 w-4" />
          <span>{message}</span>
        </div>
      )}

      {/* Enquiries & Demo Bookings */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">
          Demo Bookings &amp; Enquiries ({enquiries.length})
        </h2>
        <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
          <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
            <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
              <tr>
                <th className="px-4 py-3">Lead</th>
                <th className="px-4 py-3">Type</th>
                <th className="px-4 py-3">Course / Preference</th>
                <th className="px-4 py-3">Message</th>
                <th className="px-4 py-3">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {enquiries.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-4 py-6 text-center text-brand-muted">
                    No enquiries received yet.
                  </td>
                </tr>
              ) : (
                enquiries.map((enq) => (
                  <tr key={enq.id}>
                    <td className="px-4 py-3">
                      <strong className="block text-brand-navy">{enq.full_name}</strong>
                      <span className="text-brand-muted">{enq.email} | {enq.phone}</span>
                    </td>
                    <td className="px-4 py-3">
                      <Badge variant="blue">{enq.enquiry_type}</Badge>
                    </td>
                    <td className="px-4 py-3 text-brand-navy">
                      {enq.course_interest_text || '-'}
                      <span className="block text-brand-muted">
                        {TRAINING_MODE_SHORT_LABELS[enq.training_preference] || enq.training_preference}
                      </span>
                    </td>
                    <td className="max-w-xs truncate px-4 py-3 text-brand-muted">
                      {enq.message || '-'}
                    </td>
                    <td className="px-4 py-3">
                      <select
                        value={enq.status}
                        onChange={(e) => handleEnquiryStatus(enq.id, e.target.value)}
                        className="rounded border border-slate-300 bg-white px-2 py-1 text-xs font-semibold text-brand-navy"
                      >
                        <option value="new">New</option>
                        <option value="contacted">Contacted</option>
                        <option value="converted">Converted</option>
                        <option value="closed">Closed</option>
                      </select>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Batches Manager */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">Batch Schedule Manager ({batches.length})</h2>
        {courses.length > 0 && (
          <form onSubmit={handleCreateBatch} className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <select
              value={batchForm.course_id || courses[0]?.id}
              onChange={(e) => setBatchForm({ ...batchForm, course_id: e.target.value })}
              className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium"
            >
              {courses.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.title}
                </option>
              ))}
            </select>

            <input
              type="text"
              required
              value={batchForm.batch_name}
              onChange={(e) => setBatchForm({ ...batchForm, batch_name: e.target.value })}
              placeholder="Batch Name (e.g., Jan Weekend Batch 01)"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />

            <select
              value={batchForm.training_mode}
              onChange={(e) => setBatchForm({ ...batchForm, training_mode: e.target.value })}
              className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs"
            >
              <option value="group_5_10">Group (5–10)</option>
              <option value="group_2_4">Group (2–4)</option>
              <option value="one_to_one">One-to-One</option>
            </select>

            <input
              type="date"
              required
              value={batchForm.start_date}
              onChange={(e) => setBatchForm({ ...batchForm, start_date: e.target.value })}
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />

            <input
              type="text"
              value={batchForm.schedule_text}
              onChange={(e) => setBatchForm({ ...batchForm, schedule_text: e.target.value })}
              placeholder="Schedule (e.g., Sat & Sun 10 AM IST)"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs lg:col-span-2"
            />

            <input
              type="number"
              min="1"
              max="20"
              value={batchForm.capacity}
              onChange={(e) => setBatchForm({ ...batchForm, capacity: e.target.value })}
              placeholder="Seats"
              className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />

            <Button type="submit" variant="primary" size="sm">
              <Plus className="h-4 w-4" />
              Add Batch
            </Button>
          </form>
        )}

        {batches.length > 0 && (
          <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
            <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
              <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
                <tr>
                  <th className="px-4 py-2.5">Batch</th>
                  <th className="px-4 py-2.5">Course</th>
                  <th className="px-4 py-2.5">Start Date</th>
                  <th className="px-4 py-2.5">Schedule</th>
                  <th className="px-4 py-2.5 text-right">Action</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-200 bg-white">
                {batches.map((b) => (
                  <tr key={b.id}>
                    <td className="px-4 py-2.5 font-bold text-brand-navy">{b.batch_name}</td>
                    <td className="px-4 py-2.5 text-brand-muted">{b.course?.title || '-'}</td>
                    <td className="px-4 py-2.5">{b.start_date}</td>
                    <td className="px-4 py-2.5 text-brand-muted">{b.schedule_text}</td>
                    <td className="px-4 py-2.5 text-right">
                      <button
                        type="button"
                        onClick={() => handleDeleteBatch(b.id)}
                        className="text-red-600 hover:underline"
                      >
                        <Trash2 className="inline h-3.5 w-3.5" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* FAQs & User Roles */}
      <div className="grid gap-6 lg:grid-cols-2">
        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
          <h2 className="text-lg font-bold text-brand-navy">Website FAQs ({faqs.length})</h2>
          <form onSubmit={handleAddFaq} className="mt-4 space-y-3">
            <input
              type="text"
              value={faqQuestion}
              onChange={(e) => setFaqQuestion(e.target.value)}
              placeholder="FAQ Question"
              className="block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <textarea
              rows={2}
              value={faqAnswer}
              onChange={(e) => setFaqAnswer(e.target.value)}
              placeholder="Clear answer..."
              className="block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
            />
            <Button type="submit" variant="secondary" size="sm">
              <Plus className="h-4 w-4" />
              Publish FAQ
            </Button>
          </form>
        </div>

        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
          <h2 className="flex items-center gap-2 text-lg font-bold text-brand-navy">
            <ShieldCheck className="h-5 w-5 text-brand-primary" />
            Registered Users &amp; Roles ({users.length})
          </h2>
          <div className="mt-4 space-y-3">
            {users.map((u) => {
              const userRoles = (u.roles || []).map((r) => r.role);
              return (
                <div
                  key={u.id}
                  className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-slate-200 bg-brand-surface/60 p-3 text-xs"
                >
                  <div>
                    <strong className="text-brand-navy">{u.full_name}</strong>
                    <span className="block text-brand-muted">{u.email}</span>
                  </div>
                  <div className="flex gap-1.5">
                    {['student', 'trainer', 'admin'].map((r) => {
                      const active = userRoles.includes(r);
                      return (
                        <button
                          key={r}
                          type="button"
                          onClick={() => toggleUserRole(u.id, r, active)}
                          className={`rounded-md px-2.5 py-1 font-semibold uppercase ${
                            active
                              ? 'bg-brand-primary text-white'
                              : 'border border-slate-300 bg-white text-brand-muted'
                          }`}
                        >
                          {r}
                        </button>
                      );
                    })}
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </div>
  );
}