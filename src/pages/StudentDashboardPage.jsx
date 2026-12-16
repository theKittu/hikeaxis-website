import { useEffect, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { BookOpen, Calendar, CheckCircle2, FileText, GraduationCap } from 'lucide-react';
import { supabase } from '../lib/supabase';

export default function StudentDashboardPage() {
  const navigate = useNavigate();
  const [user, setUser] = useState(null);
  const [enrollments, setEnrollments] = useState([]);

  useEffect(() => {
    document.title = 'Student Portal | HikeAxis';
    async function init() {
      if (!supabase) return;
      const { data } = await supabase.auth.getUser();
      if (!data?.user) {
        navigate('/login');
        return;
      }
      setUser(data.user);

      const { data: enr } = await supabase
        .from('enrollments')
        .select('*')
        .eq('email', data.user.email)
        .order('created_at', { ascending: false });
      if (Array.isArray(enr)) setEnrollments(enr);
    }
    init();
  }, [navigate]);

  return (
    <div className="min-h-screen bg-brand-surface/40 py-12 text-brand-navy">
      <div className="mx-auto max-w-6xl px-4 sm:px-6 lg:px-8">
        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
          <div className="flex items-center gap-2 text-xs font-bold text-brand-primary">
            <GraduationCap className="h-4 w-4" />
            <span>Student Portal</span>
          </div>
          <h1 className="mt-1 text-2xl font-extrabold text-brand-navy">
            Welcome, {user?.user_metadata?.full_name || user?.email || 'Student'}
          </h1>
          <p className="mt-1 text-xs text-brand-muted">
            View your enrolled courses, batch modes, payment status, and read-only syllabus PDFs.
          </p>
        </div>

        <div className="mt-8">
          <h2 className="mb-4 flex items-center gap-2 text-lg font-extrabold text-brand-navy">
            <BookOpen className="h-5 w-5 text-brand-primary" />
            <span>My Enrolled Courses ({enrollments.length})</span>
          </h2>

          {enrollments.length === 0 ? (
            <div className="rounded-2xl border border-slate-200 bg-white p-6 text-xs text-brand-muted shadow-card">
              You have no active enrollments under <strong>{user?.email}</strong> yet.{' '}
              <Link to="/courses" className="font-bold text-brand-primary underline">
                Browse Courses &amp; Enroll
              </Link>
            </div>
          ) : (
            <div className="grid gap-5 md:grid-cols-2">
              {enrollments.map((item) => (
                <div
                  key={item.id}
                  className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card"
                >
                  <div className="flex items-center justify-between">
                    <span className="text-base font-extrabold text-brand-navy">
                      {String(item.course_slug || '')}
                    </span>
                    <span className="rounded-full bg-emerald-50 px-2.5 py-0.5 text-[11px] font-bold text-emerald-700">
                      {String(item.payment_status || 'enrolled')}
                    </span>
                  </div>
                  <div className="mt-2 space-y-1 text-xs text-brand-muted">
                    <div className="flex items-center gap-1.5">
                      <Calendar className="h-3.5 w-3.5 text-brand-primary" />
                      <span>Training Mode: {String(item.training_mode || '')}</span>
                    </div>
                    <div className="flex items-center gap-1.5">
                      <CheckCircle2 className="h-3.5 w-3.5 text-emerald-600" />
                      <span>Status: Active Learner</span>
                    </div>
                  </div>
                  <div className="mt-4 flex gap-2">
                    <Link
                      to={`/courses/${item.course_slug}`}
                      className="rounded-lg border border-slate-300 px-3 py-1.5 text-xs font-bold text-brand-navy hover:bg-brand-surface"
                    >
                      Course Syllabus
                    </Link>
                    <a
                      href={`/catalog/${item.course_slug}`}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex items-center gap-1 rounded-lg border border-amber-300 bg-amber-50 px-3 py-1.5 text-xs font-bold text-amber-900"
                    >
                      <FileText className="h-3.5 w-3.5" />
                      <span>View PDF</span>
                    </a>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}