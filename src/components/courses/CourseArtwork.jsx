import { useState } from 'react';
import { TechIcon } from '../common/TechIcon';

const COURSE_PHOTOS = {
  'it-project-management-professional': '/courses/it-project-management-professional.webp',
  'jira-and-confluence': '/courses/jira-and-confluence.webp',
  'frontend-development': '/courses/frontend-development.webp',
  'backend-development': '/courses/backend-development.webp',
  'java-programming': '/courses/java-programming.webp',
  'data-structures-and-algorithms': '/courses/data-structures-and-algorithms.webp',
  'java-plus-dsa': '/courses/java-plus-dsa.webp',
  'aws-and-devops': '/courses/aws-and-devops.webp',
  'sql-and-database-management': '/courses/sql-and-database-management.webp',
  'data-analytics-excel-sql-power-bi': '/courses/data-analytics-excel-sql-power-bi.webp',
  'advanced-excel-and-power-bi': '/courses/advanced-excel-and-power-bi.webp',
  'ai-tools-and-automation': '/courses/ai-tools-and-automation.webp',
  'ai-and-generative-ai-fundamentals': '/courses/ai-and-generative-ai-fundamentals.webp',
  'git-and-github': '/courses/git-and-github.webp',
};

const FALLBACK_POOL = Object.values(COURSE_PHOTOS);

function detectTheme(course) {
  const slug = (course?.slug || '').toLowerCase();
  const hay = `${slug} ${course?.title || ''} ${course?.category?.name || ''}`.toLowerCase();

  let photo = COURSE_PHOTOS[slug] || (slug ? `/courses/${slug}.webp` : '');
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