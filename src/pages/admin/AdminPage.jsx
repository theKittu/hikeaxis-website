import { useCallback, useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  AlertTriangle,
  ArrowUpDown,
  BarChart3,
  Bell,
  BookOpen,
  Calendar as CalendarIcon,
  CheckCircle2,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  Clock,
  Download,
  Edit3,
  Eye,
  GraduationCap,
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
  Settings,
  Shield,
  Sparkles,
  Trash2,
  UserCheck,
  Users,
  X,
} from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { useAuth } from '../../context/AuthContext';
import { formatINR, getStartingCoursePrice, TRAINING_MODE_SHORT_LABELS } from '../../lib/pricing';
import AdminCoursesTab from './AdminCoursesTab';
import CourseArtwork from '../../components/courses/CourseArtwork';

const NAV_ITEMS = [
  { id: 'overview', label: 'Dashboard', icon: LayoutDashboard, group: 'WORKSPACE' },
  { id: 'courses', label: 'Course Management', icon: BookOpen, group: 'WORKSPACE' },
  { id: 'batches', label: 'Batches & Trials', icon: CalendarIcon, group: 'WORKSPACE' },
  { id: 'students', label: 'Student Management', icon: GraduationCap, group: 'WORKSPACE' },
  { id: 'trainers', label: 'Trainers & Rosters', icon: UserCheck, group: 'ADMINISTRATION' },
  { id: 'users', label: 'Manage Users', icon: Users, group: 'ADMINISTRATION' },
  { id: 'enquiries', label: 'Enquiries & Demos', icon: MessageSquare, group: 'ADMINISTRATION' },
  { id: 'calendar', label: 'Calendar', icon: CalendarIcon, group: 'ADMINISTRATION' },
  { id: 'reports', label: 'Reports & Analytics', icon: BarChart3, group: 'ADMINISTRATION' },
  { id: 'settings', label: 'Settings', icon: Settings, group: 'ADMINISTRATION' },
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

export default function AdminPage() {
  const { user, profile, signOut } = useAuth();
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

  // Confirmation modal state
  const [confirmDialog, setConfirmDialog] = useState({
    open: false,
    title: '',
    message: '',
    onConfirm: null,
  });

  // Student profile drawer
  const [inspectedStudent, setInspectedStudent] = useState(null);

  // Core datasets
  const [courses, setCourses] = useState([]);
  const [profilesList, setProfilesList] = useState([]);
  const [userRolesList, setUserRolesList] = useState([]);
  const [batches, setBatches] = useState([]);
  const [enrollments, setEnrollments] = useState([]);
  const [batchEnrollments, setBatchEnrollments] = useState([]);
  const [demoBookings, setDemoBookings] = useState([]);
  const [enquiries, setEnquiries] = useState([]);

  // Course Management
  const [courseSearch, setCourseSearch] = useState('');
  const [courseLevelFilter, setCourseLevelFilter] = useState('all');
  const [courseEditorOpen, setCourseEditorOpen] = useState(false);

  // Student Management + Sort + Pagination
  const [studentSearch, setStudentSearch] = useState('');
  const [studentBatchFilter, setStudentBatchFilter] = useState('all');
  const [studentSortAsc, setStudentSortAsc] = useState(true);
  const [studentPage, setStudentPage] = useState(1);
  const [assigningStudentId, setAssigningStudentId] = useState('');
  const [selectedBatchForAssign, setSelectedBatchForAssign] = useState('');

  // Trainers & Course Rosters
  const [promoteUserId, setPromoteUserId] = useState('');
  const [selectedCourseRosterId, setSelectedCourseRosterId] = useState('all');

  // Manage Users + Pagination
  const [userSearch, setUserSearch] = useState('');
  const [userRoleFilter, setUserRoleFilter] = useState('all');
  const [userStatusFilter, setUserStatusFilter] = useState('all');
  const [userPage, setUserPage] = useState(1);

  // Calendar & Batches
  const [calMonth, setCalMonth] = useState(() => {
    const now = new Date();
    return new Date(now.getFullYear(), now.getMonth(), 1);
  });
  const [selectedDateStr, setSelectedDateStr] = useState(() => toISODate(new Date()));
  const [newBatchForm, setNewBatchForm] = useState({
    batch_code: '',
    course_id: '',
    trainer_id: '',
    start_date: toISODate(new Date()),
    schedule_days: 'Mon, Wed, Fri',
    time_slot: '07:00 PM - 08:30 PM IST',
    training_mode: 'group_5_10',
  });
  const [creatingBatch, setCreatingBatch] = useState(false);

  // Settings form state
  const [orgSettings, setOrgSettings] = useState({
    brandName: 'HikeAxis',
    supportEmail: 'support@hikeaxis.in',
    defaultTimezone: 'Asia/Kolkata (IST)',
    requireEmailVerification: true,
    allowSelfStudentSignup: true,
  });

  const PAGE_SIZE = 8;

  const showToast = (type, text) => {
    setToast({ type, text });
    setTimeout(() => setToast({ type: '', text: '' }), 4500);
  };

  const askConfirm = (title, message, onConfirm) => {
    setConfirmDialog({ open: true, title, message, onConfirm });
  };

  const closeConfirm = () => {
    setConfirmDialog({ open: false, title: '', message: '', onConfirm: null });
  };

  const fetchAllData = useCallback(async () => {
    if (!supabase) {
      setLoading(false);
      return;
    }
    setLoading(true);
    try {
      const [
        coursesRes,
        profilesRes,
        rolesRes,
        batchesRes,
        enrollmentsRes,
        batchEnrollRes,
        demosRes,
        enquiriesRes,
      ] = await Promise.all([
        supabase.from('courses').select('*, pricing:course_pricing(*)').order('created_at', { ascending: false }),
        supabase.from('profiles').select('*').order('created_at', { ascending: false }),
        supabase.from('user_roles').select('*'),
        supabase.from('batches').select('*').order('created_at', { ascending: false }),
        supabase.from('enrollments').select('*').order('created_at', { ascending: false }),
        supabase.from('batch_enrollments').select('*'),
        supabase.from('demo_bookings').select('*').order('created_at', { ascending: false }),
        supabase.from('contact_enquiries').select('*').order('created_at', { ascending: false }),
      ]);

      setCourses(coursesRes.data || []);
      setProfilesList(profilesRes.data || []);
      setUserRolesList(rolesRes.data || []);
      setBatches(batchesRes.data || []);
      setEnrollments(enrollmentsRes.data || []);
      setBatchEnrollments(batchEnrollRes.data || []);
      setDemoBookings(demosRes.data || []);
      setEnquiries(enquiriesRes.data || []);
    } catch (err) {
      showToast('error', err.message || 'Failed to load workspace data.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchAllData();
  }, [fetchAllData]);

  const handleGlobalSearchKeyDown = (e) => {
    if (e.key === 'Enter' && globalSearch.trim()) {
      const q = globalSearch.trim().toLowerCase();
      if (q.includes('course')) setActiveTab('courses');
      else if (q.includes('student')) setActiveTab('students');
      else if (q.includes('trainer')) setActiveTab('trainers');
      else if (q.includes('cal') || q.includes('batch')) setActiveTab('calendar');
      else if (q.includes('report')) setActiveTab('reports');
      else {
        setUserSearch(globalSearch.trim());
        setStudentSearch(globalSearch.trim());
        setCourseSearch(globalSearch.trim());
      }
    }
  };

  const usersWithRoles = useMemo(() => {
    const roleMap = {};
    userRolesList.forEach((r) => {
      if (!roleMap[r.user_id]) roleMap[r.user_id] = new Set();
      if (r.role) roleMap[r.user_id].add(r.role);
    });
    return profilesList.map((p) => {
      const set = roleMap[p.id] || new Set();
      if (p.role) set.add(p.role);
      const roles = set.size > 0 ? Array.from(set) : ['student'];
      const primaryRole = roles.includes('admin')
        ? 'admin'
        : roles.includes('trainer')
        ? 'trainer'
        : 'student';
      return { ...p, roles, primaryRole };
    });
  }, [profilesList, userRolesList]);

  const studentsList = useMemo(
    () => usersWithRoles.filter((u) => u.roles.includes('student') || u.primaryRole === 'student'),
    [usersWithRoles]
  );

  const trainersList = useMemo(
    () => usersWithRoles.filter((u) => u.roles.includes('trainer')),
    [usersWithRoles]
  );

  const adminsList = useMemo(
    () => usersWithRoles.filter((u) => u.roles.includes('admin')),
    [usersWithRoles]
  );

  const courseMap = useMemo(() => {
    const m = {};
    courses.forEach((c) => {
      m[c.id] = c;
    });
    return m;
  }, [courses]);

  const userMap = useMemo(() => {
    const m = {};
    usersWithRoles.forEach((u) => {
      m[u.id] = u;
    });
    return m;
  }, [usersWithRoles]);

  const batchMap = useMemo(() => {
    const m = {};
    batches.forEach((b) => {
      m[b.id] = b;
    });
    return m;
  }, [batches]);

  const enrichedStudents = useMemo(() => {
    return studentsList.map((st) => {
      const stEnrollments = enrollments.filter(
        (e) => e.student_id === st.id || e.user_id === st.id || (st.email && e.email === st.email)
      );
      const stBatchLinks = batchEnrollments.filter(
        (be) => be.student_id === st.id || be.user_id === st.id
      );
      const assignedBatches = stBatchLinks.map((be) => batchMap[be.batch_id]).filter(Boolean);
      const enrolledCourses = stEnrollments.map((e) => courseMap[e.course_id]).filter(Boolean);
      return {
        ...st,
        enrollments: stEnrollments,
        assignedBatches,
        enrolledCourses,
      };
    });
  }, [studentsList, enrollments, batchEnrollments, batchMap, courseMap]);

  const handleRoleChange = async (targetUserId, newRole) => {
    if (!supabase) return;
    try {
      await supabase.from('profiles').update({ role: newRole }).eq('id', targetUserId);
      await supabase
        .from('user_roles')
        .upsert({ user_id: targetUserId, role: newRole }, { onConflict: 'user_id,role' });
      showToast('success', 'Role updated to ' + newRole.toUpperCase() + '.');
      fetchAllData();
    } catch (err) {
      showToast('error', err.message || 'Failed to update role.');
    }
  };

  const handleStatusToggle = async (targetUser) => {
    if (!supabase) return;
    const nextStatus = targetUser.status === 'inactive' ? 'active' : 'inactive';
    const { error } = await supabase
      .from('profiles')
      .update({ status: nextStatus })
      .eq('id', targetUser.id);
    if (error) showToast('error', error.message);
    else {
      showToast('success', (targetUser.full_name || 'User') + ' is now ' + nextStatus + '.');
      fetchAllData();
    }
  };

  const handleAssignCourseTrainer = async (courseId, trainerId) => {
    if (!supabase) return;
    const { error } = await supabase
      .from('courses')
      .update({ trainer_id: trainerId || null })
      .eq('id', courseId);
    if (error) showToast('error', error.message);
    else {
      showToast('success', 'Assigned trainer updated.');
      fetchAllData();
    }
  };

  const handleAssignStudentToBatch = async (studentId, batchId) => {
    if (!supabase || !studentId || !batchId) return;
    const { error } = await supabase
      .from('batch_enrollments')
      .upsert({ batch_id: batchId, student_id: studentId, status: 'active' }, { onConflict: 'batch_id,student_id' });
    if (error) showToast('error', error.message);
    else {
      showToast('success', 'Student assigned to batch.');
      setAssigningStudentId('');
      setSelectedBatchForAssign('');
      fetchAllData();
    }
  };

  const handleCreateBatch = async (e) => {
    e.preventDefault();
    if (!supabase || !newBatchForm.course_id) {
      showToast('error', 'Please choose a course first.');
      return;
    }
    setCreatingBatch(true);
    try {
      const payload = {
        batch_code: newBatchForm.batch_code.trim() || 'HA-' + Math.floor(100 + Math.random() * 900),
        course_id: newBatchForm.course_id,
        trainer_id: newBatchForm.trainer_id || null,
        start_date: newBatchForm.start_date || null,
        schedule_days: newBatchForm.schedule_days,
        time_slot: newBatchForm.time_slot,
        training_mode: newBatchForm.training_mode,
        status: 'upcoming',
      };
      const { error } = await supabase.from('batches').insert(payload);
      if (error) throw error;
      showToast('success', 'Batch ' + payload.batch_code + ' created.');
      setNewBatchForm((prev) => ({ ...prev, batch_code: '' }));
      fetchAllData();
    } catch (err) {
      showToast('error', err.message || 'Unable to create batch.');
    } finally {
      setCreatingBatch(false);
    }
  };

  const handleDeleteBatchConfirmed = async (batchId) => {
    if (!supabase) return;
    const { error } = await supabase.from('batches').delete().eq('id', batchId);
    if (error) showToast('error', error.message);
    else {
      showToast('success', 'Batch removed.');
      fetchAllData();
    }
  };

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
      const trainer = userMap[b.trainer_id];
      const label = (b.batch_code || 'Batch') + ' • ' + (course?.title || 'Course');
      const dayIndices = parseScheduleDays(b.schedule_days);
      const startObj = b.start_date ? new Date(b.start_date + 'T00:00:00') : null;

      if (b.start_date) {
        addEvt(b.start_date, {
          id: 'start-' + b.id,
          type: 'batch_start',
          title: 'Start: ' + label,
          time: b.time_slot || 'TBD',
          meta: trainer?.full_name || 'Unassigned',
          badgeColor: 'bg-[#173B66]/10 text-[#173B66] border-[#173B66]/20',
        });
      }

      if (dayIndices.length > 0) {
        for (let d = 1; d <= daysInMonth; d++) {
          const cur = new Date(year, month, d);
          if (startObj && cur < startObj) continue;
          if (dayIndices.includes(cur.getDay())) {
            addEvt(toISODate(cur), {
              id: 'sess-' + b.id + '-' + d,
              type: 'class_session',
              title: label,
              time: b.time_slot || 'Scheduled Session',
              meta: trainer?.full_name || 'Unassigned',
              badgeColor: 'bg-[#2875C7]/10 text-[#2875C7] border-[#2875C7]/25',
            });
          }
        }
      }
    });

    demoBookings.forEach((demo) => {
      const dateKey = (demo.preferred_date || demo.created_at || '').slice(0, 10);
      if (!dateKey) return;
      const course = courseMap[demo.course_id];
      addEvt(dateKey, {
        id: 'demo-' + demo.id,
        type: 'demo',
        title: 'Trial: ' + (demo.full_name || demo.name || 'Prospect'),
        time: demo.preferred_time || demo.time_slot || 'Free Demo',
        meta: course?.title || 'General Inquiry',
        badgeColor: 'bg-[#F59E0B]/15 text-[#92400E] border-[#F59E0B]/35',
      });
    });

    return map;
  }, [batches, demoBookings, calMonth, courseMap, userMap]);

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

  const filteredCourses = useMemo(() => {
    return courses.filter((c) => {
      const q = (courseSearch || globalSearch).toLowerCase();
      const matchesQ =
        !q ||
        (c.title || '').toLowerCase().includes(q) ||
        (c.category || '').toLowerCase().includes(q);
      const matchesLevel =
        courseLevelFilter === 'all' ||
        (c.level || '').toLowerCase() === courseLevelFilter.toLowerCase();
      return matchesQ && matchesLevel;
    });
  }, [courses, courseSearch, globalSearch, courseLevelFilter]);

  const filteredStudents = useMemo(() => {
    const list = enrichedStudents.filter((st) => {
      const q = (studentSearch || globalSearch).toLowerCase();
      const matchesQ =
        !q ||
        (st.full_name || '').toLowerCase().includes(q) ||
        (st.email || '').toLowerCase().includes(q) ||
        (st.phone || '').includes(q);
      const matchesBatch =
        studentBatchFilter === 'all' ||
        (studentBatchFilter === 'unassigned' && st.assignedBatches.length === 0) ||
        st.assignedBatches.some((b) => b.id === studentBatchFilter);
      return matchesQ && matchesBatch;
    });

    return [...list].sort((a, b) => {
      const nameA = (a.full_name || a.email || '').toLowerCase();
      const nameB = (b.full_name || b.email || '').toLowerCase();
      return studentSortAsc ? nameA.localeCompare(nameB) : nameB.localeCompare(nameA);
    });
  }, [enrichedStudents, studentSearch, globalSearch, studentBatchFilter, studentSortAsc]);

  const totalStudentPages = Math.max(1, Math.ceil(filteredStudents.length / PAGE_SIZE));
  const paginatedStudents = filteredStudents.slice(
    (studentPage - 1) * PAGE_SIZE,
    studentPage * PAGE_SIZE
  );

  const filteredUsers = useMemo(() => {
    return usersWithRoles.filter((u) => {
      const q = (userSearch || globalSearch).toLowerCase();
      const matchesQ =
        !q ||
        (u.full_name || '').toLowerCase().includes(q) ||
        (u.email || '').toLowerCase().includes(q);
      const matchesRole = userRoleFilter === 'all' || u.roles.includes(userRoleFilter);
      const st = u.status || 'active';
      const matchesStatus = userStatusFilter === 'all' || st === userStatusFilter;
      return matchesQ && matchesRole && matchesStatus;
    });
  }, [usersWithRoles, userSearch, globalSearch, userRoleFilter, userStatusFilter]);

  const totalUserPages = Math.max(1, Math.ceil(filteredUsers.length / PAGE_SIZE));
  const paginatedUsers = filteredUsers.slice((userPage - 1) * PAGE_SIZE, userPage * PAGE_SIZE);

  const exportCSV = () => {
    const headers = ['Name', 'Email', 'Phone', 'Roles', 'Status'];
    const rows = filteredUsers.map((u) => [
      '"' + (u.full_name || '').replace(/"/g, '""') + '"',
      '"' + (u.email || '') + '"',
      '"' + (u.phone || '') + '"',
      '"' + u.roles.join(', ') + '"',
      '"' + (u.status || 'active') + '"',
    ]);
    const csv = [headers.join(','), ...rows.map((r) => r.join(','))].join('\n');
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = 'hikeaxis-report-' + toISODate(new Date()) + '.csv';
    a.click();
    URL.revokeObjectURL(url);
    showToast('success', 'CSV report downloaded.');
  };

  const handleLogout = async () => {
    await signOut();
    navigate('/');
  };

  const currentNav = NAV_ITEMS.find((n) => n.id === activeTab) || NAV_ITEMS[0];
  const selectedDayEvents = calendarEventsByDate[selectedDateStr] || [];

  const renderSidebarContent = () => (
    <div className="flex h-full flex-col justify-between bg-[#173B66] text-white">
      <div>
        <div className="flex items-center justify-between border-b border-white/15 px-4 py-4">
          <div className="flex items-center gap-2.5 overflow-hidden">
            <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-[#2875C7] text-sm font-extrabold text-white shadow">
              HA
            </div>
            {!sidebarCollapsed && (
              <div className="truncate">
                <p className="truncate text-sm font-extrabold tracking-tight text-white">HikeAxis</p>
                <p className="truncate text-[11px] text-blue-200">Admin SaaS Suite</p>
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

        {['WORKSPACE', 'ADMINISTRATION'].map((groupName) => (
          <div key={groupName} className="px-2.5 pt-4">
            {!sidebarCollapsed && (
              <p className="px-3 text-[10px] font-bold uppercase tracking-wider text-blue-200/80">
                {groupName}
              </p>
            )}
            <nav className="mt-1.5 space-y-1">
              {NAV_ITEMS.filter((i) => i.group === groupName).map((item) => {
                const Icon = item.icon;
                const isActive = activeTab === item.id;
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
                      'flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-left text-xs font-semibold transition-all ' +
                      (isActive
                        ? 'bg-[#2875C7] text-white shadow-sm'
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
            <p className="truncate text-xs font-bold text-white">{profile?.full_name || 'Admin'}</p>
            <p className="truncate text-[11px] text-blue-200/80">{user?.email}</p>
            <div className="mt-2.5 flex gap-1.5">
              <button
                type="button"
                onClick={() => navigate('/trainer')}
                className="flex-1 rounded-lg bg-[#2875C7] px-2 py-1.5 text-[11px] font-semibold text-white hover:bg-[#1f62aa]"
              >
                Trainer View
              </button>
              <button
                type="button"
                onClick={handleLogout}
                className="inline-flex items-center gap-1 rounded-lg bg-[#DC4545]/20 px-2.5 py-1.5 text-[11px] font-semibold text-rose-200 hover:bg-[#DC4545]/35"
              >
                <LogOut className="h-3.5 w-3.5" />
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
          <div className="sticky top-0 h-screen">{renderSidebarContent()}</div>
        </aside>

        {/* Mobile Drawer Sidebar */}
        {mobileMenuOpen && (
          <div className="fixed inset-0 z-50 flex lg:hidden">
            <div className="w-64 max-w-[80vw]">{renderSidebarContent()}</div>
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
                aria-label="Open navigation menu"
              >
                <Menu className="h-4 w-4" />
              </button>
              <div className="truncate">
                <h1 className="truncate text-base font-extrabold text-[#172B45] sm:text-lg">
                  {currentNav.label}
                </h1>
              </div>
            </div>

            <div className="flex items-center gap-2.5 sm:gap-3">
              {/* Header Search Bar */}
              <div className="relative hidden md:block w-64">
                <Search className="absolute left-3 top-1/2 h-3.5 w-3.5 -translate-y-1/2 text-[#667085]" />
                <input
                  type="text"
                  value={globalSearch}
                  onChange={(e) => setGlobalSearch(e.target.value)}
                  onKeyDown={handleGlobalSearchKeyDown}
                  placeholder="Search courses, students, users..."
                  className="w-full rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] py-1.5 pl-9 pr-3 text-xs text-[#172B45] placeholder:text-[#667085] focus:border-[#2875C7] focus:bg-white focus:outline-none"
                />
              </div>

              {/* Refresh Button */}
              <button
                type="button"
                onClick={fetchAllData}
                title="Sync latest data"
                className="rounded-lg border border-[#E2E8F0] bg-white p-2 text-[#172B45] hover:bg-[#F5F7FA]"
              >
                <RefreshCw className={'h-4 w-4 ' + (loading ? 'animate-spin text-[#2875C7]' : '')} />
              </button>

              {/* Notification Bell & Popover */}
              <div className="relative">
                <button
                  type="button"
                  onClick={() => {
                    setNotificationsOpen((o) => !o);
                    setProfileMenuOpen(false);
                  }}
                  title="Notifications"
                  className="relative rounded-lg border border-[#E2E8F0] bg-white p-2 text-[#172B45] hover:bg-[#F5F7FA]"
                >
                  <Bell className="h-4 w-4" />
                  {(demoBookings.length > 0 || enquiries.length > 0) && (
                    <span className="absolute right-1.5 top-1.5 h-2 w-2 rounded-full bg-[#F59E0B]" />
                  )}
                </button>

                {notificationsOpen && (
                  <div className="absolute right-0 mt-2 w-80 rounded-xl border border-[#E2E8F0] bg-white p-4 shadow-lg z-40">
                    <div className="flex items-center justify-between border-b border-[#E2E8F0] pb-2.5">
                      <span className="text-xs font-extrabold text-[#172B45]">Notifications</span>
                      <span className="rounded-full bg-[#2875C7]/10 px-2 py-0.5 text-[10px] font-bold text-[#2875C7]">
                        {demoBookings.length + enquiries.length} Alerts
                      </span>
                    </div>
                    <div className="mt-2.5 max-h-60 space-y-2 overflow-y-auto text-xs">
                      {demoBookings.slice(0, 3).map((d) => (
                        <div key={d.id} className="rounded-lg bg-[#F5F7FA] p-2.5">
                          <p className="font-bold text-[#172B45]">
                            Demo Request: {d.full_name || d.name || 'Prospect'}
                          </p>
                          <p className="text-[11px] text-[#667085]">
                            {d.preferred_date || 'Upcoming'} • {d.preferred_time || 'Slot TBD'}
                          </p>
                        </div>
                      ))}
                      {enquiries.slice(0, 2).map((enq) => (
                        <div key={enq.id} className="rounded-lg bg-[#F5F7FA] p-2.5">
                          <p className="font-bold text-[#172B45]">
                            Enquiry: {enq.full_name || enq.name || 'Visitor'}
                          </p>
                          <p className="truncate text-[11px] text-[#667085]">
                            {enq.subject || enq.message || 'Course enquiry'}
                          </p>
                        </div>
                      ))}
                      {demoBookings.length === 0 && enquiries.length === 0 && (
                        <p className="py-4 text-center text-[#667085]">No new notifications.</p>
                      )}
                    </div>
                  </div>
                )}
              </div>

              {/* Admin Profile Dropdown */}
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
                    {(profile?.full_name || user?.email || 'A').slice(0, 1).toUpperCase()}
                  </span>
                  <span className="hidden sm:inline max-w-[120px] truncate">
                    {profile?.full_name || 'Admin'}
                  </span>
                  <ChevronDown className="h-3.5 w-3.5 text-[#667085]" />
                </button>

                {profileMenuOpen && (
                  <div className="absolute right-0 mt-2 w-52 rounded-xl border border-[#E2E8F0] bg-white p-1.5 shadow-lg z-40 text-xs">
                    <button
                      type="button"
                      onClick={() => {
                        setActiveTab('settings');
                        setProfileMenuOpen(false);
                      }}
                      className="flex w-full items-center gap-2 rounded-lg px-3 py-2 text-left font-semibold text-[#172B45] hover:bg-[#F5F7FA]"
                    >
                      <Settings className="h-3.5 w-3.5 text-[#667085]" />
                      Portal Settings
                    </button>
                    <button
                      type="button"
                      onClick={() => {
                        setProfileMenuOpen(false);
                        navigate('/trainer');
                      }}
                      className="flex w-full items-center gap-2 rounded-lg px-3 py-2 text-left font-semibold text-[#172B45] hover:bg-[#F5F7FA]"
                    >
                      <UserCheck className="h-3.5 w-3.5 text-[#2875C7]" />
                      Switch to Trainer View
                    </button>
                    <div className="my-1 border-t border-[#E2E8F0]" />
                    <button
                      type="button"
                      onClick={handleLogout}
                      className="flex w-full items-center gap-2 rounded-lg px-3 py-2 text-left font-semibold text-[#DC4545] hover:bg-rose-50"
                    >
                      <LogOut className="h-3.5 w-3.5" />
                      Sign Out
                    </button>
                  </div>
                )}
              </div>
            </div>
          </header>

          {/* Toast Feedback Banner */}
          {toast.text && (
            <div className="mx-4 mt-4 sm:mx-6">
              <div
                className={
                  'flex items-center justify-between rounded-xl border px-4 py-3 text-xs font-semibold shadow-xs ' +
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

          {/* Main Workspace Body */}
          <main className="ha-portal-main flex-1 p-4 sm:p-6">
            {/* MODULE: DASHBOARD OVERVIEW (ONLY TAB WITH TOP KPI CARDS) */}
            {activeTab === 'overview' && (
              <div className="space-y-6">
                <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
                  <button
                    type="button"
                    onClick={() => setActiveTab('users')}
                    className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-white p-5 text-left shadow-xs transition hover:border-[#2875C7] hover:shadow-md"
                  >
                    <div>
                      <p className="text-xs font-semibold text-[#667085]">Total Users</p>
                      <p className="mt-1 text-2xl font-extrabold text-[#172B45]">{usersWithRoles.length}</p>
                      <p className="mt-1 text-[11px] font-medium text-[#2875C7]">
                        {adminsList.length} Admin • {trainersList.length} Trainers →
                      </p>
                    </div>
                    <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#173B66]/10 text-[#173B66]">
                      <Users className="h-5 w-5" />
                    </div>
                  </button>

                  <button
                    type="button"
                    onClick={() => setActiveTab('students')}
                    className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-white p-5 text-left shadow-xs transition hover:border-[#16A36A] hover:shadow-md"
                  >
                    <div>
                      <p className="text-xs font-semibold text-[#667085]">Students & Enrollments</p>
                      <p className="mt-1 text-2xl font-extrabold text-[#172B45]">{studentsList.length}</p>
                      <p className="mt-1 text-[11px] font-bold text-[#16A36A]">
                        {enrollments.length} Active Enrollments →
                      </p>
                    </div>
                    <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#16A36A]/10 text-[#16A36A]">
                      <GraduationCap className="h-5 w-5" />
                    </div>
                  </button>

                  <button
                    type="button"
                    onClick={() => setActiveTab('courses')}
                    className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-white p-5 text-left shadow-xs transition hover:border-[#2875C7] hover:shadow-md"
                  >
                    <div>
                      <p className="text-xs font-semibold text-[#667085]">Published Courses</p>
                      <p className="mt-1 text-2xl font-extrabold text-[#172B45]">{courses.length}</p>
                      <p className="mt-1 text-[11px] font-medium text-[#667085]">
                        {batches.length} Active Batches →
                      </p>
                    </div>
                    <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#2875C7]/10 text-[#2875C7]">
                      <BookOpen className="h-5 w-5" />
                    </div>
                  </button>

                  <button
                    type="button"
                    onClick={() => setActiveTab('calendar')}
                    className="flex items-center justify-between rounded-xl border border-[#E2E8F0] bg-white p-5 text-left shadow-xs transition hover:border-[#F59E0B] hover:shadow-md"
                  >
                    <div>
                      <p className="text-xs font-semibold text-[#667085]">Demo & Trial Bookings</p>
                      <p className="mt-1 text-2xl font-extrabold text-[#172B45]">{demoBookings.length}</p>
                      <p className="mt-1 text-[11px] font-bold text-[#F59E0B]">
                        Open Live Calendar →
                      </p>
                    </div>
                    <div className="flex h-11 w-11 items-center justify-center rounded-xl bg-[#F59E0B]/15 text-[#D97706]">
                      <Sparkles className="h-5 w-5" />
                    </div>
                  </button>
                </div>

                <div className="grid gap-6 lg:grid-cols-2">
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                    <div className="flex items-center justify-between">
                      <h2 className="text-sm font-extrabold text-[#172B45]">Recent Student Enrollments</h2>
                      <button
                        type="button"
                        onClick={() => setActiveTab('students')}
                        className="text-xs font-bold text-[#2875C7] hover:underline"
                      >
                        Manage Students
                      </button>
                    </div>
                    <div className="mt-4 divide-y divide-[#E2E8F0]">
                      {enrollments.slice(0, 5).map((enr) => {
                        const st = userMap[enr.student_id] || userMap[enr.user_id];
                        const crs = courseMap[enr.course_id];
                        return (
                          <div key={enr.id} className="flex items-center justify-between py-3 text-xs">
                            <div>
                              <p className="font-bold text-[#172B45]">
                                {st?.full_name || enr.full_name || enr.email || 'Student'}
                              </p>
                              <p className="text-[#667085]">{crs?.title || 'Course Enrollment'}</p>
                            </div>
                            <span className="rounded-full bg-[#16A36A]/10 px-2.5 py-1 text-[11px] font-bold text-[#16A36A]">
                              {TRAINING_MODE_SHORT_LABELS[enr.training_mode] || enr.status || 'Active'}
                            </span>
                          </div>
                        );
                      })}
                      {enrollments.length === 0 && (
                        <p className="py-6 text-center text-xs text-[#667085]">No enrollments yet.</p>
                      )}
                    </div>
                  </div>

                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                    <div className="flex items-center justify-between">
                      <h2 className="text-sm font-extrabold text-[#172B45]">Scheduled Batches</h2>
                      <button
                        type="button"
                        onClick={() => setActiveTab('calendar')}
                        className="text-xs font-bold text-[#2875C7] hover:underline"
                      >
                        View Calendar
                      </button>
                    </div>
                    <div className="mt-4 divide-y divide-[#E2E8F0]">
                      {batches.slice(0, 5).map((b) => {
                        const crs = courseMap[b.course_id];
                        const tr = userMap[b.trainer_id];
                        return (
                          <div key={b.id} className="flex items-center justify-between py-3 text-xs">
                            <div>
                              <p className="font-bold text-[#172B45]">
                                {b.batch_code || 'Batch'} • {crs?.title || 'Course'}
                              </p>
                              <p className="text-[#667085]">
                                {b.schedule_days || 'Flexible'} • {b.time_slot || 'TBD'} •{' '}
                                {tr?.full_name || 'Unassigned'}
                              </p>
                            </div>
                            <span className="rounded-full bg-[#173B66]/10 px-2.5 py-1 text-[11px] font-bold text-[#173B66]">
                              {b.start_date || 'Upcoming'}
                            </span>
                          </div>
                        );
                      })}
                      {batches.length === 0 && (
                        <p className="py-6 text-center text-xs text-[#667085]">No batches scheduled yet.</p>
                      )}
                    </div>
                  </div>
                </div>
              </div>
            )}

            {/* MODULE: COURSE MANAGEMENT */}
            {activeTab === 'courses' && (
              <div className="space-y-5">
                <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-[#E2E8F0] bg-white p-4 shadow-xs">
                  <div className="relative flex-1 min-w-[220px]">
                    <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#667085]" />
                    <input
                      type="text"
                      value={courseSearch}
                      onChange={(e) => setCourseSearch(e.target.value)}
                      placeholder="Search courses..."
                      className="w-full rounded-lg border border-[#E2E8F0] py-2 pl-9 pr-3 text-xs text-[#172B45] focus:border-[#2875C7] focus:outline-none"
                    />
                  </div>
                  <select
                    value={courseLevelFilter}
                    onChange={(e) => setCourseLevelFilter(e.target.value)}
                    className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs font-semibold text-[#172B45]"
                  >
                    <option value="all">All Levels</option>
                    <option value="Beginner">Beginner</option>
                    <option value="Intermediate">Intermediate</option>
                    <option value="Advanced">Advanced</option>
                    <option value="Professional">Professional</option>
                  </select>
                  <button
                    type="button"
                    onClick={() => setCourseEditorOpen((v) => !v)}
                    className="inline-flex items-center gap-1.5 rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white hover:bg-[#2875C7]"
                  >
                    <Plus className="h-4 w-4" />
                    {courseEditorOpen ? 'Close Course Form' : 'New / Edit Course'}
                  </button>
                </div>

                {courseEditorOpen && (
                  <div className="rounded-xl border border-[#2875C7]/40 bg-white p-5 shadow-xs">
                    <div className="mb-4 flex items-center justify-between border-b border-[#E2E8F0] pb-3">
                      <h2 className="text-sm font-extrabold text-[#172B45]">
                        Course Builder & Editor
                      </h2>
                      <button
                        type="button"
                        onClick={() => setCourseEditorOpen(false)}
                        className="rounded-lg border border-[#E2E8F0] px-3 py-1 text-xs font-semibold text-[#667085] hover:bg-[#F5F7FA]"
                      >
                        Cancel / Back
                      </button>
                    </div>
                    <AdminCoursesTab courses={courses} onRefresh={fetchAllData} />
                  </div>
                )}

                <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
                  {filteredCourses.map((course) => {
                    const starting = getStartingCoursePrice(course.pricing || []);
                    const assignedTrainer = userMap[course.trainer_id];
                    const enrolledCount = enrollments.filter((e) => e.course_id === course.id).length;

                    return (
                      <div
                        key={course.id}
                        className="flex flex-col justify-between overflow-hidden rounded-xl border border-[#E2E8F0] bg-white shadow-xs transition hover:border-[#2875C7] hover:shadow-md"
                      >
                        <div>
                          <div className="relative h-36 w-full overflow-hidden bg-[#172B45]">
                            {course.image_url ? (
                              <img
                                src={course.image_url}
                                alt={course.title}
                                className="h-full w-full object-cover"
                              />
                            ) : (
                              <CourseArtwork course={course} />
                            )}
                            <span className="absolute left-2.5 top-2.5 rounded-md bg-white/95 px-2 py-0.5 text-[10px] font-bold text-[#172B45]">
                              {course.level || 'Professional'}
                            </span>
                          </div>
                          <div className="p-4">
                            <h3 className="line-clamp-2 text-sm font-bold text-[#172B45]">
                              {course.title}
                            </h3>
                            <p className="mt-1 text-[11px] text-[#667085]">
                              Trainer:{' '}
                              <strong className="text-[#172B45]">
                                {assignedTrainer?.full_name || 'Unassigned'}
                              </strong>
                            </p>
                            <div className="mt-3 flex items-center justify-between border-t border-[#E2E8F0] pt-2.5 text-xs">
                              <span className="font-extrabold text-[#173B66]">
                                {starting ? formatINR(starting.effectivePrice) : 'Custom Fee'}
                              </span>
                              <span className="rounded-full bg-[#F5F7FA] px-2 py-0.5 text-[10px] font-bold text-[#667085]">
                                {enrolledCount} Students
                              </span>
                            </div>
                          </div>
                        </div>
                        <div className="border-t border-[#E2E8F0] bg-[#F5F7FA] p-3">
                          <button
                            type="button"
                            onClick={() => setCourseEditorOpen(true)}
                            className="flex w-full items-center justify-center gap-1.5 rounded-lg border border-[#E2E8F0] bg-white py-2 text-xs font-bold text-[#173B66] hover:border-[#2875C7] hover:text-[#2875C7]"
                          >
                            <Edit3 className="h-3.5 w-3.5" />
                            Edit Course
                          </button>
                        </div>
                      </div>
                    );
                  })}
                </div>
              </div>
            )}

            {/* MODULE: STUDENT MANAGEMENT */}
            {activeTab === 'students' && (
              <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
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
                      placeholder="Search students by name, email, or phone..."
                      className="w-full rounded-lg border border-[#E2E8F0] py-2 pl-9 pr-3 text-xs text-[#172B45] focus:border-[#2875C7] focus:outline-none"
                    />
                  </div>
                  <select
                    value={studentBatchFilter}
                    onChange={(e) => {
                      setStudentBatchFilter(e.target.value);
                      setStudentPage(1);
                    }}
                    className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs font-semibold text-[#172B45]"
                  >
                    <option value="all">All Batches</option>
                    <option value="unassigned">Unassigned Batch</option>
                    {batches.map((b) => (
                      <option key={b.id} value={b.id}>
                        {b.batch_code || 'Batch'} — {courseMap[b.course_id]?.title || 'Course'}
                      </option>
                    ))}
                  </select>
                </div>

                <div className="ha-table-wrap mt-4">
                  <table className="w-full text-left text-xs">
                    <thead>
                      <tr className="border-b border-[#E2E8F0] text-[11px] font-bold uppercase text-[#667085]">
                        <th className="py-3 pr-4">
                          <button
                            type="button"
                            onClick={() => setStudentSortAsc((s) => !s)}
                            className="inline-flex items-center gap-1 hover:text-[#172B45]"
                          >
                            Student <ArrowUpDown className="h-3 w-3" />
                          </button>
                        </th>
                        <th className="py-3 pr-4">Enrolled Courses</th>
                        <th className="py-3 pr-4">Batch</th>
                        <th className="py-3 pr-4">Status</th>
                        <th className="py-3 text-right">Actions</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-[#E2E8F0]">
                      {paginatedStudents.map((st) => (
                        <tr key={st.id} className="hover:bg-[#F5F7FA]/70">
                          <td className="py-3 pr-4">
                            <p className="font-bold text-[#172B45]">{st.full_name || 'Student'}</p>
                            <p className="text-[11px] text-[#667085]">{st.email}</p>
                          </td>
                          <td className="py-3 pr-4">
                            {st.enrolledCourses.length > 0 ? (
                              <div className="flex flex-wrap gap-1">
                                {st.enrolledCourses.map((c) => (
                                  <span
                                    key={c.id}
                                    className="rounded-md bg-[#2875C7]/10 px-2 py-0.5 text-[11px] font-semibold text-[#2875C7]"
                                  >
                                    {c.title}
                                  </span>
                                ))}
                              </div>
                            ) : (
                              <span className="text-[#667085]">—</span>
                            )}
                          </td>
                          <td className="py-3 pr-4">
                            {st.assignedBatches.length > 0 ? (
                              st.assignedBatches.map((b) => (
                                <span
                                  key={b.id}
                                  className="mr-1 rounded-md bg-[#173B66]/10 px-2 py-0.5 text-[11px] font-bold text-[#173B66]"
                                >
                                  {b.batch_code || 'Batch'}
                                </span>
                              ))
                            ) : (
                              <span className="rounded-md bg-[#F59E0B]/15 px-2 py-0.5 text-[11px] font-semibold text-[#B45309]">
                                Unassigned
                              </span>
                            )}
                          </td>
                          <td className="py-3 pr-4">
                            <span className="inline-flex items-center gap-1 rounded-full bg-[#16A36A]/10 px-2.5 py-0.5 text-[11px] font-bold text-[#16A36A]">
                              <CheckCircle2 className="h-3 w-3" />
                              {st.status || 'Active'}
                            </span>
                          </td>
                          <td className="py-3 text-right">
                            <div className="inline-flex items-center gap-1.5">
                              <button
                                type="button"
                                onClick={() => setInspectedStudent(st)}
                                className="rounded-lg border border-[#E2E8F0] bg-white p-1.5 text-[#172B45] hover:bg-[#F5F7FA]"
                                title="View Student Profile"
                              >
                                <Eye className="h-3.5 w-3.5" />
                              </button>
                              {assigningStudentId === st.id ? (
                                <>
                                  <select
                                    value={selectedBatchForAssign}
                                    onChange={(e) => setSelectedBatchForAssign(e.target.value)}
                                    className="rounded-lg border border-[#E2E8F0] px-2 py-1 text-[11px]"
                                  >
                                    <option value="">Batch...</option>
                                    {batches.map((b) => (
                                      <option key={b.id} value={b.id}>
                                        {b.batch_code || 'Batch'}
                                      </option>
                                    ))}
                                  </select>
                                  <button
                                    type="button"
                                    onClick={() => handleAssignStudentToBatch(st.id, selectedBatchForAssign)}
                                    className="rounded-lg bg-[#173B66] px-2.5 py-1 text-[11px] font-bold text-white"
                                  >
                                    Save
                                  </button>
                                  <button
                                    type="button"
                                    onClick={() => setAssigningStudentId('')}
                                    className="rounded-lg border border-[#E2E8F0] px-2 py-1 text-[11px] text-[#667085]"
                                  >
                                    Cancel
                                  </button>
                                </>
                              ) : (
                                <button
                                  type="button"
                                  onClick={() => {
                                    setAssigningStudentId(st.id);
                                    setSelectedBatchForAssign('');
                                  }}
                                  className="rounded-lg border border-[#E2E8F0] bg-white px-2.5 py-1 text-[11px] font-bold text-[#173B66] hover:border-[#2875C7]"
                                >
                                  + Batch
                                </button>
                              )}
                            </div>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>

                {/* Pagination */}
                <div className="mt-4 flex items-center justify-between text-xs text-[#667085]">
                  <span>
                    Page {studentPage} of {totalStudentPages} ({filteredStudents.length} students)
                  </span>
                  <div className="flex gap-1.5">
                    <button
                      type="button"
                      disabled={studentPage <= 1}
                      onClick={() => setStudentPage((p) => Math.max(1, p - 1))}
                      className="rounded-lg border border-[#E2E8F0] px-3 py-1 font-semibold disabled:opacity-40"
                    >
                      Previous
                    </button>
                    <button
                      type="button"
                      disabled={studentPage >= totalStudentPages}
                      onClick={() => setStudentPage((p) => Math.min(totalStudentPages, p + 1))}
                      className="rounded-lg border border-[#E2E8F0] px-3 py-1 font-semibold disabled:opacity-40"
                    >
                      Next
                    </button>
                  </div>
                </div>
              </div>
            )}

            {/* MODULE: TRAINERS & COURSE ROSTERS */}
            {activeTab === 'trainers' && (
              <div className="space-y-6">
                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                  <div className="flex flex-wrap items-center justify-between gap-4">
                    <div>
                      <h2 className="text-sm font-extrabold text-[#172B45]">
                        Trainers ({trainersList.length})
                      </h2>
                      <p className="text-xs text-[#667085]">
                        View active trainers or promote a user to Trainer.
                      </p>
                    </div>
                    <div className="flex items-center gap-2">
                      <select
                        value={promoteUserId}
                        onChange={(e) => setPromoteUserId(e.target.value)}
                        className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                      >
                        <option value="">Select user...</option>
                        {usersWithRoles
                          .filter((u) => !u.roles.includes('trainer'))
                          .map((u) => (
                            <option key={u.id} value={u.id}>
                              {u.full_name || u.email}
                            </option>
                          ))}
                      </select>
                      <button
                        type="button"
                        disabled={!promoteUserId}
                        onClick={() => {
                          handleRoleChange(promoteUserId, 'trainer');
                          setPromoteUserId('');
                        }}
                        className="rounded-lg bg-[#173B66] px-3.5 py-2 text-xs font-bold text-white disabled:opacity-40"
                      >
                        Make Trainer
                      </button>
                    </div>
                  </div>

                  <div className="mt-4 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
                    {trainersList.map((tr) => {
                      const trCourses = courses.filter((c) => c.trainer_id === tr.id);
                      return (
                        <div
                          key={tr.id}
                          className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-4"
                        >
                          <div className="flex items-center justify-between">
                            <p className="text-sm font-bold text-[#172B45]">
                              {tr.full_name || 'Trainer'}
                            </p>
                            <span className="rounded-full bg-[#173B66] px-2.5 py-0.5 text-[10px] font-bold text-white">
                              Trainer
                            </span>
                          </div>
                          <p className="mt-0.5 text-[11px] text-[#667085]">{tr.email}</p>
                          <p className="mt-2.5 text-[11px] font-bold text-[#172B45]">
                            Courses ({trCourses.length}):
                          </p>
                          <div className="mt-1 flex flex-wrap gap-1">
                            {trCourses.length > 0 ? (
                              trCourses.map((c) => (
                                <span
                                  key={c.id}
                                  className="rounded-md border border-[#E2E8F0] bg-white px-2 py-0.5 text-[10px] font-semibold text-[#172B45]"
                                >
                                  {c.title}
                                </span>
                              ))
                            ) : (
                              <span className="text-[11px] text-[#667085]">None assigned</span>
                            )}
                          </div>
                        </div>
                      );
                    })}
                  </div>
                </div>

                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                  <div className="flex flex-wrap items-center justify-between gap-3">
                    <div>
                      <h2 className="text-sm font-extrabold text-[#172B45]">
                        Course-by-Course Trainer & Enrolled Students
                      </h2>
                      <p className="text-xs text-[#667085]">
                        Each course displayed separately with its trainer and enrolled students.
                      </p>
                    </div>
                    <select
                      value={selectedCourseRosterId}
                      onChange={(e) => setSelectedCourseRosterId(e.target.value)}
                      className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs font-semibold text-[#172B45]"
                    >
                      <option value="all">All Courses ({courses.length})</option>
                      {courses.map((c) => (
                        <option key={c.id} value={c.id}>
                          {c.title}
                        </option>
                      ))}
                    </select>
                  </div>

                  <div className="mt-5 space-y-4">
                    {courses
                      .filter((c) => selectedCourseRosterId === 'all' || c.id === selectedCourseRosterId)
                      .map((course) => {
                        const courseEnrs = enrollments.filter((e) => e.course_id === course.id);
                        return (
                          <div
                            key={course.id}
                            className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA]/60 p-5"
                          >
                            <div className="flex flex-wrap items-center justify-between gap-3 border-b border-[#E2E8F0] pb-3.5">
                              <div>
                                <h3 className="text-sm font-extrabold text-[#172B45]">
                                  {course.title}
                                </h3>
                                <p className="text-[11px] text-[#667085]">
                                  {courseEnrs.length} Enrolled Students
                                </p>
                              </div>
                              <div className="flex items-center gap-2">
                                <span className="text-[11px] font-semibold text-[#667085]">
                                  Trainer:
                                </span>
                                <select
                                  value={course.trainer_id || ''}
                                  onChange={(e) => handleAssignCourseTrainer(course.id, e.target.value)}
                                  className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-1.5 text-xs font-semibold text-[#172B45]"
                                >
                                  <option value="">Unassigned</option>
                                  {trainersList.map((tr) => (
                                    <option key={tr.id} value={tr.id}>
                                      {tr.full_name || tr.email}
                                    </option>
                                  ))}
                                </select>
                              </div>
                            </div>

                            <div className="mt-3.5">
                              {courseEnrs.length > 0 ? (
                                <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
                                  {courseEnrs.map((enr) => {
                                    const st = userMap[enr.student_id] || userMap[enr.user_id];
                                    return (
                                      <div
                                        key={enr.id}
                                        className="flex items-center justify-between rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs"
                                      >
                                        <div className="min-w-0">
                                          <p className="truncate font-bold text-[#172B45]">
                                            {st?.full_name || enr.full_name || 'Student'}
                                          </p>
                                          <p className="truncate text-[11px] text-[#667085]">
                                            {st?.email || enr.email}
                                          </p>
                                        </div>
                                        <span className="ml-2 rounded bg-[#16A36A]/10 px-2 py-0.5 text-[10px] font-bold text-[#16A36A]">
                                          {TRAINING_MODE_SHORT_LABELS[enr.training_mode] || 'Enrolled'}
                                        </span>
                                      </div>
                                    );
                                  })}
                                </div>
                              ) : (
                                <p className="text-xs text-[#667085]">
                                  No students enrolled in this course yet.
                                </p>
                              )}
                            </div>
                          </div>
                        );
                      })}
                  </div>
                </div>
              </div>
            )}

            {/* MODULE: MANAGE USERS */}
            {activeTab === 'users' && (
              <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div className="relative flex-1 min-w-[220px]">
                    <Search className="absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-[#667085]" />
                    <input
                      type="text"
                      value={userSearch}
                      onChange={(e) => {
                        setUserSearch(e.target.value);
                        setUserPage(1);
                      }}
                      placeholder="Search users by name or email..."
                      className="w-full rounded-lg border border-[#E2E8F0] py-2 pl-9 pr-3 text-xs text-[#172B45] focus:border-[#2875C7] focus:outline-none"
                    />
                  </div>
                  <div className="flex flex-wrap gap-2">
                    <select
                      value={userRoleFilter}
                      onChange={(e) => {
                        setUserRoleFilter(e.target.value);
                        setUserPage(1);
                      }}
                      className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs font-semibold text-[#172B45]"
                    >
                      <option value="all">All Roles</option>
                      <option value="student">Student</option>
                      <option value="trainer">Trainer</option>
                      <option value="admin">Admin</option>
                    </select>
                    <select
                      value={userStatusFilter}
                      onChange={(e) => {
                        setUserStatusFilter(e.target.value);
                        setUserPage(1);
                      }}
                      className="rounded-lg border border-[#E2E8F0] bg-white px-3 py-2 text-xs font-semibold text-[#172B45]"
                    >
                      <option value="all">All Status</option>
                      <option value="active">Active</option>
                      <option value="inactive">Inactive</option>
                    </select>
                    <button
                      type="button"
                      onClick={exportCSV}
                      className="inline-flex items-center gap-1.5 rounded-lg bg-[#173B66] px-3.5 py-2 text-xs font-bold text-white hover:bg-[#2875C7]"
                    >
                      <Download className="h-3.5 w-3.5" />
                      Export CSV
                    </button>
                  </div>
                </div>

                <div className="ha-table-wrap mt-4">
                  <table className="w-full text-left text-xs">
                    <thead>
                      <tr className="border-b border-[#E2E8F0] text-[11px] font-bold uppercase text-[#667085]">
                        <th className="py-3 pr-4">Name</th>
                        <th className="py-3 pr-4">Email</th>
                        <th className="py-3 pr-4">Role</th>
                        <th className="py-3 pr-4">Status</th>
                        <th className="py-3 text-right">Action</th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-[#E2E8F0]">
                      {paginatedUsers.map((u) => {
                        const isActive = (u.status || 'active') === 'active';
                        return (
                          <tr key={u.id} className="hover:bg-[#F5F7FA]/70">
                            <td className="py-3 pr-4 font-bold text-[#172B45]">
                              {u.full_name || 'Member'}
                            </td>
                            <td className="py-3 pr-4 text-[#667085]">{u.email}</td>
                            <td className="py-3 pr-4">
                              <select
                                value={u.primaryRole}
                                onChange={(e) => handleRoleChange(u.id, e.target.value)}
                                className="rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] px-2.5 py-1 text-[11px] font-bold text-[#172B45]"
                              >
                                <option value="student">Student</option>
                                <option value="trainer">Trainer</option>
                                <option value="admin">Admin</option>
                              </select>
                            </td>
                            <td className="py-3 pr-4">
                              <span
                                className={
                                  'rounded-full px-2.5 py-0.5 text-[11px] font-bold ' +
                                  (isActive
                                    ? 'bg-[#16A36A]/10 text-[#16A36A]'
                                    : 'bg-[#F59E0B]/15 text-[#B45309]')
                                }
                              >
                                {isActive ? 'Active' : 'Inactive'}
                              </span>
                            </td>
                            <td className="py-3 text-right">
                              <button
                                type="button"
                                onClick={() => handleStatusToggle(u)}
                                className="rounded-lg border border-[#E2E8F0] bg-white px-2.5 py-1 text-[11px] font-semibold text-[#172B45] hover:bg-[#F5F7FA]"
                              >
                                {isActive ? 'Deactivate' : 'Activate'}
                              </button>
                            </td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>

                <div className="mt-4 flex items-center justify-between text-xs text-[#667085]">
                  <span>
                    Page {userPage} of {totalUserPages} ({filteredUsers.length} users)
                  </span>
                  <div className="flex gap-1.5">
                    <button
                      type="button"
                      disabled={userPage <= 1}
                      onClick={() => setUserPage((p) => Math.max(1, p - 1))}
                      className="rounded-lg border border-[#E2E8F0] px-3 py-1 font-semibold disabled:opacity-40"
                    >
                      Previous
                    </button>
                    <button
                      type="button"
                      disabled={userPage >= totalUserPages}
                      onClick={() => setUserPage((p) => Math.min(totalUserPages, p + 1))}
                      className="rounded-lg border border-[#E2E8F0] px-3 py-1 font-semibold disabled:opacity-40"
                    >
                      Next
                    </button>
                  </div>
                </div>
              </div>
            )}

            {/* MODULE: ENQUIRIES & DEMO BOOKINGS / BATCHES & TRIALS */}
            {(activeTab === 'enquiries' || activeTab === 'batches') && (
              <div className="grid gap-6 lg:grid-cols-2">
                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                  <h2 className="text-sm font-extrabold text-[#172B45]">
                    Free Demo & Trial Bookings ({demoBookings.length})
                  </h2>
                  <div className="mt-4 space-y-2.5">
                    {demoBookings.map((d) => (
                      <div key={d.id} className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-3.5 text-xs">
                        <p className="font-bold text-[#172B45]">
                          {d.full_name || d.name || 'Prospect'} • {d.phone || d.email || ''}
                        </p>
                        <p className="mt-1 text-[#667085]">
                          Course: <strong>{courseMap[d.course_id]?.title || 'General'}</strong> •{' '}
                          {d.preferred_date || 'Date TBD'} ({d.preferred_time || 'Time TBD'})
                        </p>
                      </div>
                    ))}
                    {demoBookings.length === 0 && (
                      <p className="py-6 text-center text-xs text-[#667085]">No demo bookings yet.</p>
                    )}
                  </div>
                </div>

                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                  <h2 className="text-sm font-extrabold text-[#172B45]">
                    Contact Enquiries ({enquiries.length})
                  </h2>
                  <div className="mt-4 space-y-2.5">
                    {enquiries.map((enq) => (
                      <div key={enq.id} className="rounded-xl border border-[#E2E8F0] bg-[#F5F7FA] p-3.5 text-xs">
                        <p className="font-bold text-[#172B45]">
                          {enq.full_name || enq.name || 'Visitor'} • {enq.email || ''}
                        </p>
                        <p className="mt-1 text-[#667085]">{enq.message || enq.subject || ''}</p>
                      </div>
                    ))}
                    {enquiries.length === 0 && (
                      <p className="py-6 text-center text-xs text-[#667085]">No enquiries yet.</p>
                    )}
                  </div>
                </div>
              </div>
            )}

            {/* MODULE: INTERACTIVE CALENDAR */}
            {activeTab === 'calendar' && (
              <div className="grid gap-6 lg:grid-cols-12">
                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs lg:col-span-8">
                  <div className="flex flex-wrap items-center justify-between gap-3">
                    <div>
                      <h2 className="text-base font-extrabold text-[#172B45]">
                        {calMonth.toLocaleString('en-US', { month: 'long', year: 'numeric' })}
                      </h2>
                      <p className="text-xs text-[#667085]">
                        Select any day to inspect batch starts, classes, and trial bookings.
                      </p>
                    </div>
                    <div className="flex items-center gap-2">
                      <button
                        type="button"
                        onClick={() => {
                          const now = new Date();
                          setCalMonth(new Date(now.getFullYear(), now.getMonth(), 1));
                          setSelectedDateStr(toISODate(now));
                        }}
                        className="rounded-lg border border-[#E2E8F0] px-3 py-1.5 text-xs font-semibold text-[#172B45] hover:bg-[#F5F7FA]"
                      >
                        Today
                      </button>
                      <button
                        type="button"
                        onClick={() =>
                          setCalMonth(new Date(calMonth.getFullYear(), calMonth.getMonth() - 1, 1))
                        }
                        className="rounded-lg border border-[#E2E8F0] p-1.5 text-[#172B45] hover:bg-[#F5F7FA]"
                      >
                        <ChevronLeft className="h-4 w-4" />
                      </button>
                      <button
                        type="button"
                        onClick={() =>
                          setCalMonth(new Date(calMonth.getFullYear(), calMonth.getMonth() + 1, 1))
                        }
                        className="rounded-lg border border-[#E2E8F0] p-1.5 text-[#172B45] hover:bg-[#F5F7FA]"
                      >
                        <ChevronRight className="h-4 w-4" />
                      </button>
                    </div>
                  </div>

                  <div className="ha-cal-grid mt-4 gap-1 text-center text-[11px] font-bold uppercase text-[#667085]">
                    {WEEKDAYS.map((w) => (
                      <div key={w} className="py-1.5">
                        {w}
                      </div>
                    ))}
                  </div>

                  <div className="ha-cal-grid mt-1 gap-1.5">
                    {calendarGridDays.map((cell, idx) => {
                      if (!cell) {
                        return <div key={'empty-' + idx} className="h-24 rounded-lg bg-[#F5F7FA]/70" />;
                      }
                      const dayEvents = calendarEventsByDate[cell.dateStr] || [];
                      const isSelected = cell.dateStr === selectedDateStr;
                      const isToday = cell.dateStr === toISODate(new Date());

                      return (
                        <button
                          key={cell.dateStr}
                          type="button"
                          onClick={() => setSelectedDateStr(cell.dateStr)}
                          className={
                            'flex h-24 flex-col justify-between rounded-lg border p-2 text-left transition ' +
                            (isSelected
                              ? 'border-[#173B66] bg-[#2875C7]/5 ring-2 ring-[#2875C7]/20'
                              : 'border-[#E2E8F0] bg-white hover:border-[#2875C7]')
                          }
                        >
                          <div className="flex items-center justify-between">
                            <span
                              className={
                                'flex h-6 w-6 items-center justify-center rounded-full text-xs font-bold ' +
                                (isToday ? 'bg-[#173B66] text-white' : 'text-[#172B45]')
                              }
                            >
                              {cell.day}
                            </span>
                            {dayEvents.length > 0 && (
                              <span className="rounded-full bg-[#F5F7FA] px-1.5 text-[10px] font-bold text-[#667085]">
                                {dayEvents.length}
                              </span>
                            )}
                          </div>
                          <div className="space-y-1 overflow-hidden">
                            {dayEvents.slice(0, 2).map((ev) => (
                              <div
                                key={ev.id}
                                className={'truncate rounded border px-1.5 py-0.5 text-[10px] font-semibold ' + ev.badgeColor}
                              >
                                {ev.title}
                              </div>
                            ))}
                          </div>
                        </button>
                      );
                    })}
                  </div>
                </div>

                <div className="space-y-6 lg:col-span-4">
                  <div className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs">
                    <h3 className="text-sm font-extrabold text-[#172B45]">
                      Agenda • {selectedDateStr}
                    </h3>
                    <div className="mt-3 space-y-2.5">
                      {selectedDayEvents.length > 0 ? (
                        selectedDayEvents.map((ev) => (
                          <div
                            key={ev.id}
                            className="rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] p-3 text-xs"
                          >
                            <p className="font-bold text-[#172B45]">{ev.title}</p>
                            <p className="mt-1 flex items-center gap-1.5 text-[11px] text-[#667085]">
                              <Clock className="h-3.5 w-3.5 text-[#2875C7]" />
                              {ev.time}
                            </p>
                            <p className="mt-0.5 text-[11px] text-[#667085]">{ev.meta}</p>
                          </div>
                        ))
                      ) : (
                        <p className="py-5 text-center text-xs text-[#667085]">
                          No events on this date.
                        </p>
                      )}
                    </div>
                  </div>

                  <form
                    onSubmit={handleCreateBatch}
                    className="space-y-3 rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs"
                  >
                    <h3 className="text-sm font-extrabold text-[#172B45]">+ Add Batch Schedule</h3>
                    <input
                      type="text"
                      placeholder="Batch Code (e.g. HA-PM-102)"
                      value={newBatchForm.batch_code}
                      onChange={(e) => setNewBatchForm((p) => ({ ...p, batch_code: e.target.value }))}
                      className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                    />
                    <select
                      required
                      value={newBatchForm.course_id}
                      onChange={(e) => setNewBatchForm((p) => ({ ...p, course_id: e.target.value }))}
                      className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                    >
                      <option value="">Select Course *</option>
                      {courses.map((c) => (
                        <option key={c.id} value={c.id}>
                          {c.title}
                        </option>
                      ))}
                    </select>
                    <select
                      value={newBatchForm.trainer_id}
                      onChange={(e) => setNewBatchForm((p) => ({ ...p, trainer_id: e.target.value }))}
                      className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                    >
                      <option value="">Assign Trainer (Optional)</option>
                      {trainersList.map((tr) => (
                        <option key={tr.id} value={tr.id}>
                          {tr.full_name || tr.email}
                        </option>
                      ))}
                    </select>
                    <div className="grid grid-cols-2 gap-2">
                      <input
                        type="date"
                        value={newBatchForm.start_date}
                        onChange={(e) => setNewBatchForm((p) => ({ ...p, start_date: e.target.value }))}
                        className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                      />
                      <input
                        type="text"
                        value={newBatchForm.schedule_days}
                        onChange={(e) =>
                          setNewBatchForm((p) => ({ ...p, schedule_days: e.target.value }))
                        }
                        className="rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                      />
                    </div>
                    <input
                      type="text"
                      value={newBatchForm.time_slot}
                      onChange={(e) => setNewBatchForm((p) => ({ ...p, time_slot: e.target.value }))}
                      className="w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                    />
                    <button
                      type="submit"
                      disabled={creatingBatch}
                      className="w-full rounded-lg bg-[#173B66] py-2.5 text-xs font-bold text-white hover:bg-[#2875C7]"
                    >
                      {creatingBatch ? 'Saving...' : 'Create Batch'}
                    </button>
                  </form>

                  {batches.length > 0 && (
                    <div className="rounded-xl border border-[#E2E8F0] bg-white p-5 shadow-xs">
                      <h3 className="text-xs font-extrabold uppercase text-[#667085]">
                        Batches ({batches.length})
                      </h3>
                      <div className="mt-3 space-y-2">
                        {batches.map((b) => (
                          <div
                            key={b.id}
                            className="flex items-center justify-between rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] px-3 py-2 text-xs"
                          >
                            <div className="min-w-0">
                              <p className="truncate font-bold text-[#172B45]">
                                {b.batch_code || 'Batch'} • {courseMap[b.course_id]?.title || 'Course'}
                              </p>
                              <p className="text-[10px] text-[#667085]">
                                {b.schedule_days} • {b.time_slot}
                              </p>
                            </div>
                            <button
                              type="button"
                              onClick={() =>
                                askConfirm(
                                  'Delete Batch',
                                  'Are you sure you want to delete batch ' + (b.batch_code || '') + '?',
                                  () => handleDeleteBatchConfirmed(b.id)
                                )
                              }
                              className="rounded-lg p-1.5 text-[#DC4545] hover:bg-rose-50"
                            >
                              <Trash2 className="h-3.5 w-3.5" />
                            </button>
                          </div>
                        ))}
                      </div>
                    </div>
                  )}
                </div>
              </div>
            )}

            {/* MODULE: REPORTS & ANALYTICS */}
            {activeTab === 'reports' && (
              <div className="grid gap-6 lg:grid-cols-2">
                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                  <div className="flex items-center justify-between">
                    <h2 className="text-sm font-extrabold text-[#172B45]">Course Enrollment Distribution</h2>
                    <Layers className="h-4 w-4 text-[#2875C7]" />
                  </div>
                  <div className="mt-4 space-y-3.5">
                    {courses.map((c) => {
                      const count = enrollments.filter((e) => e.course_id === c.id).length;
                      const pct =
                        enrollments.length > 0 ? Math.round((count / enrollments.length) * 100) : 0;
                      return (
                        <div key={c.id}>
                          <div className="flex justify-between text-xs">
                            <span className="font-semibold text-[#172B45]">{c.title}</span>
                            <span className="font-bold text-[#173B66]">
                              {count} ({pct}%)
                            </span>
                          </div>
                          <div className="mt-1.5 h-2 w-full rounded-full bg-[#F5F7FA]">
                            <div
                              className="h-full rounded-full bg-[#2875C7]"
                              style={{ width: pct + '%' }}
                            />
                          </div>
                        </div>
                      );
                    })}
                  </div>
                </div>

                <div className="rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs">
                  <div className="flex items-center justify-between">
                    <h2 className="text-sm font-extrabold text-[#172B45]">Training Modes & Export</h2>
                    <Shield className="h-4 w-4 text-[#16A36A]" />
                  </div>
                  <div className="mt-4 space-y-2.5 text-xs">
                    {['one_to_one', 'group_2_4', 'group_5_10'].map((mode) => {
                      const cnt = enrollments.filter((e) => e.training_mode === mode).length;
                      return (
                        <div
                          key={mode}
                          className="flex items-center justify-between rounded-lg border border-[#E2E8F0] bg-[#F5F7FA] px-4 py-3"
                        >
                          <span className="font-semibold text-[#172B45]">
                            {TRAINING_MODE_SHORT_LABELS[mode] || mode}
                          </span>
                          <span className="font-extrabold text-[#173B66]">{cnt}</span>
                        </div>
                      );
                    })}
                    <button
                      type="button"
                      onClick={exportCSV}
                      className="mt-3 inline-flex w-full items-center justify-center gap-2 rounded-lg bg-[#173B66] py-2.5 text-xs font-bold text-white hover:bg-[#2875C7]"
                    >
                      <Download className="h-4 w-4" />
                      Download Users & Roster CSV
                    </button>
                  </div>
                </div>
              </div>
            )}

            {/* MODULE: SETTINGS */}
            {activeTab === 'settings' && (
              <div className="max-w-2xl rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xs space-y-4">
                <h2 className="text-sm font-extrabold text-[#172B45]">HikeAxis Portal Preferences</h2>
                <div>
                  <label className="block text-xs font-semibold text-[#667085]">Organization Name</label>
                  <input
                    type="text"
                    value={orgSettings.brandName}
                    onChange={(e) => setOrgSettings((s) => ({ ...s, brandName: e.target.value }))}
                    className="mt-1 w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-[#667085]">Support Email</label>
                  <input
                    type="email"
                    value={orgSettings.supportEmail}
                    onChange={(e) => setOrgSettings((s) => ({ ...s, supportEmail: e.target.value }))}
                    className="mt-1 w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-[#667085]">Default Timezone</label>
                  <input
                    type="text"
                    value={orgSettings.defaultTimezone}
                    onChange={(e) =>
                      setOrgSettings((s) => ({ ...s, defaultTimezone: e.target.value }))
                    }
                    className="mt-1 w-full rounded-lg border border-[#E2E8F0] px-3 py-2 text-xs"
                  />
                </div>
                <div className="flex justify-end gap-2 pt-2">
                  <button
                    type="button"
                    onClick={() => setActiveTab('overview')}
                    className="rounded-lg border border-[#E2E8F0] px-4 py-2 text-xs font-semibold text-[#667085]"
                  >
                    Back
                  </button>
                  <button
                    type="button"
                    onClick={() => showToast('success', 'Settings saved for current session.')}
                    className="rounded-lg bg-[#173B66] px-4 py-2 text-xs font-bold text-white hover:bg-[#2875C7]"
                  >
                    Save Changes
                  </button>
                </div>
              </div>
            )}
          </main>
        </div>
      </div>

      {/* Student Profile Drawer Modal */}
      {inspectedStudent && (
        <div className="fixed inset-0 z-50 flex items-center justify-end bg-[#172B45]/50">
          <div className="h-full w-full max-w-md overflow-y-auto bg-white p-6 shadow-2xl">
            <div className="flex items-center justify-between border-b border-[#E2E8F0] pb-4">
              <h3 className="text-base font-extrabold text-[#172B45]">Student Profile</h3>
              <button
                type="button"
                onClick={() => setInspectedStudent(null)}
                className="rounded-lg p-1 text-[#667085] hover:bg-[#F5F7FA]"
              >
                <X className="h-4 w-4" />
              </button>
            </div>
            <div className="mt-4 space-y-3 text-xs">
              <p className="text-sm font-extrabold text-[#172B45]">
                {inspectedStudent.full_name || 'Student'}
              </p>
              <p className="text-[#667085]">Email: {inspectedStudent.email}</p>
              {inspectedStudent.phone && (
                <p className="text-[#667085]">Phone: {inspectedStudent.phone}</p>
              )}
              <div className="pt-2">
                <p className="font-bold text-[#172B45]">Enrolled Courses</p>
                <div className="mt-1.5 flex flex-wrap gap-1.5">
                  {inspectedStudent.enrolledCourses.length > 0 ? (
                    inspectedStudent.enrolledCourses.map((c) => (
                      <span
                        key={c.id}
                        className="rounded-md bg-[#2875C7]/10 px-2.5 py-1 text-[11px] font-semibold text-[#2875C7]"
                      >
                        {c.title}
                      </span>
                    ))
                  ) : (
                    <span className="text-[#667085]">None</span>
                  )}
                </div>
              </div>
              <div className="pt-2">
                <p className="font-bold text-[#172B45]">Assigned Batches</p>
                <div className="mt-1.5 flex flex-wrap gap-1.5">
                  {inspectedStudent.assignedBatches.length > 0 ? (
                    inspectedStudent.assignedBatches.map((b) => (
                      <span
                        key={b.id}
                        className="rounded-md bg-[#173B66]/10 px-2.5 py-1 text-[11px] font-bold text-[#173B66]"
                      >
                        {b.batch_code || 'Batch'}
                      </span>
                    ))
                  ) : (
                    <span className="text-[#667085]">None</span>
                  )}
                </div>
              </div>
            </div>
            <div className="mt-6">
              <button
                type="button"
                onClick={() => setInspectedStudent(null)}
                className="w-full rounded-lg bg-[#173B66] py-2 text-xs font-bold text-white"
              >
                Close Profile
              </button>
            </div>
          </div>
        </div>
      )}

      {/* Delete Confirmation Modal */}
      {confirmDialog.open && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-[#172B45]/50 p-4">
          <div className="w-full max-w-sm rounded-xl border border-[#E2E8F0] bg-white p-6 shadow-xl">
            <div className="flex items-center gap-2.5 text-[#DC4545]">
              <AlertTriangle className="h-5 w-5" />
              <h3 className="text-sm font-extrabold text-[#172B45]">{confirmDialog.title}</h3>
            </div>
            <p className="mt-2 text-xs text-[#667085]">{confirmDialog.message}</p>
            <div className="mt-5 flex justify-end gap-2">
              <button
                type="button"
                onClick={closeConfirm}
                className="rounded-lg border border-[#E2E8F0] px-3.5 py-1.5 text-xs font-semibold text-[#172B45]"
              >
                Cancel
              </button>
              <button
                type="button"
                onClick={async () => {
                  const fn = confirmDialog.onConfirm;
                  closeConfirm();
                  if (fn) await fn();
                }}
                className="rounded-lg bg-[#DC4545] px-3.5 py-1.5 text-xs font-bold text-white hover:bg-red-700"
              >
                Confirm Delete
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
