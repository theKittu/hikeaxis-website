import { FolderKanban } from 'lucide-react';

function getDeliverablesForCourse(course) {
  const hay = `${course?.slug || ''} ${course?.title || ''} ${course?.category?.name || ''}`.toLowerCase();

  if (hay.includes('jira') || hay.includes('project management') || hay.includes('agile')) {
    return [
      {
        title: 'Configured Jira Scrum Board & Sprints',
        caption: 'Custom workflows, epics, story points, velocity charts & sprint backlog.',
        accent: 'from-blue-600 to-indigo-700',
        tag: 'Jira & Agile',
      },
      {
        title: 'Risk Register & RACI Governance Matrix',
        caption: 'Stakeholder communication plan, RAID log & milestone schedule.',
        accent: 'from-slate-800 to-blue-900',
        tag: 'PM Governance',
      },
      {
        title: 'Confluence Project Documentation Space',
        caption: 'Structured BRD, sprint retrospectives, release notes & decision logs.',
        accent: 'from-sky-600 to-blue-700',
        tag: 'Confluence',
      },
    ];
  }

  if (hay.includes('aws') || hay.includes('devops') || hay.includes('git')) {
    return [
      {
        title: 'Multi-Tier AWS VPC & Cloud Architecture',
        caption: 'EC2, IAM security policies, S3 storage & auto-scaling setup.',
        accent: 'from-slate-900 to-blue-800',
        tag: 'AWS Cloud',
      },
      {
        title: 'Dockerized Application & CI/CD Pipeline',
        caption: 'Automated build, test & deployment workflow with Git branching.',
        accent: 'from-sky-700 to-indigo-800',
        tag: 'DevOps & CI/CD',
      },
      {
        title: 'Git Pull-Request & Release Workflow',
        caption: 'Repository branching strategy, code review checks & rollback tags.',
        accent: 'from-blue-700 to-slate-800',
        tag: 'Git & GitHub',
      },
    ];
  }

  if (hay.includes('data') || hay.includes('sql') || hay.includes('excel') || hay.includes('power bi')) {
    return [
      {
        title: 'Interactive Power BI Executive Dashboard',
        caption: 'Dynamic KPI cards, drill-down slicers & automated data refresh.',
        accent: 'from-emerald-700 to-teal-800',
        tag: 'Power BI',
      },
      {
        title: 'Relational SQL Reporting & Joins Suite',
        caption: 'Normalized schema queries, window functions & business aggregations.',
        accent: 'from-blue-700 to-indigo-800',
        tag: 'SQL Analytics',
      },
      {
        title: 'Automated Excel Pivot & Forecasting Model',
        caption: 'Data cleaning rules, lookup formulas & management summary sheets.',
        accent: 'from-teal-700 to-emerald-800',
        tag: 'Advanced Excel',
      },
    ];
  }

  if (hay.includes('ai') || hay.includes('generative') || hay.includes('automation')) {
    return [
      {
        title: 'Document Q&A RAG Knowledge Assistant',
        caption: 'Retrieval-Augmented Generation pipeline grounded on custom PDFs.',
        accent: 'from-indigo-700 to-violet-800',
        tag: 'RAG & LLMs',
      },
      {
        title: 'Structured Prompt Engineering Playbook',
        caption: 'Reusable role, chain-of-thought & validation prompt templates.',
        accent: 'from-blue-700 to-indigo-800',
        tag: 'Prompt Design',
      },
      {
        title: 'No-Code / API Workflow Automation',
        caption: 'Automated email triage, report drafting & task routing pipelines.',
        accent: 'from-violet-700 to-purple-800',
        tag: 'Automation',
      },
    ];
  }

  return [
    {
      title: 'Full-Stack / Modular Application Project',
      caption: 'Clean component architecture, API integration & error handling.',
      accent: 'from-blue-700 to-indigo-800',
      tag: 'Core Build',
    },
    {
      title: 'Algorithmic & Data Structure Solutions',
      caption: 'Optimized time/space complexity solutions across key patterns.',
      accent: 'from-slate-800 to-blue-900',
      tag: 'Problem Solving',
    },
    {
      title: 'Git-Versioned Portfolio Repository',
      caption: 'Documented codebase ready for technical interviews and reviews.',
      accent: 'from-sky-700 to-blue-800',
      tag: 'Portfolio',
    },
  ];
}

export default function CourseDeliverablesGallery({ course }) {
  const items = getDeliverablesForCourse(course);

  return (
    <div className="rounded-2xl border border-slate-200 bg-brand-surface/60 p-6">
      <div className="flex items-center gap-2">
        <FolderKanban className="h-5 w-5 text-brand-primary" />
        <h2 className="text-lg font-bold text-brand-navy">What You Will Build &amp; Practice</h2>
      </div>
      <p className="mt-1 text-xs text-brand-muted">
        Hands-on artifacts and practical deliverables covered during live sessions and assignments:
      </p>

      <div className="mt-4 grid gap-4 sm:grid-cols-3">
        {items.map((item) => (
          <div
            key={item.title}
            className="overflow-hidden rounded-xl border border-slate-200 bg-white shadow-xs"
          >
            <div className={`bg-gradient-to-r ${item.accent} px-4 py-3 text-white`}>
              <span className="rounded bg-white/20 px-2 py-0.5 text-[10px] font-bold uppercase tracking-wider">
                {item.tag}
              </span>
              <h3 className="mt-2 text-sm font-bold leading-snug">{item.title}</h3>
            </div>
            <p className="p-3.5 text-xs leading-relaxed text-brand-muted">{item.caption}</p>
          </div>
        ))}
      </div>
    </div>
  );
}