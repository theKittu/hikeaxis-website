$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-CodeFile($path, $content) {
    $fullPath = Join-Path (Get-Location) $path
    $dir = Split-Path $fullPath -Parent
    if (!(Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    [System.IO.File]::WriteAllText($fullPath, $content.TrimStart("`r", "`n"), $utf8NoBom)
    Write-Host "Created: $path" -ForegroundColor Green
}

Write-CodeFile "package.json" @'
{
  "name": "hikeaxis-lms",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vite build",
    "preview": "vite preview"
  },
  "dependencies": {
    "@hookform/resolvers": "^3.9.1",
    "@supabase/supabase-js": "^2.47.10",
    "lucide-react": "^0.468.0",
    "react": "^18.3.1",
    "react-dom": "^18.3.1",
    "react-hook-form": "^7.54.2",
    "react-router-dom": "^6.28.1",
    "zod": "^3.24.1"
  },
  "devDependencies": {
    "@vitejs/plugin-react": "^4.3.4",
    "autoprefixer": "^10.4.20",
    "postcss": "^8.4.49",
    "tailwindcss": "^3.4.17",
    "vite": "^6.0.6"
  }
}
'@

Write-CodeFile ".env.example" @'
# Public Supabase configuration (safe for frontend; protected by RLS)
VITE_SUPABASE_URL=https://your-project-ref.supabase.co
VITE_SUPABASE_ANON_KEY=your-supabase-anon-key

# Public site URL for canonical metadata
VITE_SITE_URL=https://hikeaxis.com
'@

if (!(Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Host "Created: .env (replace placeholders with your Supabase keys later)" -ForegroundColor Yellow
}

Write-CodeFile "vite.config.js" @'
import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    open: true,
  },
});
'@

Write-CodeFile "postcss.config.js" @'
export default {
  plugins: {
    tailwindcss: {},
    autoprefixer: {},
  },
};
'@

Write-CodeFile "tailwind.config.js" @'
/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,jsx}'],
  theme: {
    extend: {
      colors: {
        brand: {
          primary: '#173D70',
          secondary: '#2865A6',
          light: '#EAF2FB',
          navy: '#172B45',
          surface: '#F5F7FA',
          muted: '#667085',
        },
      },
      fontFamily: {
        sans: ['Inter', 'system-ui', '-apple-system', 'BlinkMacSystemFont', 'Segoe UI', 'Roboto', 'sans-serif'],
      },
      boxShadow: {
        card: '0 1px 3px rgba(23, 43, 69, 0.06), 0 6px 16px rgba(23, 43, 69, 0.04)',
        'card-hover': '0 4px 12px rgba(23, 43, 69, 0.08), 0 12px 24px rgba(23, 43, 69, 0.06)',
      },
    },
  },
  plugins: [],
};
'@

Write-CodeFile "index.html" @'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>HikeAxis | Online IT Training and Professional Courses</title>
    <meta
      name="description"
      content="Learn industry-relevant IT skills with HikeAxis through expert-led online training, One-to-One sessions, group batches, and practical projects."
    />
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link
      href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap"
      rel="stylesheet"
    />
  </head>
  <body class="bg-white text-[#172B45] antialiased selection:bg-[#EAF2FB] selection:text-[#173D70]">
    <div id="root"></div>
    <script type="module" src="/src/main.jsx"></script>
  </body>
</html>
'@

Write-CodeFile "supabase/migrations/001_phase1_public_homepage.sql" @'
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
'@

Write-CodeFile "src/index.css" @'
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  html {
    scroll-behavior: smooth;
    font-family: 'Inter', system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
  }

  body {
    color: #172B45;
    background-color: #FFFFFF;
  }
}
'@

Write-CodeFile "src/main.jsx" @'
import { StrictMode } from 'react';
import { createRoot } from 'react-dom/client';
import App from './App';
import './index.css';

createRoot(document.getElementById('root')).render(
  <StrictMode>
    <App />
  </StrictMode>
);
'@

Write-CodeFile "src/lib/supabase.js" @'
import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

const hasRealUrl = Boolean(supabaseUrl && !supabaseUrl.includes('your-project-ref'));
const hasRealKey = Boolean(supabaseAnonKey && !supabaseAnonKey.includes('your-supabase-anon-key'));

export const isSupabaseConfigured = hasRealUrl && hasRealKey;

export const supabase = isSupabaseConfigured
  ? createClient(supabaseUrl, supabaseAnonKey, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true,
      },
    })
  : null;
'@

Write-CodeFile "src/lib/pricing.js" @'
export const TRAINING_MODE_LABELS = {
  group_5_8: 'Group Training (5–8 Students)',
  group_3_4: 'Group Training (3–4 Students)',
  one_to_one: 'One-to-One Training',
};

export const TRAINING_MODE_SHORT_LABELS = {
  group_5_8: 'Group (5–8)',
  group_3_4: 'Group (3–4)',
  one_to_one: 'One-to-One',
};

export function formatINR(amount) {
  if (amount === null || amount === undefined || Number.isNaN(Number(amount))) {
    return null;
  }
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: 'INR',
    maximumFractionDigits: 0,
  }).format(Number(amount));
}

export function calculateEffectivePrice(pricingRecord, referenceDate = new Date()) {
  if (!pricingRecord) return null;

  const originalPrice = Number(pricingRecord.original_price);
  const discountedPrice =
    pricingRecord.discounted_price !== null && pricingRecord.discounted_price !== undefined
      ? Number(pricingRecord.discounted_price)
      : null;

  if (Number.isNaN(originalPrice) || originalPrice < 0) {
    return null;
  }

  const now = referenceDate.getTime();
  const startMs = pricingRecord.offer_start_date
    ? new Date(pricingRecord.offer_start_date).getTime()
    : null;
  const endMs = pricingRecord.offer_end_date
    ? new Date(pricingRecord.offer_end_date).getTime()
    : null;

  const withinWindow =
    (startMs === null || now >= startMs) && (endMs === null || now <= endMs);

  const hasValidDiscount =
    Boolean(pricingRecord.is_discount_enabled) &&
    discountedPrice !== null &&
    !Number.isNaN(discountedPrice) &&
    discountedPrice >= 0 &&
    discountedPrice < originalPrice &&
    withinWindow;

  if (!hasValidDiscount) {
    return {
      trainingMode: pricingRecord.training_mode,
      trainingModeLabel: TRAINING_MODE_LABELS[pricingRecord.training_mode] || pricingRecord.training_mode,
      originalPrice,
      effectivePrice: originalPrice,
      discountedPrice: null,
      discountAmount: 0,
      discountPercentage: 0,
      isDiscountActive: false,
      offerEndDate: null,
      offerStatus: 'Regular Price',
    };
  }

  const discountAmount = originalPrice - discountedPrice;
  const discountPercentage =
    originalPrice > 0 ? Math.round((discountAmount / originalPrice) * 100) : 0;

  return {
    trainingMode: pricingRecord.training_mode,
    trainingModeLabel: TRAINING_MODE_LABELS[pricingRecord.training_mode] || pricingRecord.training_mode,
    originalPrice,
    effectivePrice: discountedPrice,
    discountedPrice,
    discountAmount,
    discountPercentage,
    isDiscountActive: true,
    offerEndDate: pricingRecord.offer_end_date || null,
    offerStatus: `${discountPercentage}% OFF`,
  };
}

export function getStartingCoursePrice(pricingList = []) {
  if (!Array.isArray(pricingList) || pricingList.length === 0) return null;

  const computed = pricingList
    .filter((item) => item.is_active && item.show_price)
    .map((item) => calculateEffectivePrice(item))
    .filter(Boolean);

  if (computed.length === 0) return null;

  return computed.reduce((lowest, current) =>
    current.effectivePrice < lowest.effectivePrice ? current : lowest
  );
}

export function formatOfferDate(dateString) {
  if (!dateString) return null;
  const date = new Date(dateString);
  if (Number.isNaN(date.getTime())) return null;
  return new Intl.DateTimeFormat('en-IN', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  }).format(date);
}
'@

Write-CodeFile "src/hooks/useHomepageData.js" @'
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
'@

Write-CodeFile "src/components/common/Logo.jsx" @'
import { Link } from 'react-router-dom';

export default function Logo({ variant = 'light', showTagline = false }) {
  const isDarkBg = variant === 'dark';

  return (
    <Link
      to="/"
      className="inline-flex items-center gap-2.5 focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-secondary rounded-md"
      aria-label="HikeAxis Home"
    >
      <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-brand-primary text-white shadow-sm">
        <svg
          width="22"
          height="22"
          viewBox="0 0 24 24"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
          aria-hidden="true"
        >
          <path
            d="M4 18L9.5 6L13.5 13.5L16.5 9L20 18H4Z"
            stroke="currentColor"
            strokeWidth="2"
            strokeLinejoin="round"
          />
          <path
            d="M15.5 5.5L19.5 5.5M19.5 5.5L19.5 9.5M19.5 5.5L14 11"
            stroke="#93C5FD"
            strokeWidth="2"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
        </svg>
      </span>
      <span className="flex flex-col leading-none">
        <span
          className={`text-xl font-bold tracking-tight ${
            isDarkBg ? 'text-white' : 'text-brand-navy'
          }`}
        >
          Hike<span className={isDarkBg ? 'text-blue-300' : 'text-brand-secondary'}>Axis</span>
        </span>
        {showTagline && (
          <span
            className={`mt-0.5 text-[11px] font-medium tracking-wide ${
              isDarkBg ? 'text-blue-100/80' : 'text-brand-muted'
            }`}
          >
            Learn. Build. Grow.
          </span>
        )}
      </span>
    </Link>
  );
}
'@

Write-CodeFile "src/components/common/Button.jsx" @'
import { Link } from 'react-router-dom';

const VARIANT_CLASSES = {
  primary:
    'bg-brand-primary text-white hover:bg-brand-secondary focus-visible:ring-brand-secondary shadow-sm',
  secondary:
    'bg-brand-secondary text-white hover:bg-brand-primary focus-visible:ring-brand-primary shadow-sm',
  outline:
    'border border-brand-primary text-brand-primary bg-white hover:bg-brand-light focus-visible:ring-brand-secondary',
  ghost:
    'text-brand-navy hover:bg-brand-light hover:text-brand-primary focus-visible:ring-brand-secondary',
  white:
    'bg-white text-brand-primary hover:bg-brand-light focus-visible:ring-white shadow-sm',
};

