import { useCallback, useEffect, useState } from 'react';
import {
  BookOpen,
  Calendar,
  FileText,
  GraduationCap,
  Inbox,
  LayoutDashboard,
  LogOut,
  Menu,
  RefreshCw,
  Tag,
  UserCheck,
  Users,
  X,
} from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../../context/AuthContext';
import { supabase } from '../../lib/supabase';
import Button from '../../components/common/Button';
import AdminCoursesTab from './AdminCoursesTab';
import AdminSyllabusPricingTab from './AdminSyllabusPricingTab';
import AdminOperationsTab from './AdminOperationsTab';
import AdminEnrollmentsTab from './AdminEnrollmentsTab';
import AdminCmsTab from './AdminCmsTab';
import AdminTrainersSection from '../../components/admin/AdminTrainersSection';

const ADMIN_TABS = [
  { key: 'dashboard', label: 'Dashboard', icon: LayoutDashboard, group: 'WORKSPACE' },
  { key: 'courses', label: 'Course Management', icon: BookOpen, group: 'WORKSPACE' },
  { key: 'pricing', label: 'Pricing & Syllabus', icon: Tag, group: 'WORKSPACE' },
  { key: 'enrollments', label: 'Student Management', icon: GraduationCap, group: 'WORKSPACE' },
  { key: 'operations', label: 'Batches & Enquiries', icon: Inbox, group: 'ADMINISTRATION' },
  { key: 'trainers', label: 'Trainers & Assignments', icon: UserCheck, group: 'ADMINISTRATION' },
  { key: 'cms', label: 'Policies & Careers', icon: FileText, group: 'ADMINISTRATION' },
];

