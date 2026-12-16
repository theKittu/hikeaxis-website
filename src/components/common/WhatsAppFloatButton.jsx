import { useEffect, useState } from 'react';
import { useLocation } from 'react-router-dom';
import { MessageCircle } from 'lucide-react';
import { isSupabaseConfigured, supabase } from '../../lib/supabase';

export default function WhatsAppFloatButton() {
  const location = useLocation();
  const [whatsappNumber, setWhatsappNumber] = useState('');

  useEffect(() => {
    let active = true;
    async function loadWhatsapp() {
      if (!isSupabaseConfigured || !supabase) return;
      const { data } = await supabase
        .from('website_settings')
        .select('whatsapp_number')
        .limit(1)
        .maybeSingle();
      if (active && data?.whatsapp_number) {
        setWhatsappNumber(data.whatsapp_number.replace(/[^0-9]/g, ''));
      }
    }
    loadWhatsapp();
    return () => {
      active = false;
    };
  }, []);

  if (!whatsappNumber) return null;

  // Hide inside private portals to keep dashboards clean
  if (
    location.pathname.startsWith('/admin') ||
    location.pathname.startsWith('/trainer') ||
    location.pathname.startsWith('/student')
  ) {
    return null;
  }

  let prefill = 'Hi HikeAxis, I would like to know more about your online IT training courses and batch timings.';
  if (location.pathname.startsWith('/courses/')) {
    const slug = location.pathname.replace('/courses/', '').replace(/-/g, ' ');
    prefill = `Hi HikeAxis, I am interested in the "${slug}" course. Please share upcoming batch timings and fee details.`;
  } else if (location.pathname.startsWith('/enroll')) {
    prefill = 'Hi HikeAxis, I have a question regarding course enrollment and batch schedules.';
  }

  const href = `https://wa.me/${whatsappNumber}?text=${encodeURIComponent(prefill)}`;

  return (
    <a
      href={href}
      target="_blank"
      rel="noopener noreferrer"
      aria-label="Chat with HikeAxis Admissions on WhatsApp"
      className="fixed bottom-16 left-4 z-40 inline-flex items-center gap-2 rounded-full bg-emerald-600 px-4 py-3 text-xs font-bold text-white shadow-lg transition-transform hover:-translate-y-0.5 hover:bg-emerald-700 lg:bottom-6 lg:left-6"
    >
      <MessageCircle className="h-4 w-4 fill-white/20" />
      <span>WhatsApp Admissions</span>
    </a>
  );
}