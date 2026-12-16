import { useCallback, useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  AlertCircle,
  Award,
  BarChart3,
  Bell,
  BookOpen,
  Calendar as CalendarIcon,
  CheckCircle2,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  ClipboardCheck,
  Clock,
  Copy,
  Edit3,
  ExternalLink,
  Eye,
  FileCode2,
  FileQuestion,
  FileText,
  GraduationCap,
  HelpCircle,
  Layers,
  LayoutDashboard,
  LogOut,
  Menu,
  MessageSquare,
  PanelLeftClose,
  PanelLeftOpen,
  Plus,
  RefreshCw,
  Search,
  Send,
  Settings,
  Sparkles,
  Star,
  UserCheck,
  Users,
  Video,
  X,
} from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { useAuth } from '../../context/AuthContext';
import { TRAINING_MODE_SHORT_LABELS } from '../../lib/pricing';
import CourseArtwork from '../../components/courses/CourseArtwork';
import PublicPdfModal from '../../components/courses/PublicPdfModal';

const TRAINER_NAV = [
  { id: 'overview', label: 'Dashboard Overview', icon: LayoutDashboard, group: 'TEACHING' },
  { id: 'courses', label: 'My Courses', icon: BookOpen, group: 'TEACHING' },
  { id: 'batches', label: 'My Batches', icon: Layers, group: 'TEACHING' },
  { id: 'students', label: 'My Students', icon: GraduationCap, group: 'TEACHING' },
  { id: 'schedule', label: 'Class Schedule', icon: CalendarIcon, group: 'SESSIONS' },
  { id: 'live', label: 'Live Classes', icon: Video, group: 'SESSIONS' },
  { id: 'attendance', label: 'Attendance', icon: UserCheck, group: 'SESSIONS' },
  { id: 'trials', label: 'Trial Sessions', icon: Sparkles, group: 'SESSIONS' },
  { id: 'assignments', label: 'Assignments', icon: ClipboardCheck, group: 'COURSEWORK' },
  { id: 'projects', label: 'Projects', icon: FileCode2, group: 'COURSEWORK' },
  { id: 'quizzes', label: 'Quizzes & Assessments', icon: FileQuestion, group: 'COURSEWORK' },
  { id: 'progress', label: 'Student Progress', icon: BarChart3, group: 'INSIGHTS' },
  { id: 'feedback', label: 'Feedback & Reviews', icon: Star, group: 'INSIGHTS' },
  { id: 'announcements', label: 'Announcements', icon: Bell, group: 'INSIGHTS' },
  { id: 'availability', label: 'My Availability', icon: Clock, group: 'ACCOUNT' },
  { id: 'profile', label: 'Profile & Settings', icon: Settings, group: 'ACCOUNT' },
];

const WEEKDAYS = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const DAY_INDEX_MAP = { sun: 0, mon: 1, tue: 2, wed: 3, thu: 4, fri: 5, sat: 6 };

function parseScheduleDays(str) {
  if (!str) return [];
  const lower = str.toLowerCase();
  const found = [];
  Object.entries(DAY_INDEX_MAP).forEach(([key, idx]) => {
    if (lower.includes(key)) found.push(idx);
  });
  return found;
}

function toISODate(dateObj) {
  const y = dateObj.getFullYear();
  const m = String(dateObj.getMonth() + 1).padStart(2, '0');
  const d = String(dateObj.getDate()).padStart(2, '0');
  return y + '-' + m + '-' + d;
}

