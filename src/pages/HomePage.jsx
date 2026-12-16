import HeroSection from '../components/home/HeroSection';
import BatchesShowcase from '../components/home/BatchesShowcase';
import PopularCoursesSection from '../components/home/PopularCoursesSection';
import TrainingModesSection from '../components/home/TrainingModesSection';
import WhyChooseSection from '../components/home/WhyChooseSection';
import TrainingApproachSection from '../components/home/TrainingApproachSection';
import ProjectsAssignmentsSection from '../components/home/ProjectsAssignmentsSection';
import TestimonialsSection from '../components/home/TestimonialsSection';
import FaqSection from '../components/home/FaqSection';
import ContactEnquirySection from '../components/home/ContactEnquirySection';
import { ErrorBanner } from '../components/common/StateViews';

export default function HomePage({ homepageState, onOpenDemoModal }) {
  const { data = {}, loading = false, error = null, refetch } = homepageState || {};
  const sectionsMap = data.sectionsMap || {};

  return (
    <>
      {error && (
        <div className="mx-auto max-w-7xl px-4 pt-6 sm:px-6 lg:px-8">
          <ErrorBanner message={error} onRetry={refetch} />
        </div>
      )}

      <HeroSection section={sectionsMap.hero} onOpenDemoModal={onOpenDemoModal} />

      <BatchesShowcase
        batches={data.batches || []}
        loading={loading}
        onOpenDemoModal={onOpenDemoModal}
      />

      <PopularCoursesSection
        courses={data.popularCourses || []}
        loading={loading}
        onOpenDemoModal={onOpenDemoModal}
      />

      <TrainingModesSection
        oneToOneSection={sectionsMap.one_to_one_training}
        groupSection={sectionsMap.group_training}
        onOpenDemoModal={onOpenDemoModal}
      />

      <WhyChooseSection section={sectionsMap.why_choose} />

      <TrainingApproachSection section={sectionsMap.training_approach} />

      <ProjectsAssignmentsSection
        section={sectionsMap.projects_assignments}
        onOpenDemoModal={onOpenDemoModal}
      />

      <TestimonialsSection testimonials={data.testimonials || []} loading={loading} />

      <FaqSection faqs={data.faqs || []} loading={loading} />

      <ContactEnquirySection
        courses={data.allPublishedCourses || []}
        settings={data.settings}
      />
    </>
  );
}
