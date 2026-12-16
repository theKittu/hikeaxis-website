CREATE EXTENSION IF NOT EXISTS "pgcrypto";

CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE IF NOT EXISTS public.website_settings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  site_key TEXT UNIQUE NOT NULL DEFAULT 'default',
  brand_name TEXT NOT NULL DEFAULT 'HikeAxis',
  tagline TEXT NOT NULL DEFAULT 'Learn. Build. Grow.',
  support_email TEXT,
  support_phone TEXT,
  office_address TEXT,
  business_hours TEXT,
  linkedin_url TEXT,
  youtube_url TEXT,
  instagram_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_website_settings_updated_at
BEFORE UPDATE ON public.website_settings
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.homepage_sections (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  section_key TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  subtitle TEXT,
  content JSONB NOT NULL DEFAULT '{}'::jsonb,
  is_visible BOOLEAN NOT NULL DEFAULT TRUE,
  display_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_homepage_sections_updated_at
BEFORE UPDATE ON public.homepage_sections
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.announcements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  link_text TEXT,
  link_url TEXT,
  starts_at TIMESTAMPTZ,
  ends_at TIMESTAMPTZ,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_announcements_updated_at
BEFORE UPDATE ON public.announcements
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.course_categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  description TEXT,
  display_order INT NOT NULL DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_course_categories_updated_at
BEFORE UPDATE ON public.course_categories
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.courses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id UUID REFERENCES public.course_categories(id) ON DELETE SET NULL,
  title TEXT NOT NULL,
  slug TEXT UNIQUE NOT NULL,
  short_description TEXT NOT NULL,
  detailed_overview TEXT,
  duration_label TEXT NOT NULL,
  level TEXT NOT NULL CHECK (level IN ('Beginner', 'Intermediate', 'Advanced', 'All Levels')) DEFAULT 'All Levels',
  image_url TEXT,
  is_featured BOOLEAN NOT NULL DEFAULT FALSE,
  is_published BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  display_order INT NOT NULL DEFAULT 0,
  seo_title TEXT,
  seo_description TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_courses_published ON public.courses (is_published, is_active, is_featured);
CREATE INDEX IF NOT EXISTS idx_courses_category ON public.courses (category_id);

CREATE TRIGGER trg_courses_updated_at
BEFORE UPDATE ON public.courses
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.course_pricing (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
  training_mode TEXT NOT NULL CHECK (training_mode IN ('group_5_8', 'group_3_4', 'one_to_one')),
  original_price NUMERIC(10, 2) NOT NULL CHECK (original_price >= 0),
  discounted_price NUMERIC(10, 2) CHECK (discounted_price IS NULL OR discounted_price >= 0),
  is_discount_enabled BOOLEAN NOT NULL DEFAULT FALSE,
  offer_start_date TIMESTAMPTZ,
  offer_end_date TIMESTAMPTZ,
  show_price BOOLEAN NOT NULL DEFAULT TRUE,
  coupon_eligible BOOLEAN NOT NULL DEFAULT TRUE,
  installment_available BOOLEAN NOT NULL DEFAULT FALSE,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (course_id, training_mode),
  CONSTRAINT chk_valid_discount_price CHECK (
    NOT is_discount_enabled
    OR (discounted_price IS NOT NULL AND discounted_price <= original_price)
  )
);

CREATE INDEX IF NOT EXISTS idx_course_pricing_course ON public.course_pricing (course_id, is_active);

CREATE TRIGGER trg_course_pricing_updated_at
BEFORE UPDATE ON public.course_pricing
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.batches (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id UUID NOT NULL REFERENCES public.courses(id) ON DELETE CASCADE,
  batch_name TEXT NOT NULL,
  training_mode TEXT NOT NULL CHECK (training_mode IN ('group_5_8', 'group_3_4', 'one_to_one')),
  start_date DATE NOT NULL,
  end_date DATE,
  schedule_text TEXT NOT NULL,
  capacity INT NOT NULL CHECK (capacity > 0),
  enrolled_count INT NOT NULL DEFAULT 0 CHECK (enrolled_count >= 0),
  trainer_display_name TEXT,
  fee_override NUMERIC(10, 2) CHECK (fee_override IS NULL OR fee_override >= 0),
  status TEXT NOT NULL CHECK (status IN ('upcoming', 'ongoing', 'completed', 'cancelled', 'archived')) DEFAULT 'upcoming',
  is_starting_soon BOOLEAN NOT NULL DEFAULT FALSE,
  is_published BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_batches_public ON public.batches (is_published, status, start_date);

CREATE TRIGGER trg_batches_updated_at
BEFORE UPDATE ON public.batches
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.testimonials (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  student_name TEXT NOT NULL,
  course_or_role TEXT,
  quote TEXT NOT NULL,
  rating SMALLINT CHECK (rating IS NULL OR (rating >= 1 AND rating <= 5)),
  display_order INT NOT NULL DEFAULT 0,
  is_published BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_testimonials_updated_at
BEFORE UPDATE ON public.testimonials
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.faqs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id UUID REFERENCES public.courses(id) ON DELETE CASCADE,
  question TEXT NOT NULL,
  answer TEXT NOT NULL,
  display_order INT NOT NULL DEFAULT 0,
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_faqs_public ON public.faqs (is_published, course_id, display_order);

CREATE TRIGGER trg_faqs_updated_at
BEFORE UPDATE ON public.faqs
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE TABLE IF NOT EXISTS public.enquiries (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  enquiry_type TEXT NOT NULL CHECK (enquiry_type IN ('contact', 'demo_booking', 'corporate')) DEFAULT 'contact',
  full_name TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT NOT NULL,
  course_id UUID REFERENCES public.courses(id) ON DELETE SET NULL,
  course_interest_text TEXT,
  training_preference TEXT CHECK (training_preference IN ('one_to_one', 'group_3_4', 'group_5_8', 'undecided')) DEFAULT 'undecided',
  message TEXT,
  status TEXT NOT NULL CHECK (status IN ('new', 'contacted', 'scheduled', 'converted', 'closed')) DEFAULT 'new',
  internal_notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_enquiries_status ON public.enquiries (status, created_at DESC);

CREATE TRIGGER trg_enquiries_updated_at
BEFORE UPDATE ON public.enquiries
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

ALTER TABLE public.website_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.homepage_sections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.course_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.courses ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.course_pricing ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.testimonials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.faqs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enquiries ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public can read website settings" ON public.website_settings FOR SELECT TO anon, authenticated USING (TRUE);
CREATE POLICY "Public can read visible homepage sections" ON public.homepage_sections FOR SELECT TO anon, authenticated USING (is_visible = TRUE);
CREATE POLICY "Public can read active announcements" ON public.announcements FOR SELECT TO anon, authenticated USING (is_active = TRUE AND (starts_at IS NULL OR starts_at <= NOW()) AND (ends_at IS NULL OR ends_at >= NOW()));
CREATE POLICY "Public can read active categories" ON public.course_categories FOR SELECT TO anon, authenticated USING (is_active = TRUE);
CREATE POLICY "Public can read published active courses" ON public.courses FOR SELECT TO anon, authenticated USING (is_published = TRUE AND is_active = TRUE);
CREATE POLICY "Public can read active pricing for published courses" ON public.course_pricing FOR SELECT TO anon, authenticated USING (is_active = TRUE AND show_price = TRUE AND EXISTS (SELECT 1 FROM public.courses c WHERE c.id = course_pricing.course_id AND c.is_published = TRUE AND c.is_active = TRUE));
CREATE POLICY "Public can read published non-archived batches" ON public.batches FOR SELECT TO anon, authenticated USING (is_published = TRUE AND status IN ('upcoming', 'ongoing', 'completed'));
CREATE POLICY "Public can read published testimonials" ON public.testimonials FOR SELECT TO anon, authenticated USING (is_published = TRUE);
CREATE POLICY "Public can read published FAQs" ON public.faqs FOR SELECT TO anon, authenticated USING (is_published = TRUE);
CREATE POLICY "Public can submit enquiries" ON public.enquiries FOR INSERT TO anon, authenticated WITH CHECK (status = 'new' AND internal_notes IS NULL);

INSERT INTO public.website_settings (site_key, brand_name, tagline)
VALUES ('default', 'HikeAxis', 'Learn. Build. Grow.')
ON CONFLICT (site_key) DO NOTHING;

INSERT INTO public.homepage_sections (section_key, title, subtitle, content, display_order)
VALUES (
  'hero',
  'Upgrade Your Skills. Build Your Future.',
  'Learn industry-relevant IT skills through practical training, expert guidance, and real-world projects.',
  '{"badge": "Online IT Training & LMS", "primary_cta": "Explore Courses", "secondary_cta": "Enroll Now", "tertiary_cta": "Book a Free Demo"}'::jsonb,
  1
)
ON CONFLICT (section_key) DO NOTHING;