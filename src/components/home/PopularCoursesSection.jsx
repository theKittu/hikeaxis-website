import { ArrowRight, BookOpen } from 'lucide-react';
import Button from '../common/Button';
import SectionHeading from '../common/SectionHeading';
import CourseCard from '../courses/CourseCard';
import { EmptyState, LoadingCardsSkeleton } from '../common/StateViews';

export default function PopularCoursesSection({ courses = [], loading, onOpenDemoModal }) {
  return (
    <section className="bg-white py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Course Catalog"
          title="Popular Courses"
          description="Explore our published IT training programs with transparent pricing, live sessions, and practical curriculum."
          action={
            <Button variant="outline" size="sm" to="/courses">
              Explore All Courses
              <ArrowRight className="h-4 w-4" />
            </Button>
          }
        />

        {loading ? (
          <LoadingCardsSkeleton count={3} />
        ) : courses.length > 0 ? (
          <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {courses.map((course) => (
              <CourseCard key={course.id} course={course} />
            ))}
          </div>
        ) : (
          <EmptyState
            icon={BookOpen}
            title="Published courses will appear here"
            description="Courses added and published via the HikeAxis Admin Dashboard are displayed here automatically with live pricing and active offers."
            action={
              <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                Enquire About Training
              </Button>
            }
          />
        )}
      </div>
    </section>
  );
}