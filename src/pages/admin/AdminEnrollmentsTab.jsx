import { useState } from 'react';
import { Award, CheckCircle2, Plus } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { TRAINING_MODE_SHORT_LABELS, formatINR } from '../../lib/pricing';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

export default function AdminEnrollmentsTab({ courses, users, enrollments, payments, onRefresh }) {
  const [studentId, setStudentId] = useState(users[0]?.id || '');
  const [courseId, setCourseId] = useState(courses[0]?.id || '');
  const [mode, setMode] = useState('group_5_10');
  const [banner, setBanner] = useState('');

  const handleManualEnroll = async (e) => {
    e.preventDefault();
    const sId = studentId || users[0]?.id;
    const cId = courseId || courses[0]?.id;
    if (!sId || !cId) return;

    const { error } = await supabase.from('enrollments').upsert(
      [
        {
          student_id: sId,
          course_id: cId,
          training_mode: mode,
          status: 'active',
          progress_percent: 0,
        },
      ],
      { onConflict: 'student_id,course_id' }
    );

    if (error) {
      setBanner(`Error: ${error.message}`);
      return;
    }

    setBanner('Student enrolled successfully.');
    onRefresh();
  };

  const handleIssueCertificate = async (enr) => {
    const certNumber = `HX-CERT-${new Date().getFullYear()}-${Math.floor(100000 + Math.random() * 900000)}`;

    await supabase
      .from('enrollments')
      .update({
        status: 'completed',
        progress_percent: 100,
        completed_at: new Date().toISOString(),
      })
      .eq('id', enr.id);

    await supabase.from('certificates').insert([
      {
        certificate_number: certNumber,
        student_id: enr.student_id,
        course_id: enr.course_id,
        enrollment_id: enr.id,
        issued_date: new Date().toISOString().slice(0, 10),
        grade_label: 'Completed Successfully',
      },
    ]);

    setBanner(`Certificate ${certNumber} issued to ${enr.student?.full_name || 'student'}.`);
    onRefresh();
  };

  return (
    <div className="space-y-8">
      {banner && (
        <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-800">
          <CheckCircle2 className="h-4 w-4" />
          <span>{banner}</span>
        </div>
      )}

      {/* Manual Enrollment Card */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">Enroll a Registered Learner</h2>
        <form onSubmit={handleManualEnroll} className="mt-4 grid gap-3 sm:grid-cols-4">
          <select
            value={studentId || users[0]?.id || ''}
            onChange={(e) => setStudentId(e.target.value)}
            className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium"
          >
            {users.map((u) => (
              <option key={u.id} value={u.id}>
                {u.full_name} ({u.email})
              </option>
            ))}
          </select>

          <select
            value={courseId || courses[0]?.id || ''}
            onChange={(e) => setCourseId(e.target.value)}
            className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium"
          >
            {courses.map((c) => (
              <option key={c.id} value={c.id}>
                {c.title}
              </option>
            ))}
          </select>

          <select
            value={mode}
            onChange={(e) => setMode(e.target.value)}
            className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs"
          >
            <option value="group_5_10">Group (5–10)</option>
            <option value="group_2_4">Group (2–4)</option>
            <option value="one_to_one">One-to-One</option>
          </select>

          <Button type="submit" variant="primary" size="sm">
            <Plus className="h-4 w-4" />
            Grant Course Access
          </Button>
        </form>
      </div>

      {/* Active Enrollments Table */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">
          Student Enrollments ({enrollments.length})
        </h2>
        <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
          <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
            <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
              <tr>
                <th className="px-4 py-3">Student</th>
                <th className="px-4 py-3">Course</th>
                <th className="px-4 py-3">Mode</th>
                <th className="px-4 py-3">Progress</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3 text-right">Certificate</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {enrollments.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-4 py-6 text-center text-brand-muted">
                    No enrollments recorded yet.
                  </td>
                </tr>
              ) : (
                enrollments.map((enr) => (
                  <tr key={enr.id}>
                    <td className="px-4 py-3">
                      <strong className="block text-brand-navy">{enr.student?.full_name}</strong>
                      <span className="text-brand-muted">{enr.student?.email}</span>
                    </td>
                    <td className="px-4 py-3 font-semibold text-brand-navy">{enr.course?.title}</td>
                    <td className="px-4 py-3 text-brand-muted">
                      {TRAINING_MODE_SHORT_LABELS[enr.training_mode] || enr.training_mode}
                    </td>
                    <td className="px-4 py-3 font-bold text-brand-primary">{enr.progress_percent}%</td>
                    <td className="px-4 py-3">
                      <Badge variant={enr.status === 'completed' ? 'green' : 'blue'}>
                        {enr.status.toUpperCase()}
                      </Badge>
                    </td>
                    <td className="px-4 py-3 text-right">
                      {enr.status === 'completed' ? (
                        <span className="text-xs font-semibold text-emerald-700">Issued</span>
                      ) : (
                        <Button
                          variant="outline"
                          size="sm"
                          onClick={() => handleIssueCertificate(enr)}
                        >
                          <Award className="h-3.5 w-3.5" />
                          Complete &amp; Issue Certificate
                        </Button>
                      )}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>

      {/* Payments Table */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">Recorded Payments ({payments.length})</h2>
        <div className="mt-4 overflow-x-auto rounded-xl border border-slate-200">
          <table className="min-w-full divide-y divide-slate-200 text-left text-xs">
            <thead className="bg-brand-surface font-semibold uppercase text-brand-navy">
              <tr>
                <th className="px-4 py-3">Ref</th>
                <th className="px-4 py-3">Learner</th>
                <th className="px-4 py-3">Course</th>
                <th className="px-4 py-3">Total Paid</th>
                <th className="px-4 py-3">Status</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-200 bg-white">
              {payments.length === 0 ? (
                <tr>
                  <td colSpan={5} className="px-4 py-6 text-center text-brand-muted">
                    No payments recorded yet.
                  </td>
                </tr>
              ) : (
                payments.map((p) => (
                  <tr key={p.id}>
                    <td className="px-4 py-3 font-bold text-brand-navy">{p.transaction_ref}</td>
                    <td className="px-4 py-3 text-brand-muted">{p.student?.full_name}</td>
                    <td className="px-4 py-3 text-brand-navy">{p.course?.title}</td>
                    <td className="px-4 py-3 font-extrabold text-brand-primary">
                      {formatINR(p.total_paid_inr)}
                    </td>
                    <td className="px-4 py-3">
                      <Badge variant="green">{p.status.toUpperCase()}</Badge>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      </div>
    </div>
  );
}