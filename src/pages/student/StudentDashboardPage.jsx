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
  Download,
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
  PlayCircle,
  RefreshCw,
  Search,
  Send,
  Settings,
  Sparkles,
  Star,
  UserCheck,
  Video,
  X,
} from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { useAuth } from '../../context/AuthContext';
import { TRAINING_MODE_SHORT_LABELS } from '../../lib/pricing';
import CourseArtwork from '../../components/courses/CourseArtwork';
import PublicPdfModal from '../../components/courses/PublicPdfModal';

const STUDENT_NAV = [
  { id: 'overview', label: 'Dashboard Overview', icon: LayoutDashboard, group: 'LEARNING' },
  { id: 'courses', label: 'My Courses', icon: BookOpen, group: 'LEARNING' },
  { id: 'course_player', label: 'Course Learning Page', icon: Layers, group: 'LEARNING' },
  { id: 'live', label: 'Live Classes', icon: Video, group: 'SESSIONS' },
  { id: 'schedule', label: 'Class Schedule', icon: CalendarIcon, group: 'SESSIONS' },
  { id: 'materials', label: 'Course Materials', icon: FileText, group: 'RESOURCES' },
  { id: 'recordings', label: 'Class Recordings', icon: PlayCircle, group: 'RESOURCES' },
  { id: 'assignments', label: 'Assignments', icon: ClipboardCheck, group: 'COURSEWORK' },
  { id: 'projects', label: 'Projects', icon: FileCode2, group: 'COURSEWORK' },
  { id: 'quizzes', label: 'Quizzes & Assessments', icon: FileQuestion, group: 'COURSEWORK' },
  { id: 'progress', label: 'My Progress', icon: BarChart3, group: 'PERFORMANCE' },
  { id: 'attendance', label: 'Attendance', icon: UserCheck, group: 'PERFORMANCE' },
  { id: 'certificates', label: 'Certificates', icon: Award, group: 'PERFORMANCE' },
  { id: 'trainers', label: 'Trainer Information', icon: GraduationCap, group: 'COMMUNITY' },
  { id: 'trial', label: 'Book Free Trial', icon: Sparkles, group: 'COMMUNITY' },
  { id: 'announcements', label: 'Announcements', icon: Bell, group: 'COMMUNITY' },
  { id: 'feedback', label: 'Feedback & Reviews', icon: Star, group: 'SUPPORT' },
  { id: 'support', label: 'Support & Help', icon: HelpCircle, group: 'SUPPORT' },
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

export default function StudentDashboardPage() {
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
  const [pdfDoc, setPdfDoc] = useState(null);

  // Database records
  const [allCatalogCourses, setAllCatalogCourses] = useState([]);
  const [enrolledCourses, setEnrolledCourses] = useState([]);
  const [enrollments, setEnrollments] = useState([]);
  const [batches, setBatches] = useState([]);
  const [courseDocs, setCourseDocs] = useState([]);
  const [recordings, setRecordings] = useState([]);
  const [assignments, setAssignments] = useState([]);
  const [submissions, setSubmissions] = useState([]);
  const [quizzes, setQuizzes] = useState([]);
  const [attendanceRecords, setAttendanceRecords] = useState([]);
  const [certificates, setCertificates] = useState([]);
  const [profilesList, setProfilesList] = useState([]);
  const [demoBookings, setDemoBookings] = useState([]);
  const [availabilitySlots, setAvailabilitySlots] = useState([]);
  const [supportTickets, setSupportTickets] = useState([]);
  const [announcementsList, setAnnouncementsList] = useState([]);

  // Course Learning Page state
  const [activeCourseId, setActiveCourseId] = useState('');
  const [expandedModuleIdx, setExpandedModuleIdx] = useState(0);
  const [completedLessons, setCompletedLessons] = useState([]);

  // Schedule & Calendar state
  const [calendarView, setCalendarView] = useState('month');
  const [calMonth, setCalMonth] = useState(() => {
    const now = new Date();
    return new Date(now.getFullYear(), now.getMonth(), 1);
  });
  const [selectedDateStr, setSelectedDateStr] = useState(() => toISODate(new Date()));

  // Materials & Recordings filters
  const [materialSearch, setMaterialSearch] = useState('');
  const [materialCourseFilter, setMaterialCourseFilter] = useState('all');
  const [recordingSearch, setRecordingSearch] = useState('');
  const [recordingCourseFilter, setRecordingCourseFilter] = useState('all');

  // Assignment / Project submission state
  const [submittingAssignmentId, setSubmittingAssignmentId] = useState('');
  const [submissionForm, setSubmissionForm] = useState({ file_url: '', comments: '' });
  const [submittingWork, setSubmittingWork] = useState(false);

  // Interactive Quiz Player state
  const [activeQuiz, setActiveQuiz] = useState(null);
  const [quizQuestionIdx, setQuizQuestionIdx] = useState(0);
  const [quizAnswers, setQuizAnswers] = useState({});
  const [confirmQuizSubmit, setConfirmQuizSubmit] = useState(false);
  const [quizResult, setQuizResult] = useState(null);

  // 5-Step Trial Booking Wizard state
  const [trialStep, setTrialStep] = useState(1);
  const [trialBookingForm, setTrialBookingForm] = useState({
    course_id: '',
    preferred_date: toISODate(new Date(Date.now() + 86400000)),
    preferred_time: '',
    notes: '',
  });
  const [submittingTrial, setSubmittingTrial] = useState(false);
  const [confirmedTrialRecord, setConfirmedTrialRecord] = useState(null);

  // Notifications read state
  const [readNotifs, setReadNotifs] = useState([]);

  // Feedback form state
  const [feedbackForm, setFeedbackForm] = useState({
    course_id: '',
    category: 'Overall Experience',
    rating: 5,
    comment: '',
  });
  const [submittedFeedbacks, setSubmittedFeedbacks] = useState([]);

  // Support ticket state
  const [ticketForm, setTicketForm] = useState({
    category: 'Course-related query',
    subject: '',
    message: '',
  });
  const [submittingTicket, setSubmittingTicket] = useState(false);

  // Profile & Settings state
  const [profileForm, setProfileForm] = useState({
    full_name: '',
    phone: '',
  });
  const [newPassword, setNewPassword] = useState('');
  const [notifPrefs, setNotifPrefs] = useState({
    classReminders: true,
    assignmentAlerts: true,
    materialUploads: true,
  });
  const [savingProfile, setSavingProfile] = useState(false);

  const showToast = (type, text) => {
    setToast({ type, text });
    setTimeout(() => setToast({ type: '', text: '' }), 4500);
  };

  useEffect(() => {
    if (profile) {
      setProfileForm({
        full_name: profile.full_name || '',
        phone: profile.phone || '',
      });
    }
  }, [profile]);

  const fetchStudentData = useCallback(async () => {
    if (!supabase || !user) {
      setLoading(false);
      return;
    }
    setLoading(true);
    try {
      const [
        coursesRes,
        enrollmentsRes,
        batchEnrollRes,
        batchesRes,
        docsRes,
        recRes,
        assignmentsRes,
        submissionsRes,
        quizzesRes,
        attRes,
        certRes,
        profilesRes,
        demosRes,
        availRes,
        ticketsRes,
        annRes,
      ] = await Promise.all([
        supabase.from('courses').select('*, pricing:course_pricing(*)').order('created_at', { ascending: false }),
        supabase.from('enrollments').select('*').order('created_at', { ascending: false }),
        supabase.from('batch_enrollments').select('*'),
        supabase.from('batches').select('*').order('created_at', { ascending: false }),
        supabase.from('course_documents').select('*').order('created_at', { ascending: false }),
        supabase.from('class_recordings').select('*').order('created_at', { ascending: false }),
        supabase.from('assignments').select('*').order('created_at', { ascending: false }),
        supabase.from('assignment_submissions').select('*').order('created_at', { ascending: false }),
        supabase.from('quizzes').select('*').order('created_at', { ascending: false }),
        supabase.from('attendance').select('*').order('session_date', { ascending: false }),
        supabase.from('certificates').select('*').order('created_at', { ascending: false }),
        supabase.from('profiles').select('id, full_name, role, bio, skills, experience_years, avatar_url'),
        supabase.from('demo_bookings').select('*').order('created_at', { ascending: false }),
        supabase.from('trainer_availability').select('*'),
        supabase.from('contact_enquiries').select('*').order('created_at', { ascending: false }),
        supabase.from('announcements').select('*').order('created_at', { ascending: false }),
      ]);

      const catalog = coursesRes.data || [];
      setAllCatalogCourses(catalog);

      // Filter strictly to this student's enrollments & batch links
      const myEnrollments = (enrollmentsRes.data || []).filter(
        (e) =>
          e.student_id === user.id ||
          e.user_id === user.id ||
          (user.email && e.email === user.email)
      );
      const myBatchLinks = (batchEnrollRes.data || []).filter(
        (be) => be.student_id === user.id || be.user_id === user.id
      );
      const myBatchIds = new Set(myBatchLinks.map((be) => be.batch_id));
      const allBatches = batchesRes.data || [];
      const myBatches = isAdmin
        ? allBatches
        : allBatches.filter(
            (b) => myBatchIds.has(b.id) || myEnrollments.some((e) => e.course_id === b.course_id)
          );

      const enrolledCourseIds = new Set([
        ...myEnrollments.map((e) => e.course_id),
        ...myBatches.map((b) => b.course_id),
      ]);

      const myCourses = isAdmin
        ? catalog
        : catalog.filter((c) => enrolledCourseIds.has(c.id));
      const allowedIds = new Set(myCourses.map((c) => c.id));

      setEnrollments(myEnrollments);
      setEnrolledCourses(myCourses);
      if (myCourses.length > 0 && !activeCourseId) {
        setActiveCourseId(myCourses[0].id);
      }

      setBatches(myBatches);
      setCourseDocs((docsRes.data || []).filter((d) => allowedIds.has(d.course_id)));
      setRecordings((recRes.data || []).filter((r) => allowedIds.has(r.course_id)));
      setAssignments((assignmentsRes.data || []).filter((a) => allowedIds.has(a.course_id)));
      setSubmissions(
        (submissionsRes.data || []).filter((s) => s.student_id === user.id || s.user_id === user.id)
      );
      setQuizzes((quizzesRes.data || []).filter((q) => allowedIds.has(q.course_id)));
      setAttendanceRecords(
        (attRes.data || []).filter((r) => r.student_id === user.id || r.user_id === user.id)
      );
      setCertificates(
        (certRes.data || []).filter((c) => c.student_id === user.id || c.user_id === user.id)
      );
      setProfilesList(profilesRes.data || []);
      setDemoBookings(
        (demosRes.data || []).filter(
          (d) =>
            d.student_id === user.id ||
            d.user_id === user.id ||
            (user.email && d.email === user.email)
        )
      );
      setAvailabilitySlots(availRes.data || []);
      setSupportTickets(
        (ticketsRes.data || []).filter(
          (t) => t.user_id === user.id || (user.email && t.email === user.email)
        )
      );
      setAnnouncementsList(annRes.data || []);
    } catch (err) {
      showToast('error', err.message || 'Unable to load student workspace.');
    } finally {
      setLoading(false);
    }
  }, [user, isAdmin, activeCourseId]);

  useEffect(() => {
    fetchStudentData();
  }, [fetchStudentData]);

  // Lookup maps
  const courseMap = useMemo(() => {
    const m = {};
    allCatalogCourses.forEach((c) => {
      m[c.id] = c;
    });
    return m;
  }, [allCatalogCourses]);

  const trainerMap = useMemo(() => {
    const m = {};
    profilesList.forEach((p) => {
      m[p.id] = p;
    });
    return m;
  }, [profilesList]);

  // Split assignments vs practical projects
  const regularAssignments = useMemo(
    () => assignments.filter((a) => !a.is_project && !(a.title || '').toLowerCase().startsWith('project')),
    [assignments]
  );

  const projectItems = useMemo(
    () => assignments.filter((a) => a.is_project || (a.title || '').toLowerCase().startsWith('project')),
    [assignments]
  );

  // Derived metrics
  const pendingAssignments = useMemo(() => {
    const subSet = new Set(submissions.map((s) => s.assignment_id));
    return regularAssignments.filter((a) => !subSet.has(a.id));
  }, [regularAssignments, submissions]);

  const completedProjectsCount = useMemo(() => {
    const subSet = new Set(submissions.map((s) => s.assignment_id));
    return projectItems.filter((p) => subSet.has(p.id)).length;
  }, [projectItems, submissions]);

  const overallAttendancePct = useMemo(() => {
    if (attendanceRecords.length === 0) return 100;
    const attended = attendanceRecords.filter(
      (r) => r.status === 'present' || r.status === 'late'
    ).length;
    return Math.round((attended / attendanceRecords.length) * 100);
  }, [attendanceRecords]);

  const overallProgressPct = useMemo(() => {
    if (enrolledCourses.length === 0) return 0;
    const totalTasks = Math.max(1, assignments.length + attendanceRecords.length);
    const doneTasks = submissions.length + attendanceRecords.filter((r) => r.status === 'present').length;
    return Math.min(100, Math.max(15, Math.round((doneTasks / totalTasks) * 100)));
  }, [enrolledCourses.length, assignments.length, attendanceRecords, submissions.length]);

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
      const crs = courseMap[b.course_id];
      const tr = trainerMap[b.trainer_id || crs?.trainer_id];
      const dayIndices = parseScheduleDays(b.schedule_days);
      const startObj = b.start_date ? new Date(b.start_date + 'T00:00:00') : null;

      for (let d = 1; d <= daysInMonth; d++) {
        const cur = new Date(year, month, d);
        if (startObj && cur < startObj) continue;
        if (dayIndices.includes(cur.getDay())) {
          addEvt(toISODate(cur), {
            id: 'class-' + b.id + '-' + d,
            title: (crs?.title || 'Live Class') + ' (' + (b.batch_code || 'Batch') + ')',
            courseName: crs?.title || 'Course',
            time: b.time_slot || 'Scheduled Class',
            trainerName: tr?.full_name || 'Assigned Trainer',
            type: 'Live Class',
            meetingUrl: b.meeting_url || crs?.meeting_url || '',
            badgeClass: 'bg-[#2875C7]/10 text-[#2875C7] border-[#2875C7]/25',
          });
        }
      }
    });

    assignments.forEach((a) => {
      if (!a.due_date) return;
      const crs = courseMap[a.course_id];
      addEvt(a.due_date.slice(0, 10), {
        id: 'due-' + a.id,
        title: 'Due: ' + a.title,
        courseName: crs?.title || 'Course',
        time: '11:59 PM',
        trainerName: trainerMap[crs?.trainer_id]?.full_name || 'Instructor',
        type: a.is_project ? 'Project Deadline' : 'Assignment Deadline',
        badgeClass: 'bg-[#DC4545]/10 text-[#DC4545] border-[#DC4545]/25',
      });
    });

    demoBookings.forEach((d) => {
      const dateKey = (d.preferred_date || '').slice(0, 10);
      if (!dateKey) return;
      const crs = courseMap[d.course_id];
      addEvt(dateKey, {
        id: 'trial-' + d.id,
        title: '30-Min Trial: ' + (crs?.title || 'Counselling'),
        courseName: crs?.title || 'Trial Session',
        time: d.preferred_time || '30 mins',
        trainerName: trainerMap[d.trainer_id]?.full_name || 'HikeAxis Mentor',
        type: 'Trial Session (' + (d.status || 'pending') + ')',
        meetingUrl: d.meeting_url || '',
        badgeClass: 'bg-[#F59E0B]/15 text-[#92400E] border-[#F59E0B]/35',
      });
    });

    return map;
  }, [batches, assignments, demoBookings, calMonth, courseMap, trainerMap]);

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
  const todaysClasses = calendarEventsByDate[todayStr] || [];
  const selectedDayEvents = calendarEventsByDate[selectedDateStr] || [];

  // Notifications feed
  const notificationsFeed = useMemo(() => {
    const list = [];
    announcementsList.slice(0, 4).forEach((ann) => {
      list.push({
        id: 'ann-' + ann.id,
        title: ann.title || 'Announcement',
        detail: ann.message || ann.content || '',
        tab: 'announcements',
      });
    });
    courseDocs.slice(0, 3).forEach((doc) => {
      list.push({
        id: 'doc-' + doc.id,
        title: 'New Study Material: ' + doc.title,
        detail: courseMap[doc.course_id]?.title || 'Course Resource',
        tab: 'materials',
      });
    });
    pendingAssignments.slice(0, 3).forEach((a) => {
      list.push({
        id: 'asg-' + a.id,
        title: 'Pending Assignment: ' + a.title,
        detail: 'Due ' + (a.due_date || 'soon'),
        tab: 'assignments',
      });
    });
    return list;
  }, [announcementsList, courseDocs, pendingAssignments, courseMap]);

  const unreadNotifCount = notificationsFeed.filter((n) => !readNotifs.includes(n.id)).length;

  // Handlers
  const handleSubmitAssignment = async (assignmentId) => {
    if (!supabase || !user || !submissionForm.file_url.trim()) {
      showToast('error', 'Please provide a valid file link or project URL.');
      return;
    }
    setSubmittingWork(true);
    try {
      const { error } = await supabase.from('assignment_submissions').upsert(
        {
          assignment_id: assignmentId,
          student_id: user.id,
          submission_url: submissionForm.file_url.trim(),
          student_comments: submissionForm.comments.trim(),
          status: 'submitted',
          submitted_at: new Date().toISOString(),
        },
        { onConflict: 'assignment_id,student_id' }
      );
      if (error) throw error;
      showToast('success', 'Work submitted successfully for trainer evaluation.');
      setSubmittingAssignmentId('');
      setSubmissionForm({ file_url: '', comments: '' });
      fetchStudentData();
    } catch (err) {
      showToast('error', err.message || 'Unable to submit assignment.');
    } finally {
      setSubmittingWork(false);
    }
  };

  // Available time slots for Step 3 of Trial Booking
  const availableTrialSlots = useMemo(() => {
    const selectedCourse = courseMap[trialBookingForm.course_id];
    const targetTrainerId = selectedCourse?.trainer_id;
    const dayName = new Date(trialBookingForm.preferred_date + 'T00:00:00').toLocaleDateString(
      'en-US',
      { weekday: 'long' }
    );

    const matchingSlots = availabilitySlots.filter(
      (s) =>
        s.is_available !== false &&
        (!targetTrainerId || s.trainer_id === targetTrainerId) &&
        (!s.day_of_week || s.day_of_week.toLowerCase() === dayName.toLowerCase())
    );

    const bookedTimes = new Set(
      demoBookings
        .filter((d) => d.preferred_date === trialBookingForm.preferred_date && d.status !== 'cancelled')
        .map((d) => d.preferred_time)
    );

    if (matchingSlots.length > 0) {
      return matchingSlots
        .map((s) => s.start_time + ' - ' + s.end_time)
        .filter((slot) => !bookedTimes.has(slot));
    }

    return ['10:00 AM - 10:30 AM IST', '04:00 PM - 04:30 PM IST', '07:30 PM - 08:00 PM IST'].filter(
      (slot) => !bookedTimes.has(slot)
    );
  }, [trialBookingForm.course_id, trialBookingForm.preferred_date, courseMap, availabilitySlots, demoBookings]);

  const handleConfirmTrialBooking = async () => {
    if (!supabase || !user || !trialBookingForm.course_id || !trialBookingForm.preferred_time) {
      showToast('error', 'Please complete course, date, and time slot selection.');
      return;
    }
    setSubmittingTrial(true);
    try {
      const selectedCourse = courseMap[trialBookingForm.course_id];
      const payload = {
        student_id: user.id,
        full_name: profile?.full_name || user.email,
        email: user.email,
        phone: profile?.phone || '',
        course_id: trialBookingForm.course_id,
        trainer_id: selectedCourse?.trainer_id || null,
        preferred_date: trialBookingForm.preferred_date,
        preferred_time: trialBookingForm.preferred_time,
        notes: trialBookingForm.notes,
        status: 'pending',
      };
      const { data, error } = await supabase.from('demo_bookings').insert(payload).select().single();
      if (error) throw error;
      setConfirmedTrialRecord(data || payload);
      setTrialStep(5);
      showToast('success', '30-minute free trial session booked!');
      fetchStudentData();
    } catch (err) {
      showToast('error', err.message || 'Could not complete trial booking.');
    } finally {
      setSubmittingTrial(false);
    }
  };

  const handleSupportSubmit = async (e) => {
    e.preventDefault();
    if (!supabase || !user || !ticketForm.subject.trim() || !ticketForm.message.trim()) {
      showToast('error', 'Please enter both subject and message.');
      return;
    }
    setSubmittingTicket(true);
    try {
      const { error } = await supabase.from('contact_enquiries').insert({
        user_id: user.id,
        full_name: profile?.full_name || user.email,
        email: user.email,
        phone: profile?.phone || '',
        subject: '[' + ticketForm.category + '] ' + ticketForm.subject.trim(),
        message: ticketForm.message.trim(),
        status: 'open',
      });
      if (error) throw error;
      showToast('success', 'Support request submitted. Our team will respond shortly.');
      setTicketForm({ category: 'Course-related query', subject: '', message: '' });
      fetchStudentData();
    } catch (err) {
      showToast('error', err.message || 'Unable to submit support ticket.');
    } finally {
      setSubmittingTicket(false);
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
      showToast('success', 'Profile & preferences saved.');
    } catch (err) {
      showToast('error', err.message || 'Unable to save profile.');
    } finally {
      setSavingProfile(false);
    }
  };

  const handleLogout = async () => {
    await signOut();
    navigate('/');
  };

  // Active course for Course Learning Page
  const activeLearningCourse =
    enrolledCourses.find((c) => c.id === activeCourseId) || enrolledCourses[0] || null;
  const activeCourseModules = useMemo(() => {
    if (!activeLearningCourse) return [];
    if (Array.isArray(activeLearningCourse.syllabus) && activeLearningCourse.syllabus.length > 0) {
      return activeLearningCourse.syllabus;
    }
    return [
      { title: 'Module 1: Foundations & Core Architecture', topics: ['Environment Setup', 'Core Concepts', 'Hands-On Walkthrough'] },
      { title: 'Module 2: Applied Workflows & Tooling', topics: ['Real-World Scenarios', 'Best Practices', 'Guided Lab'] },
      { title: 'Module 3: Capstone Implementation & Review', topics: ['Project 1 Execution', 'Project 2 Delivery', 'Final Assessment'] },
    ];
  }, [activeLearningCourse]);

  // Assigned trainers for student's courses
  const myTrainers = useMemo(() => {
    const ids = new Set();
    enrolledCourses.forEach((c) => {
      if (c.trainer_id) ids.add(c.trainer_id);
    });
    batches.forEach((b) => {
      if (b.trainer_id) ids.add(b.trainer_id);
    });
    return Array.from(ids)
      .map((id) => trainerMap[id])
      .filter(Boolean);
  }, [enrolledCourses, batches, trainerMap]);

  const currentNav = STUDENT_NAV.find((n) => n.id === activeTab) || STUDENT_NAV[0];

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
                <p className="truncate text-[11px] text-blue-200">Student Portal</p>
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

        {['LEARNING', 'SESSIONS', 'RESOURCES', 'COURSEWORK', 'PERFORMANCE', 'COMMUNITY', 'SUPPORT', 'ACCOUNT'].map(
          (grp) => (
            <div key={grp} className="px-2.5 pt-3">
              {!sidebarCollapsed && (
                <p className="px-3 text-[10px] font-bold uppercase tracking-wider text-blue-200/75">
                  {grp}
                </p>
              )}
              <nav className="mt-1 space-y-0.5">
                {STUDENT_NAV.filter((i) => i.group === grp).map((item) => {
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
          )
        )}
      </div>

      <div className="border-t border-white/15 p-3">
        {!sidebarCollapsed ? (
          <div className="rounded-xl bg-[#172B45] p-3">
            <p className="truncate text-xs font-bold text-white">
              {profile?.full_name || 'Student'}
            </p>
            <p className="truncate text-[11px] text-blue-200/80">{user?.email}</p>
            <button
              type="button"
              onClick={handleLogout}
              className="mt-2.5 flex w-full items-center justify-center gap-1.5 rounded-lg bg-[#DC4545]/20 py-1.5 text-[11px] font-semibold text-rose-200 hover:bg-[#DC4545]/35"
            >
              <LogOut className="h-3.5 w-3.5" />
              Logout
            </button>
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
        {/* Desktop Sidebar */}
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

        {/* Right Workspace */}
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
                  Welcome, {profile?.full_name || 'Learner'} •{' '}
                  <span className="text-[#2875C7]">{currentNav.label}</span>
                </h1>
              </div>
            </div>

            <div className="flex items-center gap-2 sm:gap-3">
              <div className="relative hidden md:block w-56">
                <Search className="absolute left-3 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-[#667085]" />
                <input
                  type="text"
                  value={globalSearch}
                  onChange={(e) => setGlobalSearch(e.target.value)}
                  placeholder="Search courses, PDFs..."
                  className="w-full rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] py-1.5 pl-9 pr-3 text-xs text-[#172B45] focus:border-[#2875C7] focus:bg-white focus:outline-none"
                />
              </div>

              <button
                type="button"
                onClick={fetchStudentData}
                title="Refresh data"
                className="rounded-lg border border-[#E2E8F0] bg-white p-2 text-[#172B45] hover:bg-[#F5F7FA]"
              >
                <RefreshCw className={'h-4 w-4 ' + (loading ? 'animate-spin text-[#2875C7]' : '')} />
              </button>

              <button
                type="button"
                onClick={() => setActiveTab('support')}
                title="Help & Support"
                className="hidden sm:inline-flex rounded-lg border border-[#E2E8F0] bg-white p-2 text-[#172B45] hover:bg-[#F5F7FA]"
              >
                <HelpCircle className="h-4 w-4" />
              </button>

              {/* Notifications */}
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
                  {unreadNotifCount > 0 && (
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
                            setReadNotifs((r) => [...r, n.id]);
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
                        <p className="py-4 text-center text-[#667085]">No new notifications.</p>
                      )}
                    </div>
                  </div>
                )}
              </div>

              {/* Profile Menu */}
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
                    {(profile?.full_name || user?.email || 'S').slice(0, 1).toUpperCase()}
                  </span>
                  <span className="hidden sm:inline max-w-[110px] truncate">
                    {profile?.full_name || 'Student'}
                  </span>
                  <ChevronDown className="h-3.5 w-3.5 text-[#667085]" />
                </button>
                {profileMenuOpen && (
                  <div className="absolute right-0 mt-2 w-48 rounded-xl border border-[#E2E8F0] bg-white p-1.5 shadow-lg z-40 text-xs">
                    <button
                      type="button"
                      onClick={() => {
                        setActiveTab('profile');
                        setProfileMenuOpen(false);
                      }}
                      className="flex w-full items-center gap-2 rounded-lg px-3 py-2 text-left font-semibold hover:bg-[#F5F7FA]"
                    >
                      <Settings className="h-3.5 w-3.5 text-[#667085]" />
                      Profile & Settings
                    </button>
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

          {/* Toast */}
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
                { label: 'Enrolled Courses', value: enrolledCourses.length, tab: 'courses', icon: BookOpen, tone: 'text-[#173B66] bg-[#173B66]/10' },
                { label: 'Active Courses', value: enrolledCourses.length, tab: 'course_player', icon: Layers, tone: 'text-[#2875C7] bg-[#2875C7]/10' },
                { label: "Today's Classes", value: todaysClasses.length, tab: 'live', icon: Video, tone: 'text-[#16A36A] bg-[#16A36A]/10' },
                { label: 'Pending Tasks', value: pendingAssignments.length, tab: 'assignments', icon: ClipboardCheck, tone: 'text-[#D97706] bg-[#F59E0B]/15' },
                { label: 'Completed Projects', value: completedProjectsCount, tab: 'projects', icon: FileCode2, tone: 'text-[#173B66] bg-[#173B66]/10' },
                { label: 'Overall Progress', value: overallProgressPct + '%', tab: 'progress', icon: BarChart3, tone: 'text-[#16A36A] bg-[#16A36A]/10' },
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
                {/* Continue Learning Banner */}
                {activeLearningCourse ? (
                  <div className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                    <div>
                      <span className="rounded-full bg-[#2875C7]/10 px-3 py-0.5 text-[11px] font-bold text-[#2875C7]">
                        Continue Learning
                      </span>
                      <h2 className="mt-2 text-lg font-extrabold text-[#172B45]">
                        {activeLearningCourse.title}
                      </h2>
                      <p className="mt-0.5 text-xs text-[#667085]">
                        Duration: {activeLearningCourse.duration_label || 'Self-Paced'} • Progress:{' '}
                        <strong>{overallProgressPct}%</strong>
                      </p>
                    </div>
                    <div className="flex gap-2.5">
                      <button
                        type="button"
                        onClick={() => setActiveTab('course_player')}
                        className="rounded-lg bg-[#173B66] px-4 py-2.5 text-xs font-bold text-white hover:bg-[#2875C7]"
                      >
                        Resume Course Modules →
                      </button>
                      <button
                        type="button"
                        onClick={() => setActiveTab('live')}
                        className="rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] px-4 py-2.5 text-xs font-bold text-[#172B45]"
                      >
                        Live Classes
                      </button>
                    </div>
                  </div>
                ) : (
                  <div className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                    <div>
                      <h2 className="text-base font-extrabold text-[#172B45]">
                        Start Your HikeAxis Learning Journey
                      </h2>
                      <p className="mt-1 text-xs text-[#667085]">
                        Book a free 30-minute trial session or explore our live cohorts.
                      </p>
                    </div>
                    <div className="flex gap-2">
                      <button
                        type="button"
                        onClick={() => setActiveTab('trial')}
                        className="rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white"
                      >
                        Book Free Trial
                      </button>
                      <button
                        type="button"
                        onClick={() => navigate('/courses')}
                        className="rounded-lg border border-[#E2E8F0] px-4 py-2 text-xs font-bold text-[#172B45]"
                      >
                        Browse Catalog
                      </button>
                    </div>
                  </div>
                )}

                <div className="grid gap-6 lg:grid-cols-2">
                  {/* Today's Schedule */}
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                    <div className="flex items-center justify-between">
                      <h3 className="text-sm font-extrabold text-[#172B45]">
                        Today&apos;s Class Schedule ({todayStr})
                      </h3>
                      <button
                        type="button"
                        onClick={() => setActiveTab('schedule')}
                        className="text-xs font-bold text-[#2875C7] hover:underline"
                      >
                        Full Calendar
                      </button>
                    </div>
                    <div className="mt-4 space-y-2.5">
                      {todaysClasses.length > 0 ? (
                        todaysClasses.map((ev) => (
                          <div
                            key={ev.id}
                            className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-3.5 text-xs"
                          >
                            <div>
                              <p className="font-bold text-[#172B45]">{ev.title}</p>
                              <p className="text-[11px] text-[#667085]">
                                {ev.time} • {ev.trainerName}
                              </p>
                            </div>
                            <button
                              type="button"
                              onClick={() => setActiveTab('live')}
                              className="rounded-lg bg-[#16A36A] px-3 py-1.5 text-[11px] font-bold text-white"
                            >
                              Join
                            </button>
                          </div>
                        ))
                      ) : (
                        <p className="py-6 text-center text-xs text-[#667085]">
                          No classes scheduled today.
                        </p>
                      )}
                    </div>
                  </div>

                  {/* Recently Uploaded Materials */}
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                    <div className="flex items-center justify-between">
                      <h3 className="text-sm font-extrabold text-[#172B45]">
                        Recently Uploaded Materials
                      </h3>
                      <button
                        type="button"
                        onClick={() => setActiveTab('materials')}
                        className="text-xs font-bold text-[#2875C7] hover:underline"
                      >
                        All Materials ({courseDocs.length})
                      </button>
                    </div>
                    <div className="mt-4 space-y-2.5">
                      {courseDocs.slice(0, 4).map((doc) => (
                        <div
                          key={doc.id}
                          className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-3 text-xs"
                        >
                          <div className="min-w-0">
                            <p className="truncate font-bold text-[#172B45]">{doc.title}</p>
                            <p className="text-[11px] text-[#667085]">
                              {courseMap[doc.course_id]?.title || 'Course Resource'}
                            </p>
                          </div>
                          <button
                            type="button"
                            onClick={() => setPdfDoc(doc)}
                            className="ml-2 rounded-lg bg-white border border-[#E2E8F0] px-2.5 py-1 text-[11px] font-bold text-[#173B66]"
                          >
                            Preview
                          </button>
                        </div>
                      ))}
                      {courseDocs.length === 0 && (
                        <p className="py-6 text-center text-xs text-[#667085]">
                          Course PDFs and notes uploaded by your trainer will appear here.
                        </p>
                      )}
                    </div>
                  </div>
                </div>
              </div>
            )}

            {/* 2. MY COURSES */}
            {activeTab === 'courses' && (
              <div className="mt-6 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
                {enrolledCourses.map((course) => {
                  const tr = trainerMap[course.trainer_id];
                  const enr = enrollments.find((e) => e.course_id === course.id);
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
                          <p className="mt-1 line-clamp-2 text-xs text-[#667085]">
                            {course.short_description}
                          </p>
                          <p className="mt-2.5 text-[11px] text-[#667085]">
                            Trainer: <strong className="text-[#172B45]">{tr?.full_name || 'Assigned Instructor'}</strong> •{' '}
                            {TRAINING_MODE_SHORT_LABELS[enr?.training_mode] || 'Cohort'}
                          </p>
                          <div className="mt-3">
                            <div className="flex justify-between text-[11px] font-bold">
                              <span>Completion</span>
                              <span className="text-[#2875C7]">{overallProgressPct}%</span>
                            </div>
                            <div className="mt-1 h-2 rounded-full bg-[#F5F7FA]">
                              <div
                                className="h-full rounded-full bg-[#2875C7]"
                                style={{ width: overallProgressPct + '%' }}
                              />
                            </div>
                          </div>
                        </div>
                      </div>

                      <div className="grid grid-cols-2 gap-2 border-t border-[#E2E8F0] bg-[#F5F7FA] p-3 text-xs font-bold">
                        <button
                          type="button"
                          onClick={() => {
                            setActiveCourseId(course.id);
                            setActiveTab('course_player');
                          }}
                          className="rounded-lg bg-[#173B66] py-2 text-white hover:bg-[#2875C7]"
                        >
                          Open Course
                        </button>
                        <button
                          type="button"
                          onClick={() => setActiveTab('materials')}
                          className="rounded-lg border border-[#E2E8F0] bg-white py-2 text-[#173B66]"
                        >
                          Materials
                        </button>
                      </div>
                    </div>
                  );
                })}
                {enrolledCourses.length === 0 && (
                  <div className="col-span-full rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    You are not enrolled in any courses yet. Book a free trial or enroll from our catalog!
                  </div>
                )}
              </div>
            )}

            {/* 3. COURSE LEARNING PAGE */}
            {activeTab === 'course_player' && (
              <div className="mt-6 space-y-5">
                {enrolledCourses.length > 1 && (
                  <div className="flex flex-wrap gap-2">
                    {enrolledCourses.map((c) => (
                      <button
                        key={c.id}
                        type="button"
                        onClick={() => setActiveCourseId(c.id)}
                        className={
                          'rounded-lg px-3.5 py-2 text-xs font-bold border ' +
                          (activeLearningCourse?.id === c.id
                            ? 'border-[#173B66] bg-[#173B66] text-white'
                            : 'border-[#E2E8F0] bg-white text-[#172B45]')
                        }
                      >
                        {c.title}
                      </button>
                    ))}
                  </div>
                )}

                {activeLearningCourse ? (
                  <div className="grid gap-6 lg:grid-cols-12">
                    <div className="space-y-4 lg:col-span-8">
                      <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                        <h2 className="text-lg font-extrabold text-[#172B45]">
                          {activeLearningCourse.title}
                        </h2>
                        <p className="mt-1 text-xs text-[#667085]">
                          {activeLearningCourse.short_description}
                        </p>
                      </div>

                      <div className="space-y-3">
                        {activeCourseModules.map((mod, mIdx) => {
                          const isOpen = expandedModuleIdx === mIdx;
                          const topics = Array.isArray(mod.topics) ? mod.topics : ['Core Lesson'];
                          return (
                            <div
                              key={mIdx}
                              className="overflow-hidden rounded-xl border border-[#E2E8F0] bg-white shadow-xs"
                            >
                              <button
                                type="button"
                                onClick={() => setExpandedModuleIdx(isOpen ? -1 : mIdx)}
                                className="flex w-full items-center justify-between px-5 py-4 text-left text-xs font-extrabold text-[#172B45] hover:bg-[#F5F7FA]"
                              >
                                <span>{mod.title || 'Module ' + (mIdx + 1)}</span>
                                <ChevronDown
                                  className={'h-4 w-4 transition ' + (isOpen ? 'rotate-180' : '')}
                                />
                              </button>
                              {isOpen && (
                                <div className="divide-y divide-[#E2E8F0] border-t border-[#E2E8F0] px-5 py-2">
                                  {topics.map((topic, tIdx) => {
                                    const lessonKey = activeLearningCourse.id + ':' + mIdx + ':' + tIdx;
                                    const done = completedLessons.includes(lessonKey);
                                    return (
                                      <div
                                        key={lessonKey}
                                        className="flex items-center justify-between py-3 text-xs"
                                      >
                                        <span className={done ? 'line-through text-[#667085]' : 'font-semibold'}>
                                          {typeof topic === 'string' ? topic : topic.title || 'Lesson'}
                                        </span>
                                        <button
                                          type="button"
                                          onClick={() =>
                                            setCompletedLessons((prev) =>
                                              prev.includes(lessonKey)
                                                ? prev.filter((k) => k !== lessonKey)
                                                : [...prev, lessonKey]
                                            )
                                          }
                                          className={
                                            'rounded-lg px-2.5 py-1 text-[11px] font-bold ' +
                                            (done
                                              ? 'bg-[#16A36A]/10 text-[#16A36A]'
                                              : 'border border-[#E2E8F0] text-[#173B66]')
                                          }
                                        >
                                          {done ? 'Completed ✓' : 'Mark Complete'}
                                        </button>
                                      </div>
                                    );
                                  })}
                                </div>
                              )}
                            </div>
                          );
                        })}
                      </div>
                    </div>

                    <div className="space-y-4 lg:col-span-4">
                      <div className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs space-y-3 text-xs">
                        <h3 className="text-sm font-extrabold text-[#172B45]">Quick Course Tools</h3>
                        <button
                          type="button"
                          onClick={() => setActiveTab('materials')}
                          className="flex w-full items-center justify-between rounded-lg bg-[#F5F7FA] px-3.5 py-2.5 font-bold text-[#173B66]"
                        >
                          <span>Study Materials & PDFs</span>
                          <span>→</span>
                        </button>
                        <button
                          type="button"
                          onClick={() => setActiveTab('assignments')}
                          className="flex w-full items-center justify-between rounded-lg bg-[#F5F7FA] px-3.5 py-2.5 font-bold text-[#173B66]"
                        >
                          <span>Module Assignments</span>
                          <span>→</span>
                        </button>
                        <button
                          type="button"
                          onClick={() => setActiveTab('projects')}
                          className="flex w-full items-center justify-between rounded-lg bg-[#F5F7FA] px-3.5 py-2.5 font-bold text-[#173B66]"
                        >
                          <span>Project 1 & Project 2</span>
                          <span>→</span>
                        </button>
                      </div>
                    </div>
                  </div>
                ) : (
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    Enroll in a course to unlock interactive modules and lessons.
                  </div>
                )}
              </div>
            )}

            {/* 4. LIVE CLASSES */}
            {activeTab === 'live' && (
              <div className="mt-6 space-y-4">
                {batches.map((b) => {
                  const crs = courseMap[b.course_id];
                  const tr = trainerMap[b.trainer_id || crs?.trainer_id];
                  const meetingUrl = b.meeting_url || crs?.meeting_url || '';

                  return (
                    <div
                      key={b.id}
                      className="flex flex-wrap items-center justify-between gap-4 rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs"
                    >
                      <div>
                        <span className="rounded-md bg-[#2875C7]/10 px-2.5 py-0.5 text-[10px] font-bold text-[#2875C7]">
                          {b.batch_code || 'Live Batch'}
                        </span>
                        <h3 className="mt-1 text-base font-extrabold text-[#172B45]">
                          {crs?.title || 'Live Class'}
                        </h3>
                        <p className="text-xs text-[#667085]">
                          Trainer: <strong>{tr?.full_name || 'Instructor'}</strong> • {b.schedule_days} •{' '}
                          {b.time_slot}
                        </p>
                      </div>

                      <div>
                        {meetingUrl ? (
                          <a
                            href={meetingUrl}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="inline-flex items-center gap-1.5 rounded-lg bg-[#16A36A] px-4 py-2.5 text-xs font-bold text-white"
                          >
                            <ExternalLink className="h-3.5 w-3.5" />
                            Join Live Class
                          </a>
                        ) : (
                          <span className="inline-flex items-center gap-1.5 rounded-lg border border-[#F59E0B]/40 bg-[#F59E0B]/10 px-3 py-2 text-xs font-semibold text-[#92400E]">
                            <AlertCircle className="h-3.5 w-3.5" />
                            Meeting link opens before class start
                          </span>
                        )}
                      </div>
                    </div>
                  );
                })}
                {batches.length === 0 && (
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    No live class batches assigned yet.
                  </div>
                )}
              </div>
            )}

            {/* 5. CLASS SCHEDULE */}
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
                                    {ev.title}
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
                      {selectedDayEvents.map((ev) => (
                        <div key={ev.id} className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-4 text-xs">
                          <p className="font-bold text-[#172B45]">{ev.title}</p>
                          <p className="mt-1 text-[#667085]">
                            {ev.time} • {ev.trainerName} • {ev.type}
                          </p>
                        </div>
                      ))}
                      {selectedDayEvents.length === 0 && (
                        <p className="py-6 text-center text-xs text-[#667085]">
                          No classes or deadlines on {selectedDateStr}.
                        </p>
                      )}
                    </div>
                  )}
                </div>

                <div className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs lg:col-span-4">
                  <h3 className="text-sm font-extrabold text-[#172B45]">
                    Agenda • {selectedDateStr}
                  </h3>
                  <div className="mt-3 space-y-2.5">
                    {selectedDayEvents.map((ev) => (
                      <div key={ev.id} className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-3.5 text-xs">
                        <p className="font-bold text-[#172B45]">{ev.title}</p>
                        <p className="mt-1 text-[11px] text-[#667085]">
                          {ev.time} • {ev.trainerName}
                        </p>
                        <button
                          type="button"
                          onClick={() => showToast('success', 'Reminder set for ' + ev.title)}
                          className="mt-2 rounded-lg border border-[#E2E8F0] bg-white px-2.5 py-1 text-[11px] font-bold text-[#173B66]"
                        >
                          Set Reminder
                        </button>
                      </div>
                    ))}
                    {selectedDayEvents.length === 0 && (
                      <p className="py-6 text-center text-xs text-[#667085]">
                        Select a date on the calendar to inspect sessions.
                      </p>
                    )}
                  </div>
                </div>
              </div>
            )}

            {/* 6. COURSE MATERIALS */}
            {activeTab === 'materials' && (
              <div className="mt-6 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div className="relative flex-1 min-w-[220px]">
                    <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#667085]" />
                    <input
                      type="text"
                      value={materialSearch}
                      onChange={(e) => setMaterialSearch(e.target.value)}
                      placeholder="Search syllabus PDFs, notes, and files..."
                      className="w-full rounded-lg border border-[#E2E8F0] py-2 pl-9 pr-3 text-xs"
                    />
                  </div>
                  <select
                    value={materialCourseFilter}
                    onChange={(e) => setMaterialCourseFilter(e.target.value)}
                    className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs font-semibold"
                  >
                    <option value="all">All Enrolled Courses</option>
                    {enrolledCourses.map((c) => (
                      <option key={c.id} value={c.id}>
                        {c.title}
                      </option>
                    ))}
                  </select>
                </div>

                <div className="mt-5 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                  {courseDocs
                    .filter((d) => {
                      const matchesCrs =
                        materialCourseFilter === 'all' || d.course_id === materialCourseFilter;
                      const matchesQ =
                        !materialSearch ||
                        (d.title || '').toLowerCase().includes(materialSearch.toLowerCase());
                      return matchesCrs && matchesQ;
                    })
                    .map((doc) => (
                      <div
                        key={doc.id}
                        className="flex flex-col justify-between rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-4 text-xs"
                      >
                        <div>
                          <span className="rounded bg-[#173B66]/10 px-2 py-0.5 text-[10px] font-bold text-[#173B66]">
                            {courseMap[doc.course_id]?.title || 'Course PDF'}
                          </span>
                          <h3 className="mt-2 text-sm font-bold text-[#172B45]">{doc.title}</h3>
                        </div>
                        <div className="mt-4 flex gap-2">
                          <button
                            type="button"
                            onClick={() => setPdfDoc(doc)}
                            className="flex-1 rounded-lg bg-[#173B66] py-2 font-bold text-white"
                          >
                            Preview PDF
                          </button>
                          {doc.allow_download && doc.file_url && (
                            <a
                              href={doc.file_url}
                              download
                              target="_blank"
                              rel="noopener noreferrer"
                              className="inline-flex items-center justify-center rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-[#172B45]"
                            >
                              <Download className="h-3.5 w-3.5" />
                            </a>
                          )}
                        </div>
                      </div>
                    ))}
                  {courseDocs.length === 0 && (
                    <p className="col-span-full py-8 text-center text-xs text-[#667085]">
                      No study materials available for your courses yet.
                    </p>
                  )}
                </div>
              </div>
            )}

            {/* 7. CLASS RECORDINGS */}
            {activeTab === 'recordings' && (
              <div className="mt-6 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div className="relative flex-1 min-w-[220px]">
                    <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#667085]" />
                    <input
                      type="text"
                      value={recordingSearch}
                      onChange={(e) => setRecordingSearch(e.target.value)}
                      placeholder="Search class recordings..."
                      className="w-full rounded-lg border border-[#E2E8F0] py-2 pl-9 pr-3 text-xs"
                    />
                  </div>
                  <select
                    value={recordingCourseFilter}
                    onChange={(e) => setRecordingCourseFilter(e.target.value)}
                    className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs font-semibold"
                  >
                    <option value="all">All Enrolled Courses</option>
                    {enrolledCourses.map((c) => (
                      <option key={c.id} value={c.id}>
                        {c.title}
                      </option>
                    ))}
                  </select>
                </div>

                <div className="mt-5 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                  {recordings
                    .filter((r) => {
                      const matchesC =
                        recordingCourseFilter === 'all' || r.course_id === recordingCourseFilter;
                      const matchesQ =
                        !recordingSearch ||
                        (r.title || '').toLowerCase().includes(recordingSearch.toLowerCase());
                      return matchesC && matchesQ;
                    })
                    .map((rec) => (
                      <div
                        key={rec.id}
                        className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-4 text-xs"
                      >
                        <h3 className="text-sm font-bold text-[#172B45]">{rec.title}</h3>
                        <p className="mt-1 text-[#667085]">
                          {courseMap[rec.course_id]?.title || 'Course'} • {rec.duration_label || 'Session'}
                        </p>
                        {rec.video_url && (
                          <a
                            href={rec.video_url}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="mt-3 inline-flex items-center gap-1.5 rounded-lg bg-[#173B66] px-3.5 py-2 font-bold text-white"
                          >
                            <PlayCircle className="h-3.5 w-3.5" />
                            Watch Recording
                          </a>
                        )}
                      </div>
                    ))}
                  {recordings.length === 0 && (
                    <p className="col-span-full py-8 text-center text-xs text-[#667085]">
                      Recorded live sessions will appear here after classes are published.
                    </p>
                  )}
                </div>
              </div>
            )}

            {/* 8 & 9. ASSIGNMENTS & PROJECTS */}
            {(activeTab === 'assignments' || activeTab === 'projects') && (
              <div className="mt-6 space-y-4">
                {(activeTab === 'projects' ? projectItems : regularAssignments).map((item) => {
                  const sub = submissions.find((s) => s.assignment_id === item.id);
                  const statusLabel = sub ? sub.status || 'Submitted' : 'Pending';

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
                        <span
                          className={
                            'rounded-full px-3 py-1 text-[11px] font-bold uppercase ' +
                            (sub
                              ? 'bg-[#16A36A]/10 text-[#16A36A]'
                              : 'bg-[#F59E0B]/15 text-[#92400E]')
                          }
                        >
                          {statusLabel}
                        </span>
                      </div>

                      {item.instructions && (
                        <p className="mt-2 text-xs text-[#667085]">{item.instructions}</p>
                      )}

                      {sub && (
                        <div className="mt-3 rounded-lg bg-[#F5F7FA] p-3 text-xs">
                          <p className="font-semibold text-[#172B45]">
                            Submitted Link: <span className="text-[#2875C7]">{sub.submission_url}</span>
                          </p>
                          {sub.marks_obtained != null && (
                            <p className="mt-1 font-bold text-[#16A36A]">
                              Score: {sub.marks_obtained} / {item.max_marks || 100}
                            </p>
                          )}
                          {sub.trainer_feedback && (
                            <p className="mt-1 text-[#667085]">
                              Trainer Feedback: <strong>{sub.trainer_feedback}</strong>
                            </p>
                          )}
                        </div>
                      )}

                      {submittingAssignmentId === item.id ? (
                        <div className="mt-4 space-y-2.5 border-t border-[#E2E8F0] pt-3">
                          <input
                            type="url"
                            required
                            value={submissionForm.file_url}
                            onChange={(e) =>
                              setSubmissionForm((f) => ({ ...f, file_url: e.target.value }))
                            }
                            placeholder="Paste Google Drive, GitHub, or file submission link *"
                            className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                          />
                          <input
                            type="text"
                            value={submissionForm.comments}
                            onChange={(e) =>
                              setSubmissionForm((f) => ({ ...f, comments: e.target.value }))
                            }
                            placeholder="Optional notes for your trainer..."
                            className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                          />
                          <div className="flex gap-2">
                            <button
                              type="button"
                              disabled={submittingWork}
                              onClick={() => handleSubmitAssignment(item.id)}
                              className="rounded-lg bg-[#16A36A] px-4 py-2 text-xs font-bold text-white"
                            >
                              {submittingWork ? 'Submitting...' : 'Confirm Submit'}
                            </button>
                            <button
                              type="button"
                              onClick={() => setSubmittingAssignmentId('')}
                              className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                            >
                              Cancel
                            </button>
                          </div>
                        </div>
                      ) : (
                        <button
                          type="button"
                          onClick={() => {
                            setSubmittingAssignmentId(item.id);
                            setSubmissionForm({
                              file_url: sub?.submission_url || '',
                              comments: sub?.student_comments || '',
                            });
                          }}
                          className="mt-3 rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white hover:bg-[#2875C7]"
                        >
                          {sub ? 'Resubmit Work' : 'Submit Work'}
                        </button>
                      )}
                    </div>
                  );
                })}
                {(activeTab === 'projects' ? projectItems : regularAssignments).length === 0 && (
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    No items assigned in this section yet.
                  </div>
                )}
              </div>
            )}

            {/* 10. QUIZZES & ASSESSMENTS */}
            {activeTab === 'quizzes' && (
              <div className="mt-6 space-y-4">
                {activeQuiz ? (
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                    <div className="flex items-center justify-between border-b border-[#E2E8F0] pb-4">
                      <div>
                        <h3 className="text-base font-extrabold text-[#172B45]">{activeQuiz.title}</h3>
                        <p className="text-xs text-[#667085]">
                          Question {quizQuestionIdx + 1} of{' '}
                          {(activeQuiz.questions || []).length || 1}
                        </p>
                      </div>
                      <button
                        type="button"
                        onClick={() => {
                          setActiveQuiz(null);
                          setQuizResult(null);
                        }}
                        className="rounded-lg border border-[#E2E8F0] px-3 py-1.5 text-xs font-semibold"
                      >
                        Exit Quiz
                      </button>
                    </div>

                    {quizResult ? (
                      <div className="py-8 text-center">
                        <Award className="mx-auto h-10 w-10 text-[#16A36A]" />
                        <h4 className="mt-2 text-lg font-extrabold text-[#172B45]">
                          Assessment Submitted!
                        </h4>
                        <p className="mt-1 text-xs text-[#667085]">
                          Score: <strong>{quizResult.score}%</strong> ({quizResult.correct} of{' '}
                          {quizResult.total} answered)
                        </p>
                      </div>
                    ) : (
                      (() => {
                        const qList =
                          Array.isArray(activeQuiz.questions) && activeQuiz.questions.length > 0
                            ? activeQuiz.questions
                            : [
                                {
                                  question: 'Confirm readiness for ' + activeQuiz.title,
                                  options: ['Ready to proceed', 'Need revision'],
                                  correctIndex: 0,
                                },
                              ];
                        const curQ = qList[quizQuestionIdx] || qList[0];
                        return (
                          <div className="mt-5 space-y-4">
                            <p className="text-sm font-bold text-[#172B45]">{curQ.question}</p>
                            <div className="space-y-2">
                              {(curQ.options || []).map((opt, oIdx) => (
                                <button
                                  key={oIdx}
                                  type="button"
                                  onClick={() =>
                                    setQuizAnswers((a) => ({ ...a, [quizQuestionIdx]: oIdx }))
                                  }
                                  className={
                                    'block w-full rounded-xl border p-3 text-left text-xs font-semibold ' +
                                    (quizAnswers[quizQuestionIdx] === oIdx
                                      ? 'border-[#173B66] bg-[#2875C7]/10 text-[#173B66]'
                                      : 'border-[#E2E8F0] hover:bg-[#F5F7FA]')
                                  }
                                >
                                  {opt}
                                </button>
                              ))}
                            </div>

                            <div className="flex items-center justify-between pt-4">
                              <button
                                type="button"
                                disabled={quizQuestionIdx === 0}
                                onClick={() => setQuizQuestionIdx((i) => Math.max(0, i - 1))}
                                className="rounded-lg border border-[#E2E8F0] px-4 py-2 text-xs font-semibold disabled:opacity-40"
                              >
                                Previous
                              </button>
                              {quizQuestionIdx < qList.length - 1 ? (
                                <button
                                  type="button"
                                  onClick={() => setQuizQuestionIdx((i) => i + 1)}
                                  className="rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white"
                                >
                                  Next
                                </button>
                              ) : confirmQuizSubmit ? (
                                <button
                                  type="button"
                                  onClick={() => {
                                    let correct = 0;
                                    qList.forEach((item, idx) => {
                                      if (quizAnswers[idx] === (item.correctIndex ?? 0)) correct++;
                                    });
                                    setQuizResult({
                                      correct,
                                      total: qList.length,
                                      score: Math.round((correct / qList.length) * 100),
                                    });
                                    setConfirmQuizSubmit(false);
                                  }}
                                  className="rounded-lg bg-[#16A36A] px-4 py-2 text-xs font-bold text-white"
                                >
                                  Confirm Final Submit
                                </button>
                              ) : (
                                <button
                                  type="button"
                                  onClick={() => setConfirmQuizSubmit(true)}
                                  className="rounded-lg bg-[#2875C7] px-4 py-2 text-xs font-bold text-white"
                                >
                                  Submit Assessment
                                </button>
                              )}
                            </div>
                          </div>
                        );
                      })()
                    )}
                  </div>
                ) : (
                  <>
                    {quizzes.map((q) => (
                      <div
                        key={q.id}
                        className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs"
                      >
                        <div>
                          <h3 className="text-sm font-extrabold text-[#172B45]">{q.title}</h3>
                          <p className="text-xs text-[#667085]">
                            {courseMap[q.course_id]?.title || 'Course'} • Passing:{' '}
                            {q.passing_score || 70}%
                          </p>
                        </div>
                        <button
                          type="button"
                          onClick={() => {
                            setActiveQuiz(q);
                            setQuizQuestionIdx(0);
                            setQuizAnswers({});
                            setQuizResult(null);
                            setConfirmQuizSubmit(false);
                          }}
                          className="rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white hover:bg-[#2875C7]"
                        >
                          Start Quiz
                        </button>
                      </div>
                    ))}
                    {quizzes.length === 0 && (
                      <div className="rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                        No quizzes published for your enrolled courses yet.
                      </div>
                    )}
                  </>
                )}
              </div>
            )}

            {/* 11. MY PROGRESS */}
            {activeTab === 'progress' && (
              <div className="mt-6 grid gap-6 lg:grid-cols-2">
                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs space-y-4">
                  <h2 className="text-sm font-extrabold text-[#172B45]">Learning Progress Summary</h2>
                  {[
                    { label: 'Overall Course Completion', pct: overallProgressPct, color: 'bg-[#2875C7]' },
                    { label: 'Attendance Rate', pct: overallAttendancePct, color: 'bg-[#16A36A]' },
                    {
                      label: 'Assignments Completed',
                      pct:
                        regularAssignments.length > 0
                          ? Math.round(
                              ((regularAssignments.length - pendingAssignments.length) /
                                regularAssignments.length) *
                                100
                            )
                          : 100,
                      color: 'bg-[#173B66]',
                    },
                  ].map((bar) => (
                    <div key={bar.label}>
                      <div className="flex justify-between text-xs font-bold">
                        <span>{bar.label}</span>
                        <span>{bar.pct}%</span>
                      </div>
                      <div className="mt-1.5 h-2.5 rounded-full bg-[#F5F7FA]">
                        <div className={'h-full rounded-full ' + bar.color} style={{ width: bar.pct + '%' }} />
                      </div>
                    </div>
                  ))}
                </div>

                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                  <h2 className="text-sm font-extrabold text-[#172B45]">Completed Milestones</h2>
                  <ul className="mt-4 space-y-2.5 text-xs">
                    <li className="flex items-center gap-2 text-[#16A36A] font-semibold">
                      <CheckCircle2 className="h-4 w-4" />
                      <span>Enrolled in {enrolledCourses.length} HikeAxis Program(s)</span>
                    </li>
                    <li className="flex items-center gap-2 text-[#16A36A] font-semibold">
                      <CheckCircle2 className="h-4 w-4" />
                      <span>Submitted {submissions.length} Practical Assignment / Project Deliverable(s)</span>
                    </li>
                    <li className="flex items-center gap-2 text-[#173B66] font-semibold">
                      <Award className="h-4 w-4" />
                      <span>Earned {certificates.length} Authorized Certificate(s)</span>
                    </li>
                  </ul>
                </div>
              </div>
            )}

            {/* 12. ATTENDANCE (READ-ONLY) */}
            {activeTab === 'attendance' && (
              <div className="mt-6 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                <div className="flex items-center justify-between">
                  <h2 className="text-sm font-extrabold text-[#172B45]">
                    Attendance History ({overallAttendancePct}% Overall)
                  </h2>
                  <span className="rounded-full bg-[#16A36A]/10 px-3 py-1 text-xs font-bold text-[#16A36A]">
                    {attendanceRecords.length} Recorded Sessions
                  </span>
                </div>
                <div className="ha-table-wrap mt-4">
                  <table className="w-full text-left text-xs">
                    <thead>
                      <tr className="border-b border-[#E2E8F0] text-[11px] font-bold uppercase text-[#667085]">
                        <th className="py-3 pr-4">Date</th>
                        <th className="py-3 pr-4">Course</th>
                        <th className="py-3 text-right">Status</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-[#E2E8F0]">
                      {attendanceRecords.map((rec) => (
                        <tr key={rec.id}>
                          <td className="py-3 pr-4 font-semibold">{rec.session_date}</td>
                          <td className="py-3 pr-4">{courseMap[rec.course_id]?.title || 'Class Session'}</td>
                          <td className="py-3 text-right">
                            <span className="rounded-full bg-[#16A36A]/10 px-2.5 py-0.5 text-[11px] font-bold uppercase text-[#16A36A]">
                              {rec.status}
                            </span>
                          </td>
                        </tr>
                      ))}
                      {attendanceRecords.length === 0 && (
                        <tr>
                          <td colSpan={3} className="py-8 text-center text-[#667085]">
                            Attendance logs appear once your trainer records live class sessions.
                          </td>
                        </tr>
                      )}
                    </tbody>
                  </table>
                </div>
              </div>
            )}

            {/* 13. CERTIFICATES */}
            {activeTab === 'certificates' && (
              <div className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                {certificates.map((cert) => (
                  <div key={cert.id} className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs">
                    <Award className="h-7 w-7 text-[#16A36A]" />
                    <h3 className="mt-2 text-sm font-extrabold text-[#172B45]">
                      {courseMap[cert.course_id]?.title || cert.title || 'Course Certificate'}
                    </h3>
                    <p className="mt-1 text-xs text-[#667085]">
                      Status: <strong className="text-[#16A36A]">{cert.status || 'Issued'}</strong>
                    </p>
                    {cert.certificate_url && (
                      <a
                        href={cert.certificate_url}
                        target="_blank"
                        rel="noopener noreferrer"
                        className="mt-3 inline-flex items-center gap-1.5 rounded-lg bg-[#173B66] px-3.5 py-2 text-xs font-bold text-white"
                      >
                        <Download className="h-3.5 w-3.5" />
                        Download Certificate PDF
                      </a>
                    )}
                  </div>
                ))}
                {certificates.length === 0 && (
                  <div className="col-span-full rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    Certificates are issued automatically upon completing course modules and capstone projects.
                  </div>
                )}
              </div>
            )}

            {/* 14. TRAINER INFORMATION */}
            {activeTab === 'trainers' && (
              <div className="mt-6 grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
                {myTrainers.map((tr) => (
                  <div key={tr.id} className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs">
                    <h3 className="text-base font-extrabold text-[#172B45]">
                      {tr.full_name || 'HikeAxis Instructor'}
                    </h3>
                    <p className="mt-1 text-xs text-[#667085]">
                      {tr.bio || 'Industry Practitioner & Technical Mentor at HikeAxis'}
                    </p>
                    <button
                      type="button"
                      onClick={() => setActiveTab('support')}
                      className="mt-4 rounded-lg bg-[#173B66] px-3.5 py-2 text-xs font-bold text-white"
                    >
                      Ask Mentor via Support
                    </button>
                  </div>
                ))}
                {myTrainers.length === 0 && (
                  <div className="col-span-full rounded-xl border border-[#E2E8F0] bg-white p-8 text-center text-xs text-[#667085]">
                    Assigned trainer details appear once your batch is scheduled.
                  </div>
                )}
              </div>
            )}

            {/* 15. 5-STEP FREE TRIAL BOOKING WIZARD */}
            {activeTab === 'trial' && (
              <div className="mt-6 max-w-3xl rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                <div className="flex flex-wrap items-center gap-2 border-b border-[#E2E8F0] pb-4 text-xs font-bold">
                  {[
                    '1. Select Course',
                    '2. Select Date',
                    '3. Time Slot',
                    '4. Review',
                    '5. Confirmed',
                  ].map((label, idx) => (
                    <span
                      key={label}
                      className={
                        'rounded-full px-3 py-1 ' +
                        (trialStep === idx + 1
                          ? 'bg-[#173B66] text-white'
                          : 'bg-[#F5F7FA] text-[#667085]')
                      }
                    >
                      {label}
                    </span>
                  ))}
                </div>

                {trialStep === 1 && (
                  <div className="mt-5 space-y-3">
                    <h3 className="text-sm font-extrabold">Step 1: Choose a Course for Your Free 30-Min Trial</h3>
                    <div className="grid gap-3 sm:grid-cols-2">
                      {allCatalogCourses.map((c) => (
                        <button
                          key={c.id}
                          type="button"
                          onClick={() => {
                            setTrialBookingForm((f) => ({ ...f, course_id: c.id }));
                            setTrialStep(2);
                          }}
                          className={
                            'rounded-xl border p-4 text-left text-xs transition ' +
                            (trialBookingForm.course_id === c.id
                              ? 'border-[#173B66] bg-[#2875C7]/10'
                              : 'border-[#E2E8F0] hover:border-[#2875C7]')
                          }
                        >
                          <p className="font-bold text-[#172B45]">{c.title}</p>
                          <p className="mt-1 text-[11px] text-[#667085]">{c.duration_label || '30-Min Demo'}</p>
                        </button>
                      ))}
                    </div>
                  </div>
                )}

                {trialStep === 2 && (
                  <div className="mt-5 space-y-4">
                    <h3 className="text-sm font-extrabold">Step 2: Select Preferred Date</h3>
                    <input
                      type="date"
                      min={todayStr}
                      value={trialBookingForm.preferred_date}
                      onChange={(e) =>
                        setTrialBookingForm((f) => ({ ...f, preferred_date: e.target.value }))
                      }
                      className="rounded-lg border border-[#E2E8F0] px-3.5 py-2 text-xs"
                    />
                    <div className="flex gap-2">
                      <button
                        type="button"
                        onClick={() => setTrialStep(1)}
                        className="rounded-lg border border-[#E2E8F0] px-4 py-2 text-xs font-semibold"
                      >
                        Back
                      </button>
                      <button
                        type="button"
                        onClick={() => setTrialStep(3)}
                        className="rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white"
                      >
                        Next: Available Slots
                      </button>
                    </div>
                  </div>
                )}

                {trialStep === 3 && (
                  <div className="mt-5 space-y-4">
                    <h3 className="text-sm font-extrabold">
                      Step 3: Choose Available Trainer Slot ({trialBookingForm.preferred_date})
                    </h3>
                    <div className="flex flex-wrap gap-2">
                      {availableTrialSlots.map((slot) => (
                        <button
                          key={slot}
                          type="button"
                          onClick={() => {
                            setTrialBookingForm((f) => ({ ...f, preferred_time: slot }));
                            setTrialStep(4);
                          }}
                          className="rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] px-3.5 py-2 text-xs font-bold text-[#172B45] hover:border-[#173B66]"
                        >
                          {slot}
                        </button>
                      ))}
                    </div>
                    <button
                      type="button"
                      onClick={() => setTrialStep(2)}
                      className="rounded-lg border border-[#E2E8F0] px-4 py-2 text-xs font-semibold"
                    >
                      Back
                    </button>
                  </div>
                )}

                {trialStep === 4 && (
                  <div className="mt-5 space-y-3 text-xs">
                    <h3 className="text-sm font-extrabold">Step 4: Confirm Booking Details</h3>
                    <div className="rounded-xl bg-[#F5F7FA] p-4 space-y-1">
                      <p>
                        Course: <strong>{courseMap[trialBookingForm.course_id]?.title}</strong>
                      </p>
                      <p>
                        Date & Time: <strong>{trialBookingForm.preferred_date}</strong> •{' '}
                        <strong>{trialBookingForm.preferred_time}</strong> (30 mins)
                      </p>
                    </div>
                    <textarea
                      rows={2}
                      value={trialBookingForm.notes}
                      onChange={(e) =>
                        setTrialBookingForm((f) => ({ ...f, notes: e.target.value }))
                      }
                      placeholder="Share your learning goals or questions for the trainer..."
                      className="w-full rounded-lg border border-[#E2E8F0] p-2.5 text-xs"
                    />
                    <div className="flex gap-2">
                      <button
                        type="button"
                        onClick={() => setTrialStep(3)}
                        className="rounded-lg border border-[#E2E8F0] px-4 py-2 font-semibold"
                      >
                        Back
                      </button>
                      <button
                        type="button"
                        disabled={submittingTrial}
                        onClick={handleConfirmTrialBooking}
                        className="rounded-lg bg-[#16A36A] px-5 py-2 font-bold text-white"
                      >
                        {submittingTrial ? 'Booking...' : 'Confirm Free Trial'}
                      </button>
                    </div>
                  </div>
                )}

                {trialStep === 5 && (
                  <div className="mt-5 rounded-xl border border-[#16A36A]/30 bg-[#16A36A]/10 p-6 text-center text-xs">
                    <CheckCircle2 className="mx-auto h-10 w-10 text-[#16A36A]" />
                    <h3 className="mt-2 text-base font-extrabold text-[#172B45]">
                      Trial Session Confirmed!
                    </h3>
                    <p className="mt-1 text-[#667085]">
                      {courseMap[confirmedTrialRecord?.course_id]?.title} on{' '}
                      <strong>{confirmedTrialRecord?.preferred_date}</strong> at{' '}
                      <strong>{confirmedTrialRecord?.preferred_time}</strong>.
                    </p>
                    <button
                      type="button"
                      onClick={() => setTrialStep(1)}
                      className="mt-4 rounded-lg bg-[#173B66] px-4 py-2 font-bold text-white"
                    >
                      Book Another Session
                    </button>
                  </div>
                )}
              </div>
            )}

            {/* 16. ANNOUNCEMENTS */}
            {activeTab === 'announcements' && (
              <div className="mt-6 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs space-y-3">
                <h2 className="text-sm font-extrabold text-[#172B45]">
                  Announcements & Notifications ({notificationsFeed.length})
                </h2>
                {notificationsFeed.map((n) => (
                  <div
                    key={n.id}
                    className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-4 text-xs"
                  >
                    <div>
                      <p className="font-bold text-[#172B45]">{n.title}</p>
                      <p className="text-[11px] text-[#667085]">{n.detail}</p>
                    </div>
                    <button
                      type="button"
                      onClick={() => setActiveTab(n.tab)}
                      className="rounded-lg bg-[#173B66] px-3 py-1.5 text-[11px] font-bold text-white"
                    >
                      Open
                    </button>
                  </div>
                ))}
              </div>
            )}

            {/* 17. FEEDBACK & REVIEWS */}
            {activeTab === 'feedback' && (
              <div className="mt-6 max-w-2xl rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs space-y-4">
                <h2 className="text-sm font-extrabold text-[#172B45]">Share Course & Trainer Feedback</h2>
                <div className="grid gap-3 sm:grid-cols-2">
                  <select
                    value={feedbackForm.course_id}
                    onChange={(e) => setFeedbackForm((f) => ({ ...f, course_id: e.target.value }))}
                    className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                  >
                    <option value="">Select Course...</option>
                    {enrolledCourses.map((c) => (
                      <option key={c.id} value={c.id}>
                        {c.title}
                      </option>
                    ))}
                  </select>
                  <select
                    value={feedbackForm.category}
                    onChange={(e) => setFeedbackForm((f) => ({ ...f, category: e.target.value }))}
                    className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                  >
                    <option>Overall Experience</option>
                    <option>Course Content</option>
                    <option>Trainer</option>
                    <option>Live Classes</option>
                    <option>Learning Materials</option>
                  </select>
                </div>
                <textarea
                  rows={3}
                  value={feedbackForm.comment}
                  onChange={(e) => setFeedbackForm((f) => ({ ...f, comment: e.target.value }))}
                  placeholder="Write your review or suggestions..."
                  className="w-full rounded-lg border border-[#E2E8F0] p-2.5 text-xs"
                />
                <button
                  type="button"
                  onClick={() => {
                    if (!feedbackForm.comment.trim()) return;
                    setSubmittedFeedbacks((prev) => [
                      { ...feedbackForm, id: Date.now() },
                      ...prev,
                    ]);
                    setFeedbackForm((f) => ({ ...f, comment: '' }));
                    showToast('success', 'Thank you! Your feedback has been submitted.');
                  }}
                  className="rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white"
                >
                  Submit Feedback
                </button>
                {submittedFeedbacks.map((fb) => (
                  <div key={fb.id} className="rounded-lg bg-[#F5F7FA] p-3 text-xs">
                    <p className="font-bold">{fb.category}</p>
                    <p className="text-[#667085]">{fb.comment}</p>
                  </div>
                ))}
              </div>
            )}

            {/* 18. SUPPORT & HELP */}
            {activeTab === 'support' && (
              <div className="mt-6 grid gap-6 lg:grid-cols-2">
                <form
                  onSubmit={handleSupportSubmit}
                  className="space-y-3 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs"
                >
                  <h2 className="text-sm font-extrabold text-[#172B45]">Submit Support Request</h2>
                  <select
                    value={ticketForm.category}
                    onChange={(e) => setTicketForm((t) => ({ ...t, category: e.target.value }))}
                    className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs font-semibold"
                  >
                    <option>Course-related query</option>
                    <option>Technical support</option>
                    <option>Class-related issue</option>
                    <option>Assignment-related question</option>
                  </select>
                  <input
                    type="text"
                    required
                    value={ticketForm.subject}
                    onChange={(e) => setTicketForm((t) => ({ ...t, subject: e.target.value }))}
                    placeholder="Subject *"
                    className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                  />
                  <textarea
                    rows={3}
                    required
                    value={ticketForm.message}
                    onChange={(e) => setTicketForm((t) => ({ ...t, message: e.target.value }))}
                    placeholder="Describe your question or issue *"
                    className="w-full rounded-lg border border-[#E2E8F0] p-2.5 text-xs"
                  />
                  <button
                    type="submit"
                    disabled={submittingTicket}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white"
                  >
                    <Send className="h-3.5 w-3.5" />
                    {submittingTicket ? 'Sending...' : 'Submit Ticket'}
                  </button>
                </form>

                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                  <h2 className="text-sm font-extrabold text-[#172B45]">
                    Your Support Tickets ({supportTickets.length})
                  </h2>
                  <div className="mt-4 space-y-2.5">
                    {supportTickets.map((t) => (
                      <div key={t.id} className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-3.5 text-xs">
                        <div className="flex items-center justify-between">
                          <p className="font-bold text-[#172B45]">{t.subject}</p>
                          <span className="rounded-full bg-[#2875C7]/10 px-2.5 py-0.5 text-[10px] font-bold uppercase text-[#2875C7]">
                            {t.status || 'Open'}
                          </span>
                        </div>
                        <p className="mt-1 text-[#667085]">{t.message}</p>
                      </div>
                    ))}
                    {supportTickets.length === 0 && (
                      <p className="py-6 text-center text-xs text-[#667085]">
                        No support tickets submitted yet.
                      </p>
                    )}
                  </div>
                </div>
              </div>
            )}

            {/* 19. PROFILE & SETTINGS */}
            {activeTab === 'profile' && (
              <form
                onSubmit={handleSaveProfile}
                className="mt-6 max-w-2xl space-y-4 rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs"
              >
                <h2 className="text-sm font-extrabold text-[#172B45]">
                  Student Profile & Account Settings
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
                <div className="space-y-2 pt-1 text-xs">
                  <label className="flex items-center gap-2 font-semibold text-[#667085]">
                    <input
                      type="checkbox"
                      checked={notifPrefs.classReminders}
                      onChange={(e) =>
                        setNotifPrefs((p) => ({ ...p, classReminders: e.target.checked }))
                      }
                    />
                    Receive upcoming live class reminders
                  </label>
                  <label className="flex items-center gap-2 font-semibold text-[#667085]">
                    <input
                      type="checkbox"
                      checked={notifPrefs.assignmentAlerts}
                      onChange={(e) =>
                        setNotifPrefs((p) => ({ ...p, assignmentAlerts: e.target.checked }))
                      }
                    />
                    Receive assignment & project deadline notifications
                  </label>
                </div>
                <button
                  type="submit"
                  disabled={savingProfile}
                  className="rounded-lg bg-[#173B66] px-5 py-2.5 text-xs font-bold text-white hover:bg-[#2875C7]"
                >
                  {savingProfile ? 'Saving...' : 'Save Settings'}
                </button>
              </form>
            )}
          </main>
        </div>
      </div>

      {/* Syllabus PDF Modal */}
      <PublicPdfModal isOpen={Boolean(pdfDoc)} onClose={() => setPdfDoc(null)} documentItem={pdfDoc} />
    </div>
  );
}
