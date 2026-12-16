import { useEffect, useState } from 'react';
import { CheckCircle2, Loader2, Plus, Save, Trash2 } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import { TRAINING_MODE_LABELS, calculateEffectivePrice, formatINR } from '../../lib/pricing';
import Button from '../../components/common/Button';
import Badge from '../../components/common/Badge';

const MODES = ['group_5_10', 'group_2_4', 'one_to_one'];

export default function AdminSyllabusPricingTab({ courses, onRefresh }) {
  const [selectedCourseId, setSelectedCourseId] = useState(courses[0]?.id || '');
  const [modules, setModules] = useState([]);
  const [newModTitle, setNewModTitle] = useState('');
  const [newModDesc, setNewModDesc] = useState('');
  const [lessonInputs, setLessonInputs] = useState({});

  const [tierForms, setTierForms] = useState({});
  const [savingPricing, setSavingPricing] = useState(false);
  const [feedback, setFeedback] = useState({ type: '', text: '' });

  useEffect(() => {
    if (!selectedCourseId && courses.length > 0) {
      setSelectedCourseId(courses[0].id);
    }
  }, [courses, selectedCourseId]);

  const selectedCourse = courses.find((c) => c.id === selectedCourseId) || null;

  const loadModules = async (courseId) => {
    if (!courseId) {
      setModules([]);
      return;
    }
    const { data } = await supabase
      .from('course_modules')
      .select('*, lessons:course_lessons(*)')
      .eq('course_id', courseId)
      .order('display_order', { ascending: true });

    const sorted = (data || []).map((m) => ({
      ...m,
      lessons: (m.lessons || []).sort((a, b) => a.display_order - b.display_order),
    }));
    setModules(sorted);
  };

  useEffect(() => {
    if (!selectedCourse) return;
    loadModules(selectedCourse.id);

    const nextForms = {};
    MODES.forEach((mode) => {
      const existing = (selectedCourse.pricing || []).find((p) => p.training_mode === mode);
      nextForms[mode] = {
        id: existing?.id || null,
        original_price: existing?.original_price ?? '',
        discounted_price: existing?.discounted_price ?? '',
        is_discount_enabled: Boolean(existing?.is_discount_enabled),
        offer_end_date: existing?.offer_end_date ? existing.offer_end_date.slice(0, 10) : '',
        installment_available: Boolean(existing?.installment_available),
        show_price: existing ? Boolean(existing.show_price) : true,
        is_active: existing ? Boolean(existing.is_active) : true,
      };
    });
    setTierForms(nextForms);
  }, [selectedCourse]);

  const handleSavePricing = async (e) => {
    e.preventDefault();
    if (!selectedCourse) return;
    setSavingPricing(true);
    setFeedback({ type: '', text: '' });

    for (const mode of MODES) {
      const f = tierForms[mode];
      if (!f || f.original_price === '' || f.original_price === null) continue;

      const payload = {
        course_id: selectedCourse.id,
        training_mode: mode,
        original_price: Number(f.original_price),
        discounted_price:
          f.discounted_price !== '' && f.discounted_price !== null ? Number(f.discounted_price) : null,
        is_discount_enabled: Boolean(f.is_discount_enabled),
        offer_end_date: f.offer_end_date ? new Date(f.offer_end_date).toISOString() : null,
        installment_available: Boolean(f.installment_available),
        show_price: Boolean(f.show_price),
        is_active: Boolean(f.is_active),
      };

      const res = f.id
        ? await supabase.from('course_pricing').update(payload).eq('id', f.id)
        : await supabase.from('course_pricing').insert([payload]);

      if (res.error) {
        setSavingPricing(false);
        setFeedback({ type: 'error', text: res.error.message });
        return;
      }
    }

    setSavingPricing(false);
    setFeedback({ type: 'success', text: '3-tier course pricing saved.' });
    onRefresh();
  };

  const handleAddModule = async (e) => {
    e.preventDefault();
    if (!selectedCourse || !newModTitle.trim()) return;
    const { error } = await supabase.from('course_modules').insert([
      {
        course_id: selectedCourse.id,
        title: newModTitle.trim(),
        description: newModDesc.trim() || null,
        display_order: modules.length + 1,
      },
    ]);
    if (!error) {
      setNewModTitle('');
      setNewModDesc('');
      loadModules(selectedCourse.id);
    }
  };

  const handleDeleteModule = async (modId) => {
    await supabase.from('course_modules').delete().eq('id', modId);
    loadModules(selectedCourse.id);
  };

  const handleAddLesson = async (mod) => {
    const draft = lessonInputs[mod.id] || {};
    if (!draft.title?.trim()) return;

    const { error } = await supabase.from('course_lessons').insert([
      {
        module_id: mod.id,
        title: draft.title.trim(),
        summary: draft.summary?.trim() || null,
        duration_minutes: draft.duration ? Number(draft.duration) : null,
        display_order: mod.lessons.length + 1,
      },
    ]);

    if (!error) {
      setLessonInputs((prev) => ({ ...prev, [mod.id]: { title: '', summary: '', duration: '' } }));
      loadModules(selectedCourse.id);
    }
  };

  const handleDeleteLesson = async (lessonId) => {
    await supabase.from('course_lessons').delete().eq('id', lessonId);
    loadModules(selectedCourse.id);
  };

  if (courses.length === 0) {
    return (
      <div className="rounded-2xl border border-slate-200 bg-white p-8 text-center text-sm text-brand-muted">
        Create at least one course in the <strong>Courses &amp; Categories</strong> tab first, then configure its pricing and syllabus here.
      </div>
    );
  }

  return (
    <div className="space-y-8">
      <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-card">
        <label className="block text-xs font-bold uppercase tracking-wider text-brand-secondary">
          Select Course to Manage
        </label>
        <select
          value={selectedCourseId}
          onChange={(e) => setSelectedCourseId(e.target.value)}
          className="mt-2 block w-full max-w-xl rounded-lg border border-slate-300 bg-white px-3.5 py-2.5 text-sm font-semibold text-brand-navy"
        >
          {courses.map((c) => (
            <option key={c.id} value={c.id}>
              {c.title}
            </option>
          ))}
        </select>
      </div>

      {feedback.text && (
        <div
          className={`flex items-center gap-2 rounded-xl border px-4 py-3 text-sm ${
            feedback.type === 'error' ? 'border-red-200 bg-red-50 text-red-700'
              : 'border-emerald-200 bg-emerald-50 text-emerald-800'
          }`}
        >
          <CheckCircle2 className="h-4 w-4" />
          <span>{feedback.text}</span>
        </div>
      )}

      {/* 3-Tier Pricing Editor */}
      <form
        onSubmit={handleSavePricing}
        className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card"
      >
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div>
            <h2 className="text-lg font-bold text-brand-navy">
              3-Tier Pricing &amp; Automatic Discounts
            </h2>
            <p className="mt-0.5 text-xs text-brand-muted">
              Set original INR fees and optional discounted offer prices per training mode.
            </p>
          </div>
          <Button type="submit" variant="primary" size="sm" disabled={savingPricing}>
            {savingPricing ? <Loader2 className="h-4 w-4 animate-spin" /> : <Save className="h-4 w-4" />}
            Save Pricing Tiers
          </Button>
        </div>

        <div className="mt-6 grid gap-5 lg:grid-cols-3">
          {MODES.map((mode) => {
            const f = tierForms[mode] || {};
            const preview =
              f.original_price !== '' ? calculateEffectivePrice({
                    training_mode: mode,
                    original_price: Number(f.original_price),
                    discounted_price: f.discounted_price !== '' ? Number(f.discounted_price) : null,
                    is_discount_enabled: f.is_discount_enabled,
                    offer_end_date: f.offer_end_date || null,
                  })
                : null;

            return (
              <div key={mode} className="rounded-xl border border-slate-200 bg-brand-surface/70 p-4">
                <div className="flex items-center justify-between gap-2">
                  <h3 className="text-sm font-bold text-brand-navy">{TRAINING_MODE_LABELS[mode]}</h3>
                  {preview?.isDiscountActive && (
                    <Badge variant="green">{preview.discountPercentage}% OFF</Badge>
                  )}
                </div>

                <div className="mt-4 space-y-3">
                  <div>
                    <label className="block text-xs font-medium text-brand-navy">
                      Original Price (INR)
                    </label>
                    <input
                      type="number"
                      min="0"
                      value={f.original_price ?? ''}
                      onChange={(e) =>
                        setTierForms((prev) => ({
                          ...prev,
                          [mode]: { ...prev[mode], original_price: e.target.value },
                        }))
                      }
                      placeholder="e.g., 12000"
                      className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm"
                    />
                  </div>

                  <label className="flex items-center gap-2 text-xs font-semibold text-brand-navy">
                    <input
                      type="checkbox"
                      checked={Boolean(f.is_discount_enabled)}
                      onChange={(e) =>
                        setTierForms((prev) => ({
                          ...prev,
                          [mode]: { ...prev[mode], is_discount_enabled: e.target.checked },
                        }))
                      }
                      className="h-4 w-4 rounded border-slate-300"
                    />
                    Enable Promotional Discount
                  </label>

                  {f.is_discount_enabled && (
                    <div className="grid grid-cols-2 gap-2">
                      <div>
                        <label className="block text-[11px] font-medium text-brand-navy">
                          Offer Price (INR)
                        </label>
                        <input
                          type="number"
                          min="0"
                          value={f.discounted_price ?? ''}
                          onChange={(e) =>
                            setTierForms((prev) => ({
                              ...prev,
                              [mode]: { ...prev[mode], discounted_price: e.target.value },
                            }))
                          }
                          placeholder="e.g., 8999"
                          className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs"
                        />
                      </div>
                      <div>
                        <label className="block text-[11px] font-medium text-brand-navy">
                          Offer End Date
                        </label>
                        <input
                          type="date"
                          value={f.offer_end_date ?? ''}
                          onChange={(e) =>
                            setTierForms((prev) => ({
                              ...prev,
                              [mode]: { ...prev[mode], offer_end_date: e.target.value },
                            }))
                          }
                          className="mt-1 block w-full rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs"
                        />
                      </div>
                    </div>
                  )}

                  <div className="flex items-center justify-between pt-1 text-xs">
                    <label className="inline-flex items-center gap-1.5 text-brand-navy">
                      <input
                        type="checkbox"
                        checked={f.is_active !== false}
                        onChange={(e) =>
                          setTierForms((prev) => ({
                            ...prev,
                            [mode]: { ...prev[mode], is_active: e.target.checked },
                          }))
                        }
                      />
                      Active Tier
                    </label>
                    {preview && (
                      <span className="font-bold text-brand-primary">
                        Final: {formatINR(preview.effectivePrice)}
                      </span>
                    )}
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </form>

      {/* Syllabus Modules & Lessons Builder */}
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card">
        <h2 className="text-lg font-bold text-brand-navy">Syllabus Modules &amp; Lessons</h2>
        <p className="mt-0.5 text-xs text-brand-muted">
          Add structured modules and lesson topics displayed on the public Course Details page.
        </p>

        <form onSubmit={handleAddModule} className="mt-4 grid gap-3 sm:grid-cols-12">
          <input
            type="text"
            value={newModTitle}
            onChange={(e) => setNewModTitle(e.target.value)}
            placeholder="Module Title (e.g., Module 1: Agile & Scrum Foundations)"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm sm:col-span-5"
          />
          <input
            type="text"
            value={newModDesc}
            onChange={(e) => setNewModDesc(e.target.value)}
            placeholder="Brief module summary (optional)"
            className="rounded-lg border border-slate-300 px-3 py-2 text-sm sm:col-span-5"
          />
          <Button type="submit" variant="secondary" size="sm" className="sm:col-span-2">
            <Plus className="h-4 w-4" />
            Add Module
          </Button>
        </form>

        <div className="mt-6 space-y-4">
          {modules.map((mod, idx) => {
            const draft = lessonInputs[mod.id] || { title: '', summary: '', duration: '' };
            return (
              <div key={mod.id} className="rounded-xl border border-slate-200 bg-brand-surface/50 p-4">
                <div className="flex items-start justify-between gap-3">
                  <div>
                    <span className="text-xs font-bold text-brand-secondary">Module {idx + 1}</span>
                    <h3 className="text-base font-bold text-brand-navy">{mod.title}</h3>
                    {mod.description && <p className="text-xs text-brand-muted">{mod.description}</p>}
                  </div>
                  <button
                    type="button"
                    onClick={() => handleDeleteModule(mod.id)}
                    className="rounded p-1 text-red-600 hover:bg-red-50"
                    title="Delete module"
                  >
                    <Trash2 className="h-4 w-4" />
                  </button>
                </div>

                {mod.lessons.length > 0 && (
                  <ul className="mt-3 space-y-1.5">
                    {mod.lessons.map((les, lIdx) => (
                      <li
                        key={les.id}
                        className="flex items-center justify-between rounded-lg bg-white px-3 py-2 text-xs"
                      >
                        <div>
                          <strong className="text-brand-navy">
                            {idx + 1}.{lIdx + 1} {les.title}
                          </strong>
                          {les.duration_minutes ? ` (${les.duration_minutes} mins)` : ''}
                        </div>
                        <button
                          type="button"
                          onClick={() => handleDeleteLesson(les.id)}
                          className="text-slate-400 hover:text-red-600"
                        >
                          <Trash2 className="h-3.5 w-3.5" />
                        </button>
                      </li>
                    ))}
                  </ul>
                )}

                <div className="mt-3 flex flex-wrap gap-2">
                  <input
                    type="text"
                    value={draft.title}
                    onChange={(e) =>
                      setLessonInputs((prev) => ({
                        ...prev,
                        [mod.id]: { ...draft, title: e.target.value },
                      }))
                    }
                    placeholder="New lesson title..."
                    className="min-w-[200px] flex-1 rounded-lg border border-slate-300 bg-white px-3 py-1.5 text-xs"
                  />
                  <input
                    type="number"
                    value={draft.duration}
                    onChange={(e) =>
                      setLessonInputs((prev) => ({
                        ...prev,
                        [mod.id]: { ...draft, duration: e.target.value },
                      }))
                    }
                    placeholder="Mins"
                    className="w-20 rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs"
                  />
                  <Button variant="outline" size="sm" onClick={() => handleAddLesson(mod)}>
                    + Add Lesson
                  </Button>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}