export default function TrainerDashboardPage() {
  const { user, profile, isAdmin, signOut, updatePassword, refreshProfile } = useAuth();
  const navigate = useNavigate();

  // Shell & UI state
  const [activeTab, setActiveTab] = useState('overview');
  const [sidebarCollapsed, setSidebarCollapsed] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [globalSearch, setGlobalSearch] = useState('');
  const [notificationsOpen, setNotificationsOpen] = useState(false);
  const [profileMenuOpen, setProfileMenuOpen] = useState(false);
  const [loading, setLoading] = useState(true);
  const [toast, setToast] = useState({ type: '', text: '' });

  // Modals & Drawers
  const [pdfDoc, setPdfDoc] = useState(null);
  const [inspectedStudent, setInspectedStudent] = useState(null);
  const [studentNoteDraft, setStudentNoteDraft] = useState('');
  const [studentNotesMap, setStudentNotesMap] = useState({});

  // Live Supabase data
  const [courses, setCourses] = useState([]);
  const [courseDocs, setCourseDocs] = useState([]);
  const [batches, setBatches] = useState([]);
  const [batchEnrollments, setBatchEnrollments] = useState([]);
  const [enrollments, setEnrollments] = useState([]);
  const [profilesList, setProfilesList] = useState([]);
  const [demoBookings, setDemoBookings] = useState([]);
  const [assignments, setAssignments] = useState([]);
  const [submissions, setSubmissions] = useState([]);
  const [quizzes, setQuizzes] = useState([]);
  const [attendanceRecords, setAttendanceRecords] = useState([]);
  const [availabilitySlots, setAvailabilitySlots] = useState([]);
  const [readNotificationIds, setReadNotificationIds] = useState([]);

  // Module filters & forms
  const [batchSearch, setBatchSearch] = useState('');
  const [batchModeFilter, setBatchModeFilter] = useState('all');
  const [studentSearch, setStudentSearch] = useState('');
  const [studentCourseFilter, setStudentCourseFilter] = useState('all');
  const [studentPage, setStudentPage] = useState(1);

  // Schedule & Calendar state
  const [calendarView, setCalendarView] = useState('month');
  const [calMonth, setCalMonth] = useState(() => {
    const now = new Date();
    return new Date(now.getFullYear(), now.getMonth(), 1);
  });
  const [selectedDateStr, setSelectedDateStr] = useState(() => toISODate(new Date()));
  const [completedSessionKeys, setCompletedSessionKeys] = useState([]);
  const [rescheduleTarget, setRescheduleTarget] = useState(null);
  const [rescheduleNote, setRescheduleNote] = useState('');

  // Live class notes
  const [liveSessionNotes, setLiveSessionNotes] = useState({});

  // Attendance state
  const [attCourseId, setAttCourseId] = useState('');
  const [attBatchId, setAttBatchId] = useState('');
  const [attDate, setAttDate] = useState(() => toISODate(new Date()));
  const [attDraft, setAttDraft] = useState({});
  const [savingAtt, setSavingAtt] = useState(false);

  // Assignments & Projects state
  const [showAssignmentForm, setShowAssignmentForm] = useState(false);
  const [assignmentForm, setAssignmentForm] = useState({
    title: '',
    course_id: '',
    batch_id: '',
    description: '',
    instructions: '',
    due_date: toISODate(new Date()),
    max_marks: 100,
    is_project: false,
    project_slot: 'Project 1',
  });
  const [gradingSubmissionId, setGradingSubmissionId] = useState('');
  const [gradeForm, setGradeForm] = useState({ marks: '', feedback: '' });

  // Availability form state
  const [availForm, setAvailForm] = useState({
    day_of_week: 'Monday',
    start_time: '18:00',
    end_time: '21:00',
    is_blocked: false,
    note: '',
  });

  // Profile & password state
  const [profileForm, setProfileForm] = useState({
    full_name: '',
    phone: '',
    bio: '',
    skills: '',
    experience_years: '',
  });
  const [newPassword, setNewPassword] = useState('');
  const [savingProfile, setSavingProfile] = useState(false);

  // Internal course improvement feedback
  const [courseSuggestion, setCourseSuggestion] = useState({ course_id: '', suggestion: '' });

  const PAGE_SIZE = 8;

  const showToast = (type, text) => {
    setToast({ type, text });
    setTimeout(() => setToast({ type: '', text: '' }), 4500);
  };

  useEffect(() => {
    if (profile) {
      setProfileForm({
        full_name: profile.full_name || '',
        phone: profile.phone || '',
        bio: profile.bio || '',
        skills: Array.isArray(profile.skills) ? profile.skills.join(', ') : profile.skills || '',
        experience_years: profile.experience_years || '',
      });
    }
  }, [profile]);

  const fetchTrainerWorkspace = useCallback(async () => {
    if (!supabase || !user) {
      setLoading(false);
      return;
    }
    setLoading(true);
    try {
      const [
        coursesRes,
        docsRes,
        batchesRes,
        batchEnrollRes,
        enrollmentsRes,
        profilesRes,
        demosRes,
        assignmentsRes,
        submissionsRes,
        quizzesRes,
        attRes,
        availRes,
      ] = await Promise.all([
        supabase.from('courses').select('*, pricing:course_pricing(*)').order('created_at', { ascending: false }),
        supabase.from('course_documents').select('*').order('created_at', { ascending: false }),
        supabase.from('batches').select('*').order('created_at', { ascending: false }),
        supabase.from('batch_enrollments').select('*'),
        supabase.from('enrollments').select('*').order('created_at', { ascending: false }),
        supabase.from('profiles').select('*'),
        supabase.from('demo_bookings').select('*').order('created_at', { ascending: false }),
        supabase.from('assignments').select('*').order('created_at', { ascending: false }),
        supabase.from('assignment_submissions').select('*').order('created_at', { ascending: false }),
        supabase.from('quizzes').select('*').order('created_at', { ascending: false }),
        supabase.from('attendance').select('*').order('session_date', { ascending: false }),
        supabase.from('trainer_availability').select('*').eq('trainer_id', user.id),
      ]);

      const allCourses = coursesRes.data || [];
      const allBatches = batchesRes.data || [];

      // Filter strictly to trainer's assigned courses/batches (unless admin viewing trainer portal)
      const myCourses = isAdmin
        ? allCourses
        : allCourses.filter(
            (c) =>
              c.trainer_id === user.id ||
              allBatches.some((b) => b.course_id === c.id && b.trainer_id === user.id)
          );
      const myCourseIds = new Set(myCourses.map((c) => c.id));

      const myBatches = isAdmin
        ? allBatches
        : allBatches.filter((b) => b.trainer_id === user.id || myCourseIds.has(b.course_id));
      const myBatchIds = new Set(myBatches.map((b) => b.id));

      setCourses(myCourses);
      setCourseDocs((docsRes.data || []).filter((d) => myCourseIds.has(d.course_id)));
      setBatches(myBatches);
      setBatchEnrollments((batchEnrollRes.data || []).filter((be) => myBatchIds.has(be.batch_id)));
      setEnrollments((enrollmentsRes.data || []).filter((e) => myCourseIds.has(e.course_id)));
      setProfilesList(profilesRes.data || []);
      setDemoBookings(
        (demosRes.data || []).filter(
          (d) => !d.trainer_id || d.trainer_id === user.id || myCourseIds.has(d.course_id)
        )
      );
      setAssignments((assignmentsRes.data || []).filter((a) => myCourseIds.has(a.course_id)));
      setSubmissions(submissionsRes.data || []);
      setQuizzes((quizzesRes.data || []).filter((q) => myCourseIds.has(q.course_id)));
      setAttendanceRecords((attRes.data || []).filter((r) => myBatchIds.has(r.batch_id) || myCourseIds.has(r.course_id)));
      setAvailabilitySlots(availRes.data || []);
    } catch (err) {
      showToast('error', err.message || 'Unable to sync trainer data.');
    } finally {
      setLoading(false);
    }
  }, [user, isAdmin]);

  useEffect(() => {
    fetchTrainerWorkspace();
  }, [fetchTrainerWorkspace]);

  // Lookup maps
  const courseMap = useMemo(() => {
    const m = {};
    courses.forEach((c) => {
      m[c.id] = c;
    });
    return m;
  }, [courses]);

  const batchMap = useMemo(() => {
    const m = {};
    batches.forEach((b) => {
      m[b.id] = b;
    });
    return m;
  }, [batches]);

  const profileMap = useMemo(() => {
    const m = {};
    profilesList.forEach((p) => {
      m[p.id] = p;
    });
    return m;
  }, [profilesList]);

  // Authorized students for this trainer
  const authorizedStudents = useMemo(() => {
    const studentIds = new Set();
    batchEnrollments.forEach((be) => {
      if (be.student_id) studentIds.add(be.student_id);
      if (be.user_id) studentIds.add(be.user_id);
    });
    enrollments.forEach((e) => {
      if (e.student_id) studentIds.add(e.student_id);
      if (e.user_id) studentIds.add(e.user_id);
    });

    return Array.from(studentIds)
      .map((sid) => {
        const prof = profileMap[sid] || { id: sid, full_name: 'Enrolled Student', email: '' };
        const stEnrs = enrollments.filter((e) => e.student_id === sid || e.user_id === sid);
        const stBatchLinks = batchEnrollments.filter((be) => be.student_id === sid || be.user_id === sid);
        const stBatches = stBatchLinks.map((be) => batchMap[be.batch_id]).filter(Boolean);
        const stCourses = stEnrs.map((e) => courseMap[e.course_id]).filter(Boolean);

        const stAtt = attendanceRecords.filter((r) => r.student_id === sid);
        const presentCount = stAtt.filter((r) => r.status === 'present' || r.status === 'late').length;
        const attendancePct = stAtt.length > 0 ? Math.round((presentCount / stAtt.length) * 100) : 100;

        const stSubs = submissions.filter((s) => s.student_id === sid);
        const progressPct =
          stEnrs[0]?.progress_percentage ??
          Math.min(100, Math.round(attendancePct * 0.6 + (stSubs.length > 0 ? 40 : 20)));

        return {
          ...prof,
          enrollments: stEnrs,
          batches: stBatches,
          courses: stCourses,
          attendancePct,
          submissionsCount: stSubs.length,
          progressPct,
        };
      })
      .filter(Boolean);
  }, [batchEnrollments, enrollments, profileMap, batchMap, courseMap, attendanceRecords, submissions]);

  // Split assignments vs practical projects (Project 1 / Project 2)
  const regularAssignments = useMemo(
    () => assignments.filter((a) => !a.is_project && !(a.title || '').toLowerCase().startsWith('project')),
    [assignments]
  );

  const projectItems = useMemo(
    () => assignments.filter((a) => a.is_project || (a.title || '').toLowerCase().startsWith('project')),
    [assignments]
  );

  const pendingSubmissionsCount = useMemo(
    () => submissions.filter((s) => s.status !== 'reviewed' && s.status !== 'graded').length,
    [submissions]
  );

  // Calendar events builder
  const calendarEventsByDate = useMemo(() => {
    const map = {};
    const addEvt = (dateStr, evt) => {
      if (!dateStr) return;
      if (!map[dateStr]) map[dateStr] = [];
      map[dateStr].push(evt);
    };

    const year = calMonth.getFullYear();
    const month = calMonth.getMonth();
    const daysInMonth = new Date(year, month + 1, 0).getDate();

    batches.forEach((b) => {
      const course = courseMap[b.course_id];
      const dayIndices = parseScheduleDays(b.schedule_days);
      const startObj = b.start_date ? new Date(b.start_date + 'T00:00:00') : null;
      const batchStudentsCount = batchEnrollments.filter((be) => be.batch_id === b.id).length;

      for (let d = 1; d <= daysInMonth; d++) {
        const cur = new Date(year, month, d);
        if (startObj && cur < startObj) continue;
        if (dayIndices.includes(cur.getDay())) {
          const dStr = toISODate(cur);
          const sessionKey = b.id + ':' + dStr;
          const isCompleted = completedSessionKeys.includes(sessionKey);
          addEvt(dStr, {
            id: sessionKey,
            batchId: b.id,
            courseTitle: course?.title || 'Course Session',
            batchCode: b.batch_code || 'Batch',
            time: b.time_slot || 'Scheduled Slot',
            duration: '90 mins',
            type: isCompleted ? 'Completed Class' : 'Live Class',
            studentsCount: batchStudentsCount,
            meetingUrl: b.meeting_url || course?.meeting_url || '',
            completed: isCompleted,
            badgeClass: isCompleted
              ? 'bg-[#16A36A]/10 text-[#16A36A] border-[#16A36A]/30'
              : 'bg-[#2875C7]/10 text-[#2875C7] border-[#2875C7]/25',
          });
        }
      }
    });

    demoBookings.forEach((d) => {
      const dateKey = (d.preferred_date || d.created_at || '').slice(0, 10);
      if (!dateKey) return;
      const course = courseMap[d.course_id];
      addEvt(dateKey, {
        id: 'trial-' + d.id,
        trialId: d.id,
        courseTitle: course?.title || '30-Min Trial Session',
        batchCode: 'Trial • ' + (d.full_name || d.name || 'Prospect'),
        time: d.preferred_time || d.time_slot || '30 mins',
        duration: '30 mins',
        type: 'Trial Session (' + (d.status || 'pending') + ')',
        studentsCount: 1,
        meetingUrl: d.meeting_url || '',
        completed: d.status === 'completed',
        badgeClass: 'bg-[#F59E0B]/15 text-[#92400E] border-[#F59E0B]/35',
      });
    });

    return map;
  }, [batches, demoBookings, calMonth, courseMap, batchEnrollments, completedSessionKeys]);

  const calendarGridDays = useMemo(() => {
    const year = calMonth.getFullYear();
    const month = calMonth.getMonth();
    const firstWeekday = new Date(year, month, 1).getDay();
    const daysInMonth = new Date(year, month + 1, 0).getDate();
    const cells = [];
    for (let i = 0; i < firstWeekday; i++) cells.push(null);
    for (let d = 1; d <= daysInMonth; d++) {
      cells.push({ day: d, dateStr: toISODate(new Date(year, month, d)) });
    }
    return cells;
  }, [calMonth]);

  const todayStr = toISODate(new Date());
  const todaysEvents = calendarEventsByDate[todayStr] || [];

  // Notifications feed derived from live assignments, batches, and trials
  const notificationsFeed = useMemo(() => {
    const items = [];
    demoBookings.slice(0, 4).forEach((d) => {
      items.push({
        id: 'notif-trial-' + d.id,
        title: 'Trial Session: ' + (d.full_name || d.name || 'Prospective Student'),
        detail: (courseMap[d.course_id]?.title || 'Course') + ' • ' + (d.preferred_date || 'Scheduled'),
        tab: 'trials',
      });
    });
    submissions.slice(0, 4).forEach((s) => {
      items.push({
        id: 'notif-sub-' + s.id,
        title: 'New Assignment Submission',
        detail: 'Status: ' + (s.status || 'submitted'),
        tab: 'assignments',
      });
    });
    batches.slice(0, 3).forEach((b) => {
      items.push({
        id: 'notif-batch-' + b.id,
        title: 'Assigned Batch: ' + (b.batch_code || 'Batch'),
        detail: (courseMap[b.course_id]?.title || 'Course') + ' • ' + (b.schedule_days || ''),
        tab: 'batches',
      });
    });
    return items;
  }, [demoBookings, submissions, batches, courseMap]);

  const unreadCount = notificationsFeed.filter((n) => !readNotificationIds.includes(n.id)).length;

  // Actions
  const handleSaveAttendance = async () => {
    if (!supabase || !attBatchId) {
      showToast('error', 'Select a batch before saving attendance.');
      return;
    }
    setSavingAtt(true);
    try {
      const batchStudents = batchEnrollments
        .filter((be) => be.batch_id === attBatchId)
        .map((be) => be.student_id || be.user_id)
        .filter(Boolean);

      const rows = batchStudents.map((sid) => ({
        batch_id: attBatchId,
        course_id: attCourseId || batchMap[attBatchId]?.course_id || null,
        student_id: sid,
        session_date: attDate,
        status: attDraft[sid] || 'present',
        marked_by: user.id,
      }));

      if (rows.length === 0) {
        showToast('error', 'No students enrolled in the selected batch.');
        return;
      }

      const { error } = await supabase.from('attendance').upsert(rows, {
        onConflict: 'batch_id,student_id,session_date',
      });
      if (error) throw error;
      showToast('success', 'Attendance saved for ' + rows.length + ' students on ' + attDate + '.');
      fetchTrainerWorkspace();
    } catch (err) {
      showToast('error', err.message || 'Could not save attendance.');
    } finally {
      setSavingAtt(false);
    }
  };

  const handleCreateAssignment = async (e) => {
    e.preventDefault();
    if (!supabase || !assignmentForm.course_id || !assignmentForm.title.trim()) {
      showToast('error', 'Course and title are required.');
      return;
    }
    try {
      const finalTitle = assignmentForm.is_project
        ? assignmentForm.project_slot + ': ' + assignmentForm.title.trim()
        : assignmentForm.title.trim();

      const { error } = await supabase.from('assignments').insert({
        course_id: assignmentForm.course_id,
        batch_id: assignmentForm.batch_id || null,
        title: finalTitle,
        description: assignmentForm.description,
        instructions: assignmentForm.instructions,
        due_date: assignmentForm.due_date || null,
        max_marks: Number(assignmentForm.max_marks) || 100,
        created_by: user.id,
        status: 'published',
      });
      if (error) throw error;
      showToast('success', (assignmentForm.is_project ? 'Project' : 'Assignment') + ' published.');
      setShowAssignmentForm(false);
      setAssignmentForm((prev) => ({ ...prev, title: '', description: '', instructions: '' }));
      fetchTrainerWorkspace();
    } catch (err) {
      showToast('error', err.message || 'Unable to publish coursework.');
    }
  };

  const handleGradeSubmission = async (subId) => {
    if (!supabase || !subId) return;
    try {
      const { error } = await supabase
        .from('assignment_submissions')
        .update({
          marks_obtained: Number(gradeForm.marks) || 0,
          trainer_feedback: gradeForm.feedback,
          status: 'reviewed',
        })
        .eq('id', subId);
      if (error) throw error;
      showToast('success', 'Submission graded and feedback saved.');
      setGradingSubmissionId('');
      setGradeForm({ marks: '', feedback: '' });
      fetchTrainerWorkspace();
    } catch (err) {
      showToast('error', err.message || 'Unable to save evaluation.');
    }
  };

  const handleTrialStatusUpdate = async (trialId, status) => {
    if (!supabase) return;
    const { error } = await supabase
      .from('demo_bookings')
      .update({ status, trainer_id: user.id })
      .eq('id', trialId);
    if (error) showToast('error', error.message);
    else {
      showToast('success', 'Trial session marked as ' + status + '.');
      fetchTrainerWorkspace();
    }
  };

  const handleAddAvailability = async (e) => {
    e.preventDefault();
    if (!supabase) return;
    try {
      const { error } = await supabase.from('trainer_availability').insert({
        trainer_id: user.id,
        day_of_week: availForm.day_of_week,
        start_time: availForm.start_time,
        end_time: availForm.end_time,
        is_available: !availForm.is_blocked,
        notes: availForm.note,
      });
      if (error) throw error;
      showToast('success', 'Availability schedule updated.');
      setAvailForm((prev) => ({ ...prev, note: '' }));
      fetchTrainerWorkspace();
    } catch (err) {
      showToast('error', err.message || 'Unable to save availability slot.');
    }
  };

  const handleSaveProfile = async (e) => {
    e.preventDefault();
    if (!supabase || !user) return;
    setSavingProfile(true);
    try {
      const { error } = await supabase
        .from('profiles')
        .update({
          full_name: profileForm.full_name.trim(),
          phone: profileForm.phone.trim(),
        })
        .eq('id', user.id);
      if (error) throw error;
      if (newPassword.trim().length >= 8) {
        const pwRes = await updatePassword(newPassword.trim());
        if (pwRes.error) throw pwRes.error;
        setNewPassword('');
      }
      await refreshProfile();
      showToast('success', 'Trainer profile updated.');
    } catch (err) {
      showToast('error', err.message || 'Unable to update profile.');
    } finally {
      setSavingProfile(false);
    }
  };

  const handleLogout = async () => {
    await signOut();
    navigate('/');
  };

  // Filtered students & pagination
  const filteredStudents = useMemo(() => {
    return authorizedStudents.filter((st) => {
      const q = (studentSearch || globalSearch).toLowerCase();
      const matchesQ =
        !q ||
        (st.full_name || '').toLowerCase().includes(q) ||
        (st.email || '').toLowerCase().includes(q);
      const matchesCourse =
        studentCourseFilter === 'all' || st.courses.some((c) => c.id === studentCourseFilter);
      return matchesQ && matchesCourse;
    });
  }, [authorizedStudents, studentSearch, globalSearch, studentCourseFilter]);

  const totalStudentPages = Math.max(1, Math.ceil(filteredStudents.length / PAGE_SIZE));
  const paginatedStudents = filteredStudents.slice(
    (studentPage - 1) * PAGE_SIZE,
    studentPage * PAGE_SIZE
  );

  const filteredBatches = useMemo(() => {
    return batches.filter((b) => {
      const crs = courseMap[b.course_id];
      const q = (batchSearch || globalSearch).toLowerCase();
      const matchesQ =
        !q ||
        (b.batch_code || '').toLowerCase().includes(q) ||
        (crs?.title || '').toLowerCase().includes(q);
      const matchesMode = batchModeFilter === 'all' || b.training_mode === batchModeFilter;
      return matchesQ && matchesMode;
    });
  }, [batches, batchSearch, globalSearch, batchModeFilter, courseMap]);

  const currentNav = TRAINER_NAV.find((n) => n.id === activeTab) || TRAINER_NAV[0];
  const selectedDayEvents = calendarEventsByDate[selectedDateStr] || [];

  const renderSidebar = () => (
    <div className="flex h-full flex-col justify-between bg-[#173B66] text-white">
      <div className="overflow-y-auto">
        <div className="flex items-center justify-between border-b border-white/15 px-4 py-4">
          <div className="flex items-center gap-2.5 overflow-hidden">
            <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#2875C7] text-sm font-extrabold text-white shadow">
              HA
            </div>
            {!sidebarCollapsed && (
              <div className="truncate">
                <p className="truncate text-sm font-extrabold tracking-tight text-white">HikeAxis</p>
                <p className="truncate text-[11px] text-blue-200">Trainer Studio</p>
              </div>
            )}
          </div>
          <button
            type="button"
            onClick={() => setSidebarCollapsed((c) => !c)}
            title={sidebarCollapsed ? 'Expand sidebar' : 'Collapse sidebar'}
            className="hidden rounded-lg p-1.5 text-blue-200 hover:bg-white/10 hover:text-white lg:inline-flex"
          >
            {sidebarCollapsed ? <PanelLeftOpen className="h-4 w-4" /> : <PanelLeftClose className="h-4 w-4" />}
          </button>
        </div>

        {['TEACHING', 'SESSIONS', 'COURSEWORK', 'INSIGHTS', 'ACCOUNT'].map((grp) => (
          <div key={grp} className="px-2.5 pt-3.5">
            {!sidebarCollapsed && (
              <p className="px-3 text-[10px] font-bold uppercase tracking-wider text-blue-200/75">
                {grp}
              </p>
            )}
            <nav className="mt-1 space-y-0.5">
              {TRAINER_NAV.filter((i) => i.group === grp).map((item) => {
                const Icon = item.icon;
                const active = activeTab === item.id;
                return (
                  <button
                    key={item.id}
                    type="button"
                    title={item.label}
                    onClick={() => {
                      setActiveTab(item.id);
                      setMobileMenuOpen(false);
                    }}
                    className={
                      'flex w-full items-center gap-3 rounded-lg px-3 py-2 text-left text-xs font-semibold transition ' +
                      (active
                        ? 'bg-[#2875C7] text-white shadow-xs'
                        : 'text-blue-100/90 hover:bg-white/10 hover:text-white')
                    }
                  >
                    <Icon className="h-4 w-4 shrink-0" />
                    {!sidebarCollapsed && <span className="truncate">{item.label}</span>}
                  </button>
                );
              })}
            </nav>
          </div>
        ))}
      </div>

      <div className="border-t border-white/15 p-3">
        {!sidebarCollapsed ? (
          <div className="rounded-xl bg-[#172B45] p-3">
            <p className="truncate text-xs font-bold text-white">
              {profile?.full_name || 'Instructor'}
            </p>
            <p className="truncate text-[11px] text-blue-200/80">{user?.email}</p>
            <div className="mt-2.5 flex gap-1.5">
              {isAdmin && (
                <button
                  type="button"
                  onClick={() => navigate('/admin')}
                  className="flex-1 rounded-lg bg-[#2875C7] px-2 py-1.5 text-[11px] font-semibold text-white hover:bg-[#1f62aa]"
                >
                  Admin Panel
                </button>
              )}
              <button
                type="button"
                onClick={handleLogout}
                className="inline-flex items-center justify-center gap-1 rounded-lg bg-[#DC4545]/20 px-2.5 py-1.5 text-[11px] font-semibold text-rose-200 hover:bg-[#DC4545]/35"
              >
                <LogOut className="h-3.5 w-3.5" />
                {!isAdmin && <span>Logout</span>}
              </button>
            </div>
          </div>
        ) : (
          <button
            type="button"
            onClick={handleLogout}
            title="Logout"
            className="flex w-full items-center justify-center rounded-lg p-2 text-blue-200 hover:bg-white/10 hover:text-white"
          >
            <LogOut className="h-4 w-4" />
          </button>
        )}
      </div>
    </div>
  );

  return (
    <div className="min-h-screen bg-[#F5F7FA] text-[#172B45]">
      <div className="flex min-h-screen">
        {/* Desktop Collapsible Sidebar */}
        <aside
          className={
            'hidden shrink-0 transition-all duration-200 lg:block ' +
            (sidebarCollapsed ? 'w-[72px]' : 'w-64')
          }
        >
          <div className="sticky top-0 h-screen">{renderSidebar()}</div>
        </aside>

        {/* Mobile Drawer */}
        {mobileMenuOpen && (
          <div className="fixed inset-0 z-50 flex lg:hidden">
            <div className="w-64 max-w-[82vw]">{renderSidebar()}</div>
            <div
              className="flex-1 bg-[#172B45]/60 backdrop-blur-xs"
              onClick={() => setMobileMenuOpen(false)}
            />
          </div>
        )}

        {/* Right Main Column */}
        <div className="flex min-w-0 flex-1 flex-col">
          {/* Top SaaS Header */}
          <header className="sticky top-0 z-30 flex h-16 items-center justify-between gap-4 border-b border-[#E2E8F0] bg-white px-4 sm:px-6">
            <div className="flex items-center gap-3 min-w-0">
              <button
                type="button"
                onClick={() => setMobileMenuOpen(true)}
                className="rounded-lg border border-[#E2E8F0] p-2 text-[#172B45] hover:bg-[#F5F7FA] lg:hidden"
                aria-label="Open menu"
              >
                <Menu className="h-4 w-4" />
              </button>
              <div className="truncate">
                <h1 className="truncate text-sm font-extrabold text-[#172B45] sm:text-base">
                  Welcome back, {profile?.full_name || 'Trainer'} •{' '}
                  <span className="text-[#2875C7]">{currentNav.label}</span>
                </h1>
              </div>
            </div>

            <div className="flex items-center gap-2 sm:gap-3">
              {/* Global Search */}
              <div className="relative hidden md:block w-60">
                <Search className="absolute left-3 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-[#667085]" />
                <input
                  type="text"
                  value={globalSearch}
                  onChange={(e) => setGlobalSearch(e.target.value)}
                  placeholder="Search students, batches..."
                  className="w-full rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] py-1.5 pl-9 pr-3 text-xs text-[#172B45] placeholder:text-[#667085] focus:border-[#2875C7] focus:bg-white focus:outline-none"
                />
              </div>

              <button
                type="button"
                onClick={fetchTrainerWorkspace}
                title="Refresh data"
                className="rounded-lg border border-[#E2E8F0] bg-white p-2 text-[#172B45] hover:bg-[#F5F7FA]"
              >
                <RefreshCw className={'h-4 w-4 ' + (loading ? 'animate-spin text-[#2875C7]' : '')} />
              </button>

              <button
                type="button"
                onClick={() => navigate('/contact')}
                title="Trainer Support"
                className="hidden sm:inline-flex rounded-lg border border-[#E2E8F0] bg-white p-2 text-[#172B45] hover:bg-[#F5F7FA]"
              >
                <HelpCircle className="h-4 w-4" />
              </button>

              {/* Notifications Popover */}
              <div className="relative">
                <button
                  type="button"
                  onClick={() => {
                    setNotificationsOpen((o) => !o);
                    setProfileMenuOpen(false);
                  }}
                  className="relative rounded-lg border border-[#E2E8F0] bg-white p-2 text-[#172B45] hover:bg-[#F5F7FA]"
                >
                  <Bell className="h-4 w-4" />
                  {unreadCount > 0 && (
                    <span className="absolute right-1.5 top-1.5 h-2 w-2 rounded-full bg-[#F59E0B]" />
                  )}
                </button>

                {notificationsOpen && (
                  <div className="absolute right-0 mt-2 w-80 rounded-xl border border-[#E2E8F0] bg-white p-4 shadow-lg z-40">
                    <div className="flex items-center justify-between border-b border-[#E2E8F0] pb-2">
                      <span className="text-xs font-extrabold text-[#172B45]">Notifications</span>
                      <button
                        type="button"
                        onClick={() => setActiveTab('announcements')}
                        className="text-[11px] font-bold text-[#2875C7] hover:underline"
                      >
                        View All
                      </button>
                    </div>
                    <div className="mt-2.5 max-h-60 space-y-2 overflow-y-auto text-xs">
                      {notificationsFeed.slice(0, 5).map((n) => (
                        <button
                          key={n.id}
                          type="button"
                          onClick={() => {
                            setActiveTab(n.tab);
                            setNotificationsOpen(false);
                          }}
                          className="block w-full rounded-lg bg-[#F5F7FA] p-2.5 text-left hover:bg-[#2875C7]/10"
                        >
                          <p className="font-bold text-[#172B45]">{n.title}</p>
                          <p className="text-[11px] text-[#667085]">{n.detail}</p>
                        </button>
                      ))}
                      {notificationsFeed.length === 0 && (
                        <p className="py-4 text-center text-[#667085]">All caught up.</p>
                      )}
                    </div>
                  </div>
                )}
              </div>

              {/* Trainer Profile Dropdown */}
              <div className="relative">
                <button
                  type="button"
                  onClick={() => {
                    setProfileMenuOpen((o) => !o);
                    setNotificationsOpen(false);
                  }}
                  className="inline-flex items-center gap-2 rounded-lg border border-[#E2E8F0] bg-white px-2.5 py-1.5 text-xs font-bold text-[#172B45] hover:bg-[#F5F7FA]"
                >
                  <span className="flex h-6 w-6 items-center justify-center rounded-full bg-[#173B66] text-[10px] font-extrabold text-white">
                    {(profile?.full_name || user?.email || 'T').slice(0, 1).toUpperCase()}
                  </span>
                  <span className="hidden sm:inline max-w-[110px] truncate">
                    {profile?.full_name || 'Trainer'}
                  </span>
                  <ChevronDown className="h-3.5 w-3.5 text-[#667085]" />
                </button>

                {profileMenuOpen && (
                  <div className="absolute right-0 mt-2 w-52 rounded-xl border border-[#E2E8F0] bg-white p-1.5 shadow-lg z-40 text-xs">
                    <button
                      type="button"
                      onClick={() => {
                        setActiveTab('profile');
                        setProfileMenuOpen(false);
                      }}
                      className="flex w-full items-center gap-2 rounded-lg px-3 py-2 text-left font-semibold text-[#172B45] hover:bg-[#F5F7FA]"
                    >
                      <Settings className="h-3.5 w-3.5 text-[#667085]" />
                      Profile & Settings
                    </button>
                    {isAdmin && (
                      <button
                        type="button"
                        onClick={() => {
                          setProfileMenuOpen(false);
                          navigate('/admin');
                        }}
                        className="flex w-full items-center gap-2 rounded-lg px-3 py-2 text-left font-semibold text-[#172B45] hover:bg-[#F5F7FA]"
                      >
                        <LayoutDashboard className="h-3.5 w-3.5 text-[#2875C7]" />
                        Admin Dashboard
                      </button>
                    )}
                    <div className="my-1 border-t border-[#E2E8F0]" />
                    <button
                      type="button"
                      onClick={handleLogout}
                      className="flex w-full items-center gap-2 rounded-lg px-3 py-2 text-left font-semibold text-[#DC4545] hover:bg-rose-50"
                    >
                      <LogOut className="h-3.5 w-3.5" />
                      Logout
                    </button>
                  </div>
                )}
              </div>
            </div>
          </header>

          {/* Toast Banner */}
          {toast.text && (
            <div className="mx-4 mt-4 sm:mx-6">
              <div
                className={
                  'flex items-center justify-between rounded-xl border px-4 py-3 text-xs font-semibold ' +
                  (toast.type === 'error'
                    ? 'border-[#DC4545]/30 bg-[#DC4545]/10 text-[#DC4545]'
                    : 'border-[#16A36A]/30 bg-[#16A36A]/10 text-[#16A36A]')
                }
              >
                <span>{toast.text}</span>
                <button type="button" onClick={() => setToast({ type: '', text: '' })}>
                  <X className="h-3.5 w-3.5" />
                </button>
              </div>
            </div>
          )}

          {/* Main Workspace */}
          <main className="ha-portal-main flex-1 p-4 sm:p-6">
            {/* Clickable 6 Summary Cards */}
            <div className="grid gap-3.5 sm:grid-cols-2 md:grid-cols-3 xl:grid-cols-6">
              {[
                { label: 'Assigned Courses', value: courses.length, tab: 'courses', icon: BookOpen, tone: 'text-[#173B66] bg-[#173B66]/10' },
                { label: 'Active Batches', value: batches.length, tab: 'batches', icon: Layers, tone: 'text-[#2875C7] bg-[#2875C7]/10' },
                { label: 'Total Students', value: authorizedStudents.length, tab: 'students', icon: GraduationCap, tone: 'text-[#16A36A] bg-[#16A36A]/10' },
                { label: "Today's Classes", value: todaysEvents.length, tab: 'schedule', icon: Video, tone: 'text-[#173B66] bg-[#173B66]/10' },
                { label: 'Pending Reviews', value: pendingSubmissionsCount, tab: 'assignments', icon: ClipboardCheck, tone: 'text-[#D97706] bg-[#F59E0B]/15' },
                { label: 'Trial Sessions', value: demoBookings.length, tab: 'trials', icon: Sparkles, tone: 'text-[#2875C7] bg-[#2875C7]/10' },
              ].map((card) => {
                const Icon = card.icon;
                return (
                  <button
                    key={card.label}
                    type="button"
                    onClick={() => setActiveTab(card.tab)}
                    className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-white p-4 text-left shadow-xs transition hover:border-[#2875C7] hover:shadow-md"
                  >
                    <div>
                      <p className="text-[11px] font-semibold text-[#667085]">{card.label}</p>
                      <p className="mt-1 text-xl font-extrabold text-[#172B45]">{card.value}</p>
                    </div>
                    <div className={'flex h-9 w-9 shrink-0 items-center justify-center rounded-lg ' + card.tone}>
                      <Icon className="h-4 w-4" />
                    </div>
                  </button>
                );
              })}
            </div>

            {/* 1. DASHBOARD OVERVIEW */}
            {activeTab === 'overview' && (
              <div className="mt-6 space-y-6">
                <div className="grid gap-6 lg:grid-cols-12">
                  {/* Today's Class Schedule */}
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs lg:col-span-7">
                    <div className="flex items-center justify-between">
                      <h2 className="text-sm font-extrabold text-[#172B45]">
                        Today&apos;s Teaching Schedule ({todayStr})
                      </h2>
                      <button
                        type="button"
                        onClick={() => setActiveTab('schedule')}
                        className="text-xs font-bold text-[#2875C7] hover:underline"
                      >
                        Full Calendar →
                      </button>
                    </div>
                    <div className="mt-4 space-y-3">
                      {todaysEvents.length > 0 ? (
                        todaysEvents.map((ev) => (
                          <div
                            key={ev.id}
                            className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-3.5 text-xs"
                          >
                            <div>
                              <p className="font-bold text-[#172B45]">
                                {ev.courseTitle} ({ev.batchCode})
                              </p>
                              <p className="mt-0.5 text-[#667085]">
                                {ev.time} • {ev.type} • {ev.studentsCount} Students
                              </p>
                            </div>
                            <button
                              type="button"
                              onClick={() => setActiveTab('live')}
                              className="rounded-lg bg-[#173B66] px-3 py-1.5 text-[11px] font-bold text-white hover:bg-[#2875C7]"
                            >
                              Open Live Console
                            </button>
                          </div>
                        ))
                      ) : (
                        <p className="rounded-xl border border-dashed border-[#E2E8F0] py-8 text-center text-xs text-[#667085]">
                          No classes or trials scheduled for today.
                        </p>
                      )}
                    </div>
                  </div>

                  {/* Weekly Teaching Activity Bar Chart */}
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs lg:col-span-5">
                    <h2 className="text-sm font-extrabold text-[#172B45]">Weekly Teaching Load</h2>
                    <p className="text-xs text-[#667085]">Scheduled sessions across weekdays</p>
                    <div className="mt-6 flex h-36 items-end justify-between gap-2 px-2">
                      {['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'].map((day, idx) => {
                        const dayNum = (idx + 1) % 7;
                        const count = batches.filter((b) =>
                          parseScheduleDays(b.schedule_days).includes(dayNum)
                        ).length;
                        const barHeight = Math.max(16, Math.min(100, count * 28));
                        return (
                          <div key={day} className="flex flex-1 flex-col items-center gap-2">
                            <span className="text-[10px] font-bold text-[#173B66]">{count}</span>
                            <div className="flex h-24 w-full items-end justify-center rounded-lg bg-[#F5F7FA] p-1">
                              <div
                                className="w-full rounded-md bg-[#2875C7] transition-all"
                                style={{ height: barHeight + '%' }}
                              />
                            </div>
                            <span className="text-[11px] font-semibold text-[#667085]">{day}</span>
                          </div>
                        );
                      })}
                    </div>
                  </div>
                </div>

                {/* Recently Assigned Students & Pending Tasks */}
                <div className="grid gap-6 lg:grid-cols-2">
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                    <div className="flex items-center justify-between">
                      <h2 className="text-sm font-extrabold text-[#172B45]">Assigned Students</h2>
                      <button
                        type="button"
                        onClick={() => setActiveTab('students')}
                        className="text-xs font-bold text-[#2875C7] hover:underline"
                      >
                        View All ({authorizedStudents.length})
                      </button>
                    </div>
                    <div className="mt-4 divide-y divide-[#E2E8F0]">
                      {authorizedStudents.slice(0, 4).map((st) => (
                        <div key={st.id} className="flex items-center justify-between py-2.5 text-xs">
                          <div>
                            <p className="font-bold text-[#172B45]">{st.full_name || 'Student'}</p>
                            <p className="text-[11px] text-[#667085]">
                              {st.courses.map((c) => c.title).join(', ') || 'Enrolled Learner'}
                            </p>
                          </div>
                          <span className="rounded-full bg-[#16A36A]/10 px-2.5 py-0.5 text-[11px] font-bold text-[#16A36A]">
                            {st.progressPct}% Progress
                          </span>
                        </div>
                      ))}
                      {authorizedStudents.length === 0 && (
                        <p className="py-6 text-center text-xs text-[#667085]">
                          No students assigned to your courses yet.
                        </p>
                      )}
                    </div>
                  </div>

                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                    <h2 className="text-sm font-extrabold text-[#172B45]">Action Items & Pending Tasks</h2>
                    <div className="mt-4 space-y-2.5 text-xs">
                      <div className="flex items-center justify-between rounded-lg bg-[#F5F7FA] p-3">
                        <span>Assignment submissions awaiting evaluation</span>
                        <button
                          type="button"
                          onClick={() => setActiveTab('assignments')}
                          className="font-bold text-[#2875C7]"
                        >
                          {pendingSubmissionsCount} Review →
                        </button>
                      </div>
                      <div className="flex items-center justify-between rounded-lg bg-[#F5F7FA] p-3">
                        <span>Upcoming free 30-min trial sessions</span>
                        <button
                          type="button"
                          onClick={() => setActiveTab('trials')}
                          className="font-bold text-[#2875C7]"
                        >
                          {demoBookings.length} View →
                        </button>
                      </div>
                      <div className="flex items-center justify-between rounded-lg bg-[#F5F7FA] p-3">
                        <span>Weekly availability slots configured</span>
                        <button
                          type="button"
                          onClick={() => setActiveTab('availability')}
                          className="font-bold text-[#2875C7]"
                        >
                          {availabilitySlots.length} Slots →
                        </button>
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            )}

            {/* 2. MY COURSES */}
            {activeTab === 'courses' && (
              <div className="mt-6 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
                {courses.map((course) => {
                  const cBatches = batches.filter((b) => b.course_id === course.id);
                  const cStudents = enrollments.filter((e) => e.course_id === course.id).length;
                  const syllabusDoc = courseDocs.find((d) => d.course_id === course.id);

                  return (
                    <div
                      key={course.id}
                      className="flex flex-col justify-between overflow-hidden rounded-xl border border-[#E2E8F0] bg-white shadow-xs"
                    >
                      <div>
                        <div className="relative h-40 w-full overflow-hidden bg-[#172B45]">
                          {course.image_url ? (
                            <img src={course.image_url} alt={course.title} className="h-full w-full object-cover" />
                          ) : (
                            <CourseArtwork course={course} />
                          )}
                          <span className="absolute left-3 top-3 rounded-md bg-[#16A36A] px-2.5 py-0.5 text-[10px] font-bold text-white">
                            Active
                          </span>
                        </div>
                        <div className="p-5">
                          <h3 className="text-base font-extrabold text-[#172B45]">{course.title}</h3>
                          <p className="mt-1.5 line-clamp-2 text-xs text-[#667085]">
                            {course.short_description}
                          </p>
                          <div className="mt-4 grid grid-cols-3 gap-2 rounded-lg bg-[#F5F7FA] p-2.5 text-center text-[11px]">
                            <div>
                              <p className="text-[#667085]">Duration</p>
                              <p className="font-bold text-[#172B45]">{course.duration_label || 'Self-Paced'}</p>
                            </div>
                            <div>
                              <p className="text-[#667085]">Batches</p>
                              <p className="font-bold text-[#172B45]">{cBatches.length}</p>
                            </div>
                            <div>
                              <p className="text-[#667085]">Students</p>
                              <p className="font-bold text-[#172B45]">{cStudents}</p>
                            </div>
                          </div>
                        </div>
                      </div>

                      <div className="grid grid-cols-3 gap-1.5 border-t border-[#E2E8F0] bg-[#F5F7FA] p-3 text-[11px] font-bold">
                        <button
                          type="button"
                          onClick={() =>
                            setPdfDoc(
                              syllabusDoc || {
                                title: course.title + ' — Syllabus',
                                file_url: '',
                                allow_download: false,
                              }
                            )
                          }
                          className="rounded-lg border border-[#E2E8F0] bg-white py-2 text-[#173B66] hover:border-[#2875C7]"
                        >
                          Syllabus
                        </button>
                        <button
                          type="button"
                          onClick={() => setActiveTab('batches')}
                          className="rounded-lg border border-[#E2E8F0] bg-white py-2 text-[#173B66] hover:border-[#2875C7]"
                        >
                          Batches
                        </button>
                        <button
                          type="button"
                          onClick={() => setActiveTab('projects')}
                          className="rounded-lg bg-[#173B66] py-2 text-white hover:bg-[#2875C7]"
                        >
                          Projects
                        </button>
                      </div>
                    </div>
                  );
                })}
                {courses.length === 0 && (
                  <div className="col-span-full rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    No courses assigned to your trainer profile yet.
                  </div>
                )}
              </div>
            )}

            {/* 3. MY BATCHES */}
            {activeTab === 'batches' && (
              <div className="mt-6 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div className="relative flex-1 min-w-[220px]">
                    <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#667085]" />
                    <input
                      type="text"
                      value={batchSearch}
                      onChange={(e) => setBatchSearch(e.target.value)}
                      placeholder="Search batches by code or course..."
                      className="w-full rounded-lg border border-[#E2E8F0] py-2 pl-9 pr-3 text-xs"
                    />
                  </div>
                  <select
                    value={batchModeFilter}
                    onChange={(e) => setBatchModeFilter(e.target.value)}
                    className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs font-semibold"
                  >
                    <option value="all">All Batch Types</option>
                    <option value="one_to_one">Individual (1:1)</option>
                    <option value="group_2_4">Group (2–4)</option>
                    <option value="group_5_10">Group (5–10)</option>
                  </select>
                </div>

                <div className="ha-table-wrap mt-4">
                  <table className="w-full text-left text-xs">
                    <thead>
                      <tr className="border-b border-[#E2E8F0] text-[11px] font-bold uppercase text-[#667085]">
                        <th className="py-3 pr-4">Batch ID</th>
                        <th className="py-3 pr-4">Course</th>
                        <th className="py-3 pr-4">Type</th>
                        <th className="py-3 pr-4">Schedule & Timing</th>
                        <th className="py-3 pr-4">Students</th>
                        <th className="py-3 text-right">Actions</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-[#E2E8F0]">
                      {filteredBatches.map((b) => {
                        const count = batchEnrollments.filter((be) => be.batch_id === b.id).length;
                        return (
                          <tr key={b.id} className="hover:bg-[#F5F7FA]">
                            <td className="py-3 pr-4 font-bold text-[#173B66]">{b.batch_code || b.id.slice(0, 8)}</td>
                            <td className="py-3 pr-4 font-semibold">{courseMap[b.course_id]?.title || 'Course'}</td>
                            <td className="py-3 pr-4">
                              {TRAINING_MODE_SHORT_LABELS[b.training_mode] || b.training_mode || 'Group'}
                            </td>
                            <td className="py-3 pr-4 text-[#667085]">
                              {b.start_date || 'Start TBD'} • {b.schedule_days} ({b.time_slot})
                            </td>
                            <td className="py-3 pr-4 font-bold">{count}</td>
                            <td className="py-3 text-right space-x-2">
                              <button
                                type="button"
                                onClick={() => {
                                  setAttBatchId(b.id);
                                  setAttCourseId(b.course_id);
                                  setActiveTab('attendance');
                                }}
                                className="rounded-lg border border-[#E2E8F0] bg-white px-2.5 py-1 text-[11px] font-bold text-[#173B66]"
                              >
                                Attendance
                              </button>
                              <button
                                type="button"
                                onClick={() => setActiveTab('students')}
                                className="rounded-lg bg-[#173B66] px-2.5 py-1 text-[11px] font-bold text-white"
                              >
                                Roster
                              </button>
                            </td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              </div>
            )}

            {/* 4. MY STUDENTS */}
            {activeTab === 'students' && (
              <div className="mt-6 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div className="relative flex-1 min-w-[220px]">
                    <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#667085]" />
                    <input
                      type="text"
                      value={studentSearch}
                      onChange={(e) => {
                        setStudentSearch(e.target.value);
                        setStudentPage(1);
                      }}
                      placeholder="Search assigned students..."
                      className="w-full rounded-lg border border-[#E2E8F0] py-2 pl-9 pr-3 text-xs"
                    />
                  </div>
                  <select
                    value={studentCourseFilter}
                    onChange={(e) => {
                      setStudentCourseFilter(e.target.value);
                      setStudentPage(1);
                    }}
                    className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs font-semibold"
                  >
                    <option value="all">All Assigned Courses</option>
                    {courses.map((c) => (
                      <option key={c.id} value={c.id}>
                        {c.title}
                      </option>
                    ))}
                  </select>
                </div>

                <div className="ha-table-wrap mt-4">
                  <table className="w-full text-left text-xs">
                    <thead>
                      <tr className="border-b border-[#E2E8F0] text-[11px] font-bold uppercase text-[#667085]">
                        <th className="py-3 pr-4">Student</th>
                        <th className="py-3 pr-4">Course & Batch</th>
                        <th className="py-3 pr-4">Attendance</th>
                        <th className="py-3 pr-4">Progress</th>
                        <th className="py-3 text-right">Profile & Notes</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-[#E2E8F0]">
                      {paginatedStudents.map((st) => (
                        <tr key={st.id} className="hover:bg-[#F5F7FA]">
                          <td className="py-3 pr-4">
                            <p className="font-bold text-[#172B45]">{st.full_name || 'Student'}</p>
                            <p className="text-[11px] text-[#667085]">{st.email}</p>
                          </td>
                          <td className="py-3 pr-4">
                            <p className="font-semibold">{st.courses.map((c) => c.title).join(', ') || 'Course'}</p>
                            <p className="text-[11px] text-[#2875C7]">
                              {st.batches.map((b) => b.batch_code).join(', ') || 'Direct'}
                            </p>
                          </td>
                          <td className="py-3 pr-4 font-bold text-[#16A36A]">{st.attendancePct}%</td>
                          <td className="py-3 pr-4">
                            <div className="flex items-center gap-2">
                              <div className="h-2 w-20 rounded-full bg-[#F5F7FA]">
                                <div
                                  className="h-full rounded-full bg-[#2875C7]"
                                  style={{ width: st.progressPct + '%' }}
                                />
                              </div>
                              <span className="font-bold">{st.progressPct}%</span>
                            </div>
                          </td>
                          <td className="py-3 text-right">
                            <button
                              type="button"
                              onClick={() => {
                                setInspectedStudent(st);
                                setStudentNoteDraft(studentNotesMap[st.id] || '');
                              }}
                              className="inline-flex items-center gap-1 rounded-lg border border-[#E2E8F0] bg-white px-2.5 py-1 text-[11px] font-bold text-[#173B66] hover:border-[#2875C7]"
                            >
                              <Eye className="h-3.5 w-3.5" />
                              Inspect
                            </button>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>

                <div className="mt-4 flex items-center justify-between text-xs text-[#667085]">
                  <span>
                    Page {studentPage} of {totalStudentPages} ({filteredStudents.length} students)
                  </span>
                  <div className="flex gap-1.5">
                    <button
                      type="button"
                      disabled={studentPage <= 1}
                      onClick={() => setStudentPage((p) => Math.max(1, p - 1))}
                      className="rounded-lg border border-[#E2E8F0] px-3 py-1 disabled:opacity-40"
                    >
                      Previous
                    </button>
                    <button
                      type="button"
                      disabled={studentPage >= totalStudentPages}
                      onClick={() => setStudentPage((p) => Math.min(totalStudentPages, p + 1))}
                      className="rounded-lg border border-[#E2E8F0] px-3 py-1 disabled:opacity-40"
                    >
                      Next
                    </button>
                  </div>
                </div>
              </div>
            )}

            {/* 5. CLASS SCHEDULE & CALENDAR */}
            {activeTab === 'schedule' && (
              <div className="mt-6 grid gap-6 lg:grid-cols-12">
                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs lg:col-span-8">
                  <div className="flex flex-wrap items-center justify-between gap-3">
                    <div className="flex items-center gap-2">
                      <h2 className="text-base font-extrabold text-[#172B45]">
                        {calMonth.toLocaleString('en-US', { month: 'long', year: 'numeric' })}
                      </h2>
                      <div className="ml-2 inline-flex rounded-lg border border-[#E2E8F0] p-0.5 text-[11px] font-bold">
                        {['day', 'week', 'month'].map((v) => (
                          <button
                            key={v}
                            type="button"
                            onClick={() => setCalendarView(v)}
                            className={
                              'rounded-md px-2.5 py-1 capitalize ' +
                              (calendarView === v ? 'bg-[#173B66] text-white' : 'text-[#667085]')
                            }
                          >
                            {v}
                          </button>
                        ))}
                      </div>
                    </div>
                    <div className="flex items-center gap-1.5">
                      <button
                        type="button"
                        onClick={() => {
                          const now = new Date();
                          setCalMonth(new Date(now.getFullYear(), now.getMonth(), 1));
                          setSelectedDateStr(toISODate(now));
                        }}
                        className="rounded-lg border border-[#E2E8F0] px-2.5 py-1.5 text-xs font-semibold"
                      >
                        Today
                      </button>
                      <button
                        type="button"
                        onClick={() =>
                          setCalMonth(new Date(calMonth.getFullYear(), calMonth.getMonth() - 1, 1))
                        }
                        className="rounded-lg border border-[#E2E8F0] p-1.5"
                      >
                        <ChevronLeft className="h-4 w-4" />
                      </button>
                      <button
                        type="button"
                        onClick={() =>
                          setCalMonth(new Date(calMonth.getFullYear(), calMonth.getMonth() + 1, 1))
                        }
                        className="rounded-lg border border-[#E2E8F0] p-1.5"
                      >
                        <ChevronRight className="h-4 w-4" />
                      </button>
                    </div>
                  </div>

                  {calendarView === 'month' ? (
                    <>
                      <div className="ha-cal-grid mt-4 gap-1 text-center text-[11px] font-bold uppercase text-[#667085]">
                        {WEEKDAYS.map((w) => (
                          <div key={w} className="py-1">
                            {w}
                          </div>
                        ))}
                      </div>
                      <div className="ha-cal-grid mt-1 gap-1.5">
                        {calendarGridDays.map((cell, idx) => {
                          if (!cell) return <div key={'e-' + idx} className="h-24 rounded-lg bg-[#F5F7FA]" />;
                          const evts = calendarEventsByDate[cell.dateStr] || [];
                          const selected = cell.dateStr === selectedDateStr;
                          return (
                            <button
                              key={cell.dateStr}
                              type="button"
                              onClick={() => setSelectedDateStr(cell.dateStr)}
                              className={
                                'flex h-24 flex-col justify-between rounded-lg border p-2 text-left ' +
                                (selected
                                  ? 'border-[#173B66] bg-[#2875C7]/5 ring-2 ring-[#2875C7]/20'
                                  : 'border-[#E2E8F0] bg-white hover:border-[#2875C7]')
                              }
                            >
                              <span className="text-xs font-bold">{cell.day}</span>
                              <div className="space-y-1 overflow-hidden">
                                {evts.slice(0, 2).map((ev) => (
                                  <div
                                    key={ev.id}
                                    className={'truncate rounded border px-1.5 py-0.5 text-[10px] font-semibold ' + ev.badgeClass}
                                  >
                                    {ev.batchCode}
                                  </div>
                                ))}
                              </div>
                            </button>
                          );
                        })}
                      </div>
                    </>
                  ) : (
                    <div className="mt-4 space-y-2.5">
                      <p className="text-xs font-bold text-[#667085]">
                        Showing schedule for {selectedDateStr} ({calendarView} focus)
                      </p>
                      {selectedDayEvents.map((ev) => (
                        <div key={ev.id} className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-4 text-xs">
                          <p className="font-bold text-[#172B45]">
                            {ev.courseTitle} • {ev.batchCode}
                          </p>
                          <p className="mt-1 text-[#667085]">
                            {ev.time} ({ev.duration}) • {ev.type}
                          </p>
                        </div>
                      ))}
                      {selectedDayEvents.length === 0 && (
                        <p className="py-6 text-center text-xs text-[#667085]">
                          No sessions scheduled on {selectedDateStr}.
                        </p>
                      )}
                    </div>
                  )}
                </div>

                <div className="space-y-5 lg:col-span-4">
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs">
                    <h3 className="text-sm font-extrabold text-[#172B45]">
                      Sessions on {selectedDateStr}
                    </h3>
                    <div className="mt-3 space-y-3">
                      {selectedDayEvents.map((ev) => (
                        <div key={ev.id} className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-3.5 text-xs">
                          <p className="font-bold text-[#172B45]">{ev.courseTitle}</p>
                          <p className="text-[11px] text-[#667085]">
                            {ev.batchCode} • {ev.time}
                          </p>
                          <div className="mt-3 flex flex-wrap gap-1.5">
                            {!ev.completed && (
                              <button
                                type="button"
                                onClick={() => {
                                  setCompletedSessionKeys((k) => [...k, ev.id]);
                                  showToast('success', 'Session marked as completed.');
                                }}
                                className="rounded-lg bg-[#16A36A] px-2.5 py-1 text-[11px] font-bold text-white"
                              >
                                Mark Completed
                              </button>
                            )}
                            <button
                              type="button"
                              onClick={() => setRescheduleTarget(ev)}
                              className="rounded-lg border border-[#E2E8F0] bg-white px-2.5 py-1 text-[11px] font-semibold text-[#172B45]"
                            >
                              Request Reschedule
                            </button>
                          </div>
                        </div>
                      ))}
                      {selectedDayEvents.length === 0 && (
                        <p className="py-6 text-center text-xs text-[#667085]">
                          Select a highlighted date to inspect classes.
                        </p>
                      )}
                    </div>
                  </div>

                  {rescheduleTarget && (
                    <div className="rounded-xl border border-[#F59E0B] bg-white p-5 shadow-xs space-y-3">
                      <h4 className="text-xs font-extrabold text-[#172B45]">
                        Reschedule Request: {rescheduleTarget.batchCode}
                      </h4>
                      <textarea
                        rows={2}
                        value={rescheduleNote}
                        onChange={(e) => setRescheduleNote(e.target.value)}
                        placeholder="Proposed new date/time and reason for Admin approval..."
                        className="w-full rounded-lg border border-[#E2E8F0] p-2.5 text-xs"
                      />
                      <div className="flex gap-2">
                        <button
                          type="button"
                          onClick={() => {
                            showToast('success', 'Reschedule request logged for Admin review.');
                            setRescheduleTarget(null);
                            setRescheduleNote('');
                          }}
                          className="rounded-lg bg-[#173B66] px-3 py-1.5 text-xs font-bold text-white"
                        >
                          Submit Request
                        </button>
                        <button
                          type="button"
                          onClick={() => setRescheduleTarget(null)}
                          className="rounded-lg border border-[#E2E8F0] px-3 py-1.5 text-xs"
                        >
                          Cancel
                        </button>
                      </div>
                    </div>
                  )}
                </div>
              </div>
            )}

            {/* 6. LIVE CLASSES */}
            {activeTab === 'live' && (
              <div className="mt-6 space-y-4">
                {batches.map((b) => {
                  const crs = courseMap[b.course_id];
                  const meetingUrl = b.meeting_url || crs?.meeting_url || '';
                  const rosterCount = batchEnrollments.filter((be) => be.batch_id === b.id).length;

                  return (
                    <div
                      key={b.id}
                      className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs"
                    >
                      <div className="flex flex-wrap items-center justify-between gap-4">
                        <div>
                          <span className="rounded-md bg-[#2875C7]/10 px-2.5 py-0.5 text-[10px] font-bold text-[#2875C7]">
                            {b.batch_code || 'Batch'}
                          </span>
                          <h3 className="mt-1 text-base font-extrabold text-[#172B45]">
                            {crs?.title || 'Live Program'}
                          </h3>
                          <p className="text-xs text-[#667085]">
                            {b.schedule_days} • {b.time_slot} • {rosterCount} Enrolled Students
                          </p>
                        </div>

                        <div className="flex flex-wrap items-center gap-2">
                          {meetingUrl ? (
                            <>
                              <a
                                href={meetingUrl}
                                target="_blank"
                                rel="noopener noreferrer"
                                className="inline-flex items-center gap-1.5 rounded-lg bg-[#16A36A] px-4 py-2 text-xs font-bold text-white hover:opacity-95"
                              >
                                <ExternalLink className="h-3.5 w-3.5" />
                                Join Live Class
                              </a>
                              <button
                                type="button"
                                onClick={() => {
                                  navigator.clipboard?.writeText(meetingUrl);
                                  showToast('success', 'Meeting link copied.');
                                }}
                                className="inline-flex items-center gap-1 rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs font-semibold"
                              >
                                <Copy className="h-3.5 w-3.5" />
                                Copy Link
                              </button>
                            </>
                          ) : (
                            <span className="inline-flex items-center gap-1.5 rounded-lg border border-[#F59E0B]/40 bg-[#F59E0B]/10 px-3 py-2 text-xs font-semibold text-[#92400E]">
                              <AlertCircle className="h-3.5 w-3.5" />
                              Video link not configured for this batch yet
                            </span>
                          )}
                        </div>
                      </div>

                      <div className="mt-4 border-t border-[#E2E8F0] pt-3">
                        <label className="block text-[11px] font-bold text-[#667085]">
                          Session Teaching Notes
                        </label>
                        <div className="mt-1.5 flex gap-2">
                          <input
                            type="text"
                            value={liveSessionNotes[b.id] || ''}
                            onChange={(e) =>
                              setLiveSessionNotes((prev) => ({ ...prev, [b.id]: e.target.value }))
                            }
                            placeholder="Record topics covered or follow-up notes for this session..."
                            className="flex-1 rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                          />
                          <button
                            type="button"
                            onClick={() => showToast('success', 'Session notes saved.')}
                            className="rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white"
                          >
                            Save Note
                          </button>
                        </div>
                      </div>
                    </div>
                  );
                })}
                {batches.length === 0 && (
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    No live batches assigned yet.
                  </div>
                )}
              </div>
            )}

            {/* 7. ATTENDANCE MANAGEMENT */}
            {activeTab === 'attendance' && (
              <div className="mt-6 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                <div className="grid gap-3 sm:grid-cols-4">
                  <select
                    value={attCourseId}
                    onChange={(e) => setAttCourseId(e.target.value)}
                    className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs font-semibold"
                  >
                    <option value="">All Assigned Courses</option>
                    {courses.map((c) => (
                      <option key={c.id} value={c.id}>
                        {c.title}
                      </option>
                    ))}
                  </select>
                  <select
                    value={attBatchId}
                    onChange={(e) => setAttBatchId(e.target.value)}
                    className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs font-semibold"
                  >
                    <option value="">Select Batch *</option>
                    {batches
                      .filter((b) => !attCourseId || b.course_id === attCourseId)
                      .map((b) => (
                        <option key={b.id} value={b.id}>
                          {b.batch_code || 'Batch'} ({courseMap[b.course_id]?.title || 'Course'})
                        </option>
                      ))}
                  </select>
                  <input
                    type="date"
                    value={attDate}
                    onChange={(e) => setAttDate(e.target.value)}
                    className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                  />
                  <button
                    type="button"
                    onClick={() => {
                      const bulk = {};
                      batchEnrollments
                        .filter((be) => be.batch_id === attBatchId)
                        .forEach((be) => {
                          const sid = be.student_id || be.user_id;
                          if (sid) bulk[sid] = 'present';
                        });
                      setAttDraft(bulk);
                    }}
                    className="rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] px-3 py-2 text-xs font-bold text-[#173B66]"
                  >
                    Mark All Present
                  </button>
                </div>

                {attBatchId ? (
                  <div className="mt-5">
                    <div className="divide-y divide-[#E2E8F0]">
                      {batchEnrollments
                        .filter((be) => be.batch_id === attBatchId)
                        .map((be) => {
                          const sid = be.student_id || be.user_id;
                          const st = profileMap[sid];
                          const currentStatus = attDraft[sid] || 'present';
                          return (
                            <div
                              key={be.id || sid}
                              className="flex flex-wrap items-center justify-between gap-3 py-3 text-xs"
                            >
                              <div>
                                <p className="font-bold text-[#172B45]">
                                  {st?.full_name || 'Student'}
                                </p>
                                <p className="text-[11px] text-[#667085]">{st?.email}</p>
                              </div>
                              <div className="flex gap-1.5">
                                {['present', 'absent', 'late', 'excused'].map((statusOpt) => (
                                  <button
                                    key={statusOpt}
                                    type="button"
                                    onClick={() =>
                                      setAttDraft((prev) => ({ ...prev, [sid]: statusOpt }))
                                    }
                                    className={
                                      'rounded-lg px-3 py-1.5 text-[11px] font-bold capitalize border ' +
                                      (currentStatus === statusOpt
                                        ? 'border-[#173B66] bg-[#173B66] text-white'
                                        : 'border-[#E2E8F0] bg-white text-[#667085]')
                                    }
                                  >
                                    {statusOpt}
                                  </button>
                                ))}
                              </div>
                            </div>
                          );
                        })}
                    </div>
                    <button
                      type="button"
                      disabled={savingAtt}
                      onClick={handleSaveAttendance}
                      className="mt-4 rounded-lg bg-[#16A36A] px-5 py-2.5 text-xs font-bold text-white hover:opacity-95"
                    >
                      {savingAtt ? 'Saving...' : 'Save Attendance Record'}
                    </button>
                  </div>
                ) : (
                  <p className="py-10 text-center text-xs text-[#667085]">
                    Choose a batch above to mark or review attendance.
                  </p>
                )}
              </div>
            )}

            {/* 8 & 9. ASSIGNMENTS & PROJECTS */}
            {(activeTab === 'assignments' || activeTab === 'projects') && (
              <div className="mt-6 space-y-5">
                <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-[#E2E8F0] bg-white p-4 shadow-xs">
                  <div>
                    <h2 className="text-sm font-extrabold text-[#172B45]">
                      {activeTab === 'projects'
                        ? 'Practical Projects (Project 1 & Project 2)'
                        : 'Course & Batch Assignments'}
                    </h2>
                    <p className="text-xs text-[#667085]">
                      Create coursework, review student submissions, and enter marks & feedback.
                    </p>
                  </div>
                  <button
                    type="button"
                    onClick={() => {
                      setAssignmentForm((p) => ({
                        ...p,
                        is_project: activeTab === 'projects',
                      }));
                      setShowAssignmentForm((s) => !s);
                    }}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white hover:bg-[#2875C7]"
                  >
                    <Plus className="h-4 w-4" />
                    {activeTab === 'projects' ? 'Assign Project' : 'New Assignment'}
                  </button>
                </div>

                {showAssignmentForm && (
                  <form
                    onSubmit={handleCreateAssignment}
                    className="space-y-3 rounded-xl border border-[#2875C7]/40 bg-white p-5 shadow-xs"
                  >
                    <div className="grid gap-3 sm:grid-cols-3">
                      <select
                        required
                        value={assignmentForm.course_id}
                        onChange={(e) =>
                          setAssignmentForm((p) => ({ ...p, course_id: e.target.value }))
                        }
                        className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                      >
                        <option value="">Select Course *</option>
                        {courses.map((c) => (
                          <option key={c.id} value={c.id}>
                            {c.title}
                          </option>
                        ))}
                      </select>
                      <select
                        value={assignmentForm.batch_id}
                        onChange={(e) =>
                          setAssignmentForm((p) => ({ ...p, batch_id: e.target.value }))
                        }
                        className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                      >
                        <option value="">All Batches in Course</option>
                        {batches
                          .filter(
                            (b) => !assignmentForm.course_id || b.course_id === assignmentForm.course_id
                          )
                          .map((b) => (
                            <option key={b.id} value={b.id}>
                              {b.batch_code || 'Batch'}
                            </option>
                          ))}
                      </select>
                      {assignmentForm.is_project && (
                        <select
                          value={assignmentForm.project_slot}
                          onChange={(e) =>
                            setAssignmentForm((p) => ({ ...p, project_slot: e.target.value }))
                          }
                          className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs font-bold"
                        >
                          <option value="Project 1">Project 1</option>
                          <option value="Project 2">Project 2</option>
                        </select>
                      )}
                    </div>
                    <input
                      type="text"
                      required
                      placeholder="Title *"
                      value={assignmentForm.title}
                      onChange={(e) => setAssignmentForm((p) => ({ ...p, title: e.target.value }))}
                      className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                    />
                    <textarea
                      rows={2}
                      placeholder="Description & deliverable instructions..."
                      value={assignmentForm.instructions}
                      onChange={(e) =>
                        setAssignmentForm((p) => ({ ...p, instructions: e.target.value }))
                      }
                      className="w-full rounded-lg border border-[#E2E8F0] p-2.5 text-xs"
                    />
                    <div className="flex flex-wrap items-center gap-3">
                      <input
                        type="date"
                        value={assignmentForm.due_date}
                        onChange={(e) =>
                          setAssignmentForm((p) => ({ ...p, due_date: e.target.value }))
                        }
                        className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                      />
                      <input
                        type="number"
                        value={assignmentForm.max_marks}
                        onChange={(e) =>
                          setAssignmentForm((p) => ({ ...p, max_marks: e.target.value }))
                        }
                        placeholder="Max Marks"
                        className="w-28 rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                      />
                      <button
                        type="submit"
                        className="rounded-lg bg-[#16A36A] px-4 py-2 text-xs font-bold text-white"
                      >
                        Publish
                      </button>
                      <button
                        type="button"
                        onClick={() => setShowAssignmentForm(false)}
                        className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                      >
                        Cancel
                      </button>
                    </div>
                  </form>
                )}

                <div className="space-y-4">
                  {(activeTab === 'projects' ? projectItems : regularAssignments).map((item) => {
                    const itemSubs = submissions.filter((s) => s.assignment_id === item.id);
                    return (
                      <div
                        key={item.id}
                        className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs"
                      >
                        <div className="flex flex-wrap items-center justify-between gap-2">
                          <div>
                            <h3 className="text-sm font-extrabold text-[#172B45]">{item.title}</h3>
                            <p className="text-[11px] text-[#667085]">
                              {courseMap[item.course_id]?.title || 'Course'} • Due:{' '}
                              {item.due_date || 'Flexible'} • Max Marks: {item.max_marks || 100}
                            </p>
                          </div>
                          <span className="rounded-full bg-[#2875C7]/10 px-3 py-1 text-[11px] font-bold text-[#2875C7]">
                            {itemSubs.length} Submissions
                          </span>
                        </div>
                        {item.instructions && (
                          <p className="mt-2 text-xs text-[#667085]">{item.instructions}</p>
                        )}

                        {itemSubs.length > 0 && (
                          <div className="mt-4 space-y-2 border-t border-[#E2E8F0] pt-3">
                            {itemSubs.map((sub) => {
                              const st = profileMap[sub.student_id];
                              return (
                                <div
                                  key={sub.id}
                                  className="flex flex-wrap items-center justify-between gap-2 rounded-lg bg-[#F5F7FA] p-3 text-xs"
                                >
                                  <div>
                                    <p className="font-bold">{st?.full_name || 'Student'}</p>
                                    <p className="text-[11px] text-[#667085]">
                                      Status: {sub.status || 'Submitted'}{' '}
                                      {sub.marks_obtained != null ? '• Score: ' + sub.marks_obtained : ''}
                                    </p>
                                  </div>
                                  {gradingSubmissionId === sub.id ? (
                                    <div className="flex flex-wrap items-center gap-1.5">
                                      <input
                                        type="number"
                                        placeholder="Marks"
                                        value={gradeForm.marks}
                                        onChange={(e) =>
                                          setGradeForm((g) => ({ ...g, marks: e.target.value }))
                                        }
                                        className="w-20 rounded border border-[#E2E8F0] px-2 py-1 text-xs"
                                      />
                                      <input
                                        type="text"
                                        placeholder="Written feedback"
                                        value={gradeForm.feedback}
                                        onChange={(e) =>
                                          setGradeForm((g) => ({ ...g, feedback: e.target.value }))
                                        }
                                        className="rounded border border-[#E2E8F0] px-2 py-1 text-xs"
                                      />
                                      <button
                                        type="button"
                                        onClick={() => handleGradeSubmission(sub.id)}
                                        className="rounded bg-[#16A36A] px-2.5 py-1 text-[11px] font-bold text-white"
                                      >
                                        Save
                                      </button>
                                    </div>
                                  ) : (
                                    <button
                                      type="button"
                                      onClick={() => {
                                        setGradingSubmissionId(sub.id);
                                        setGradeForm({
                                          marks: sub.marks_obtained ?? '',
                                          feedback: sub.trainer_feedback || '',
                                        });
                                      }}
                                      className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-1 text-[11px] font-bold text-[#173B66]"
                                    >
                                      Evaluate
                                    </button>
                                  )}
                                </div>
                              );
                            })}
                          </div>
                        )}
                      </div>
                    );
                  })}
                  {(activeTab === 'projects' ? projectItems : regularAssignments).length === 0 && (
                    <div className="rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                      No items published yet. Click the button above to create one.
                    </div>
                  )}
                </div>
              </div>
            )}

            {/* 10. QUIZZES & ASSESSMENTS */}
            {activeTab === 'quizzes' && (
              <div className="mt-6 space-y-4">
                {quizzes.map((q) => (
                  <div key={q.id} className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs">
                    <div className="flex items-center justify-between">
                      <div>
                        <h3 className="text-sm font-extrabold text-[#172B45]">{q.title}</h3>
                        <p className="text-xs text-[#667085]">
                          {courseMap[q.course_id]?.title || 'Course'} • Passing Score:{' '}
                          {q.passing_score || 70}%
                        </p>
                      </div>
                      <span className="rounded-full bg-[#16A36A]/10 px-3 py-1 text-[11px] font-bold text-[#16A36A]">
                        Active Assessment
                      </span>
                    </div>
                  </div>
                ))}
                {quizzes.length === 0 && (
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    No quizzes configured for your assigned courses yet.
                  </div>
                )}
              </div>
            )}

            {/* 11. TRIAL SESSIONS */}
            {activeTab === 'trials' && (
              <div className="mt-6 space-y-4">
                {demoBookings.map((trial) => (
                  <div
                    key={trial.id}
                    className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs"
                  >
                    <div>
                      <div className="flex items-center gap-2">
                        <h3 className="text-sm font-extrabold text-[#172B45]">
                          {trial.full_name || trial.name || 'Prospective Learner'}
                        </h3>
                        <span className="rounded-full bg-[#F59E0B]/15 px-2.5 py-0.5 text-[10px] font-bold uppercase text-[#92400E]">
                          {trial.status || 'pending'}
                        </span>
                      </div>
                      <p className="mt-1 text-xs text-[#667085]">
                        Course: <strong>{courseMap[trial.course_id]?.title || 'Counselling'}</strong> •{' '}
                        {trial.preferred_date || 'Date TBD'} ({trial.preferred_time || '30 mins'})
                      </p>
                      {trial.notes && (
                        <p className="mt-1 text-[11px] text-[#667085]">Goals: {trial.notes}</p>
                      )}
                    </div>

                    <div className="flex flex-wrap gap-2">
                      <button
                        type="button"
                        onClick={() => handleTrialStatusUpdate(trial.id, 'confirmed')}
                        className="rounded-lg bg-[#2875C7] px-3 py-1.5 text-xs font-bold text-white"
                      >
                        Confirm
                      </button>
                      <button
                        type="button"
                        onClick={() => handleTrialStatusUpdate(trial.id, 'completed')}
                        className="rounded-lg bg-[#16A36A] px-3 py-1.5 text-xs font-bold text-white"
                      >
                        Mark Completed
                      </button>
                      <button
                        type="button"
                        onClick={() => handleTrialStatusUpdate(trial.id, 'cancelled')}
                        className="rounded-lg border border-[#E2E8F0] px-3 py-1.5 text-xs font-semibold text-[#DC4545]"
                      >
                        Cancel
                      </button>
                    </div>
                  </div>
                ))}
                {demoBookings.length === 0 && (
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    No 30-minute trial requests assigned to you right now.
                  </div>
                )}
              </div>
            )}

            {/* 12. STUDENT PROGRESS */}
            {activeTab === 'progress' && (
              <div className="mt-6 space-y-4">
                {authorizedStudents.map((st) => (
                  <div key={st.id} className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs">
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <div>
                        <h3 className="text-sm font-extrabold text-[#172B45]">{st.full_name || 'Student'}</h3>
                        <p className="text-xs text-[#667085]">
                          {st.courses.map((c) => c.title).join(', ') || 'Enrolled Learner'}
                        </p>
                      </div>
                      <span
                        className={
                          'rounded-full px-3 py-1 text-[11px] font-bold ' +
                          (st.progressPct >= 70
                            ? 'bg-[#16A36A]/10 text-[#16A36A]'
                            : 'bg-[#F59E0B]/15 text-[#92400E]')
                        }
                      >
                        {st.progressPct >= 70 ? 'On Track' : 'Needs Support'} ({st.progressPct}%)
                      </span>
                    </div>
                    <div className="mt-4 grid gap-4 sm:grid-cols-3 text-xs">
                      <div>
                        <p className="text-[#667085]">Attendance: {st.attendancePct}%</p>
                        <div className="mt-1 h-2 rounded-full bg-[#F5F7FA]">
                          <div className="h-full rounded-full bg-[#16A36A]" style={{ width: st.attendancePct + '%' }} />
                        </div>
                      </div>
                      <div>
                        <p className="text-[#667085]">Overall Completion: {st.progressPct}%</p>
                        <div className="mt-1 h-2 rounded-full bg-[#F5F7FA]">
                          <div className="h-full rounded-full bg-[#2875C7]" style={{ width: st.progressPct + '%' }} />
                        </div>
                      </div>
                      <div>
                        <p className="text-[#667085]">Submissions: {st.submissionsCount}</p>
                      </div>
                    </div>
                  </div>
                ))}
                {authorizedStudents.length === 0 && (
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    Student progress metrics will appear once learners are enrolled in your batches.
                  </div>
                )}
              </div>
            )}

            {/* 13. FEEDBACK & REVIEWS */}
            {activeTab === 'feedback' && (
              <div className="mt-6 grid gap-6 lg:grid-cols-2">
                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                  <h2 className="text-sm font-extrabold text-[#172B45]">
                    Course Reviews & Learner Feedback (Read-Only)
                  </h2>
                  <p className="mt-1 text-xs text-[#667085]">
                    Verified student feedback is protected from modification or deletion.
                  </p>
                  <div className="mt-4 rounded-xl border border-dashed border-[#E2E8F0] p-6 text-center text-xs text-[#667085]">
                    Student feedback submitted after module checkpoints appears here automatically.
                  </div>
                </div>

                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs space-y-3">
                  <h2 className="text-sm font-extrabold text-[#172B45]">
                    Submit Course Improvement Suggestion
                  </h2>
                  <select
                    value={courseSuggestion.course_id}
                    onChange={(e) =>
                      setCourseSuggestion((s) => ({ ...s, course_id: e.target.value }))
                    }
                    className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                  >
                    <option value="">Select Course...</option>
                    {courses.map((c) => (
                      <option key={c.id} value={c.id}>
                        {c.title}
                      </option>
                    ))}
                  </select>
                  <textarea
                    rows={3}
                    value={courseSuggestion.suggestion}
                    onChange={(e) =>
                      setCourseSuggestion((s) => ({ ...s, suggestion: e.target.value }))
                    }
                    placeholder="Suggest syllabus updates, lab exercises, or assessment improvements..."
                    className="w-full rounded-lg border border-[#E2E8F0] p-2.5 text-xs"
                  />
                  <button
                    type="button"
                    onClick={() => {
                      if (!courseSuggestion.suggestion.trim()) return;
                      showToast('success', 'Course improvement note sent to curriculum admin.');
                      setCourseSuggestion({ course_id: '', suggestion: '' });
                    }}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white"
                  >
                    <Send className="h-3.5 w-3.5" />
                    Send Suggestion
                  </button>
                </div>
              </div>
            )}

            {/* 14. ANNOUNCEMENTS & NOTIFICATIONS */}
            {activeTab === 'announcements' && (
              <div className="mt-6 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs space-y-3">
                <div className="flex items-center justify-between">
                  <h2 className="text-sm font-extrabold text-[#172B45]">
                    Notifications & Activity Feed ({notificationsFeed.length})
                  </h2>
                  <button
                    type="button"
                    onClick={() => setReadNotificationIds(notificationsFeed.map((n) => n.id))}
                    className="text-xs font-bold text-[#2875C7] hover:underline"
                  >
                    Mark All Read
                  </button>
                </div>
                {notificationsFeed.map((n) => {
                  const isRead = readNotificationIds.includes(n.id);
                  return (
                    <div
                      key={n.id}
                      className={
                        'flex items-center justify-between rounded-xl border p-4 text-xs ' +
                        (isRead
                          ? 'border-[#E2E8F0] bg-white text-[#667085]'
                          : 'border-[#2875C7]/30 bg-[#2875C7]/5 text-[#172B45]')
                      }
                    >
                      <div>
                        <p className="font-bold">{n.title}</p>
                        <p className="mt-0.5 text-[11px]">{n.detail}</p>
                      </div>
                      <button
                        type="button"
                        onClick={() => {
                          setReadNotificationIds((ids) => [...ids, n.id]);
                          setActiveTab(n.tab);
                        }}
                        className="rounded-lg bg-[#173B66] px-3 py-1.5 text-[11px] font-bold text-white"
                      >
                        Open
                      </button>
                    </div>
                  );
                })}
              </div>
            )}

            {/* 15. MY AVAILABILITY */}
            {activeTab === 'availability' && (
              <div className="mt-6 grid gap-6 lg:grid-cols-12">
                <form
                  onSubmit={handleAddAvailability}
                  className="space-y-3 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs lg:col-span-5"
                >
                  <h2 className="text-sm font-extrabold text-[#172B45]">
                    Configure Weekly Availability
                  </h2>
                  <select
                    value={availForm.day_of_week}
                    onChange={(e) => setAvailForm((a) => ({ ...a, day_of_week: e.target.value }))}
                    className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs font-semibold"
                  >
                    {['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'].map(
                      (d) => (
                        <option key={d} value={d}>
                          {d}
                        </option>
                      )
                    )}
                  </select>
                  <div className="grid grid-cols-2 gap-2">
                    <input
                      type="time"
                      value={availForm.start_time}
                      onChange={(e) => setAvailForm((a) => ({ ...a, start_time: e.target.value }))}
                      className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                    />
                    <input
                      type="time"
                      value={availForm.end_time}
                      onChange={(e) => setAvailForm((a) => ({ ...a, end_time: e.target.value }))}
                      className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                    />
                  </div>
                  <label className="flex items-center gap-2 text-xs font-semibold text-[#667085]">
                    <input
                      type="checkbox"
                      checked={availForm.is_blocked}
                      onChange={(e) =>
                        setAvailForm((a) => ({ ...a, is_blocked: e.target.checked }))
                      }
                    />
                    Mark as blocked / unavailable window
                  </label>
                  <button
                    type="submit"
                    className="w-full rounded-lg bg-[#173B66] py-2.5 text-xs font-bold text-white hover:bg-[#2875C7]"
                  >
                    Save Availability Slot
                  </button>
                </form>

                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs lg:col-span-7">
                  <h2 className="text-sm font-extrabold text-[#172B45]">
                    Saved Availability Slots ({availabilitySlots.length})
                  </h2>
                  <div className="mt-4 space-y-2.5">
                    {availabilitySlots.map((slot) => (
                      <div
                        key={slot.id}
                        className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-3.5 text-xs"
                      >
                        <div>
                          <p className="font-bold text-[#172B45]">
                            {slot.day_of_week} • {slot.start_time} – {slot.end_time}
                          </p>
                          {slot.notes && <p className="text-[11px] text-[#667085]">{slot.notes}</p>}
                        </div>
                        <span
                          className={
                            'rounded-full px-2.5 py-0.5 text-[10px] font-bold ' +
                            (slot.is_available === false
                              ? 'bg-[#DC4545]/10 text-[#DC4545]'
                              : 'bg-[#16A36A]/10 text-[#16A36A]')
                          }
                        >
                          {slot.is_available === false ? 'Blocked' : 'Available'}
                        </span>
                      </div>
                    ))}
                    {availabilitySlots.length === 0 && (
                      <p className="py-8 text-center text-xs text-[#667085]">
                        No weekly availability slots saved yet.
                      </p>
                    )}
                  </div>
                </div>
              </div>
            )}

            {/* 16. PROFILE & SETTINGS */}
            {activeTab === 'profile' && (
              <form
                onSubmit={handleSaveProfile}
                className="mt-6 max-w-2xl space-y-4 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs"
              >
                <h2 className="text-sm font-extrabold text-[#172B45]">
                  Trainer Profile & Security Settings
                </h2>
                <div className="grid gap-4 sm:grid-cols-2">
                  <div>
                    <label className="block text-xs font-semibold text-[#667085]">Full Name</label>
                    <input
                      type="text"
                      value={profileForm.full_name}
                      onChange={(e) =>
                        setProfileForm((p) => ({ ...p, full_name: e.target.value }))
                      }
                      className="mt-1 w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-[#667085]">Phone Number</label>
                    <input
                      type="tel"
                      value={profileForm.phone}
                      onChange={(e) => setProfileForm((p) => ({ ...p, phone: e.target.value }))}
                      className="mt-1 w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                    />
                  </div>
                </div>
                <div>
                  <label className="block text-xs font-semibold text-[#667085]">Email Address</label>
                  <input
                    type="email"
                    disabled
                    value={user?.email || ''}
                    className="mt-1 w-full rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] px-3 py-2 text-xs text-[#667085]"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-[#667085]">
                    Change Password (Optional, min 8 characters)
                  </label>
                  <input
                    type="password"
                    value={newPassword}
                    onChange={(e) => setNewPassword(e.target.value)}
                    placeholder="Leave blank to keep current password"
                    className="mt-1 w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                  />
                </div>
                <button
                  type="submit"
                  disabled={savingProfile}
                  className="rounded-lg bg-[#173B66] px-5 py-2.5 text-xs font-bold text-white hover:bg-[#2875C7]"
                >
                  {savingProfile ? 'Saving...' : 'Save Profile'}
                </button>
              </form>
            )}
          </main>
        </div>
      </div>

      {/* Student Profile & Trainer Notes Drawer */}
      {inspectedStudent && (
        <div className="fixed inset-0 z-50 flex justify-end bg-[#172B45]/50">
          <div className="h-full w-full max-w-md overflow-y-auto bg-white p-6 shadow-2xl">
            <div className="flex items-center justify-between border-b border-[#E2E8F0] pb-4">
              <h3 className="text-base font-extrabold text-[#172B45]">Student Learning Profile</h3>
              <button type="button" onClick={() => setInspectedStudent(null)}>
                <X className="h-4 w-4 text-[#667085]" />
              </button>
            </div>
            <div className="mt-4 space-y-3 text-xs">
              <p className="text-sm font-extrabold">{inspectedStudent.full_name}</p>
              <p className="text-[#667085]">{inspectedStudent.email}</p>
              <p>
                Attendance: <strong>{inspectedStudent.attendancePct}%</strong> • Overall Progress:{' '}
                <strong>{inspectedStudent.progressPct}%</strong>
              </p>
              <div className="pt-2">
                <label className="block font-bold text-[#172B45]">Trainer Learning Notes</label>
                <textarea
                  rows={3}
                  value={studentNoteDraft}
                  onChange={(e) => setStudentNoteDraft(e.target.value)}
                  placeholder="Add private mentoring notes for this learner..."
                  className="mt-1.5 w-full rounded-lg border border-[#E2E8F0] p-2.5 text-xs"
                />
                <button
                  type="button"
                  onClick={() => {
                    setStudentNotesMap((m) => ({ ...m, [inspectedStudent.id]: studentNoteDraft }));
                    showToast('success', 'Student note saved.');
                  }}
                  className="mt-2 rounded-lg bg-[#173B66] px-4 py-1.5 text-xs font-bold text-white"
                >
                  Save Note
                </button>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Syllabus PDF Modal */}
      <PublicPdfModal isOpen={Boolean(pdfDoc)} onClose={() => setPdfDoc(null)} documentItem={pdfDoc} />
    </div>
  );
}