const SIZE_CLASSES = {
  sm: 'px-3.5 py-2 text-sm',
  md: 'px-5 py-2.5 text-sm',
  lg: 'px-6 py-3 text-base',
};

export default function Button({
  children,
  to,
  href,
  variant = 'primary',
  size = 'md',
  className = '',
  type = 'button',
  disabled = false,
  ...props
}) {
  const baseClasses =
    'inline-flex items-center justify-center gap-2 rounded-lg font-semibold transition-colors duration-150 focus:outline-none focus-visible:ring-2 focus-visible:ring-offset-2 disabled:opacity-60 disabled:cursor-not-allowed';
  const combined = `${baseClasses} ${VARIANT_CLASSES[variant] || VARIANT_CLASSES.primary} ${
    SIZE_CLASSES[size] || SIZE_CLASSES.md
  } ${className}`;

  if (to) {
    return (
      <Link to={to} className={combined} {...props}>
        {children}
      </Link>
    );
  }

  if (href) {
    return (
      <a href={href} className={combined} {...props}>
        {children}
      </a>
    );
  }

  return (
    <button type={type} disabled={disabled} className={combined} {...props}>
      {children}
    </button>
  );
}
'@

Write-CodeFile "src/components/common/Badge.jsx" @'
const STYLES = {
  blue: 'bg-brand-light text-brand-primary border border-blue-200/80',
  green: 'bg-emerald-50 text-emerald-700 border border-emerald-200',
  amber: 'bg-amber-50 text-amber-800 border border-amber-200',
  navy: 'bg-brand-primary text-white border border-brand-primary',
  neutral: 'bg-brand-surface text-brand-muted border border-slate-200',
};

