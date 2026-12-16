import { useEffect } from 'react';
import { Download, ExternalLink, FileText, X } from 'lucide-react';
import Button from '../common/Button';

export default function PublicPdfModal({ isOpen, onClose, documentItem }) {
  useEffect(() => {
    if (!isOpen) return;
    const onEsc = (e) => {
      if (e.key === 'Escape') onClose();
    };
    window.addEventListener('keydown', onEsc);
    return () => window.removeEventListener('keydown', onEsc);
  }, [isOpen, onClose]);

  if (!isOpen || !documentItem) return null;

  const pdfUrl = documentItem.file_url || '';
  const viewerSrc = documentItem.allow_download
    ? pdfUrl
    : pdfUrl + (pdfUrl.includes('#') ? '&' : '#') + 'toolbar=0&navpanes=0';

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-brand-navy/75 p-3 sm:p-6 backdrop-blur-sm"
      role="dialog"
      aria-modal="true"
      aria-labelledby="pdf-viewer-title"
      onClick={onClose}
    >
      <div
        className="flex h-[90vh] w-full max-w-5xl flex-col overflow-hidden rounded-2xl bg-white shadow-2xl"
        onClick={(e) => e.stopPropagation()}
      >
        <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-200 bg-brand-surface px-4 py-3 sm:px-6">
          <div className="flex items-center gap-2.5 min-w-0">
            <FileText className="h-5 w-5 shrink-0 text-brand-primary" />
            <div className="truncate">
              <h2 id="pdf-viewer-title" className="truncate text-sm font-bold text-brand-navy sm:text-base">
                {documentItem.title}
              </h2>
              {documentItem.version_label && (
                <p className="text-xs text-brand-muted">Version {documentItem.version_label}</p>
              )}
            </div>
          </div>

          <div className="flex items-center gap-2">
            {pdfUrl && documentItem.allow_download && (
              <a
                href={pdfUrl}
                download
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-1.5 rounded-lg bg-brand-primary px-3 py-1.5 text-xs font-semibold text-white hover:bg-brand-secondary"
              >
                <Download className="h-3.5 w-3.5" />
                Download PDF
              </a>
            )}
            {pdfUrl && (
              <a
                href={pdfUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="inline-flex items-center gap-1.5 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs font-semibold text-brand-navy hover:bg-brand-light"
              >
                <ExternalLink className="h-3.5 w-3.5" />
                New Tab
              </a>
            )}
            <button
              type="button"
              onClick={onClose}
              className="rounded-lg p-1.5 text-brand-muted hover:bg-slate-200 hover:text-brand-navy"
              aria-label="Close PDF preview"
            >
              <X className="h-5 w-5" />
            </button>
          </div>
        </div>

        <div className="flex-1 bg-slate-100">
          {pdfUrl ? (
            <iframe
              src={viewerSrc}
              title={documentItem.title}
              className="h-full w-full border-0"
            />
          ) : (
            <div className="flex h-full flex-col items-center justify-center p-8 text-center">
              <FileText className="h-12 w-12 text-brand-secondary" />
              <h3 className="mt-3 text-base font-bold text-brand-navy">PDF Preview Pending Upload</h3>
              <p className="mt-1 max-w-md text-sm text-brand-muted">
                This syllabus or study document is listed, and the PDF file will appear here once uploaded in the Admin or Trainer portal.
              </p>
              <Button variant="primary" size="sm" onClick={onClose} className="mt-4">
                Close Window
              </Button>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
