import { useCallback, useEffect, useState } from 'react';
import { CalendarCheck, CheckCircle2, Clock, Plus, Trash2 } from 'lucide-react';
import { supabase } from '../../lib/supabase';
import Badge from '../common/Badge';

export default function TrainerScheduleDashboard({ trainerId, trainerName = 'Trainer' }) {
  const [slots, setSlots] = useState([]);
  const [bookings, setBookings] = useState([]);
  const [loading, setLoading] = useState(false);
  const [banner, setBanner] = useState('');

  const [slotForm, setSlotForm] = useState({
    slot_date: new Date().toISOString().slice(0, 10),
    start_time: '10:00',
    end_time: '10:30',
  });

  const loadScheduleData = useCallback(async () => {
    if (!supabase) return;
    setLoading(true);
    try {
      let slotQuery = supabase
        .from('trainer_trial_slots')
        .select('*')
        .order('slot_date', { ascending: true })
        .order('start_time', { ascending: true })
        .limit(100);

      if (trainerId) {
        slotQuery = slotQuery.eq('trainer_id', trainerId);
      }

      const [slotRes, bookRes] = await Promise.all([
        slotQuery,
        supabase
          .from('trial_bookings')
          .select('*')
          .order('created_at', { ascending: false })
          .limit(50),
      ]);

      setSlots(Array.isArray(slotRes.data) ? slotRes.data : []);
      const allBookings = Array.isArray(bookRes.data) ? bookRes.data : [];
      setBookings(
        trainerId
          ? allBookings.filter((b) => !b.trainer_id || String(b.trainer_id) === String(trainerId))
          : allBookings
      );
    } finally {
      setLoading(false);
    }
  }, [trainerId]);

  useEffect(() => {
    loadScheduleData();
  }, [loadScheduleData]);

  async function handleCreateSlot(e) {
    e.preventDefault();
    if (!supabase || !slotForm.slot_date) return;
    setBanner('');

    const startTime =
      slotForm.start_time.length === 5 ? `${slotForm.start_time}:00` : slotForm.start_time;
    const endTime = slotForm.end_time.length === 5 ? `${slotForm.end_time}:00` : slotForm.end_time;

    const { error } = await supabase.from('trainer_trial_slots').insert({
      trainer_id: trainerId || null,
      trainer_name: trainerName,
      slot_date: slotForm.slot_date,
      start_time: startTime,
      end_time: endTime,
      status: 'open',
      trial_outcome: 'pending',
    });

    if (error) {
      setBanner(`Error creating slot: ${error.message}`);
      return;
    }

    setBanner(`Added open 30-minute trial slot on ${slotForm.slot_date}.`);
    await loadScheduleData();
  }

  async function handleToggleSlot(slot) {
    if (!supabase || !slot?.id) return;
    const nextStatus = slot.status === 'open' ? 'blocked' : 'open';
    const { error } = await supabase
      .from('trainer_trial_slots')
      .update({ status: nextStatus })
      .eq('id', slot.id);

    if (!error) {
      setBanner(`Slot marked as ${nextStatus}.`);
      await loadScheduleData();
    }
  }

  async function handleOutcomeChange(slot, nextOutcome) {
    if (!supabase || !slot?.id) return;
    const { error } = await supabase
      .from('trainer_trial_slots')
      .update({ trial_outcome: nextOutcome })
      .eq('id', slot.id);

    if (!error) {
      setBanner(`Updated trial outcome to "${nextOutcome}".`);
      await loadScheduleData();
    }
  }

  async function handleDeleteSlot(slotId) {
    if (!supabase || !slotId) return;
    await supabase.from('trainer_trial_slots').delete().eq('id', slotId);
    await loadScheduleData();
  }

  return (
    <div className="space-y-6">
      <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div className="flex items-center gap-2">
            <CalendarCheck className="h-5 w-5 text-brand-primary" />
            <h2 className="text-lg font-extrabold text-brand-navy">
              30-Minute Trial Availability &amp; Outcomes
            </h2>
          </div>
          <span className="text-xs text-brand-muted">Timezone: Asia/Kolkata</span>
        </div>

        {banner && (
          <div className="flex items-center gap-2 rounded-xl border border-emerald-200 bg-emerald-50 px-4 py-2.5 text-xs font-semibold text-emerald-900">
            <CheckCircle2 className="h-4 w-4 text-emerald-600" />
            <span>{banner}</span>
          </div>
        )}

        <form onSubmit={handleCreateSlot} className="grid gap-3 sm:grid-cols-4">
          <input
            type="date"
            required
            value={slotForm.slot_date}
            onChange={(e) => setSlotForm((p) => ({ ...p, slot_date: e.target.value }))}
            className="rounded-xl border border-slate-300 px-3 py-2 text-xs"
          />
          <input
            type="time"
            required
            value={slotForm.start_time}
            onChange={(e) => setSlotForm((p) => ({ ...p, start_time: e.target.value }))}
            className="rounded-xl border border-slate-300 px-3 py-2 text-xs"
          />
          <input
            type="time"
            required
            value={slotForm.end_time}
            onChange={(e) => setSlotForm((p) => ({ ...p, end_time: e.target.value }))}
            className="rounded-xl border border-slate-300 px-3 py-2 text-xs"
          />
          <button
            type="submit"
            className="inline-flex items-center justify-center gap-1.5 rounded-xl bg-brand-primary px-4 py-2 text-xs font-bold text-white"
          >
            <Plus className="h-3.5 w-3.5" />
            <span>Add Open Slot</span>
          </button>
        </form>

        {loading ? (
          <p className="text-xs text-brand-muted">Loading trial slots...</p>
        ) : slots.length === 0 ? (
          <p className="text-xs text-brand-muted">
            No trial slots configured yet. Add an open slot above so learners can book a 30-minute trial.
          </p>
        ) : (
          <div className="divide-y divide-slate-100 rounded-xl border border-slate-200">
            {slots.map((slot) => (
              <div
                key={slot.id}
                className="flex flex-wrap items-center justify-between gap-3 px-4 py-3 text-xs"
              >
                <div className="flex items-center gap-3">
                  <Clock className="h-4 w-4 text-brand-primary shrink-0" />
                  <div>
                    <strong className="text-brand-navy">{slot.slot_date}</strong>
                    <span className="ml-2 text-brand-muted">
                      {String(slot.start_time || '').slice(0, 5)} -{' '}
                      {String(slot.end_time || '').slice(0, 5)}
                    </span>
                  </div>
                  <Badge variant={slot.status === 'open' ? 'green' : 'neutral'}>
                    {String(slot.status || '').toUpperCase()}
                  </Badge>
                </div>

                <div className="flex flex-wrap items-center gap-2">
                  <select
                    value={slot.trial_outcome || 'pending'}
                    onChange={(e) => handleOutcomeChange(slot, e.target.value)}
                    className="rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs font-medium text-brand-navy"
                  >
                    <option value="pending">Outcome: Pending</option>
                    <option value="completed_ready">Completed - Ready to Enroll</option>
                    <option value="follow_up">Needs Follow-up</option>
                    <option value="no_show">No-Show</option>
                  </select>

                  <button
                    type="button"
                    onClick={() => handleToggleSlot(slot)}
                    className="rounded-lg border border-slate-300 px-3 py-1.5 text-xs font-medium text-slate-700 hover:bg-slate-900 hover:text-white"
                  >
                    {slot.status === 'open' ? 'Block Slot' : 'Reopen Slot'}
                  </button>

                  {slot.status !== 'booked' && (
                    <button
                      type="button"
                      onClick={() => handleDeleteSlot(slot.id)}
                      aria-label="Delete slot"
                      className="rounded-lg p-1.5 text-rose-600 hover:bg-rose-50"
                    >
                      <Trash2 className="h-3.5 w-3.5" />
                    </button>
                  )}
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {bookings.length > 0 && (
        <div className="rounded-2xl border border-slate-200 bg-white p-6 shadow-card space-y-3">
          <h3 className="text-base font-extrabold text-brand-navy">
            Booked Trial Sessions ({bookings.length})
          </h3>
          <div className="divide-y divide-slate-100 text-xs">
            {bookings.map((b) => (
              <div key={b.id} className="flex flex-wrap items-center justify-between gap-2 py-3">
                <div>
                  <strong className="text-brand-navy">{b.visitor_name || 'Learner'}</strong>
                  <span className="ml-2 text-brand-primary font-semibold">{b.course_title}</span>
                  <span className="block text-brand-muted">
                    Ref: {b.booking_id} • {b.trial_date} @ {b.trial_time} ({b.batch_type})
                  </span>
                </div>
                <Badge variant="blue">{b.booking_status || 'Confirmed'}</Badge>
              </div>
            ))}
          </div>
        </div>
      )}
    </div>
  );
}