export default function Badge({ children, variant = 'blue', className = '' }) {
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-semibold ${
        STYLES[variant] || STYLES.blue
      } ${className}`}
    >
      {children}
    </span>
  );
}
'@

Write-CodeFile "src/components/common/SectionHeading.jsx" @'
import Badge from './Badge';

export default function SectionHeading({
  eyebrow,
  title,
  description,
  align = 'left',
  action = null,
}) {
  const isCentered = align === 'center';

  return (
    <div
      className={`mb-10 flex flex-col gap-4 ${
        isCentered ? 'items-center text-center max-w-2xl mx-auto' : 'sm:flex-row sm:items-end sm:justify-between'
      }`}
    >
      <div className={isCentered ? '' : 'max-w-2xl'}>
        {eyebrow && (
          <div className="mb-3">
            <Badge variant="blue">{eyebrow}</Badge>
          </div>
        )}
        <h2 className="text-2xl font-bold tracking-tight text-brand-navy sm:text-3xl">
          {title}
        </h2>
        {description && (
          <p className="mt-2.5 text-base leading-relaxed text-brand-muted">
            {description}
          </p>
        )}
      </div>
      {action && !isCentered && <div className="shrink-0">{action}</div>}
    </div>
  );
}
'@

Write-CodeFile "src/components/common/StateViews.jsx" @'
import { AlertCircle, Inbox, RefreshCw } from 'lucide-react';
import Button from './Button';

export function LoadingCardsSkeleton({ count = 3 }) {
  return (
    <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3" aria-busy="true" aria-label="Loading content">
      {Array.from({ length: count }).map((_, index) => (
        <div
          key={index}
          className="rounded-xl border border-slate-200 bg-white p-6 shadow-card animate-pulse"
        >
          <div className="h-4 w-24 rounded bg-slate-200" />
          <div className="mt-4 h-6 w-3/4 rounded bg-slate-200" />
          <div className="mt-3 space-y-2">
            <div className="h-3.5 w-full rounded bg-slate-100" />
            <div className="h-3.5 w-5/6 rounded bg-slate-100" />
          </div>
          <div className="mt-6 flex items-center justify-between pt-4 border-t border-slate-100">
            <div className="h-6 w-20 rounded bg-slate-200" />
            <div className="h-9 w-24 rounded-lg bg-slate-200" />
          </div>
        </div>
      ))}
    </div>
  );
}

export function EmptyState({ icon: Icon = Inbox, title, description, action = null }) {
  return (
    <div className="rounded-xl border border-dashed border-slate-300 bg-brand-surface/70 px-6 py-10 text-center">
      <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-brand-light text-brand-primary">
        <Icon className="h-6 w-6" aria-hidden="true" />
      </div>
      <h3 className="mt-4 text-base font-semibold text-brand-navy">{title}</h3>
      {description && (
        <p className="mx-auto mt-1.5 max-w-md text-sm text-brand-muted">{description}</p>
      )}
      {action && <div className="mt-5 flex justify-center">{action}</div>}
    </div>
  );
}

export function ErrorBanner({ message, onRetry }) {
  return (
    <div
      role="alert"
      className="flex flex-col items-start justify-between gap-4 rounded-xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-900 sm:flex-row sm:items-center"
    >
      <div className="flex items-start gap-3">
        <AlertCircle className="mt-0.5 h-5 w-5 shrink-0 text-amber-600" aria-hidden="true" />
        <div>
          <p className="font-semibold text-amber-950">Database Notice</p>
          <p className="mt-0.5 text-amber-800">{message}</p>
        </div>
      </div>
      {onRetry && (
        <Button variant="outline" size="sm" onClick={onRetry} className="border-amber-300 text-amber-900 hover:bg-amber-100">
          <RefreshCw className="h-4 w-4" />
          Retry
        </Button>
      )}
    </div>
  );
}
'@

Write-CodeFile "src/components/common/DemoBookingModal.jsx" @'
import { useEffect, useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { CheckCircle2, Loader2, X } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../../lib/supabase';
import Button from './Button';

const demoSchema = z.object({
  full_name: z.string().trim().min(2, 'Please enter your full name.'),
  email: z.string().trim().email('Please enter a valid email address.'),
  phone: z
    .string()
    .trim()
    .min(10, 'Please enter a valid phone number.')
    .max(18, 'Phone number is too long.'),
  course_id: z.string().optional(),
  course_interest_text: z.string().trim().optional(),
  training_preference: z.enum(['one_to_one', 'group_3_4', 'group_5_8', 'undecided']),
  message: z.string().trim().max(1000, 'Message must be under 1000 characters.').optional(),
});

export default function DemoBookingModal({ isOpen, onClose, courses = [], defaultCourseId = '' }) {
  const [submitState, setSubmitState] = useState({ status: 'idle', message: '' });

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm({
    resolver: zodResolver(demoSchema),
    defaultValues: {
      full_name: '',
      email: '',
      phone: '',
      course_id: defaultCourseId,
      course_interest_text: '',
      training_preference: 'undecided',
      message: '',
    },
  });

  useEffect(() => {
    if (isOpen) {
      reset({
        full_name: '',
        email: '',
        phone: '',
        course_id: defaultCourseId || '',
        course_interest_text: '',
        training_preference: 'undecided',
        message: '',
      });
      setSubmitState({ status: 'idle', message: '' });
    }
  }, [isOpen, defaultCourseId, reset]);

  useEffect(() => {
    if (!isOpen) return;
    const handleEsc = (e) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', handleEsc);
    return () => window.removeEventListener('keydown', handleEsc);
  }, [isOpen, onClose]);

  if (!isOpen) return null;

  const onSubmit = async (values) => {
    if (!isSupabaseConfigured || !supabase) {
      setSubmitState({
        status: 'error',
        message: 'Database connection is not configured yet. Please add your Supabase keys to .env.',
      });
      return;
    }

    setSubmitState({ status: 'idle', message: '' });

    const selectedCourse = courses.find((c) => c.id === values.course_id);
    const payload = {
      enquiry_type: 'demo_booking',
      full_name: values.full_name,
      email: values.email,
      phone: values.phone,
      course_id: values.course_id || null,
      course_interest_text: selectedCourse?.title || values.course_interest_text || null,
      training_preference: values.training_preference,
      message: values.message || null,
      status: 'new',
    };

    const { error } = await supabase.from('enquiries').insert([payload]);

    if (error) {
      setSubmitState({
        status: 'error',
        message: error.message || 'Could not submit your demo request. Please try again.',
      });
      return;
    }

    setSubmitState({
      status: 'success',
      message: 'Your free demo request has been received. Our team will reach out with available time slots.',
    });
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-brand-navy/60 p-4 backdrop-blur-sm"
      role="dialog"
      aria-modal="true"
      aria-labelledby="demo-modal-title"
      onClick={onClose}
    >
      <div
        className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-xl sm:p-8"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex items-start justify-between gap-4">
          <div>
            <h2 id="demo-modal-title" className="text-xl font-bold text-brand-navy">
              Book a Free Demo Session
            </h2>
            <p className="mt-1 text-sm text-brand-muted">
              Experience our teaching methodology, curriculum structure, and live Q&amp;A before enrolling.
            </p>
          </div>
          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-1.5 text-brand-muted hover:bg-brand-surface hover:text-brand-navy focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-secondary"
            aria-label="Close modal"
          >
            <X className="h-5 w-5" />
          </button>
        </div>

        {submitState.status === 'success' ? (
          <div className="mt-6 rounded-xl border border-emerald-200 bg-emerald-50 p-6 text-center">
            <CheckCircle2 className="mx-auto h-10 w-10 text-emerald-600" />
            <h3 className="mt-3 text-base font-semibold text-emerald-900">Demo Request Submitted</h3>
            <p className="mt-1.5 text-sm text-emerald-800">{submitState.message}</p>
            <div className="mt-5">
              <Button variant="primary" onClick={onClose}>
                Done
              </Button>
            </div>
          </div>
        ) : (
          <form onSubmit={handleSubmit(onSubmit)} className="mt-6 space-y-4" noValidate>
            {submitState.status === 'error' && (
              <div className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700">
                {submitState.message}
              </div>
            )}

            <div>
              <label htmlFor="demo-name" className="block text-sm font-medium text-brand-navy">
                Full Name <span className="text-red-600">*</span>
              </label>
              <input
                id="demo-name"
                type="text"
                {...register('full_name')}
                placeholder="Enter your full name"
                className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
              />
              {errors.full_name && (
                <p className="mt-1 text-xs text-red-600">{errors.full_name.message}</p>
              )}
            </div>

            <div className="grid gap-4 sm:grid-cols-2">
              <div>
                <label htmlFor="demo-email" className="block text-sm font-medium text-brand-navy">
                  Email Address <span className="text-red-600">*</span>
                </label>
                <input
                  id="demo-email"
                  type="email"
                  {...register('email')}
                  placeholder="you@example.com"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                />
                {errors.email && (
                  <p className="mt-1 text-xs text-red-600">{errors.email.message}</p>
                )}
              </div>

              <div>
                <label htmlFor="demo-phone" className="block text-sm font-medium text-brand-navy">
                  Phone Number <span className="text-red-600">*</span>
                </label>
                <input
                  id="demo-phone"
                  type="tel"
                  {...register('phone')}
                  placeholder="+91 98765 43210"
                  className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                />
                {errors.phone && (
                  <p className="mt-1 text-xs text-red-600">{errors.phone.message}</p>
                )}
              </div>
            </div>

            <div className="grid gap-4 sm:grid-cols-2">
              <div>
                <label htmlFor="demo-course" className="block text-sm font-medium text-brand-navy">
                  Course Interested In
                </label>
                {courses.length > 0 ? (
                  <select
                    id="demo-course"
                    {...register('course_id')}
                    className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                  >
                    <option value="">Select a course</option>
                    {courses.map((course) => (
                      <option key={course.id} value={course.id}>
                        {course.title}
                      </option>
                    ))}
                  </select>
                ) : (
                  <input
                    id="demo-course"
                    type="text"
                    {...register('course_interest_text')}
                    placeholder="e.g., IT Project Management, AWS, Jira"
                    className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                  />
                )}
              </div>

              <div>
                <label htmlFor="demo-mode" className="block text-sm font-medium text-brand-navy">
                  Training Preference
                </label>
                <select
                  id="demo-mode"
                  {...register('training_preference')}
                  className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                >
                  <option value="undecided">Not decided yet</option>
                  <option value="one_to_one">One-to-One Training</option>
                  <option value="group_3_4">Group Training (3–4 Students)</option>
                  <option value="group_5_8">Group Training (5–8 Students)</option>
                </select>
              </div>
            </div>

            <div>
              <label htmlFor="demo-message" className="block text-sm font-medium text-brand-navy">
                Preferred Timing or Questions (Optional)
              </label>
              <textarea
                id="demo-message"
                rows={3}
                {...register('message')}
                placeholder="Share your preferred days/time slots or learning goals..."
                className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
              />
              {errors.message && (
                <p className="mt-1 text-xs text-red-600">{errors.message.message}</p>
              )}
            </div>

            <div className="flex items-center justify-end gap-3 pt-2">
              <Button variant="ghost" onClick={onClose}>
                Cancel
              </Button>
              <Button type="submit" variant="primary" disabled={isSubmitting}>
                {isSubmitting && <Loader2 className="h-4 w-4 animate-spin" />}
                {isSubmitting ? 'Submitting...' : 'Request Free Demo'}
              </Button>
            </div>
          </form>
        )}
      </div>
    </div>
  );
}
'@

Write-CodeFile "src/components/layout/Header.jsx" @'
import { useState } from 'react';
import { NavLink } from 'react-router-dom';
import { Menu, X } from 'lucide-react';
import Logo from '../common/Logo';
import Button from '../common/Button';

const NAV_ITEMS = [
  { label: 'Home', to: '/' },
  { label: 'About Us', to: '/about' },
  { label: 'Courses', to: '/courses' },
  { label: 'Batches', to: '/batches' },
  { label: 'Pricing', to: '/pricing' },
  { label: 'Contact Us', to: '/contact' },
];

export default function Header({ onOpenDemoModal }) {
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);

  const linkClass = ({ isActive }) =>
    `text-sm font-medium transition-colors ${
      isActive ? 'text-brand-primary font-semibold' : 'text-brand-muted hover:text-brand-primary'
    }`;

  return (
    <header className="sticky top-0 z-40 border-b border-slate-200/80 bg-white/95 backdrop-blur">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        <Logo variant="light" />

        <nav className="hidden items-center gap-7 lg:flex" aria-label="Primary Navigation">
          {NAV_ITEMS.map((item) => (
            <NavLink key={item.to} to={item.to} end={item.to === '/'} className={linkClass}>
              {item.label}
            </NavLink>
          ))}
        </nav>

        <div className="hidden items-center gap-3 lg:flex">
          <Button variant="ghost" size="sm" to="/login">
            Login
          </Button>
          <Button variant="outline" size="sm" to="/register">
            Register
          </Button>
          {onOpenDemoModal && (
            <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
              Book Free Demo
            </Button>
          )}
        </div>

        <button
          type="button"
          onClick={() => setMobileMenuOpen((prev) => !prev)}
          className="inline-flex items-center justify-center rounded-lg p-2 text-brand-navy hover:bg-brand-surface focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-secondary lg:hidden"
          aria-expanded={mobileMenuOpen}
          aria-label="Toggle navigation menu"
        >
          {mobileMenuOpen ? <X className="h-6 w-6" /> : <Menu className="h-6 w-6" />}
        </button>
      </div>

      {mobileMenuOpen && (
        <div className="border-t border-slate-200 bg-white px-4 pb-6 pt-4 shadow-lg lg:hidden">
          <nav className="flex flex-col space-y-2" aria-label="Mobile Navigation">
            {NAV_ITEMS.map((item) => (
              <NavLink
                key={item.to}
                to={item.to}
                end={item.to === '/'}
                onClick={() => setMobileMenuOpen(false)}
                className={({ isActive }) =>
                  `rounded-lg px-3 py-2.5 text-sm font-medium ${
                    isActive
                      ? 'bg-brand-light text-brand-primary font-semibold'
                      : 'text-brand-navy hover:bg-brand-surface'
                  }`
                }
              >
                {item.label}
              </NavLink>
            ))}
          </nav>

          <div className="mt-4 flex flex-col gap-2.5 border-t border-slate-100 pt-4">
            <Button
              variant="outline"
              to="/login"
              onClick={() => setMobileMenuOpen(false)}
              className="w-full"
            >
              Login
            </Button>
            <Button
              variant="secondary"
              to="/register"
              onClick={() => setMobileMenuOpen(false)}
              className="w-full"
            >
              Register as Student
            </Button>
            {onOpenDemoModal && (
              <Button
                variant="primary"
                onClick={() => {
                  setMobileMenuOpen(false);
                  onOpenDemoModal();
                }}
                className="w-full"
              >
                Book a Free Demo
              </Button>
            )}
          </div>
        </div>
      )}
    </header>
  );
}
'@

Write-CodeFile "src/components/layout/Footer.jsx" @'
import { Link } from 'react-router-dom';
import { Clock, Mail, MapPin, Phone } from 'lucide-react';
import Logo from '../common/Logo';

const PLATFORM_LINKS = [
  { label: 'Home', to: '/' },
  { label: 'About Us', to: '/about' },
  { label: 'Courses', to: '/courses' },
  { label: 'Upcoming Batches', to: '/batches' },
  { label: 'Pricing', to: '/pricing' },
];

const RESOURCE_LINKS = [
  { label: 'Corporate Training', to: '/corporate-training' },
  { label: 'Careers', to: '/careers' },
  { label: 'FAQs', to: '/faq' },
  { label: 'Contact Us', to: '/contact' },
  { label: 'Student Login', to: '/login' },
];

const LEGAL_LINKS = [
  { label: 'Privacy Policy', to: '/privacy-policy' },
  { label: 'Terms & Conditions', to: '/terms-and-conditions' },
  { label: 'Refund & Cancellation Policy', to: '/refund-policy' },
  { label: 'Payment Policy', to: '/payment-policy' },
  { label: 'Enrollment Policy', to: '/enrollment-policy' },
  { label: 'Student Code of Conduct', to: '/code-of-conduct' },
];

export default function Footer({ settings }) {
  const year = new Date().getFullYear();
  const hasContactDetails = Boolean(
    settings?.support_email || settings?.support_phone || settings?.office_address
  );

  return (
    <footer className="bg-brand-navy text-slate-300">
      <div className="mx-auto max-w-7xl px-4 py-14 sm:px-6 lg:px-8">
        <div className="grid gap-10 md:grid-cols-2 lg:grid-cols-4">
          <div>
            <Logo variant="dark" showTagline />
            <p className="mt-4 text-sm leading-relaxed text-slate-300/90">
              Online IT training institute and learning management platform offering One-to-One
              coaching and structured Group batches focused on practical skills and real-world
              projects.
            </p>
          </div>

          <div>
            <h3 className="text-sm font-semibold uppercase tracking-wider text-white">Training</h3>
            <ul className="mt-4 space-y-2.5 text-sm">
              {PLATFORM_LINKS.map((link) => (
                <li key={link.to}>
                  <Link to={link.to} className="transition-colors hover:text-white">
                    {link.label}
                  </Link>
                </li>
              ))}
            </ul>
          </div>

          <div>
            <h3 className="text-sm font-semibold uppercase tracking-wider text-white">Resources</h3>
            <ul className="mt-4 space-y-2.5 text-sm">
              {RESOURCE_LINKS.map((link) => (
                <li key={link.to}>
                  <Link to={link.to} className="transition-colors hover:text-white">
                    {link.label}
                  </Link>
                </li>
              ))}
            </ul>
          </div>

          <div>
            <h3 className="text-sm font-semibold uppercase tracking-wider text-white">Contact</h3>
            {hasContactDetails ? (
              <ul className="mt-4 space-y-3 text-sm">
                {settings.support_email && (
                  <li className="flex items-start gap-2.5">
                    <Mail className="mt-0.5 h-4 w-4 shrink-0 text-blue-300" />
                    <a href={`mailto:${settings.support_email}`} className="break-all hover:text-white">
                      {settings.support_email}
                    </a>
                  </li>
                )}
                {settings.support_phone && (
                  <li className="flex items-start gap-2.5">
                    <Phone className="mt-0.5 h-4 w-4 shrink-0 text-blue-300" />
                    <a href={`tel:${settings.support_phone}`} className="hover:text-white">
                      {settings.support_phone}
                    </a>
                  </li>
                )}
                {settings.office_address && (
                  <li className="flex items-start gap-2.5">
                    <MapPin className="mt-0.5 h-4 w-4 shrink-0 text-blue-300" />
                    <span>{settings.office_address}</span>
                  </li>
                )}
                {settings.business_hours && (
                  <li className="flex items-start gap-2.5">
                    <Clock className="mt-0.5 h-4 w-4 shrink-0 text-blue-300" />
                    <span>{settings.business_hours}</span>
                  </li>
                )}
              </ul>
            ) : (
              <p className="mt-4 text-sm text-slate-400">
                Use our{' '}
                <Link to="/contact" className="text-blue-300 underline hover:text-white">
                  Contact &amp; Enquiry form
                </Link>{' '}
                to reach the HikeAxis admissions team. Contact details can be updated directly from
                the Admin Panel.
              </p>
            )}
          </div>
        </div>

        <div className="mt-12 border-t border-white/10 pt-8">
          <div className="flex flex-wrap items-center gap-x-6 gap-y-2 text-xs text-slate-400">
            {LEGAL_LINKS.map((link) => (
              <Link key={link.to} to={link.to} className="transition-colors hover:text-white">
                {link.label}
              </Link>
            ))}
          </div>
          <div className="mt-4 flex flex-col justify-between gap-2 text-xs text-slate-400 sm:flex-row sm:items-center">
            <p>&copy; {year} {settings?.brand_name || 'HikeAxis'}. All rights reserved.</p>
            <p>{settings?.tagline || 'Learn. Build. Grow.'}</p>
          </div>
        </div>
      </div>
    </footer>
  );
}
'@

Write-CodeFile "src/components/layout/MainLayout.jsx" @'
import Header from './Header';
import Footer from './Footer';
import AnnouncementBar from '../home/AnnouncementBar';

export default function MainLayout({
  children,
  settings = null,
  announcements = [],
  onOpenDemoModal,
}) {
  return (
    <div className="flex min-h-screen flex-col bg-white text-brand-navy">
      <AnnouncementBar announcements={announcements} />
      <Header onOpenDemoModal={onOpenDemoModal} />
      <main className="flex-1">{children}</main>
      <Footer settings={settings} />
    </div>
  );
}
'@

Write-CodeFile "src/components/courses/CourseCard.jsx" @'
import { ArrowRight, Clock, Layers, Tag } from 'lucide-react';
import {
  TRAINING_MODE_SHORT_LABELS,
  formatINR,
  formatOfferDate,
  getStartingCoursePrice,
} from '../../lib/pricing';
import Badge from '../common/Badge';
import Button from '../common/Button';

export default function CourseCard({ course }) {
  const startingPrice = getStartingCoursePrice(course.pricing || []);
  const availableModes = (course.pricing || [])
    .filter((p) => p.is_active)
    .map((p) => TRAINING_MODE_SHORT_LABELS[p.training_mode] || p.training_mode);

  return (
    <article className="flex h-full flex-col overflow-hidden rounded-xl border border-slate-200 bg-white shadow-card transition-shadow duration-200 hover:shadow-card-hover">
      <div className="relative aspect-[16/9] w-full overflow-hidden bg-brand-light">
        {course.image_url ? (
          <img
            src={course.image_url}
            alt={course.title}
            loading="lazy"
            className="h-full w-full object-cover"
          />
        ) : (
          <div className="flex h-full w-full flex-col items-center justify-center bg-gradient-to-br from-brand-primary to-brand-secondary p-6 text-center text-white">
            <Layers className="h-8 w-8 text-blue-200" aria-hidden="true" />
            <span className="mt-2 text-xs font-semibold uppercase tracking-wider text-blue-100">
              {course.category?.name || 'IT Training Program'}
            </span>
          </div>
        )}

        {startingPrice?.isDiscountActive && (
          <div className="absolute right-3 top-3">
            <Badge variant="navy" className="shadow-sm">
              <Tag className="h-3 w-3" />
              {startingPrice.discountPercentage}% OFF
            </Badge>
          </div>
        )}
      </div>

      <div className="flex flex-1 flex-col p-6">
        <div className="flex flex-wrap items-center gap-2">
          {course.category?.name && <Badge variant="blue">{course.category.name}</Badge>}
          {course.level && <Badge variant="neutral">{course.level}</Badge>}
        </div>

        <h3 className="mt-3 text-lg font-bold leading-snug text-brand-navy">
          {course.title}
        </h3>

        <p className="mt-2 line-clamp-3 text-sm leading-relaxed text-brand-muted">
          {course.short_description}
        </p>

        <div className="mt-4 space-y-2 border-t border-slate-100 pt-4 text-xs text-brand-muted">
          <div className="flex items-center gap-2">
            <Clock className="h-4 w-4 text-brand-secondary" aria-hidden="true" />
            <span>
              <strong className="font-semibold text-brand-navy">Duration:</strong>{' '}
              {course.duration_label}
            </span>
          </div>
          {availableModes.length > 0 && (
            <div className="flex items-start gap-2">
              <Layers className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" aria-hidden="true" />
              <span>
                <strong className="font-semibold text-brand-navy">Modes:</strong>{' '}
                {availableModes.join(' • ')}
              </span>
            </div>
          )}
        </div>

        <div className="mt-auto pt-5">
          <div className="rounded-lg bg-brand-surface p-3.5">
            {startingPrice ? (
              <div>
                <div className="flex items-center justify-between gap-2">
                  <span className="text-xs font-medium text-brand-muted">
                    Starting from ({TRAINING_MODE_SHORT_LABELS[startingPrice.trainingMode]})
                  </span>
                  {startingPrice.isDiscountActive && (
                    <span className="text-xs font-semibold text-emerald-700">
                      Save {formatINR(startingPrice.discountAmount)}
                    </span>
                  )}
                </div>

                <div className="mt-1 flex items-baseline gap-2.5">
                  <span className="text-xl font-bold text-brand-primary">
                    {formatINR(startingPrice.effectivePrice)}
                  </span>
                  {startingPrice.isDiscountActive && (
                    <span className="text-sm text-brand-muted line-through">
                      {formatINR(startingPrice.originalPrice)}
                    </span>
                  )}
                </div>

                {startingPrice.isDiscountActive && startingPrice.offerEndDate && (
                  <p className="mt-1 text-[11px] font-medium text-brand-secondary">
                    Offer valid until {formatOfferDate(startingPrice.offerEndDate)}
                  </p>
                )}
              </div>
            ) : (
              <p className="text-xs font-medium text-brand-muted">
                Pricing available on course details page.
              </p>
            )}
          </div>

          <div className="mt-4 grid grid-cols-2 gap-2.5">
            <Button variant="outline" size="sm" to={`/courses/${course.slug}`}>
              View Details
            </Button>
            <Button variant="primary" size="sm" to={`/courses/${course.slug}?action=enroll`}>
              Enroll Now
              <ArrowRight className="h-3.5 w-3.5" />
            </Button>
          </div>
        </div>
      </div>
    </article>
  );
}
'@

Write-CodeFile "src/components/home/AnnouncementBar.jsx" @'
import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Megaphone, X } from 'lucide-react';

export default function AnnouncementBar({ announcements = [] }) {
  const [dismissed, setDismissed] = useState(false);

  if (dismissed || !announcements || announcements.length === 0) {
    return null;
  }

  const active = announcements[0];

  return (
    <div className="bg-brand-primary text-white">
      <div className="mx-auto flex max-w-7xl items-center justify-between gap-4 px-4 py-2 text-xs sm:px-6 sm:text-sm lg:px-8">
        <div className="flex items-center gap-2.5">
          <Megaphone className="h-4 w-4 shrink-0 text-blue-200" aria-hidden="true" />
          <p className="font-medium">
            <span className="font-semibold">{active.title}:</span> {active.message}{' '}
            {active.link_url && (
              <Link
                to={active.link_url}
                className="ml-1 font-semibold text-blue-200 underline underline-offset-2 hover:text-white"
              >
                {active.link_text || 'Learn more'}
              </Link>
            )}
          </p>
        </div>
        <button
          type="button"
          onClick={() => setDismissed(true)}
          className="rounded p-1 text-blue-200 hover:bg-white/10 hover:text-white"
          aria-label="Dismiss announcement"
        >
          <X className="h-4 w-4" />
        </button>
      </div>
    </div>
  );
}
'@

Write-CodeFile "src/components/home/HeroSection.jsx" @'
import { ArrowRight, CalendarCheck, CheckCircle2, MonitorPlay, Users } from 'lucide-react';
import Button from '../common/Button';
import Badge from '../common/Badge';

export default function HeroSection({ section, onOpenDemoModal }) {
  const title = section?.title || 'Upgrade Your Skills. Build Your Future.';
  const subtitle =
    section?.subtitle ||
    'Learn industry-relevant IT skills through practical training, expert guidance, and real-world projects.';
  const badgeText = section?.content?.badge || 'Online IT Training & LMS';

  return (
    <section className="relative overflow-hidden border-b border-slate-200 bg-gradient-to-b from-brand-light/70 via-white to-white">
      <div className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8 lg:py-24">
        <div className="grid items-center gap-12 lg:grid-cols-12">
          <div className="lg:col-span-7">
            <Badge variant="blue" className="mb-5">
              {badgeText}
            </Badge>

            <h1 className="text-3xl font-extrabold tracking-tight text-brand-navy sm:text-5xl lg:leading-[1.12]">
              {title}
            </h1>

            <p className="mt-5 max-w-2xl text-base leading-relaxed text-brand-muted sm:text-lg">
              {subtitle}
            </p>

            <div className="mt-8 flex flex-wrap items-center gap-3.5">
              <Button variant="primary" size="lg" to="/courses">
                Explore Courses
                <ArrowRight className="h-4 w-4" />
              </Button>
              <Button variant="secondary" size="lg" to="/pricing">
                Enroll Now
              </Button>
              <Button variant="outline" size="lg" onClick={onOpenDemoModal}>
                <CalendarCheck className="h-4 w-4" />
                Book a Free Demo
              </Button>
            </div>

            <div className="mt-10 grid gap-3 border-t border-slate-200 pt-6 sm:grid-cols-3">
              <div className="flex items-center gap-2.5 text-sm font-medium text-brand-navy">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-brand-secondary" />
                <span>One-to-One &amp; Group Modes</span>
              </div>
              <div className="flex items-center gap-2.5 text-sm font-medium text-brand-navy">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-brand-secondary" />
                <span>Live Instructor-Led Classes</span>
              </div>
              <div className="flex items-center gap-2.5 text-sm font-medium text-brand-navy">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-brand-secondary" />
                <span>Dedicated LMS &amp; Projects</span>
              </div>
            </div>
          </div>

          <div className="lg:col-span-5">
            <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card sm:p-8">
              <p className="text-xs font-semibold uppercase tracking-wider text-brand-secondary">
                Structured Learning Ecosystem
              </p>
              <h2 className="mt-1.5 text-xl font-bold text-brand-navy">
                Built for Practical IT Mastery
              </h2>
              <p className="mt-2 text-sm text-brand-muted">
                Every course combines live online sessions, structured modules, study materials,
                hands-on assignments, and progress tracking inside the HikeAxis portal.
              </p>

              <div className="mt-6 space-y-4">
                <div className="flex items-start gap-3.5 rounded-xl bg-brand-surface p-4">
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-brand-light text-brand-primary">
                    <MonitorPlay className="h-5 w-5" />
                  </div>
                  <div>
                    <h3 className="text-sm font-semibold text-brand-navy">
                      One-to-One Online Training
                    </h3>
                    <p className="mt-0.5 text-xs leading-relaxed text-brand-muted">
                      Personalized pacing, flexible scheduling, and direct trainer attention tailored
                      to your career goals.
                    </p>
                  </div>
                </div>

                <div className="flex items-start gap-3.5 rounded-xl bg-brand-surface p-4">
                  <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-brand-light text-brand-primary">
                    <Users className="h-5 w-5" />
                  </div>
                  <div>
                    <h3 className="text-sm font-semibold text-brand-navy">
                      Small Group Batches (3–4 &amp; 5–8)
                    </h3>
                    <p className="mt-0.5 text-xs leading-relaxed text-brand-muted">
                      Interactive peer learning with small batch sizes designed to ensure every
                      participant receives feedback.
                    </p>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/home/BatchesShowcase.jsx" @'
import { ArrowRight, Calendar, Clock, Sparkles, UserCheck, Users } from 'lucide-react';
import {
  TRAINING_MODE_SHORT_LABELS,
  calculateEffectivePrice,
  formatINR,
} from '../../lib/pricing';
import Badge from '../common/Badge';
import Button from '../common/Button';
import SectionHeading from '../common/SectionHeading';
import { EmptyState, LoadingCardsSkeleton } from '../common/StateViews';

function formatBatchDate(dateStr) {
  if (!dateStr) return 'TBA';
  const d = new Date(dateStr);
  if (Number.isNaN(d.getTime())) return dateStr;
  return new Intl.DateTimeFormat('en-IN', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
  }).format(d);
}

function getBatchDisplayFee(batch) {
  if (batch.fee_override !== null && batch.fee_override !== undefined) {
    return formatINR(batch.fee_override);
  }
  const pricingMatch = (batch.course?.pricing || []).find(
    (p) => p.training_mode === batch.training_mode && p.is_active && p.show_price
  );
  if (!pricingMatch) return null;
  const computed = calculateEffectivePrice(pricingMatch);
  return computed ? formatINR(computed.effectivePrice) : null;
}

function BatchCard({ batch }) {
  const seatsLeft = Math.max(0, Number(batch.capacity || 0) - Number(batch.enrolled_count || 0));
  const feeDisplay = getBatchDisplayFee(batch);
  const isOngoing = batch.status === 'ongoing';

  return (
    <div className="flex flex-col justify-between rounded-xl border border-slate-200 bg-white p-5 shadow-card">
      <div>
        <div className="flex flex-wrap items-center justify-between gap-2">
          <Badge variant={isOngoing ? 'green' : 'blue'}>
            {isOngoing ? 'Ongoing' : batch.is_starting_soon ? 'Starting Soon' : 'Upcoming'}
          </Badge>
          <span className="text-xs font-medium text-brand-muted">
            {TRAINING_MODE_SHORT_LABELS[batch.training_mode] || batch.training_mode}
          </span>
        </div>

        <h3 className="mt-3 text-base font-bold text-brand-navy">
          {batch.course?.title || batch.batch_name}
        </h3>
        <p className="mt-0.5 text-xs font-medium text-brand-secondary">{batch.batch_name}</p>

        <dl className="mt-4 space-y-2 text-xs text-brand-muted">
          <div className="flex items-center gap-2">
            <Calendar className="h-3.5 w-3.5 text-brand-secondary" />
            <span>
              <strong className="text-brand-navy">Starts:</strong> {formatBatchDate(batch.start_date)}
            </span>
          </div>
          <div className="flex items-center gap-2">
            <Clock className="h-3.5 w-3.5 text-brand-secondary" />
            <span>
              <strong className="text-brand-navy">Schedule:</strong> {batch.schedule_text}
            </span>
          </div>
          {batch.trainer_display_name && (
            <div className="flex items-center gap-2">
              <UserCheck className="h-3.5 w-3.5 text-brand-secondary" />
              <span>
                <strong className="text-brand-navy">Trainer:</strong> {batch.trainer_display_name}
              </span>
            </div>
          )}
          <div className="flex items-center gap-2">
            <Users className="h-3.5 w-3.5 text-brand-secondary" />
            <span>
              <strong className="text-brand-navy">Available Seats:</strong>{' '}
              {seatsLeft > 0 ? `${seatsLeft} of ${batch.capacity}` : 'Batch Full'}
            </span>
          </div>
        </dl>
      </div>

      <div className="mt-5 flex items-center justify-between border-t border-slate-100 pt-4">
        <div>
          <span className="block text-[11px] text-brand-muted">Batch Fee</span>
          <span className="text-base font-bold text-brand-primary">
            {feeDisplay || 'See Course'}
          </span>
        </div>
        <Button
          variant="primary"
          size="sm"
          to={batch.course?.slug ? `/courses/${batch.course.slug}?batch=${batch.id}` : '/batches'}
        >
          View Batch
        </Button>
      </div>
    </div>
  );
}

export default function BatchesShowcase({ batches = [], loading, onOpenDemoModal }) {
  const upcomingBatches = batches.filter((b) => b.status === 'upcoming');
  const startingSoonBatches = upcomingBatches.filter((b) => b.is_starting_soon);
  const ongoingBatches = batches.filter((b) => b.status === 'ongoing');

  return (
    <div className="bg-brand-surface/70 border-b border-slate-200">
      {!loading && startingSoonBatches.length > 0 && (
        <div className="border-b border-blue-200/70 bg-brand-light">
          <div className="mx-auto max-w-7xl px-4 py-6 sm:px-6 lg:px-8">
            <div className="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
              <div className="flex items-start gap-3">
                <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-brand-primary text-white">
                  <Sparkles className="h-5 w-5" />
                </span>
                <div>
                  <h2 className="text-base font-bold text-brand-navy">New Batch Starting Soon</h2>
                  <p className="mt-0.5 text-sm text-brand-muted">
                    {startingSoonBatches
                      .slice(0, 2)
                      .map(
                        (b) =>
                          `${b.course?.title || b.batch_name} (${formatBatchDate(b.start_date)})`
                      )
                      .join(' • ')}
                  </p>
                </div>
              </div>
              <div className="flex flex-wrap gap-2.5">
                <Button variant="primary" size="sm" to="/batches">
                  View Schedule
                  <ArrowRight className="h-4 w-4" />
                </Button>
                <Button variant="outline" size="sm" onClick={onOpenDemoModal}>
                  Book Free Demo
                </Button>
              </div>
            </div>
          </div>
        </div>
      )}

      <section className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Live Schedule"
          title="Upcoming Batches"
          description="Reserve your seat in our upcoming instructor-led online batches."
          action={
            <Button variant="outline" size="sm" to="/batches">
              View All Batches
              <ArrowRight className="h-4 w-4" />
            </Button>
          }
        />

        {loading ? (
          <LoadingCardsSkeleton count={3} />
        ) : upcomingBatches.length > 0 ? (
          <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {upcomingBatches.slice(0, 6).map((batch) => (
              <BatchCard key={batch.id} batch={batch} />
            ))}
          </div>
        ) : (
          <EmptyState
            icon={Calendar}
            title="Upcoming batches will be published soon"
            description="New batch schedules are managed directly from the Admin Panel. Request a free demo or enquire to get notified first."
            action={
              <Button variant="primary" size="sm" onClick={onOpenDemoModal}>
                Request Batch Notification
              </Button>
            }
          />
        )}

        <div className="mt-16 border-t border-slate-200 pt-14">
          <SectionHeading
            eyebrow="Currently Running"
            title="Ongoing Batches"
            description="Active cohorts currently in progress across our online IT programs."
          />

          {loading ? (
            <LoadingCardsSkeleton count={3} />
          ) : ongoingBatches.length > 0 ? (
            <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
              {ongoingBatches.slice(0, 3).map((batch) => (
                <BatchCard key={batch.id} batch={batch} />
              ))}
            </div>
          ) : (
            <EmptyState
              icon={Clock}
              title="No ongoing batches listed right now"
              description="Active batches published by Admin appear here automatically."
            />
          )}
        </div>
      </section>
    </div>
  );
}
'@

Write-CodeFile "src/components/home/PopularCoursesSection.jsx" @'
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
'@

Write-CodeFile "src/components/home/TrainingModesSection.jsx" @'
import { ArrowRight, Check, User, Users } from 'lucide-react';
import Button from '../common/Button';
import SectionHeading from '../common/SectionHeading';

const DEFAULT_ONE_TO_ONE = [
  'Dedicated trainer with 100% individual attention',
  'Flexible session schedule aligned with your availability',
  'Customized pacing for beginners or experienced professionals',
  'Direct feedback on assignments, tools, and project deliverables',
];

const DEFAULT_GROUP = [
  'Structured cohort sizes: Group (3–4) and Group (5–8) students',
  'Interactive live discussions and collaborative problem-solving',
  'Fixed weekly class calendar for consistent accountability',
  'Cost-effective training without sacrificing trainer access',
];

export default function TrainingModesSection({ oneToOneSection, groupSection, onOpenDemoModal }) {
  const oneToOnePoints = oneToOneSection?.content?.points || DEFAULT_ONE_TO_ONE;
  const groupPoints = groupSection?.content?.points || DEFAULT_GROUP;

  return (
    <section className="border-y border-slate-200 bg-brand-surface py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Flexible Learning Formats"
          title="Choose the Training Mode That Fits You"
          description="Every HikeAxis program is available in structured Group batches and personalized One-to-One coaching."
          align="center"
        />

        <div className="grid gap-8 lg:grid-cols-2">
          <div className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-white p-7 shadow-card sm:p-8">
            <div>
              <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
                <User className="h-6 w-6" />
              </div>
              <h3 className="mt-5 text-xl font-bold text-brand-navy">
                {oneToOneSection?.title || 'One-to-One Training'}
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                {oneToOneSection?.subtitle ||
                  'Ideal for working professionals and focused learners who want personalized mentorship, flexible timings, and targeted project support.'}
              </p>

              <ul className="mt-6 space-y-3">
                {oneToOnePoints.map((point, idx) => (
                  <li key={idx} className="flex items-start gap-2.5 text-sm text-brand-navy">
                    <Check className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </div>

            <div className="mt-8 flex flex-wrap gap-3 border-t border-slate-100 pt-6">
              <Button variant="primary" size="sm" to="/pricing">
                View One-to-One Pricing
                <ArrowRight className="h-4 w-4" />
              </Button>
              <Button variant="outline" size="sm" onClick={onOpenDemoModal}>
                Book a Free Demo
              </Button>
            </div>
          </div>

          <div className="flex flex-col justify-between rounded-2xl border border-slate-200 bg-white p-7 shadow-card sm:p-8">
            <div>
              <div className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-light text-brand-primary">
                <Users className="h-6 w-6" />
              </div>
              <h3 className="mt-5 text-xl font-bold text-brand-navy">
                {groupSection?.title || 'Group Training'}
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-brand-muted">
                {groupSection?.subtitle ||
                  'Designed for collaborative learning in intentionally small batches of 3–4 or 5–8 learners with scheduled milestones and peer discussions.'}
              </p>

              <ul className="mt-6 space-y-3">
                {groupPoints.map((point, idx) => (
                  <li key={idx} className="flex items-start gap-2.5 text-sm text-brand-navy">
                    <Check className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                    <span>{point}</span>
                  </li>
                ))}
              </ul>
            </div>

            <div className="mt-8 flex flex-wrap gap-3 border-t border-slate-100 pt-6">
              <Button variant="primary" size="sm" to="/batches">
                Explore Group Batches
                <ArrowRight className="h-4 w-4" />
              </Button>
              <Button variant="outline" size="sm" to="/pricing">
                Compare Group Tiers
              </Button>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/home/WhyChooseSection.jsx" @'
import { Award, BookOpenCheck, FolderKanban, Laptop, ShieldCheck, Users } from 'lucide-react';
import SectionHeading from '../common/SectionHeading';

const DEFAULT_REASONS = [
  {
    icon: Laptop,
    title: 'Live Instructor-Led Sessions',
    description:
      'Interactive online classes focused on real concepts and tool workflows rather than passive pre-recorded playlists.',
  },
  {
    icon: FolderKanban,
    title: 'Practical Assignments & Projects',
    description:
      'Apply each module immediately through structured assignments, case studies, and trainer-reviewed projects.',
  },
  {
    icon: Users,
    title: 'Small Batches & 1-on-1 Options',
    description:
      'Choose personalized One-to-One coaching or small group cohorts (3–4 or 5–8 students) for active trainer interaction.',
  },
  {
    icon: BookOpenCheck,
    title: 'Centralized Student LMS',
    description:
      'Access course modules, downloadable study PDFs, quizzes, attendance logs, and feedback from one clean dashboard.',
  },
  {
    icon: ShieldCheck,
    title: 'Transparent Course Pricing',
    description:
      'Clear original prices, valid promotional offers, and complete payment receipts with zero hidden fees.',
  },
  {
    icon: Award,
    title: 'Verified Completion Certificates',
    description:
      'Receive official course completion certificates directly in your Student Portal after meeting course requirements.',
  },
];

export default function WhyChooseSection({ section }) {
  const items = section?.content?.items || DEFAULT_REASONS;

  return (
    <section className="bg-white py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="The HikeAxis Standard"
          title={section?.title || 'Why Choose HikeAxis?'}
          description={
            section?.subtitle ||
            'A disciplined, practical online IT training experience built around clarity, accountability, and real-world skill development.'
          }
          align="center"
        />

        <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {items.map((item, idx) => {
            const IconComponent = item.icon || DEFAULT_REASONS[idx % DEFAULT_REASONS.length].icon;
            return (
              <div
                key={item.title}
                className="rounded-xl border border-slate-200 bg-white p-6 shadow-card"
              >
                <div className="flex h-11 w-11 items-center justify-center rounded-lg bg-brand-light text-brand-primary">
                  <IconComponent className="h-5 w-5" />
                </div>
                <h3 className="mt-4 text-base font-bold text-brand-navy">{item.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-brand-muted">{item.description}</p>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/home/TrainingApproachSection.jsx" @'
import SectionHeading from '../common/SectionHeading';

const DEFAULT_STEPS = [
  {
    step: '01',
    title: 'Concept Clarity',
    description:
      'Live sessions break down core principles, architecture, and workplace terminology using structured modules and reference PDFs.',
  },
  {
    step: '02',
    title: 'Guided Tool Walkthroughs',
    description:
      'Follow hands-on demonstrations using industry tools and workflows step by step with live Q&A.',
  },
  {
    step: '03',
    title: 'Assignments & Assessments',
    description:
      'Submit practical exercises and timed quizzes inside the LMS to reinforce understanding and identify gaps early.',
  },
  {
    step: '04',
    title: 'Capstone Review & Feedback',
    description:
      'Complete real-world project deliverables and receive actionable trainer reviews to prepare for workplace execution.',
  },
];

export default function TrainingApproachSection({ section }) {
  const steps = section?.content?.steps || DEFAULT_STEPS;

  return (
    <section className="border-y border-slate-200 bg-brand-surface py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Methodology"
          title={section?.title || 'Our Training Approach'}
          description={
            section?.subtitle ||
            'A four-stage learning cycle engineered to move learners from foundational understanding to independent execution.'
          }
          align="center"
        />

        <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-4">
          {steps.map((item) => (
            <div
              key={item.step}
              className="relative rounded-xl border border-slate-200 bg-white p-6 shadow-card"
            >
              <span className="inline-flex h-10 w-10 items-center justify-center rounded-lg bg-brand-primary text-sm font-bold text-white">
                {item.step}
              </span>
              <h3 className="mt-4 text-base font-bold text-brand-navy">{item.title}</h3>
              <p className="mt-2 text-sm leading-relaxed text-brand-muted">{item.description}</p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/home/ProjectsAssignmentsSection.jsx" @'
import { CheckCircle2, ClipboardCheck, FileCode2, FileText, LineChart } from 'lucide-react';
import Button from '../common/Button';

const DELIVERABLES = [
  {
    icon: ClipboardCheck,
    title: 'Module-Level Assignments',
    description:
      'Structured file uploads and project link submissions with clear due dates, trainer comments, and resubmission support.',
  },
  {
    icon: FileCode2,
    title: 'Real-World Practical Projects',
    description:
      'Scenario-based tasks reflecting actual IT team workflows, documentation standards, and delivery practices.',
  },
  {
    icon: FileText,
    title: 'Study Materials & Course PDFs',
    description:
      'Full syllabus previews and protected course reference documents organized directly inside your LMS portal.',
  },
  {
    icon: LineChart,
    title: 'Quizzes & Progress Tracking',
    description:
      'Automated objective assessments, attendance records, and module completion tracking throughout the batch.',
  },
];

export default function ProjectsAssignmentsSection({ section, onOpenDemoModal }) {
  return (
    <section className="bg-white py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid items-center gap-10 rounded-2xl border border-slate-200 bg-brand-primary p-8 text-white shadow-card sm:p-10 lg:grid-cols-12 lg:p-12">
          <div className="lg:col-span-5">
            <span className="inline-block rounded-full bg-white/15 px-3 py-1 text-xs font-semibold text-blue-100">
              Hands-On Practice
            </span>
            <h2 className="mt-4 text-2xl font-bold tracking-tight sm:text-3xl">
              {section?.title || 'Practical Projects and Assignments'}
            </h2>
            <p className="mt-3 text-sm leading-relaxed text-blue-100 sm:text-base">
              {section?.subtitle ||
                'Theory alone does not build confidence. Every HikeAxis program integrates practical assignments, structured feedback, and project work inside the Student Dashboard.'}
            </p>

            <ul className="mt-6 space-y-2.5 text-sm text-blue-50">
              <li className="flex items-center gap-2.5">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-blue-300" />
                <span>Direct trainer evaluation and written feedback</span>
              </li>
              <li className="flex items-center gap-2.5">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-blue-300" />
                <span>Track grades, attendance, and module milestones</span>
              </li>
              <li className="flex items-center gap-2.5">
                <CheckCircle2 className="h-4 w-4 shrink-0 text-blue-300" />
                <span>Build demonstrable work aligned with IT roles</span>
              </li>
            </ul>

            <div className="mt-8 flex flex-wrap gap-3">
              <Button variant="white" size="md" to="/courses">
                Browse Curriculum
              </Button>
              <Button
                variant="outline"
                size="md"
                onClick={onOpenDemoModal}
                className="border-white/40 bg-transparent text-white hover:bg-white/10"
              >
                Book Free Demo
              </Button>
            </div>
          </div>

          <div className="grid gap-4 sm:grid-cols-2 lg:col-span-7">
            {DELIVERABLES.map((item) => {
              const Icon = item.icon;
              return (
                <div
                  key={item.title}
                  className="rounded-xl border border-white/15 bg-white/10 p-5 backdrop-blur-sm"
                >
                  <Icon className="h-5 w-5 text-blue-200" />
                  <h3 className="mt-3 text-base font-semibold text-white">{item.title}</h3>
                  <p className="mt-1.5 text-xs leading-relaxed text-blue-100/90">
                    {item.description}
                  </p>
                </div>
              );
            })}
          </div>
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/home/TestimonialsSection.jsx" @'
import { MessageSquareQuote, Star } from 'lucide-react';
import SectionHeading from '../common/SectionHeading';
import { EmptyState, LoadingCardsSkeleton } from '../common/StateViews';

export default function TestimonialsSection({ testimonials = [], loading }) {
  return (
    <section className="border-t border-slate-200 bg-brand-surface py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Learner Feedback"
          title="Student Testimonials"
          description="Verified feedback shared by HikeAxis learners and published through our Admin Panel."
          align="center"
        />

        {loading ? (
          <LoadingCardsSkeleton count={3} />
        ) : testimonials.length > 0 ? (
          <div className="grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {testimonials.map((item) => (
              <figure
                key={item.id}
                className="flex flex-col justify-between rounded-xl border border-slate-200 bg-white p-6 shadow-card"
              >
                <div>
                  {item.rating && (
                    <div className="mb-3 flex items-center gap-0.5 text-amber-500" aria-label={`Rated ${item.rating} out of 5`}>
                      {Array.from({ length: item.rating }).map((_, idx) => (
                        <Star key={idx} className="h-4 w-4 fill-current" />
                      ))}
                    </div>
                  )}
                  <blockquote className="text-sm leading-relaxed text-brand-navy">
                    &ldquo;{item.quote}&rdquo;
                  </blockquote>
                </div>
                <figcaption className="mt-5 border-t border-slate-100 pt-4">
                  <div className="text-sm font-bold text-brand-navy">{item.student_name}</div>
                  {item.course_or_role && (
                    <div className="text-xs text-brand-muted">{item.course_or_role}</div>
                  )}
                </figcaption>
              </figure>
            ))}
          </div>
        ) : (
          <EmptyState
            icon={MessageSquareQuote}
            title="Verified student reviews will appear here"
            description="HikeAxis only publishes authentic learner feedback approved through the Admin Dashboard."
          />
        )}
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/home/FaqSection.jsx" @'
import { useState } from 'react';
import { ChevronDown, HelpCircle } from 'lucide-react';
import SectionHeading from '../common/SectionHeading';
import { EmptyState } from '../common/StateViews';

const DEFAULT_GENERAL_FAQS = [
  {
    id: 'default-1',
    question: 'What training modes does HikeAxis offer?',
    answer:
      'HikeAxis offers One-to-One Online Training as well as small Group Training batches (3–4 students and 5–8 students). Each course details page lists its available modes and corresponding pricing.',
  },
  {
    id: 'default-2',
    question: 'Can I attend a demo session before enrolling?',
    answer:
      'Yes. Click "Book a Free Demo" anywhere on the website to request a session with our team and understand the course structure before enrolling.',
  },
  {
    id: 'default-3',
    question: 'How do I access course materials, assignments, and quizzes?',
    answer:
      'Once enrolled, you receive access to the HikeAxis Student Dashboard where all your authorized PDFs, module lessons, assignments, quizzes, attendance logs, and certificates are available in one place.',
  },
  {
    id: 'default-4',
    question: 'How are course payments processed?',
    answer:
      'All online enrollments are securely processed via Razorpay (supporting UPI, cards, and net banking) with server-side payment verification and downloadable payment receipts.',
  },
];

export default function FaqSection({ faqs = [], loading }) {
  const displayFaqs = faqs.length > 0 ? faqs : DEFAULT_GENERAL_FAQS;
  const [openId, setOpenId] = useState(displayFaqs[0]?.id || null);

  return (
    <section className="border-t border-slate-200 bg-white py-16 lg:py-20">
      <div className="mx-auto max-w-4xl px-4 sm:px-6 lg:px-8">
        <SectionHeading
          eyebrow="Common Questions"
          title="Frequently Asked Questions"
          description="Clear answers about our online IT courses, batch formats, demo sessions, and student portal."
          align="center"
        />

        {loading ? (
          <div className="space-y-3 animate-pulse">
            {[1, 2, 3].map((i) => (
              <div key={i} className="h-16 rounded-xl bg-slate-100" />
            ))}
          </div>
        ) : displayFaqs.length > 0 ? (
          <div className="divide-y divide-slate-200 rounded-2xl border border-slate-200 bg-white shadow-card">
            {displayFaqs.map((faq) => {
              const isOpen = openId === faq.id;
              return (
                <div key={faq.id} className="p-5 sm:p-6">
                  <button
                    type="button"
                    onClick={() => setOpenId(isOpen ? null : faq.id)}
                    className="flex w-full items-center justify-between gap-4 text-left focus:outline-none focus-visible:ring-2 focus-visible:ring-brand-secondary rounded"
                    aria-expanded={isOpen}
                  >
                    <span className="text-base font-semibold text-brand-navy">{faq.question}</span>
                    <ChevronDown
                      className={`h-5 w-5 shrink-0 text-brand-secondary transition-transform duration-200 ${
                        isOpen ? 'rotate-180' : ''
                      }`}
                    />
                  </button>
                  {isOpen && (
                    <p className="mt-3 text-sm leading-relaxed text-brand-muted">{faq.answer}</p>
                  )}
                </div>
              );
            })}
          </div>
        ) : (
          <EmptyState
            icon={HelpCircle}
            title="No FAQs available yet"
            description="FAQs managed in the Admin Dashboard will appear here."
          />
        )}
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/components/home/ContactEnquirySection.jsx" @'
import { useState } from 'react';
import { useForm } from 'react-hook-form';
import { zodResolver } from '@hookform/resolvers/zod';
import { z } from 'zod';
import { CheckCircle2, Clock, Loader2, Mail, MapPin, Phone, Send } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../../lib/supabase';
import Button from '../common/Button';
import SectionHeading from '../common/SectionHeading';

const enquirySchema = z.object({
  full_name: z.string().trim().min(2, 'Please enter your full name.'),
  email: z.string().trim().email('Please enter a valid email address.'),
  phone: z
    .string()
    .trim()
    .min(10, 'Please enter a valid phone number.')
    .max(18, 'Phone number is too long.'),
  course_id: z.string().optional(),
  course_interest_text: z.string().trim().optional(),
  training_preference: z.enum(['one_to_one', 'group_3_4', 'group_5_8', 'undecided']),
  message: z.string().trim().min(10, 'Please share a brief message (at least 10 characters).'),
});

export default function ContactEnquirySection({ courses = [], settings = null }) {
  const [submitState, setSubmitState] = useState({ status: 'idle', message: '' });

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm({
    resolver: zodResolver(enquirySchema),
    defaultValues: {
      full_name: '',
      email: '',
      phone: '',
      course_id: '',
      course_interest_text: '',
      training_preference: 'undecided',
      message: '',
    },
  });

  const onSubmit = async (values) => {
    if (!isSupabaseConfigured || !supabase) {
      setSubmitState({
        status: 'error',
        message: 'Supabase is not connected yet. Please add your keys to .env.',
      });
      return;
    }

    setSubmitState({ status: 'idle', message: '' });

    const selectedCourse = courses.find((c) => c.id === values.course_id);
    const { error } = await supabase.from('enquiries').insert([
      {
        enquiry_type: 'contact',
        full_name: values.full_name,
        email: values.email,
        phone: values.phone,
        course_id: values.course_id || null,
        course_interest_text: selectedCourse?.title || values.course_interest_text || null,
        training_preference: values.training_preference,
        message: values.message,
        status: 'new',
      },
    ]);

    if (error) {
      setSubmitState({
        status: 'error',
        message: error.message || 'Unable to submit enquiry. Please try again.',
      });
      return;
    }

    reset();
    setSubmitState({
      status: 'success',
      message: 'Thank you for reaching out. Your enquiry has been recorded and our team will contact you shortly.',
    });
  };

  return (
    <section id="contact-enquiry" className="border-t border-slate-200 bg-brand-surface py-16 lg:py-20">
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="grid gap-10 lg:grid-cols-12">
          <div className="lg:col-span-5">
            <SectionHeading
              eyebrow="Get in Touch"
              title="Contact & Course Enquiry"
              description="Have questions about course syllabi, batch timings, One-to-One coaching, or corporate training? Send us a message."
            />

            <div className="space-y-4 rounded-xl border border-slate-200 bg-white p-6 shadow-card">
              <h3 className="text-sm font-bold uppercase tracking-wider text-brand-primary">
                HikeAxis Admissions &amp; Support
              </h3>
              {settings?.support_email || settings?.support_phone || settings?.office_address ? (
                <ul className="space-y-3 text-sm text-brand-muted">
                  {settings.support_email && (
                    <li className="flex items-start gap-3">
                      <Mail className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <a href={`mailto:${settings.support_email}`} className="hover:text-brand-primary">
                        {settings.support_email}
                      </a>
                    </li>
                  )}
                  {settings.support_phone && (
                    <li className="flex items-start gap-3">
                      <Phone className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <a href={`tel:${settings.support_phone}`} className="hover:text-brand-primary">
                        {settings.support_phone}
                      </a>
                    </li>
                  )}
                  {settings.office_address && (
                    <li className="flex items-start gap-3">
                      <MapPin className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <span>{settings.office_address}</span>
                    </li>
                  )}
                  {settings.business_hours && (
                    <li className="flex items-start gap-3">
                      <Clock className="mt-0.5 h-4 w-4 shrink-0 text-brand-secondary" />
                      <span>{settings.business_hours}</span>
                    </li>
                  )}
                </ul>
              ) : (
                <p className="text-sm leading-relaxed text-brand-muted">
                  Submit the enquiry form with your preferred course and training mode. Official
                  contact details configured in the Admin Panel will appear here automatically.
                </p>
              )}
            </div>
          </div>

          <div className="lg:col-span-7">
            <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card sm:p-8">
              {submitState.status === 'success' && (
                <div className="mb-6 flex items-start gap-3 rounded-xl border border-emerald-200 bg-emerald-50 p-4 text-sm text-emerald-800">
                  <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-emerald-600" />
                  <p>{submitState.message}</p>
                </div>
              )}

              {submitState.status === 'error' && (
                <div className="mb-6 rounded-xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
                  {submitState.message}
                </div>
              )}

              <form onSubmit={handleSubmit(onSubmit)} className="space-y-4" noValidate>
                <div className="grid gap-4 sm:grid-cols-2">
                  <div>
                    <label htmlFor="enq-name" className="block text-sm font-medium text-brand-navy">
                      Full Name <span className="text-red-600">*</span>
                    </label>
                    <input
                      id="enq-name"
                      type="text"
                      {...register('full_name')}
                      placeholder="Your full name"
                      className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    />
                    {errors.full_name && (
                      <p className="mt-1 text-xs text-red-600">{errors.full_name.message}</p>
                    )}
                  </div>

                  <div>
                    <label htmlFor="enq-email" className="block text-sm font-medium text-brand-navy">
                      Email Address <span className="text-red-600">*</span>
                    </label>
                    <input
                      id="enq-email"
                      type="email"
                      {...register('email')}
                      placeholder="you@example.com"
                      className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    />
                    {errors.email && (
                      <p className="mt-1 text-xs text-red-600">{errors.email.message}</p>
                    )}
                  </div>
                </div>

                <div className="grid gap-4 sm:grid-cols-2">
                  <div>
                    <label htmlFor="enq-phone" className="block text-sm font-medium text-brand-navy">
                      Phone Number <span className="text-red-600">*</span>
                    </label>
                    <input
                      id="enq-phone"
                      type="tel"
                      {...register('phone')}
                      placeholder="+91 98765 43210"
                      className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    />
                    {errors.phone && (
                      <p className="mt-1 text-xs text-red-600">{errors.phone.message}</p>
                    )}
                  </div>

                  <div>
                    <label htmlFor="enq-mode" className="block text-sm font-medium text-brand-navy">
                      Training Preference
                    </label>
                    <select
                      id="enq-mode"
                      {...register('training_preference')}
                      className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    >
                      <option value="undecided">Not decided yet</option>
                      <option value="one_to_one">One-to-One Training</option>
                      <option value="group_3_4">Group Training (3–4 Students)</option>
                      <option value="group_5_8">Group Training (5–8 Students)</option>
                    </select>
                  </div>
                </div>

                <div>
                  <label htmlFor="enq-course" className="block text-sm font-medium text-brand-navy">
                    Course Interested In
                  </label>
                  {courses.length > 0 ? (
                    <select
                      id="enq-course"
                      {...register('course_id')}
                      className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm text-brand-navy focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    >
                      <option value="">Select a course (Optional)</option>
                      {courses.map((course) => (
                        <option key={course.id} value={course.id}>
                          {course.title}
                        </option>
                      ))}
                    </select>
                  ) : (
                    <input
                      id="enq-course"
                      type="text"
                      {...register('course_interest_text')}
                      placeholder="Enter course or skill topic"
                      className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                    />
                  )}
                </div>

                <div>
                  <label htmlFor="enq-message" className="block text-sm font-medium text-brand-navy">
                    Message <span className="text-red-600">*</span>
                  </label>
                  <textarea
                    id="enq-message"
                    rows={4}
                    {...register('message')}
                    placeholder="Tell us about your background, target skills, or questions..."
                    className="mt-1 block w-full rounded-lg border border-slate-300 px-3.5 py-2.5 text-sm text-brand-navy placeholder:text-slate-400 focus:border-brand-secondary focus:outline-none focus:ring-2 focus:ring-brand-light"
                  />
                  {errors.message && (
                    <p className="mt-1 text-xs text-red-600">{errors.message.message}</p>
                  )}
                </div>

                <Button type="submit" variant="primary" size="lg" disabled={isSubmitting} className="w-full sm:w-auto">
                  {isSubmitting ? (
                    <Loader2 className="h-4 w-4 animate-spin" />
                  ) : (
                    <Send className="h-4 w-4" />
                  )}
                  {isSubmitting ? 'Sending Enquiry...' : 'Submit Enquiry'}
                </Button>
              </form>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/pages/HomePage.jsx" @'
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
  const { data, loading, error, refetch } = homepageState;

  return (
    <>
      {error && (
        <div className="mx-auto max-w-7xl px-4 pt-6 sm:px-6 lg:px-8">
          <ErrorBanner message={error} onRetry={refetch} />
        </div>
      )}

      <HeroSection section={data.sectionsMap.hero} onOpenDemoModal={onOpenDemoModal} />

      <BatchesShowcase
        batches={data.batches}
        loading={loading}
        onOpenDemoModal={onOpenDemoModal}
      />

      <PopularCoursesSection
        courses={data.popularCourses}
        loading={loading}
        onOpenDemoModal={onOpenDemoModal}
      />

      <TrainingModesSection
        oneToOneSection={data.sectionsMap.one_to_one_training}
        groupSection={data.sectionsMap.group_training}
        onOpenDemoModal={onOpenDemoModal}
      />

      <WhyChooseSection section={data.sectionsMap.why_choose} />

      <TrainingApproachSection section={data.sectionsMap.training_approach} />

      <ProjectsAssignmentsSection
        section={data.sectionsMap.projects_assignments}
        onOpenDemoModal={onOpenDemoModal}
      />

      <TestimonialsSection testimonials={data.testimonials} loading={loading} />

      <FaqSection faqs={data.faqs} loading={loading} />

      <ContactEnquirySection
        courses={data.allPublishedCourses}
        settings={data.settings}
      />
    </>
  );
}
'@

Write-CodeFile "src/pages/PhaseRoutePlaceholder.jsx" @'
import { ArrowLeft, CalendarCheck } from 'lucide-react';
import Badge from '../components/common/Badge';
import Button from '../components/common/Button';

export default function PhaseRoutePlaceholder({ title, phase, description, onOpenDemoModal }) {
  return (
    <section className="mx-auto max-w-3xl px-4 py-20 text-center sm:px-6 lg:px-8">
      <Badge variant="blue">Scheduled for {phase}</Badge>
      <h1 className="mt-4 text-3xl font-bold tracking-tight text-brand-navy">{title}</h1>
      <p className="mt-3 text-base text-brand-muted">{description}</p>
      <div className="mt-8 flex flex-wrap justify-center gap-3">
        <Button variant="outline" to="/">
          <ArrowLeft className="h-4 w-4" />
          Back to Homepage
        </Button>
        {onOpenDemoModal && (
          <Button variant="primary" onClick={onOpenDemoModal}>
            <CalendarCheck className="h-4 w-4" />
            Book a Free Demo
          </Button>
        )}
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/pages/NotFoundPage.jsx" @'
import { ArrowLeft } from 'lucide-react';
import Button from '../components/common/Button';

export default function NotFoundPage() {
  return (
    <section className="mx-auto max-w-xl px-4 py-24 text-center sm:px-6 lg:px-8">
      <p className="text-sm font-bold uppercase tracking-wider text-brand-secondary">404 Error</p>
      <h1 className="mt-2 text-3xl font-extrabold text-brand-navy sm:text-4xl">Page Not Found</h1>
      <p className="mt-3 text-base text-brand-muted">
        The page you are looking for does not exist or may have been moved.
      </p>
      <div className="mt-8 flex justify-center gap-3">
        <Button variant="primary" to="/">
          <ArrowLeft className="h-4 w-4" />
          Return Home
        </Button>
        <Button variant="outline" to="/courses">
          Explore Courses
        </Button>
      </div>
    </section>
  );
}
'@

Write-CodeFile "src/App.jsx" @'
import { useState } from 'react';
import { BrowserRouter, Route, Routes } from 'react-router-dom';
import MainLayout from './components/layout/MainLayout';
import DemoBookingModal from './components/common/DemoBookingModal';
import { useHomepageData } from './hooks/useHomepageData';
import HomePage from './pages/HomePage';
import PhaseRoutePlaceholder from './pages/PhaseRoutePlaceholder';
import NotFoundPage from './pages/NotFoundPage';

export default function App() {
  const homepageState = useHomepageData();
  const [demoModalOpen, setDemoModalOpen] = useState(false);

  const openDemoModal = () => setDemoModalOpen(true);
  const closeDemoModal = () => setDemoModalOpen(false);

  return (
    <BrowserRouter>
      <MainLayout
        settings={homepageState.data.settings}
        announcements={homepageState.data.announcements}
        onOpenDemoModal={openDemoModal}
      >
        <Routes>
          <Route
            path="/"
            element={
              <HomePage homepageState={homepageState} onOpenDemoModal={openDemoModal} />
            }
          />

          <Route
            path="/about"
            element={
              <PhaseRoutePlaceholder
                title="About HikeAxis"
                phase="Phase 2"
                description="Full mission, vision, training philosophy, and learning approach page will be built in Phase 2."
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/courses"
            element={
              <PhaseRoutePlaceholder
                title="Course Catalog"
                phase="Phase 2"
                description="Full searchable and filterable course catalog connected to Supabase will be built in Phase 2."
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/courses/:slug"
            element={
              <PhaseRoutePlaceholder
                title="Course Details"
                phase="Phase 2"
                description="Detailed course syllabus, 3-tier pricing table, upcoming batches, and PDF preview will be built in Phase 2."
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/batches"
            element={
              <PhaseRoutePlaceholder
                title="Batches Schedule"
                phase="Phase 2"
                description="Complete upcoming, ongoing, and completed batch directory will be built in Phase 2."
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/pricing"
            element={
              <PhaseRoutePlaceholder
                title="Course Pricing"
                phase="Phase 2"
                description="Full training mode comparison and dynamic pricing page will be built in Phase 2."
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/contact"
            element={
              <PhaseRoutePlaceholder
                title="Contact Us"
                phase="Phase 2"
                description="Dedicated Contact and Enquiry page will be built in Phase 2. You can also submit an enquiry right now from the Homepage."
                onOpenDemoModal={openDemoModal}
              />
            }
          />
          <Route
            path="/login"
            element={
              <PhaseRoutePlaceholder
                title="Portal Login"
                phase="Phase 3"
                description="Supabase Authentication for Students, Trainers, and Admins will be built in Phase 3."
              />
            }
          />
          <Route
            path="/register"
            element={
              <PhaseRoutePlaceholder
                title="Student Registration"
                phase="Phase 3"
                description="Secure student self-registration with email verification will be built in Phase 3."
              />
            }
          />

          {[
            ['/faq', 'Frequently Asked Questions', 'Phase 2'],
            ['/careers', 'Careers at HikeAxis', 'Phase 2'],
            ['/corporate-training', 'Corporate Training', 'Phase 2'],
            ['/privacy-policy', 'Privacy Policy', 'Phase 2'],
            ['/terms-and-conditions', 'Terms & Conditions', 'Phase 2'],
            ['/refund-policy', 'Refund & Cancellation Policy', 'Phase 2'],
            ['/payment-policy', 'Payment Policy', 'Phase 2'],
            ['/enrollment-policy', 'Enrollment Policy', 'Phase 2'],
            ['/code-of-conduct', 'Student Code of Conduct', 'Phase 2'],
          ].map(([path, title, phase]) => (
            <Route
              key={path}
              path={path}
              element={
                <PhaseRoutePlaceholder
                  title={title}
                  phase={phase}
                  description={`The ${title} page is routed and scheduled for implementation in ${phase}.`}
                  onOpenDemoModal={openDemoModal}
                />
              }
            />
          ))}

          <Route path="*" element={<NotFoundPage />} />
        </Routes>
      </MainLayout>

      <DemoBookingModal
        isOpen={demoModalOpen}
        onClose={closeDemoModal}
        courses={homepageState.data.allPublishedCourses}
      />
    </BrowserRouter>
  );
}
'@

Write-Host ""
Write-Host "All HikeAxis Phase 1 files created successfully!" -ForegroundColor Cyan
