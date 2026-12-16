import { useState } from 'react';
import { TechIcon } from '../common/TechIcon';

const COURSE_PHOTOS = {
  'it-project-management-professional':
    'https://images.unsplash.com/photo-1552664730-d307ca884978?auto=format&fit=crop&w=800&q=80',
  'jira-and-confluence':
    'https://images.unsplash.com/photo-1531403009284-440f080d1e12?auto=format&fit=crop&w=800&q=80',
  'frontend-development':
    'https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=800&q=80',
  'backend-development':
    'https://images.unsplash.com/photo-1555066931-4365d14bab8c?auto=format&fit=crop&w=800&q=80',
  'java-programming':
    'https://images.unsplash.com/photo-1517694712202-14dd9538aa97?auto=format&fit=crop&w=800&q=80',
  'data-structures-and-algorithms':
    'https://images.unsplash.com/photo-1509228468518-180dd4864904?auto=format&fit=crop&w=800&q=80',
  'java-plus-dsa':
    'https://images.unsplash.com/photo-1542831371-29b0f74f9713?auto=format&fit=crop&w=800&q=80',
  'aws-and-devops':
    'https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=800&q=80',
  'sql-and-database-management':
    'https://images.unsplash.com/photo-1558494949-ef010cbdcc31?auto=format&fit=crop&w=800&q=80',
  'data-analytics-excel-sql-power-bi':
    'https://images.unsplash.com/photo-1551288049-bebda4e38f71?auto=format&fit=crop&w=800&q=80',
  'advanced-excel-and-power-bi':
    'https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=800&q=80',
  'ai-tools-and-automation':
    'https://images.unsplash.com/photo-1485827404703-89b55fcc595e?auto=format&fit=crop&w=800&q=80',
  'ai-and-generative-ai-fundamentals':
    'https://images.unsplash.com/photo-1677442136019-21780ecad995?auto=format&fit=crop&w=800&q=80',
  'git-and-github':
    'https://images.unsplash.com/photo-1556075798-4825dfaaf498?auto=format&fit=crop&w=800&q=80',
};

const FALLBACK_POOL = Object.values(COURSE_PHOTOS);

function detectTheme(course) {
  const slug = (course?.slug || '').toLowerCase();
  const hay = `${slug} ${course?.title || ''} ${course?.category?.name || ''}`.toLowerCase();

  let photo = COURSE_PHOTOS[slug];
  if (!photo) {
    let hash = 0;
    for (let i = 0; i < hay.length; i += 1) {
      hash = (hash * 31 + hay.charCodeAt(i)) % FALLBACK_POOL.length;
    }
    photo = FALLBACK_POOL[Math.abs(hash)];
  }

  if (hay.includes('jira') || hay.includes('project management') || hay.includes('agile')) {
    return {
      photo,
      bg: 'from-[#0F294A] via-[#1E40AF] to-[#2563EB]',
      badgeBg: 'bg-amber-500 text-slate-950',
      label: 'Project Management',
      tools: ['Jira', 'Confluence', 'Trello'],
    };
  }

  if (hay.includes('aws') || hay.includes('devops') || hay.includes('git')) {
    return {
      photo,
      bg: 'from-[#0F172A] via-[#1E3A8A] to-[#0284C7]',
      badgeBg: 'bg-sky-400 text-slate-950',
      label: 'Cloud & DevOps',
      tools: ['AWS', 'Docker', 'Git'],
    };
  }

  if (hay.includes('data') || hay.includes('sql') || hay.includes('excel') || hay.includes('power bi')) {
    return {
      photo,
      bg: 'from-[#064E3B] via-[#0F766E] to-[#1D4ED8]',
      badgeBg: 'bg-emerald-400 text-slate-950',
      label: 'Data & Analytics',
      tools: ['Power BI', 'SQL', 'Excel'],
    };
  }

  if (hay.includes('ai') || hay.includes('generative') || hay.includes('automation')) {
    return {
      photo,
      bg: 'from-[#1E1B4B] via-[#4338CA] to-[#2563EB]',
      badgeBg: 'bg-amber-400 text-slate-950',
      label: 'AI & Automation',
      tools: ['AI', 'LLMs', 'RAG'],
    };
  }

  return {
    photo,
    bg: 'from-[#0F294A] via-[#1D4ED8] to-[#0EA5E9]',
    badgeBg: 'bg-amber-400 text-slate-950',
    label: 'Software Development',
    tools: ['React', 'Python', 'Java'],
  };
}

export default function CourseArtwork({ course }) {
  const [imgFailed, setImgFailed] = useState(false);
  const theme = detectTheme(course);

  const displayTools =
    Array.isArray(course?.tools_technologies) && course.tools_technologies.length > 0
      ? course.tools_technologies.slice(0, 3)
      : theme.tools;

  return (
    <div className={`relative h-44 w-full overflow-hidden bg-gradient-to-br ${theme.bg}`}>
      {!imgFailed && (
        <img
          src={theme.photo}
          alt={course?.title || theme.label}
          onError={() => setImgFailed(true)}
          loading="lazy"
          className="h-full w-full object-cover transition-transform duration-500 group-hover:scale-105"
        />
      )}

      <div className="absolute inset-0 bg-gradient-to-t from-slate-950/85 via-slate-950/35 to-slate-950/20" />

      <div className="relative z-10 flex h-full flex-col justify-between p-4">
        <div className="flex items-center justify-between gap-2">
          <span className={`rounded-md px-2.5 py-1 text-[11px] font-extrabold shadow-xs ${theme.badgeBg}`}>
            {course?.category?.name || theme.label}
          </span>
        </div>

        <div className="flex flex-wrap items-center gap-1.5">
          {displayTools.map((tool) => (
            <span
              key={tool}
              className="inline-flex items-center gap-1 rounded-md bg-white/95 px-2 py-1 text-[11px] font-bold text-brand-navy shadow-xs"
            >
              <TechIcon name={tool} className="h-3.5 w-3.5" />
              <span>{tool}</span>
            </span>
          ))}
        </div>
      </div>
    </div>
  );
}