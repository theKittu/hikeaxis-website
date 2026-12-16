import { useEffect, useState } from 'react';
import { BrowserRouter, Route, Routes, useLocation } from 'react-router-dom';
import { AuthProvider } from './context/AuthContext';
import ProtectedRoute from './components/auth/ProtectedRoute';
import MainLayout from './components/layout/MainLayout';
import DemoBookingModal from './components/common/DemoBookingModal';
import AiMentorWidget from './components/common/AiMentorWidget';
import { useHomepageData } from './hooks/useHomepageData';
import HomePage from './pages/HomePage';
import AboutPage from './pages/AboutPage';
import CoursesPage from './pages/CoursesPage';
import CourseDetailsPage from './pages/CourseDetailsPage';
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
import AdminPage from './pages/admin/AdminPage';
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

  const homepageData = homepageState?.data || {};
  const publishedCourses = homepageData.allPublishedCourses || [];

  return (
    <>
      <ScrollToTop />
      <MainLayout
        settings={homepageData.settings}
        announcements={homepageData.announcements || []}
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
          <Route path="/batches" element={<BatchesPage onOpenDemoModal={openDemoModal} />} />
          <Route path="/pricing" element={<PricingPage onOpenDemoModal={openDemoModal} />} />
          <Route
            path="/contact"
            element={
              <ContactPage
                courses={publishedCourses}
                settings={homepageData.settings}
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/faq"
            element={
              <FaqPage
                faqs={homepageData.faqs || []}
                loading={Boolean(homepageState?.loading)}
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
                <AdminPage />
              </ProtectedRoute>
            }
          />

          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </MainLayout>

      <AiMentorWidget />

      <DemoBookingModal
        isOpen={demoModalOpen}
        onClose={closeDemoModal}
        courses={publishedCourses}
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
