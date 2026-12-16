import { useCallback, useEffect, useState } from 'react';
import {
  BookOpen,
  FileText,
  GraduationCap,
  Inbox,
  LogOut,
  RefreshCw,
  Tag,
  UserCheck,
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
import AdminTrainersSection from '../../components/admin/AdminTrainersSection';

const ADMIN_TABS = [
  { key: 'courses', label: 'Courses & Categories', icon: BookOpen },
  { key: 'pricing', label: '3-Tier Pricing & Syllabus', icon: Tag },
  { key: 'enrollments', label: 'Enrollments & Certificates', icon: GraduationCap },
  { key: 'operations', label: 'Batches, Enquiries & Users', icon: Inbox },
  { key: 'trainers', label: 'Trainers & Assignments', icon: UserCheck },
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

            {activeTab === 'trainers' && <AdminTrainersSection />}

            {activeTab === 'cms' && <AdminCmsTab />}
          </div>
        </div>
      </section>
    </>
  );
}