import {
  BarChart3,
  Bot,
  Cloud,
  Code2,
  Cpu,
  Database,
  FileSpreadsheet,
  GitBranch,
  Kanban,
  Layers,
  Terminal,
} from 'lucide-react';

export function TechIcon({ name = '', className = 'h-4 w-4' }) {
  const key = name.toLowerCase();

  if (key.includes('jira')) {
    return (
      <svg viewBox="0 0 24 24" className={className} fill="none" aria-hidden="true">
        <path d="M12.4 2L4 10.4l4.2 4.2 4.2-4.2 4.2 4.2L20.8 10.4 12.4 2z" fill="#2684FF" />
        <path d="M12.4 10.4L8.2 14.6 12.4 18.8l4.2-4.2-4.2-4.2z" fill="#0052CC" />
      </svg>
    );
  }

  if (key.includes('confluence')) {
    return (
      <svg viewBox="0 0 24 24" className={className} fill="none" aria-hidden="true">
        <path
          d="M3.5 16.2c-.3.5-.1 1.1.4 1.4l4.1 2.4c.5.3 1.1.1 1.4-.4 1.6-2.7 3.4-2.4 6.6-.9l4.1 1.9c.5.2 1.1 0 1.4-.5l1.9-4.2c.2-.5 0-1.1-.5-1.3-4.6-2.1-9.6-4.1-14.3 1.6h-5.1z"
          fill="#2684FF"
        />
        <path
          d="M20.5 7.8c.3-.5.1-1.1-.4-1.4L16 4c-.5-.3-1.1-.1-1.4.4-1.6 2.7-3.4 2.4-6.6.9L3.9 3.4c-.5-.2-1.1 0-1.4.5L.6 8.1c-.2.5 0 1.1.5 1.3 4.6 2.1 9.6 4.1 14.3-1.6h5.1z"
          fill="#0052CC"
        />
      </svg>
    );
  }

  if (key.includes('aws') || key.includes('cloud')) {
    return (
      <svg viewBox="0 0 24 24" className={className} fill="none" aria-hidden="true">
        <path
          d="M6.5 14.5h11a3.5 3.5 0 0 0 .4-6.98A5 5 0 0 0 8.2 6.4 4 4 0 0 0 6.5 14.5z"
          fill="#2563EB"
          fillOpacity="0.18"
          stroke="#1E3A8A"
          strokeWidth="1.7"
        />
        <path
          d="M4.5 17.5c4.5 2.7 10.5 2.7 15 0"
          stroke="#F59E0B"
          strokeWidth="2.1"
          strokeLinecap="round"
        />
        <path
          d="M17.8 16.2l2.1.7-.7 2.1"
          stroke="#F59E0B"
          strokeWidth="1.8"
          strokeLinecap="round"
          strokeLinejoin="round"
        />
      </svg>
    );
  }

  if (key.includes('docker') || key.includes('devops') || key.includes('ci/cd')) {
    return <Cloud className={`${className} text-sky-600`} />;
  }

  if (key.includes('react')) {
    return (
      <svg viewBox="0 0 24 24" className={className} fill="none" aria-hidden="true">
        <circle cx="12" cy="12" r="2.1" fill="#0284C7" />
        <ellipse cx="12" cy="12" rx="9.5" ry="3.8" stroke="#0284C7" strokeWidth="1.5" />
        <ellipse
          cx="12"
          cy="12"
          rx="9.5"
          ry="3.8"
          transform="rotate(60 12 12)"
          stroke="#0284C7"
          strokeWidth="1.5"
        />
        <ellipse
          cx="12"
          cy="12"
          rx="9.5"
          ry="3.8"
          transform="rotate(120 12 12)"
          stroke="#0284C7"
          strokeWidth="1.5"
        />
      </svg>
    );
  }

  if (key.includes('python') || key.includes('flask') || key.includes('fastapi')) {
    return <Terminal className={`${className} text-indigo-600`} />;
  }

  if (key.includes('java') && !key.includes('javascript')) {
    return <Cpu className={`${className} text-orange-600`} />;
  }

  if (key.includes('html') || key.includes('css') || key.includes('javascript') || key.includes('dsa')) {
    return <Code2 className={`${className} text-blue-600`} />;
  }

  if (key.includes('sql') || key.includes('database')) {
    return <Database className={`${className} text-blue-700`} />;
  }

  if (key.includes('power bi')) {
    return <BarChart3 className={`${className} text-amber-500`} />;
  }

  if (key.includes('excel')) {
    return <FileSpreadsheet className={`${className} text-emerald-600`} />;
  }

  if (key.includes('git')) {
    return <GitBranch className={`${className} text-orange-600`} />;
  }

  if (
    key.includes('ai') ||
    key.includes('llm') ||
    key.includes('rag') ||
    key.includes('generative') ||
    key.includes('automation')
  ) {
    return <Bot className={`${className} text-violet-600`} />;
  }

  if (
    key.includes('trello') ||
    key.includes('asana') ||
    key.includes('monday') ||
    key.includes('ms project') ||
    key.includes('scrum') ||
    key.includes('agile')
  ) {
    return <Kanban className={`${className} text-blue-600`} />;
  }

  return <Layers className={`${className} text-brand-secondary`} />;
}

export function TechBadge({ name, onClick, active = false }) {
  return (
    <button
      type={onClick ? 'button' : undefined}
      onClick={onClick}
      className={`inline-flex items-center gap-1.5 rounded-lg border px-2.5 py-1 text-xs font-semibold transition-all ${
        active
          ? 'border-brand-primary bg-brand-primary text-white shadow-xs'
          : onClick
          ? 'border-slate-200 bg-white text-brand-navy hover:-translate-y-0.5 hover:border-brand-secondary hover:bg-brand-light/60'
          : 'border-slate-200/90 bg-brand-surface/90 text-brand-navy'
      }`}
    >
      <TechIcon name={name} className="h-3.5 w-3.5 shrink-0" />
      <span>{name}</span>
    </button>
  );
}