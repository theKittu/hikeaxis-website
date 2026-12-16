import { useCallback, useEffect, useState } from 'react';
import { isSupabaseConfigured, supabase } from '../lib/supabase';

const INITIAL_DATA = {
  settings: null,
  sectionsMap: {},
  announcements: [],
  popularCourses: [],
  allPublishedCourses: [],
  batches: [],
  testimonials: [],
  faqs: [],
};

export function useHomepageData() {
  const [data, setData] = useState(INITIAL_DATA);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);

  const fetchHomepageData = useCallback(async () => {
    if (!isSupabaseConfigured || !supabase) {
      setLoading(false);
      setError('Supabase is not connected yet. Open the .env file in VS Code and paste your Supabase Project URL and anon key to load live database content.');
      return;
    }

    setLoading(true);
    setError(null);

    try {
      const [
        settingsRes,
        sectionsRes,
        announcementsRes,
        coursesRes,
        batchesRes,
        testimonialsRes,
        faqsRes,
      ] = await Promise.all([
        supabase.from('website_settings').select('*').eq('site_key', 'default').maybeSingle(),
        supabase.from('homepage_sections').select('*').eq('is_visible', true).order('display_order', { ascending: true }),
        supabase.from('announcements').select('*').eq('is_active', true).order('created_at', { ascending: false }).limit(3),
        supabase
          .from('courses')
          .select(`
            id,
            title,
            slug,
            short_description,
            duration_label,
            level,
            image_url,
            tools_technologies,
            is_featured,
            display_order,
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
        supabase
          .from('batches')
          .select(`
            id,
            batch_name,
            training_mode,
            start_date,
            end_date,
            schedule_text,
            capacity,
            enrolled_count,
            trainer_display_name,
            fee_override,
            status,
            is_starting_soon,
            course:courses(
              id,
              title,
              slug,
              pricing:course_pricing(
                training_mode,
                original_price,
                discounted_price,
                is_discount_enabled,
                offer_start_date,
                offer_end_date,
                show_price,
                is_active
              )
            )
          `)
          .eq('is_published', true)
          .in('status', ['upcoming', 'ongoing'])
          .order('start_date', { ascending: true }),
        supabase
          .from('testimonials')
          .select('*')
          .eq('is_published', true)
          .order('display_order', { ascending: true })
          .limit(6),
        supabase
          .from('faqs')
          .select('*')
          .is('course_id', null)
          .eq('is_published', true)
          .order('display_order', { ascending: true }),
      ]);

      const queryError =
        settingsRes.error ||
        sectionsRes.error ||
        announcementsRes.error ||
        coursesRes.error ||
        batchesRes.error ||
        testimonialsRes.error ||
        faqsRes.error;

      if (queryError) {
        throw queryError;
      }

      const sectionsMap = (sectionsRes.data || []).reduce((acc, section) => {
        acc[section.section_key] = section;
        return acc;
      }, {});

      const allPublishedCourses = coursesRes.data || [];
      const featuredCourses = allPublishedCourses.filter((c) => c.is_featured);
      const popularCourses =
        featuredCourses.length > 0 ? featuredCourses.slice(0, 6) : allPublishedCourses.slice(0, 6);

      setData({
        settings: settingsRes.data || null,
        sectionsMap,
        announcements: announcementsRes.data || [],
        popularCourses,
        allPublishedCourses,
        batches: batchesRes.data || [],
        testimonials: testimonialsRes.data || [],
        faqs: faqsRes.data || [],
      });
    } catch (err) {
      setError(err?.message || 'Unable to load website content. Please try again.');
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => {
    fetchHomepageData();
  }, [fetchHomepageData]);

  return { data, loading, error, refetch: fetchHomepageData };
}