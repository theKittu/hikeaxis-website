$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-CodeFile($path, $content) {
    $fullPath = Join-Path (Get-Location) $path
    $dir = Split-Path $fullPath -Parent
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($fullPath, $content.TrimStart("`r", "`n"), $utf8NoBom)
    Write-Host "Updated/Created: $path" -ForegroundColor Green
}

Write-CodeFile "src/pages/trainer/TrainerDashboardPage.jsx" @'
import { useCallback, useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  BookOpen,
  CalendarCheck,
  CheckCircle2,
  ClipboardCheck,
  ExternalLink,
  FileText,
  HelpCircle,
  LogOut,
  Plus,
  Trash2,
  Users,
} from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import { supabase } from '../../lib/supabase';
import { TRAINING_MODE_SHORT_LABELS } from '../../lib/pricing';
import PageHeader from '../../components/common/PageHeader';
import Badge from '../../components/common/Badge';
import Button from '../../components/common/Button';

const TRAINER_TABS = [
  { key: 'roster', label: 'Roster & Study PDFs', icon: Users },
  { key: 'assignments', label: 'Assignments & Grading', icon: ClipboardCheck },
  { key: 'quizzes', label: 'Quiz Builder & Scores', icon: HelpCircle },
  { key: 'attendance', label: 'Session Attendance', icon: CalendarCheck },
];