export default function AdminDashboardPage() {
  const { profile, signOut } = useAuth();
  const navigate = useNavigate();
  const [activeTab, setActiveTab] = useState('dashboard');
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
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

  const selectTab = (key) => {
    setActiveTab(key);
    setMobileMenuOpen(false);
  };

  const currentTabMeta = ADMIN_TABS.find((t) => t.key === activeTab) || ADMIN_TABS[0];
  const publishedCoursesCount = courses.filter((c) => c.is_published).length;
  const newEnquiriesCount = enquiries.filter((e) => e.status === 'new').length;
  const activeBatchesCount = batches.filter((b) => b.status === 'upcoming' || b.status === 'ongoing').length;

  const workspaceTabs = ADMIN_TABS.filter((t) => t.group === 'WORKSPACE');
  const adminTabs = ADMIN_TABS.filter((t) => t.group === 'ADMINISTRATION');

  const renderSidebarLinks = () => (
    <nav className="space-y-6">
      <div>
        <p className="mb-2 px-3 text-[11px] font-bold uppercase tracking-wider text-slate-400">
          Workspace
        </p>
        <div className="space-y-1">
          {workspaceTabs.map((tab) => {
            const Icon = tab.icon;
            const isSelected = activeTab === tab.key;
            return (
              <button
                key={tab.key}
                type="button"
                onClick={() => selectTab(tab.key)}
                className={`flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-left text-sm font-medium transition-colors ${
                  isSelected
                    ? 'bg-brand-primary text-white shadow-sm'
                    : 'text-slate-200 hover:bg-white/10 hover:text-white'
                }`}
              >
                <Icon className="h-4 w-4 shrink-0" />
                <span className="truncate">{tab.label}</span>
              </button>
            );
          })}
        </div>
      </div>

      <div>
        <p className="mb-2 px-3 text-[11px] font-bold uppercase tracking-wider text-slate-400">
          Administration
        </p>
        <div className="space-y-1">
          {adminTabs.map((tab) => {
            const Icon = tab.icon;
            const isSelected = activeTab === tab.key;
            return (
              <button
                key={tab.key}
                type="button"
                onClick={() => selectTab(tab.key)}
                className={`flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-left text-sm font-medium transition-colors ${
                  isSelected
                    ? 'bg-brand-primary text-white shadow-sm'
                    : 'text-slate-200 hover:bg-white/10 hover:text-white'
                }`}
              >
                <Icon className="h-4 w-4 shrink-0" />
                <span className="truncate">{tab.label}</span>
              </button>
            );
          })}
        </div>
      </div>
    </nav>
  );

  return (
    <div className="flex min-h-screen flex-col bg-slate-50 lg:flex-row">
      {/* Desktop Sidebar */}
      <aside className="hidden w-64 shrink-0 flex-col bg-brand-navy p-4 text-white lg:flex">
        <div className="mb-6 flex items-center gap-3 border-b border-white/10 px-2 pb-4">
          <div className="flex h-9 w-9 items-center justify-center rounded-lg bg-brand-primary font-bold text-white">
            HA
          </div>
          <div>
            <p className="text-sm font-bold leading-tight">HikeAxis</p>
            <p className="text-xs text-slate-300">Admin Portal</p>
          </div>
        </div>

        <div className="flex-1 overflow-y-auto">{renderSidebarLinks()}</div>

        <div className="mt-6 space-y-2 border-t border-white/10 pt-4">
          <Button variant="outline" size="sm" to="/trainer" className="w-full justify-center border-white/20 text-white hover:bg-white/10">
            Trainer Portal
          </Button>
          <Button variant="outline" size="sm" to="/student" className="w-full justify-center border-white/20 text-white hover:bg-white/10">
            Student Portal
          </Button>
          <button
            type="button"
            onClick={handleLogout}
            className="flex w-full items-center justify-center gap-2 rounded-lg px-3 py-2 text-xs font-semibold text-slate-300 hover:bg-white/10 hover:text-white"
          >
            <LogOut className="h-4 w-4" />
            Logout
          </button>
        </div>
      </aside>

      {/* Mobile Header + Drawer */}
      <div className="flex items-center justify-between bg-brand-navy px-4 py-3 text-white lg:hidden">
        <div className="flex items-center gap-2.5">
          <button
            type="button"
            onClick={() => setMobileMenuOpen((v) => !v)}
            className="rounded-lg p-1.5 hover:bg-white/10"
            aria-label="Toggle Menu"
          >
            {mobileMenuOpen ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
          </button>
          <span className="text-sm font-bold">HikeAxis Admin</span>
        </div>
        <button
          type="button"
          onClick={loadAdminData}
          className="rounded-lg p-1.5 hover:bg-white/10"
          aria-label="Refresh"
        >
          <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
        </button>
      </div>

      {mobileMenuOpen && (
        <div className="bg-brand-navy px-4 pb-5 pt-2 text-white lg:hidden">
          {renderSidebarLinks()}
          <div className="mt-4 flex flex-wrap gap-2 border-t border-white/10 pt-3">
            <Button variant="outline" size="sm" to="/trainer" className="border-white/20 text-white">
              Trainer Portal
            </Button>
            <Button variant="outline" size="sm" to="/student" className="border-white/20 text-white">
              Student Portal
            </Button>
            <button
              type="button"
              onClick={handleLogout}
              className="inline-flex items-center gap-1.5 rounded-lg border border-white/20 px-3 py-1.5 text-xs font-semibold text-slate-200"
            >
              <LogOut className="h-3.5 w-3.5" />
              Logout
            </button>
          </div>
        </div>
      )}

      {/* Main Content Area */}
      <main className="flex-1 overflow-x-hidden">
        <header className="sticky top-0 z-10 flex flex-wrap items-center justify-between gap-3 border-b border-slate-200 bg-white px-4 py-3.5 sm:px-6">
          <div>
            <h1 className="text-lg font-extrabold text-brand-navy sm:text-xl">
              {currentTabMeta.label}
            </h1>
            <p className="text-xs text-brand-muted">
              Signed in as {profile?.full_name || 'Administrator'}
            </p>
          </div>
          <div className="flex items-center gap-2">
            <Button variant="outline" size="sm" onClick={loadAdminData}>
              <RefreshCw className={`h-4 w-4 ${loading ? 'animate-spin' : ''}`} />
              <span className="hidden sm:inline">Refresh</span>
            </Button>
          </div>
        </header>

        <div className="mx-auto max-w-7xl px-4 py-6 sm:px-6">
          {/* 1. DASHBOARD OVERVIEW ONLY */}
          {activeTab === 'dashboard' && (
            <div className="space-y-6">
              <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
                <button
                  type="button"
                  onClick={() => selectTab('operations')}
                  className="rounded-xl border border-slate-200 bg-white p-5 text-left shadow-card transition hover:border-brand-primary/40"
                >
                  <div className="flex items-center justify-between text-xs font-semibold text-brand-muted">
                    <span>Registered Users</span>
                    <Users className="h-4 w-4 text-brand-primary" />
                  </div>
                  <p className="mt-2 text-3xl font-extrabold text-brand-navy">{users.length}</p>
                  <p className="mt-1 text-xs font-medium text-brand-primary">Manage Users →</p>
                </button>

                <button
                  type="button"
                  onClick={() => selectTab('enrollments')}
                  className="rounded-xl border border-slate-200 bg-white p-5 text-left shadow-card transition hover:border-brand-primary/40"
                >
                  <div className="flex items-center justify-between text-xs font-semibold text-brand-muted">
                    <span>Active Enrollments</span>
                    <GraduationCap className="h-4 w-4 text-emerald-600" />
                  </div>
                  <p className="mt-2 text-3xl font-extrabold text-brand-navy">{enrollments.length}</p>
                  <p className="mt-1 text-xs font-medium text-emerald-700">Student Management →</p>
                </button>

                <button
                  type="button"
                  onClick={() => selectTab('courses')}
                  className="rounded-xl border border-slate-200 bg-white p-5 text-left shadow-card transition hover:border-brand-primary/40"
                >
                  <div className="flex items-center justify-between text-xs font-semibold text-brand-muted">
                    <span>Published Courses</span>
                    <BookOpen className="h-4 w-4 text-brand-primary" />
                  </div>
                  <p className="mt-2 text-3xl font-extrabold text-brand-navy">
                    {publishedCoursesCount}{' '}
                    <span className="text-xs font-normal text-brand-muted">/ {courses.length}</span>
                  </p>
                  <p className="mt-1 text-xs font-medium text-brand-primary">
                    {activeBatchesCount} Active Batches →
                  </p>
                </button>

                <button
                  type="button"
                  onClick={() => selectTab('operations')}
                  className="rounded-xl border border-slate-200 bg-white p-5 text-left shadow-card transition hover:border-brand-primary/40"
                >
                  <div className="flex items-center justify-between text-xs font-semibold text-brand-muted">
                    <span>New Demo / Enquiries</span>
                    <Inbox className="h-4 w-4 text-amber-500" />
                  </div>
                  <p className="mt-2 text-3xl font-extrabold text-brand-navy">
                    {newEnquiriesCount}{' '}
                    <span className="text-xs font-normal text-brand-muted">/ {enquiries.length}</span>
                  </p>
                  <p className="mt-1 text-xs font-medium text-amber-600">View Enquiries →</p>
                </button>
              </div>

              <div className="grid gap-6 lg:grid-cols-2">
                <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-card">
                  <div className="mb-4 flex items-center justify-between">
                    <h2 className="text-sm font-bold text-brand-navy">Recent Student Enrollments</h2>
                    <button
                      type="button"
                      onClick={() => selectTab('enrollments')}
                      className="text-xs font-semibold text-brand-primary hover:underline"
                    >
                      Manage Students
                    </button>
                  </div>
                  {enrollments.length === 0 ? (
                    <p className="py-6 text-center text-sm text-brand-muted">No enrollments yet.</p>
                  ) : (
                    <ul className="divide-y divide-slate-100">
                      {enrollments.slice(0, 5).map((enr) => (
                        <li key={enr.id} className="flex items-center justify-between gap-3 py-3">
                          <div className="min-w-0">
                            <p className="truncate text-sm font-semibold text-brand-navy">
                              {enr.student?.full_name || 'Student'}
                            </p>
                            <p className="truncate text-xs text-brand-muted">
                              {enr.course?.title || 'Course'}
                            </p>
                          </div>
                          <span className="shrink-0 rounded-full bg-brand-light px-2.5 py-0.5 text-[11px] font-semibold text-brand-primary">
                            {enr.status || 'active'}
                          </span>
                        </li>
                      ))}
                    </ul>
                  )}
                </div>

                <div className="rounded-xl border border-slate-200 bg-white p-5 shadow-card">
                  <div className="mb-4 flex items-center justify-between">
                    <h2 className="text-sm font-bold text-brand-navy">Scheduled Batches</h2>
                    <button
                      type="button"
                      onClick={() => selectTab('operations')}
                      className="text-xs font-semibold text-brand-primary hover:underline"
                    >
                      View Batches
                    </button>
                  </div>
                  {batches.length === 0 ? (
                    <p className="py-6 text-center text-sm text-brand-muted">No batches scheduled yet.</p>
                  ) : (
                    <ul className="divide-y divide-slate-100">
                      {batches.slice(0, 5).map((batch) => (
                        <li key={batch.id} className="flex items-center justify-between gap-3 py-3">
                          <div className="min-w-0">
                            <p className="truncate text-sm font-semibold text-brand-navy">
                              {batch.course?.title || batch.name || 'Batch'}
                            </p>
                            <p className="flex items-center gap-1 text-xs text-brand-muted">
                              <Calendar className="h-3.5 w-3.5" />
                              {batch.start_date || 'TBA'}
                            </p>
                          </div>
                          <span className="shrink-0 rounded-full bg-slate-100 px-2.5 py-0.5 text-[11px] font-semibold text-slate-700">
                            {batch.status || 'upcoming'}
                          </span>
                        </li>
                      ))}
                    </ul>
                  )}
                </div>
              </div>
            </div>
          )}

          {/* 2. COURSES ONLY */}
          {activeTab === 'courses' && (
            <AdminCoursesTab
              categories={categories}
              courses={courses}
              onRefresh={loadAdminData}
            />
          )}

          {/* 3. PRICING & SYLLABUS ONLY */}
          {activeTab === 'pricing' && (
            <AdminSyllabusPricingTab courses={courses} onRefresh={loadAdminData} />
          )}

          {/* 4. STUDENTS / ENROLLMENTS ONLY */}
          {activeTab === 'enrollments' && (
            <AdminEnrollmentsTab
              courses={courses}
              users={users}
              enrollments={enrollments}
              payments={payments}
              onRefresh={loadAdminData}
            />
          )}

          {/* 5. BATCHES & ENQUIRIES ONLY */}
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

          {/* 6. TRAINERS ONLY */}
          {activeTab === 'trainers' && <AdminTrainersSection />}

          {/* 7. POLICIES & CAREERS ONLY */}
          {activeTab === 'cms' && <AdminCmsTab />}
        </div>
      </main>
    </div>
  );
}
