import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseKey =
  import.meta.env.VITE_SUPABASE_ANON_KEY || import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

const hasRealUrl = Boolean(supabaseUrl && !supabaseUrl.includes('your-project-ref'));
const hasRealKey = Boolean(supabaseKey && !supabaseKey.includes('your-supabase-anon-key'));

export const isSupabaseConfigured = hasRealUrl && hasRealKey;

export const supabase = isSupabaseConfigured
  ? createClient(supabaseUrl, supabaseKey, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true,
      },
    })
  : null;