export default function TrainerDashboardPage() {
  const { profile, isAdmin, signOut } = useAuth();
  const navigate = useNavigate();

  const [activeTab, setActiveTab] = useState('roster');
  const [courses, setCourses] = useState([]);
  const [selectedCourseId, setSelectedCourseId] = useState('');
  const [enrollments, setEnrollments] = useState([]);
  const [documents, setDocuments] = useState([]);
  const [assignments, setAssignments] = useState([]);
  const [submissions, setSubmissions] = useState([]);
  const [quizzes, setQuizzes] = useState([]);
  const [quizAttempts, setQuizAttempts] = useState([]);
  const [attendance, setAttendance] = useState([]);
  const [banner, setBanner] = useState('');

  // Study PDF Form
  const [docForm, setDocForm] = useState({
    title: '',
    description: '',
    file_url: '',
    visibility: 'enrolled_students',
    allow_download: true,
  });

  // Assignment Form & Grading Drafts
  const [asgForm, setAsgForm] = useState({
    title: '',
    description: '',
    due_date: '',
    max_marks: 100,
  });
  const [gradeDrafts, setGradeDrafts] = useState({});

  // Quiz Builder Form
  const [quizForm, setQuizForm] = useState({
    title: '',
    duration_minutes: 15,
    passing_score_percent: 60,
  });
  const [quizQuestions, setQuizQuestions] = useState([
    { question: '', options: ['', '', '', ''], correct_index: 0 },
  ]);

  // Attendance Form
  const [sessionDate, setSessionDate] = useState(new Date().toISOString().slice(0, 10));
  const [sessionTopic, setSessionTopic] = useState('');
  const [attendanceMarks, setAttendanceMarks] = useState({});

  const loadTrainerData = useCallback(async () => {
    if (!supabase) return;

    const { data: courseList } = await supabase
      .from('courses')
      .select('id, title, duration_label, level')
      .eq('is_active', true)
      .order('display_order', { ascending: true });

    const list = courseList || [];
    setCourses(list);
    const activeCourseId = selectedCourseId || list[0]?.id || '';
    if (!selectedCourseId && activeCourseId) {
      setSelectedCourseId(activeCourseId);
    }

    if (!activeCourseId) return;

    const [enrRes, docRes, asgRes, quizRes, attRes] = await Promise.all([
      supabase
        .from('enrollments')
        .select('*, student:profiles(id, full_name, email)')
        .eq('course_id', activeCourseId)
        .in('status', ['active', 'completed']),
      supabase
        .from('course_documents')
        .select('*')
        .eq('course_id', activeCourseId)
        .order('created_at', { ascending: false }),
      supabase
        .from('assignments')
        .select('*')
        .eq('course_id', activeCourseId)
        .order('created_at', { ascending: false }),
      supabase
        .from('quizzes')
        .select('*')
        .eq('course_id', activeCourseId)
        .order('created_at', { ascending: false }),
      supabase
        .from('attendance_records')
        .select('*, student:profiles(full_name)')
        .eq('course_id', activeCourseId)
        .order('session_date', { ascending: false }),
    ]);

    const enrList = enrRes.data || [];
    setEnrollments(enrList);
    setDocuments(docRes.data || []);

    const defaultMarks = {};
    enrList.forEach((e) => {
      defaultMarks[e.student_id] = 'present';
    });
    setAttendanceMarks(defaultMarks);

    const asgList = asgRes.data || [];
    setAssignments(asgList);
    if (asgList.length > 0) {
      const { data: subList } = await supabase
        .from('assignment_submissions')
        .select('*, student:profiles(full_name, email), assignment:assignments(title, max_marks)')
        .in(
          'assignment_id',
          asgList.map((a) => a.id)
        )
        .order('submitted_at', { ascending: false });
      setSubmissions(subList || []);
    } else {
      setSubmissions([]);
    }

    const qList = quizRes.data || [];
    setQuizzes(qList);
    if (qList.length > 0) {
      const { data: attQ } = await supabase
        .from('quiz_attempts')
        .select('*, student:profiles(full_name), quiz:quizzes(title)')
        .in(
          'quiz_id',
          qList.map((q) => q.id)
        )
        .order('submitted_at', { ascending: false });
      setQuizAttempts(attQ || []);
    } else {
      setQuizAttempts([]);
    }

    setAttendance(attRes.data || []);
  }, [selectedCourseId]);

  useEffect(() => {
    loadTrainerData();
  }, [loadTrainerData]);

  const handleAddDocument = async (e) => {
    e.preventDefault();
    if (!selectedCourseId || !docForm.title.trim()) return;

    const { error } = await supabase.from('course_documents').insert([
      {
        course_id: selectedCourseId,
        title: docForm.title.trim(),
        description: docForm.description.trim() || null,
        file_url: docForm.file_url.trim() || null,
        visibility: docForm.visibility,
        allow_download: docForm.allow_download,
        is_published: true,
      },
    ]);

    if (error) {
      setBanner(`Error: ${error.message}`);
      return;
    }

    setDocForm({
      title: '',
      description: '',
      file_url: '',
      visibility: 'enrolled_students',
      allow_download: true,
    });
    setBanner('Study document attached to course.');
    loadTrainerData();
  };

  const handleDeleteDocument = async (id) => {
    await supabase.from('course_documents').delete().eq('id', id);
    loadTrainerData();
  };

  const handleCreateAssignment = async (e) => {
    e.preventDefault();
    if (!selectedCourseId || !asgForm.title.trim()) return;

    const { error } = await supabase.from('assignments').insert([
      {
        course_id: selectedCourseId,
        title: asgForm.title.trim(),
        description: asgForm.description.trim() || null,
        due_date: asgForm.due_date || null,
        max_marks: Number(asgForm.max_marks) || 100,
        is_published: true,
      },
    ]);

    if (error) {
      setBanner(`Error: ${error.message}`);
      return;
    }

    setAsgForm({ title: '', description: '', due_date: '', max_marks: 100 });
    setBanner('Assignment published to enrolled students.');
    loadTrainerData();
  };

  const handleGradeSubmission = async (sub, status = 'graded') => {
    const draft = gradeDrafts[sub.id] || {
      marks: sub.marks_obtained ?? '',
      feedback: sub.trainer_feedback ?? '',
    };

    const { error } = await supabase
      .from('assignment_submissions')
      .update({
        marks_obtained: draft.marks !== '' ? Number(draft.marks) : null,
        trainer_feedback: draft.feedback || null,
        status,
        graded_at: new Date().toISOString(),
      })
      .eq('id', sub.id);

    if (!error) {
      setBanner(`Submission updated (${status}).`);
      loadTrainerData();
    }
  };

  const handleAddQuestionSlot = () => {
    setQuizQuestions((prev) => [
      ...prev,
      { question: '', options: ['', '', '', ''], correct_index: 0 },
    ]);
  };

  const handleCreateQuiz = async (e) => {
    e.preventDefault();
    if (!selectedCourseId || !quizForm.title.trim()) return;

    const cleanQuestions = quizQuestions
      .filter((q) => q.question.trim() && q.options.some((o) => o.trim()))
      .map((q) => ({
        question: q.question.trim(),
        options: q.options.map((o) => o.trim() || 'Option'),
        correct_index: Number(q.correct_index) || 0,
      }));

    if (cleanQuestions.length === 0) {
      setBanner('Please add at least one question with answer options.');
      return;
    }

    const { error } = await supabase.from('quizzes').insert([
      {
        course_id: selectedCourseId,
        title: quizForm.title.trim(),
        duration_minutes: Number(quizForm.duration_minutes) || 15,
        passing_score_percent: Number(quizForm.passing_score_percent) || 60,
        questions: cleanQuestions,
        is_published: true,
      },
    ]);

    if (error) {
      setBanner(`Error: ${error.message}`);
      return;
    }

    setQuizForm({ title: '', duration_minutes: 15, passing_score_percent: 60 });
    setQuizQuestions([{ question: '', options: ['', '', '', ''], correct_index: 0 }]);
    setBanner('Quiz published to enrolled students.');
    loadTrainerData();
  };

  const handleSaveAttendance = async (e) => {
    e.preventDefault();
    if (!selectedCourseId || enrollments.length === 0) return;

    const rows = enrollments.map((enr) => ({
      course_id: selectedCourseId,
      batch_id: enr.batch_id || null,
      student_id: enr.student_id,
      session_date: sessionDate,
      session_topic: sessionTopic.trim() || 'Live Instructor Session',
      status: attendanceMarks[enr.student_id] || 'present',
    }));

    const { error } = await supabase.from('attendance_records').insert(rows);
    if (error) {
      setBanner(`Error: ${error.message}`);
      return;
    }

    setSessionTopic('');
    setBanner(`Attendance saved for ${rows.length} learner(s) on ${sessionDate}.`);
    loadTrainerData();
  };

  const handleLogout = async () => {
    await signOut();
    navigate('/');
  };

  return (
    <>
      <PageHeader
        eyebrow="Instructor Portal"
        title="HikeAxis Trainer Dashboard"
        description={`Signed in as ${profile?.full_name || 'Instructor'}. Manage study PDFs, assignments, grading, quizzes, and live class attendance.`}
        breadcrumbs={[{ label: 'Trainer Dashboard' }]}
        actions={
          <>
            {isAdmin && (
              <Button variant="outline" size="sm" to="/admin">
                Back to Admin Panel
              </Button>
            )}
            <Button variant="ghost" size="sm" onClick={handleLogout}>
              <LogOut className="h-4 w-4" />
              Logout
            </Button>
          </>
        }
      />

      <section className="bg-brand-surface/50 py-10">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          {banner && (
            <div className="mb-6 flex items-center justify-between gap-3 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-3 text-sm text-emerald-900">
              <div className="flex items-center gap-2">
                <CheckCircle2 className="h-4 w-4 text-emerald-600" />
                <span>{banner}</span>
              </div>
              <button
                type="button"
                onClick={() => setBanner('')}
                className="text-xs font-bold text-emerald-800 hover:underline"
              >
                Dismiss
              </button>
            </div>
          )}

          {/* Course Selector Bar */}
          <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-card">
            <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
              <div className="flex-1">
                <label className="block text-xs font-bold uppercase tracking-wider text-brand-secondary">
                  Active Course Workspace
                </label>
                <select
                  value={selectedCourseId}
                  onChange={(e) => setSelectedCourseId(e.target.value)}
                  className="mt-1.5 block w-full max-w-xl rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm font-bold text-brand-navy"
                >
                  {courses.map((c) => (
                    <option key={c.id} value={c.id}>
                      {c.title} ({c.duration_label})
                    </option>
                  ))}
                </select>
              </div>

              <div className="flex gap-4 text-xs">
                <div className="rounded-xl bg-brand-surface px-4 py-2.5">
                  <span className="block text-brand-muted">Enrolled Learners</span>
                  <strong className="text-base font-extrabold text-brand-primary">
                    {enrollments.length}
                  </strong>
                </div>
                <div className="rounded-xl bg-brand-surface px-4 py-2.5">
                  <span className="block text-brand-muted">Assignments</span>
                  <strong className="text-base font-extrabold text-brand-navy">
                    {assignments.length}
                  </strong>
                </div>
                <div className="rounded-xl bg-brand-surface px-4 py-2.5">
                  <span className="block text-brand-muted">Quizzes</span>
                  <strong className="text-base font-extrabold text-brand-navy">
                    {quizzes.length}
                  </strong>
                </div>
              </div>
            </div>
          </div>

          {/* Navigation Tabs */}
          <div className="mt-8 flex flex-wrap gap-2 border-b border-slate-200 pb-4">
            {TRAINER_TABS.map((tab) => {
              const Icon = tab.icon;
              const isSelected = activeTab === tab.key;
              return (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => setActiveTab(tab.key)}
                  className={`inline-flex items-center gap-2 rounded-xl px-4 py-2.5 text-xs font-semibold sm:text-sm ${
                    isSelected
                      ? 'bg-brand-primary text-white shadow-xs'
                      : 'bg-white text-brand-navy hover:bg-brand-light'
                  }`}
                >
                  <Icon className="h-4 w-4" />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>

          {/* TAB 1: ROSTER & STUDY PDFS */}
          {activeTab === 'roster' && (
            <div className="mt-8 grid gap-8 lg:grid-cols-12">
              <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card lg:col-span-6">
                <h2 className="text-lg font-bold text-brand-navy">
                  Enrolled Student Roster ({enrollments.length})
                </h2>
                {enrollments.length === 0 ? (
                  <p className="mt-3 text-xs text-brand-muted">
                    No active students enrolled in this course yet.
                  </p>
                ) : (
                  <div className="mt-4 divide-y divide-slate-100">
                    {enrollments.map((enr) => (
                      <div key={enr.id} className="flex items-center justify-between py-3 text-xs">
                        <div>
                          <strong className="text-brand-navy">{enr.student?.full_name}</strong>
                          <span className="block text-brand-muted">{enr.student?.email}</span>
                        </div>
                        <div className="text-right">
                          <Badge variant="blue">
                            {TRAINING_MODE_SHORT_LABELS[enr.training_mode] || enr.training_mode}
                          </Badge>
                          <span className="mt-1 block font-bold text-brand-primary">
                            Progress: {enr.progress_percent}%
                          </span>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>

              <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card lg:col-span-6">
                <h2 className="text-lg font-bold text-brand-navy">
                  Study Materials &amp; Syllabus PDFs ({documents.length})
                </h2>
                <form onSubmit={handleAddDocument} className="mt-4 space-y-3">
                  <input
                    type="text"
                    required
                    value={docForm.title}
                    onChange={(e) => setDocForm({ ...docForm, title: e.target.value })}
                    placeholder="Document Title (e.g., Module 1 Slide Deck & Notes)"
                    className="block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
                  />
                  <input
                    type="url"
                    required
                    value={docForm.file_url}
                    onChange={(e) => setDocForm({ ...docForm, file_url: e.target.value })}
                    placeholder="PDF Link (Google Drive / Supabase Storage / Direct PDF URL)"
                    className="block w-full rounded-lg border border-slate-300 px-3 py-2 text-xs"
                  />
                  <div className="flex flex-wrap items-center gap-3">
                    <select
                      value={docForm.visibility}
                      onChange={(e) => setDocForm({ ...docForm, visibility: e.target.value })}
                      className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs"
                    >
                      <option value="enrolled_students">Enrolled Students Only</option>
                      <option value="public">Public (Shown on Course Details)</option>
                    </select>
                    <Button type="submit" variant="primary" size="sm">
                      <Plus className="h-4 w-4" />
                      Attach Study PDF
                    </Button>
                  </div>
                </form>

                {documents.length > 0 && (
                  <ul className="mt-5 divide-y divide-slate-100 text-xs">
                    {documents.map((d) => (
                      <li key={d.id} className="flex items-center justify-between py-2.5">
                        <div className="flex items-center gap-2">
                          <FileText className="h-4 w-4 text-brand-primary" />
                          <div>
                            <strong className="text-brand-navy">{d.title}</strong>
                            <span className="block text-[11px] text-brand-muted">{d.visibility}</span>
                          </div>
                        </div>
                        <button
                          type="button"
                          onClick={() => handleDeleteDocument(d.id)}
                          className="text-red-600 hover:underline"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </li>
                    ))}
                  </ul>
                )}
              </div>
            </div>
          )}

          {/* TAB 2: ASSIGNMENTS & GRADING */}
          {activeTab === 'assignments' && (
            <div className="mt-8 space-y-8">
              <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                <h2 className="text-lg font-bold text-brand-navy">Create New Course Assignment</h2>
                <form onSubmit={handleCreateAssignment} className="mt-4 grid gap-3 sm:grid-cols-12">
                  <input
                    type="text"
                    required
                    value={asgForm.title}
                    onChange={(e) => setAsgForm({ ...asgForm, title: e.target.value })}
                    placeholder="Assignment Title"
                    className="rounded-lg border border-slate-300 px-3 py-2 text-xs sm:col-span-4"
                  />
                  <input
                    type="text"
                    value={asgForm.description}
                    onChange={(e) => setAsgForm({ ...asgForm, description: e.target.value })}
                    placeholder="Instructions / Deliverable details"
                    className="rounded-lg border border-slate-300 px-3 py-2 text-xs sm:col-span-4"
                  />
                  <input
                    type="date"
                    value={asgForm.due_date}
                    onChange={(e) => setAsgForm({ ...asgForm, due_date: e.target.value })}
                    className="rounded-lg border border-slate-300 px-3 py-2 text-xs sm:col-span-2"
                  />
                  <Button type="submit" variant="primary" size="sm" className="sm:col-span-2">
                    <Plus className="h-4 w-4" />
                    Post Task
                  </Button>
                </form>
              </div>

              <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                <h2 className="text-lg font-bold text-brand-navy">
                  Student Submissions ({submissions.length})
                </h2>
                {submissions.length === 0 ? (
                  <p className="mt-3 text-xs text-brand-muted">
                    No student submissions received for this course yet.
                  </p>
                ) : (
                  <div className="mt-4 space-y-4">
                    {submissions.map((sub) => {
                      const draft = gradeDrafts[sub.id] || {
                        marks: sub.marks_obtained ?? '',
                        feedback: sub.trainer_feedback ?? '',
                      };
                      return (
                        <div
                          key={sub.id}
                          className="rounded-xl border border-slate-200 bg-brand-surface/50 p-4 text-xs"
                        >
                          <div className="flex flex-wrap items-center justify-between gap-2">
                            <div>
                              <strong className="text-sm text-brand-navy">
                                {sub.assignment?.title}
                              </strong>
                              <span className="block text-brand-muted">
                                Submitted by {sub.student?.full_name} ({sub.student?.email})
                              </span>
                            </div>
                            <Badge variant={sub.status === 'graded' ? 'green' : 'blue'}>
                              {sub.status.toUpperCase()}
                            </Badge>
                          </div>

                          {sub.submission_url && (
                            <a
                              href={sub.submission_url}
                              target="_blank"
                              rel="noopener noreferrer"
                              className="mt-2 inline-flex items-center gap-1 font-semibold text-brand-primary hover:underline"
                            >
                              <ExternalLink className="h-3.5 w-3.5" />
                              Open Student Deliverable
                            </a>
                          )}
                          {sub.submission_notes && (
                            <p className="mt-1 text-brand-navy">Notes: {sub.submission_notes}</p>
                          )}

                          <div className="mt-3 flex flex-wrap items-center gap-2">
                            <input
                              type="number"
                              min="0"
                              max={sub.assignment?.max_marks || 100}
                              value={draft.marks}
                              onChange={(e) =>
                                setGradeDrafts((prev) => ({
                                  ...prev,
                                  [sub.id]: { ...draft, marks: e.target.value },
                                }))
                              }
                              placeholder={`Marks / ${sub.assignment?.max_marks || 100}`}
                              className="w-28 rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs"
                            />
                            <input
                              type="text"
                              value={draft.feedback}
                              onChange={(e) =>
                                setGradeDrafts((prev) => ({
                                  ...prev,
                                  [sub.id]: { ...draft, feedback: e.target.value },
                                }))
                              }
                              placeholder="Trainer evaluation feedback..."
                              className="min-w-[220px] flex-1 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs"
                            />
                            <Button
                              variant="primary"
                              size="sm"
                              onClick={() => handleGradeSubmission(sub, 'graded')}
                            >
                              Save Grade
                            </Button>
                            <Button
                              variant="outline"
                              size="sm"
                              onClick={() => handleGradeSubmission(sub, 'resubmit_requested')}
                            >
                              Request Resubmit
                            </Button>
                          </div>
                        </div>
                      );
                    })}
                  </div>
                )}
              </div>
            </div>
          )}

          {/* TAB 3: QUIZ BUILDER & SCORES */}
          {activeTab === 'quizzes' && (
            <div className="mt-8 space-y-8">
              <form
                onSubmit={handleCreateQuiz}
                className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card"
              >
                <h2 className="text-lg font-bold text-brand-navy">Create Multiple-Choice Quiz</h2>
                <div className="mt-4 grid gap-3 sm:grid-cols-4">
                  <input
                    type="text"
                    required
                    value={quizForm.title}
                    onChange={(e) => setQuizForm({ ...quizForm, title: e.target.value })}
                    placeholder="Quiz Title (e.g., Module 1 Assessment)"
                    className="rounded-lg border border-slate-300 px-3 py-2 text-xs sm:col-span-2"
                  />
                  <input
                    type="number"
                    min="5"
                    value={quizForm.duration_minutes}
                    onChange={(e) => setQuizForm({ ...quizForm, duration_minutes: e.target.value })}
                    placeholder="Minutes"
                    className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
                  />
                  <input
                    type="number"
                    min="1"
                    max="100"
                    value={quizForm.passing_score_percent}
                    onChange={(e) =>
                      setQuizForm({ ...quizForm, passing_score_percent: e.target.value })
                    }
                    placeholder="Passing %"
                    className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
                  />
                </div>

                <div className="mt-5 space-y-4">
                  {quizQuestions.map((q, qIdx) => (
                    <div key={qIdx} className="rounded-xl border border-slate-200 bg-brand-surface/60 p-4">
                      <input
                        type="text"
                        value={q.question}
                        onChange={(e) => {
                          const next = [...quizQuestions];
                          next[qIdx].question = e.target.value;
                          setQuizQuestions(next);
                        }}
                        placeholder={`Question ${qIdx + 1}`}
                        className="block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-semibold"
                      />
                      <div className="mt-3 grid gap-2 sm:grid-cols-2">
                        {q.options.map((opt, oIdx) => (
                          <div key={oIdx} className="flex items-center gap-2">
                            <input
                              type="radio"
                              name={`correct-${qIdx}`}
                              checked={Number(q.correct_index) === oIdx}
                              onChange={() => {
                                const next = [...quizQuestions];
                                next[qIdx].correct_index = oIdx;
                                setQuizQuestions(next);
                              }}
                              title="Mark as correct answer"
                            />
                            <input
                              type="text"
                              value={opt}
                              onChange={(e) => {
                                const next = [...quizQuestions];
                                next[qIdx].options[oIdx] = e.target.value;
                                setQuizQuestions(next);
                              }}
                              placeholder={`Option ${oIdx + 1}`}
                              className="flex-1 rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs"
                            />
                          </div>
                        ))}
                      </div>
                    </div>
                  ))}
                </div>

                <div className="mt-4 flex flex-wrap gap-3">
                  <Button type="button" variant="outline" size="sm" onClick={handleAddQuestionSlot}>
                    <Plus className="h-4 w-4" />
                    Add Another Question
                  </Button>
                  <Button type="submit" variant="primary" size="sm">
                    Publish Quiz
                  </Button>
                </div>
              </form>

              {quizAttempts.length > 0 && (
                <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <h3 className="text-base font-bold text-brand-navy">
                    Student Quiz Scores ({quizAttempts.length})
                  </h3>
                  <ul className="mt-3 divide-y divide-slate-100 text-xs">
                    {quizAttempts.map((att) => (
                      <li key={att.id} className="flex items-center justify-between py-2.5">
                        <div>
                          <strong className="text-brand-navy">{att.student?.full_name}</strong> -{' '}
                          <span>{att.quiz?.title}</span>
                        </div>
                        <Badge variant={att.passed ? 'green' : 'neutral'}>
                          {att.score_percent}% ({att.passed ? 'PASSED' : 'FAILED'})
                        </Badge>
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </div>
          )}

          {/* TAB 4: SESSION ATTENDANCE */}
          {activeTab === 'attendance' && (
            <div className="mt-8 space-y-8">
              <form
                onSubmit={handleSaveAttendance}
                className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card"
              >
                <h2 className="text-lg font-bold text-brand-navy">Mark Live Session Attendance</h2>
                <div className="mt-4 grid gap-3 sm:grid-cols-3">
                  <input
                    type="date"
                    required
                    value={sessionDate}
                    onChange={(e) => setSessionDate(e.target.value)}
                    className="rounded-lg border border-slate-300 px-3 py-2 text-xs"
                  />
                  <input
                    type="text"
                    value={sessionTopic}
                    onChange={(e) => setSessionTopic(e.target.value)}
                    placeholder="Session Topic (e.g., Sprint Planning & Backlog)"
                    className="rounded-lg border border-slate-300 px-3 py-2 text-xs sm:col-span-2"
                  />
                </div>

                {enrollments.length === 0 ? (
                  <p className="mt-4 text-xs text-brand-muted">
                    No enrolled students in this course to mark attendance for.
                  </p>
                ) : (
                  <>
                    <div className="mt-4 divide-y divide-slate-100 rounded-xl border border-slate-200">
                      {enrollments.map((enr) => (
                        <div
                          key={enr.id}
                          className="flex items-center justify-between px-4 py-3 text-xs"
                        >
                          <strong className="text-brand-navy">{enr.student?.full_name}</strong>
                          <select
                            value={attendanceMarks[enr.student_id] || 'present'}
                            onChange={(e) =>
                              setAttendanceMarks((prev) => ({
                                ...prev,
                                [enr.student_id]: e.target.value,
                              }))
                            }
                            className="rounded border border-slate-300 bg-white px-2.5 py-1 font-semibold"
                          >
                            <option value="present">Present</option>
                            <option value="absent">Absent</option>
                            <option value="excused">Excused</option>
                          </select>
                        </div>
                      ))}
                    </div>

                    <div className="mt-4">
                      <Button type="submit" variant="primary" size="sm">
                        Save Session Attendance
                      </Button>
                    </div>
                  </>
                )}
              </form>

              {attendance.length > 0 && (
                <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
                  <h3 className="text-base font-bold text-brand-navy">Recent Attendance Logs</h3>
                  <ul className="mt-3 divide-y divide-slate-100 text-xs">
                    {attendance.slice(0, 20).map((rec) => (
                      <li key={rec.id} className="flex items-center justify-between py-2.5">
                        <div>
                          <strong className="text-brand-navy">{rec.session_date}</strong> -{' '}
                          <span>{rec.student?.full_name}</span> ({rec.session_topic})
                        </div>
                        <Badge variant={rec.status === 'present' ? 'green' : 'neutral'}>
                          {rec.status.toUpperCase()}
                        </Badge>
                      </li>
                    ))}
                  </ul>
                </div>
              )}
            </div>
          )}
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/pages/admin/AdminCmsTab.jsx" @'
import { useEffect, useState } from 'react';
import { Briefcase, CheckCircle2, FileText, Loader2, Plus, Save, Trash2 } from 'lucide-react';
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
    loadLegalPage(selectedSlug);
  }, [selectedSlug]);

  useEffect(() => {
    loadCareers();
  }, []);

  const handleSavePolicy = async (e) => {
    e.preventDefault();
    if (!policyContent.trim()) {
      setFeedback('Enter policy text before saving (or leave blank to keep the built-in default template).');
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

      {/* Legal & Policy Editor */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <div className="flex items-center gap-2">
          <FileText className="h-5 w-5 text-brand-primary" />
          <h2 className="text-lg font-bold text-brand-navy">Legal &amp; Policy Pages Editor</h2>
        </div>
        <p className="mt-1 text-xs text-brand-muted">
          Customize any footer policy page. If left empty, HikeAxis displays the built-in structured draft template.
        </p>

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
              rows={8}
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
'@

Write-CodeFile "src/pages/admin/AdminDashboardPage.jsx" @'
import { useCallback, useEffect, useState } from 'react';
import {
  BookOpen,
  FileText,
  GraduationCap,
  Inbox,
  LogOut,
  RefreshCw,
  Tag,
  Users,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import { supabase } from '../../lib/supabase';
import PageHeader from '../../components/common/PageHeader';
import Button from '../../components/common/Button';
import AdminCoursesTab from './AdminCoursesTab';
import AdminSyllabusPricingTab from './AdminSyllabusPricingTab';
import AdminOperationsTab from './AdminOperationsTab';
import AdminEnrollmentsTab from './AdminEnrollmentsTab';
import AdminCmsTab from './AdminCmsTab';

const ADMIN_TABS = [
  { key: 'courses', label: 'Courses & Categories', icon: BookOpen },
  { key: 'pricing', label: '3-Tier Pricing & Syllabus', icon: Tag },
  { key: 'enrollments', label: 'Enrollments & Certificates', icon: GraduationCap },
  { key: 'operations', label: 'Batches, Enquiries & Users', icon: Inbox },
  { key: 'cms', label: 'Website Policies & Careers', icon: FileText },
];

export default function AdminDashboardPage() {
  const { profile, signOut } = useAuth();
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState('courses');
  const [loading, setLoading] = useState(true);

  const [categories, setCategories] = useState([]);
  const [courses, setCourses] = useState([]);
  const [batches, setBatches] = useState([]);
  const [enquiries, setEnquiries] = useState([]);
  const [faqs, setFaqs] = useState([]);
  const [users, setUsers] = useState([]);
  const [enrollments, setEnrollments] = useState([]);
  const [payments, setPayments] = useState([]);

  const loadAdminData = useCallback(async () => {
    if (!supabase) return;
    setLoading(true);

    const [catRes, courseRes, batchRes, enqRes, faqRes, userRes, enrRes, payRes] = await Promise.all([
      supabase.from('course_categories').select('*').order('display_order', { ascending: true }),
      supabase
        .from('courses')
        .select('*, category:course_categories(id, name), pricing:course_pricing(*)')
        .order('display_order', { ascending: true }),
      supabase
        .from('batches')
        .select('*, course:courses(id, title)')
        .order('start_date', { ascending: true }),
      supabase.from('enquiries').select('*').order('created_at', { ascending: false }),
      supabase.from('faqs').select('*').order('display_order', { ascending: true }),
      supabase.from('profiles').select('*, roles:user_roles(role)').order('created_at', { ascending: false }),
      supabase
        .from('enrollments')
        .select('*, student:profiles(full_name, email), course:courses(title)')
        .order('enrolled_at', { ascending: false }),
      supabase
        .from('payments')
        .select('*, student:profiles(full_name), course:courses(title)')
        .order('paid_at', { ascending: false }),
    ]);

    setCategories(catRes.data || []);
    setCourses(courseRes.data || []);
    setBatches(batchRes.data || []);
    setEnquiries(enqRes.data || []);
    setFaqs(faqRes.data || []);
    setUsers(userRes.data || []);
    setEnrollments(enrRes.data || []);
    setPayments(payRes.data || []);
    setLoading(false);
  }, []);

  useEffect(() => {
    loadAdminData();
  }, [loadAdminData]);

  const handleLogout = async () => {
    await signOut();
    navigate('/');
  };

  const publishedCoursesCount = courses.filter((c) => c.is_published).length;
  const newEnquiriesCount = enquiries.filter((e) => e.status === 'new').length;

  return (
    <>
      <PageHeader
        eyebrow="Administrator Portal"
        title="HikeAxis Admin Control Panel"
        description={`Signed in as ${profile?.full_name || 'Administrator'}. Manage courses, 3-tier pricing, enrollments, batches, demo leads, and user roles.`}
        breadcrumbs={[{ label: 'Admin Control Panel' }]}
        actions={
          <>
            <Button variant="outline" size="sm" to="/trainer">
              Trainer Portal
            </Button>
            <Button variant="outline" size="sm" to="/student">
              Student Portal
            </Button>
            <Button variant="outline" size="sm" onClick={loadAdminData}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              Refresh
            </Button>
            <Button variant="ghost" size="sm" onClick={handleLogout}>
              <LogOut className="h-4 w-4" />
              Logout
            </Button>
          </>
        }
      />

      <section className="bg-brand-surface/50 py-10">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>Published Courses</span>
                <BookOpen className="h-4 w-4 text-brand-primary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-navy">
                {publishedCoursesCount}{' '}
                <span className="text-xs font-normal text-brand-muted">/ {courses.length} total</span>
              </p>
            </div>

            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>Active Enrollments</span>
                <GraduationCap className="h-4 w-4 text-brand-primary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-navy">{enrollments.length}</p>
            </div>

            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>New Demo / Enquiries</span>
                <Inbox className="h-4 w-4 text-brand-secondary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-primary">
                {newEnquiriesCount}{' '}
                <span className="text-xs font-normal text-brand-muted">/ {enquiries.length} total</span>
              </p>
            </div>

            <div className="rounded-xl border border-slate-200 bg-white p-4 shadow-card">
              <div className="flex items-center justify-between text-xs font-medium text-brand-muted">
                <span>Registered Users</span>
                <Users className="h-4 w-4 text-brand-primary" />
              </div>
              <p className="mt-2 text-2xl font-extrabold text-brand-navy">{users.length}</p>
            </div>
          </div>

          <div className="mt-8 flex flex-wrap gap-2 border-b border-slate-200 pb-4">
            {ADMIN_TABS.map((tab) => {
              const Icon = tab.icon;
              const isSelected = activeTab === tab.key;
              return (
                <button
                  key={tab.key}
                  type="button"
                  onClick={() => setActiveTab(tab.key)}
                  className={`inline-flex items-center gap-2 rounded-xl px-4 py-2.5 text-sm font-semibold transition-colors ${
                    isSelected
                      ? 'bg-brand-primary text-white shadow-xs'
                      : 'bg-white text-brand-navy hover:bg-brand-light'
                  }`}
                >
                  <Icon className="h-4 w-4" />
                  <span>{tab.label}</span>
                </button>
              );
            })}
          </div>

          <div className="mt-8">
            {activeTab === 'courses' && (
              <AdminCoursesTab
                categories={categories}
                courses={courses}
                onRefresh={loadAdminData}
              />
            )}

            {activeTab === 'pricing' && (
              <AdminSyllabusPricingTab courses={courses} onRefresh={loadAdminData} />
            )}

            {activeTab === 'enrollments' && (
              <AdminEnrollmentsTab
                courses={courses}
                users={users}
                enrollments={enrollments}
                payments={payments}
                onRefresh={loadAdminData}
              />
            )}

            {activeTab === 'operations' && (
              <AdminOperationsTab
                courses={courses}
                batches={batches}
                enquiries={enquiries}
                faqs={faqs}
                users={users}
                onRefresh={loadAdminData}
              />
            )}

            {activeTab === 'cms' && <AdminCmsTab />}
          </div>
        </div>
      </section>
    </>
  );
}
'@

Write-CodeFile "src/App.jsx" @'
import { useEffect, useState } from 'react';
import { BrowserRouter, Route, Routes, useLocation } from 'react-router-dom';
import { AuthProvider } from './context/AuthContext';
import ProtectedRoute from './components/auth/ProtectedRoute';
import MainLayout from './components/layout/MainLayout';
import DemoBookingModal from './components/common/DemoBookingModal';
import { useHomepageData } from './hooks/useHomepageData';
import HomePage from './pages/HomePage';
import AboutPage from './pages/AboutPage';
import CoursesPage from './pages/CoursesPage';
import CourseDetailsPage from './pages/CourseDetailsPage';
import EnrollPage from './pages/EnrollPage';
import BatchesPage from './pages/BatchesPage';
import PricingPage from './pages/PricingPage';
import ContactPage from './pages/ContactPage';
import FaqPage from './pages/FaqPage';
import CorporateTrainingPage from './pages/CorporateTrainingPage';
import CareersPage from './pages/CareersPage';
import LegalPage from './pages/LegalPage';
import RegisterPage from './pages/auth/RegisterPage';
import LoginPage from './pages/auth/LoginPage';
import ForgotPasswordPage from './pages/auth/ForgotPasswordPage';
import ResetPasswordPage from './pages/auth/ResetPasswordPage';
import StudentDashboardPage from './pages/student/StudentDashboardPage';
import TrainerDashboardPage from './pages/trainer/TrainerDashboardPage';
import AdminDashboardPage from './pages/admin/AdminDashboardPage';
import NotFoundPage from './pages/NotFoundPage';

function ScrollToTop() {
  const { pathname } = useLocation();
  useEffect(() => {
    window.scrollTo(0, 0);
  }, [pathname]);
  return null;
}

function AppRoutes() {
  const homepageState = useHomepageData();
  const [demoModalOpen, setDemoModalOpen] = useState(false);

  const openDemoModal = () => setDemoModalOpen(true);
  const closeDemoModal = () => setDemoModalOpen(false);

  return (
    <>
      <ScrollToTop />
      <MainLayout
        settings={homepageState.data.settings}
        announcements={homepageState.data.announcements}
        onOpenDemoModal={openDemoModal}
      >
        <Routes>
          <Route
            path="/"
            element={
              <HomePage homepageState={homepageState} onOpenDemoModal={openDemoModal} />
            }
          />
          <Route path="/about" element={<AboutPage onOpenDemoModal={openDemoModal} />} />
          <Route path="/courses" element={<CoursesPage onOpenDemoModal={openDemoModal} />} />
          <Route
            path="/courses/:slug"
            element={<CourseDetailsPage onOpenDemoModal={openDemoModal} />}
          />
          <Route path="/enroll" element={<EnrollPage />} />
          <Route path="/batches" element={<BatchesPage onOpenDemoModal={openDemoModal} />} />
          <Route path="/pricing" element={<PricingPage onOpenDemoModal={openDemoModal} />} />
          <Route
            path="/contact"
            element={
              <ContactPage
                courses={homepageState.data.allPublishedCourses}
                settings={homepageState.data.settings}
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/faq"
            element={
              <FaqPage
                faqs={homepageState.data.faqs}
                loading={homepageState.loading}
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route path="/corporate-training" element={<CorporateTrainingPage />} />
          <Route path="/careers" element={<CareersPage />} />

          {/* Legal & Policy Pages */}
          <Route path="/privacy-policy" element={<LegalPage slug="privacy-policy" />} />
          <Route path="/terms-and-conditions" element={<LegalPage slug="terms-and-conditions" />} />
          <Route path="/refund-policy" element={<LegalPage slug="refund-policy" />} />
          <Route path="/payment-policy" element={<LegalPage slug="payment-policy" />} />
          <Route path="/enrollment-policy" element={<LegalPage slug="enrollment-policy" />} />
          <Route path="/code-of-conduct" element={<LegalPage slug="code-of-conduct" />} />

          {/* Authentication Routes */}
          <Route path="/register" element={<RegisterPage />} />
          <Route path="/login" element={<LoginPage />} />
          <Route path="/forgot-password" element={<ForgotPasswordPage />} />
          <Route path="/reset-password" element={<ResetPasswordPage />} />

          {/* Protected Role-Based Portals */}
          <Route
            path="/student/*"
            element={
              <ProtectedRoute allowedRoles={['student', 'admin']}>
                <StudentDashboardPage />
              </ProtectedRoute>
            }
          />

          <Route
            path="/trainer/*"
            element={
              <ProtectedRoute allowedRoles={['trainer', 'admin']}>
                <TrainerDashboardPage />
              </ProtectedRoute>
            }
          />

          <Route
            path="/admin/*"
            element={
              <ProtectedRoute allowedRoles={['admin']}>
                <AdminDashboardPage />
              </ProtectedRoute>
            }
          />

          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </MainLayout>

      <DemoBookingModal
        isOpen={demoModalOpen}
        onClose={closeDemoModal}
        courses={homepageState.data.allPublishedCourses}
      />
    </>
  );
}

export default function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <AppRoutes />
      </AuthProvider>
    </BrowserRouter>
  );
}
'@

Write-Host ""
Write-Host "Phase 5 Trainer Portal & Admin CMS created successfully!" -ForegroundColor Cyan
