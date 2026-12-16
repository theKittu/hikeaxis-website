import { useEffect, useMemo, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import {
  BarChart3,
  BookOpen,
  Bot,
  Cloud,
  Code2,
  Kanban,
  Layers,
  RotateCcw,
  Search,
  SlidersHorizontal,
} from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';
import { getStartingCoursePrice } from '../lib/pricing';
import PageHeader from '../components/common/PageHeader';
import CourseCard from '../components/courses/CourseCard';
import Button from '../components/common/Button';
import { EmptyState, ErrorBanner, LoadingCardsSkeleton } from '../components/common/StateViews';
import { TechBadge } from '../components/common/TechIcon';

const QUICK_TOOLS = ['Jira', 'Confluence', 'AWS', 'React', 'Python', 'Java', 'Power BI', 'SQL', 'Generative AI'];

function getCategoryIcon(slug = '') {
  if (slug.includes('project')) return Kanban;
  if (slug.includes('web') || slug.includes('software')) return Code2;
  if (slug.includes('cloud')) return Cloud;
  if (slug.includes('data')) return BarChart3;
  if (slug.includes('ai')) return Bot;
  return Layers;
}

export default function CoursesPage({ onOpenDemoModal }) {
  const [searchParams, setSearchParams] = useSearchParams();
  const initialQuery = searchParams.get('q') || '';

  const [courses, setCourses] = useState([]);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const [searchQuery, setSearchQuery] = useState(initialQuery);
  const [selectedCategory, setSelectedCategory] = useState('all');
  const [selectedLevel, setSelectedLevel] = useState('all');
  const [selectedDuration, setSelectedDuration] = useState('all');
  const [selectedMode, setSelectedMode] = useState('all');
  const [priceRange, setPriceRange] = useState('all');
  const [sortBy, setSortBy] = useState('default');

  useEffect(() => {
    const q = searchParams.get('q');
    if (q !== null) {
      setSearchQuery(q);
    }
  }, [searchParams]);

  const fetchCatalog = async () => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      setError('Database connection is not configured.');
      return;
    }

    setLoading(true);
    setError(null);

    try {
      const [catRes, courseRes] = await Promise.all([
        supabase
          .from('course_categories')
          .select('id, name, slug')
          .eq('is_active', true)
          .order('display_order', { ascending: true }),
        supabase
          .from('courses')
          .select(`
            id,
            title,
            slug,
            short_description,
            duration_label,
            duration_weeks,
            level,
            image_url,
            tools_technologies,
            skills_learned,
            is_featured,
            display_order,
            category_id,
            category:course_categories(id, name, slug),
            pricing:course_pricing(
              id,
              training_mode,
              original_price,
              discounted_price,
              is_discount_enabled,
              offer_start_date,
              offer_end_date,
              show_price,
              is_active
            )
          `)
          .eq('is_published', true)
          .eq('is_active', true)
          .order('display_order', { ascending: true }),
      ]);

      if (catRes.error) throw catRes.error;
      if (courseRes.error) throw courseRes.error;

      setCategories(catRes.data || []);
      setCourses(courseRes.data || []);
    } catch (err) {
      setError(err?.message || 'Unable to load courses right now.');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchCatalog();
  }, []);

  const durationOptions = useMemo(() => {
    const labels = new Set(courses.map((c) => c.duration_label).filter(Boolean));
    return Array.from(labels);
  }, [courses]);

  const filteredCourses = useMemo(() => {
    const q = searchQuery.trim().toLowerCase();

    const list = courses.filter((course) => {
      if (q) {
        const toolsText = Array.isArray(course.tools_technologies)
          ? course.tools_technologies.join(' ')
          : '';
        const skillsText = Array.isArray(course.skills_learned)
          ? course.skills_learned.join(' ')
          : '';
        const hay = `${course.title} ${course.short_description} ${course.category?.name || ''} ${toolsText} ${skillsText}`.toLowerCase();
        if (!hay.includes(q)) return false;
      }

      if (selectedCategory !== 'all' && course.category_id !== selectedCategory) {
        return false;
      }

      if (selectedLevel !== 'all' && course.level !== selectedLevel) {
        return false;
      }

      if (selectedDuration !== 'all' && course.duration_label !== selectedDuration) {
        return false;
      }

      if (selectedMode !== 'all') {
        const hasMode = (course.pricing || []).some(
          (p) =>
            p.is_active &&
            (p.training_mode === selectedMode ||
              (selectedMode === 'group_2_4' && p.training_mode === 'group_3_4'))
        );
        if (!hasMode) return false;
      }

      if (priceRange !== 'all') {
        const start = getStartingCoursePrice(course.pricing || []);
        if (!start) return false;
        const price = start.effectivePrice;
        if (priceRange === 'under_5000' && price >= 5000) return false;
        if (priceRange === '5000_10000' && (price < 5000 || price > 10000)) return false;
        if (priceRange === '10000_20000' && (price <= 10000 || price > 20000)) return false;
        if (priceRange === 'above_20000' && price <= 20000) return false;
      }

      return true;
    });

    if (sortBy === 'price_asc' || sortBy === 'price_desc') {
      return [...list].sort((a, b) => {
        const pa = getStartingCoursePrice(a.pricing || [])?.effectivePrice ?? Number.MAX_SAFE_INTEGER;
        const pb = getStartingCoursePrice(b.pricing || [])?.effectivePrice ?? Number.MAX_SAFE_INTEGER;
        return sortBy === 'price_asc' ? pa - pb : pb - pa;
      });
    }

    return list;
  }, [
    courses,
    searchQuery,
    selectedCategory,
    selectedLevel,
    selectedDuration,
    selectedMode,
    priceRange,
    sortBy,
  ]);

  const hasActiveFilters =
    searchQuery !== '' ||
    selectedCategory !== 'all' ||
    selectedLevel !== 'all' ||
    selectedDuration !== 'all' ||
    selectedMode !== 'all' ||
    priceRange !== 'all' ||
    sortBy !== 'default';

  const resetFilters = () => {
    setSearchQuery('');
    setSelectedCategory('all');
    setSelectedLevel('all');
    setSelectedDuration('all');
    setSelectedMode('all');
    setPriceRange('all');
    setSortBy('default');
    setSearchParams({});
  };

  return (
    <>
      <PageHeader
        eyebrow="Course Catalog"
        title="Online IT Training Courses"
        description="Explore practical, instructor-led programs across Project Management, Jira, AWS, Software Development, Data Analytics, and AI."
        breadcrumbs={[{ label: 'Courses' }]}
      />

      <section className="bg-white py-10">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          {error && (
            <div className="mb-8">
              <ErrorBanner message={error} onRetry={fetchCatalog} />
            </div>
          )}

          {categories.length > 0 && (
            <div className="mb-6 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={() => setSelectedCategory('all')}
                className={`inline-flex items-center gap-2 rounded-xl border px-4 py-2 text-xs font-bold transition-all ${
                  selectedCategory === 'all'
                    ? 'border-brand-primary bg-brand-primary text-white shadow-xs'
                    : 'border-slate-200 bg-brand-surface text-brand-navy hover:bg-brand-light'
                }`}
              >
                <Layers className="h-3.5 w-3.5" />
                <span>All Programs ({courses.length})</span>
              </button>

              {categories.map((cat) => {
                const Icon = getCategoryIcon(cat.slug);
                const isSelected = selectedCategory === cat.id;
                return (
                  <button
                    key={cat.id}
                    type="button"
                    onClick={() => setSelectedCategory(cat.id)}
                    className={`inline-flex items-center gap-2 rounded-xl border px-4 py-2 text-xs font-bold transition-all ${
                      isSelected
                        ? 'border-brand-primary bg-brand-primary text-white shadow-xs'
                        : 'border-slate-200 bg-brand-surface text-brand-navy hover:bg-brand-light'
                    }`}
                  >
                    <Icon className="h-3.5 w-3.5" />
                    <span>{cat.name}</span>
                  </button>
                );
              })}
            </div>
          )}

          <div className="rounded-2xl border border-slate-200 bg-brand-surface p-5 shadow-card">
            <div className="flex flex-col gap-4 lg:flex-row lg:items-center">
              <div className="relative flex-1">
                <Search className="pointer-events-none absolute left-3.5 top-1/2 h-4 w-4 -translate-y-1/2 text-brand-muted" />
                <input
                  type="search"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="Search by course or tool (e.g., Jira, AWS, React, Java, Power BI)..."
                  aria-label="Search courses"
                  className="block w-full rounded-xl border border-slate-300 bg-white py-2.5 pl-10 pr-4 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                />
              </div>

              <div className="flex items-center gap-2 text-xs font-semibold text-brand-navy">
                <SlidersHorizontal className="h-4 w-4 text-brand-secondary" />
                <span>Refine:</span>
              </div>
            </div>

            <div className="mt-3.5 flex flex-wrap items-center gap-1.5">
              <span className="mr-1 text-[11px] font-semibold text-brand-muted">Quick Tool Filter:</span>
              {QUICK_TOOLS.map((tool) => {
                const isActive = searchQuery.toLowerCase() === tool.toLowerCase();
                return (
                  <TechBadge
                    key={tool}
                    name={tool}
                    active={isActive}
                    onClick={() => setSearchQuery(isActive ? '' : tool)}
                  />
                );
              })}
            </div>

            <div className="mt-4 grid gap-3 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-5">
              <select
                value={selectedLevel}
                onChange={(e) => setSelectedLevel(e.target.value)}
                aria-label="Filter by level"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">All Levels</option>
                <option value="Beginner">Beginner</option>
                <option value="Intermediate">Intermediate</option>
                <option value="Advanced">Advanced</option>
                <option value="All Levels">All Levels (General)</option>
              </select>

              <select
                value={selectedDuration}
                onChange={(e) => setSelectedDuration(e.target.value)}
                aria-label="Filter by duration"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">Any Duration</option>
                {durationOptions.map((dur) => (
                  <option key={dur} value={dur}>
                    {dur}
                  </option>
                ))}
              </select>

              <select
                value={selectedMode}
                onChange={(e) => setSelectedMode(e.target.value)}
                aria-label="Filter by training mode"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">All Training Modes</option>
                <option value="one_to_one">One-to-One Training</option>
                <option value="group_2_4">Group (2-4 Students)</option>
                <option value="group_5_10">Group (5-10 Students)</option>
              </select>

              <select
                value={priceRange}
                onChange={(e) => setPriceRange(e.target.value)}
                aria-label="Filter by price range"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="all">Any Price Range</option>
                <option value="under_5000">Under INR 5,000</option>
                <option value="5000_10000">INR 5,000 - INR 10,000</option>
                <option value="10000_20000">INR 10,001 - INR 20,000</option>
                <option value="above_20000">Above INR 20,000</option>
              </select>

              <select
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value)}
                aria-label="Sort courses"
                className="rounded-lg border border-slate-300 bg-white px-3 py-2 text-xs font-medium text-brand-navy focus:border-brand-secondary focus:outline-none"
              >
                <option value="default">Sort: Featured Order</option>
                <option value="price_asc">Price: Low to High</option>
                <option value="price_desc">Price: High to Low</option>
              </select>
            </div>

            {hasActiveFilters && (
              <div className="mt-3 flex items-center justify-between border-t border-slate-200 pt-3 text-xs">
                <span className="text-brand-muted">
                  Showing <strong className="text-brand-navy">{filteredCourses.length}</strong> of{' '}
                  {courses.length} published courses
                </span>
                <button
                  type="button"
                  onClick={resetFilters}
                  className="inline-flex items-center gap-1 font-semibold text-brand-primary hover:text-brand-secondary"
                >
                  <RotateCcw className="h-3.5 w-3.5" />
                  Reset Filters
                </button>
              </div>
            )}
          </div>

          <div className="mt-10">
            {loading ? (
              <LoadingCardsSkeleton count={6} />
            ) : filteredCourses.length > 0 ? (
              <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
                {filteredCourses.map((course) => (
                  <CourseCard key={course.id} course={course} />
                ))}
              </div>
            ) : courses.length > 0 ? (
              <EmptyState
                icon={Search}
                title="No courses match your selected filters"
                description="Try clearing one or more filters or searching with a broader keyword."
                action={
                  <Button variant="outline" size="sm" onClick={resetFilters}>
                    Clear All Filters
                  </Button>
                }
              />
            ) : (
              <EmptyState
                icon={BookOpen}
                title="No published courses available yet"
                description="Courses created and published in the HikeAxis Admin Dashboard will automatically appear here."
                action={
                  <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                    Request Course Information
                  </Button>
                }
              />
            )}
          </div>
        </div>
      </section>
    </>
  );
}