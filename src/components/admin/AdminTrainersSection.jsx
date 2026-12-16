import React, { useEffect, useState } from "react";
import { supabase } from "../../lib/supabase";
import CourseTrainerAssigner from "./CourseTrainerAssigner";

export default function AdminTrainersSection() {
  const [trainers, setTrainers] = useState([]);
  const [candidates, setCandidates] = useState([]);
  const [selectedCandidateId, setSelectedCandidateId] = useState("");
  const [loading, setLoading] = useState(true);
  const [statusMsg, setStatusMsg] = useState("");

  async function loadTrainers() {
    if (!supabase) return;
    setLoading(true);
    setStatusMsg("");

    const [{ data: trainerRows }, { data: allProfiles }] = await Promise.all([
      supabase
        .from("profiles")
        .select("id, full_name, email, phone, expertise, role, created_at")
        .eq("role", "trainer")
        .order("created_at", { ascending: false }),
      supabase
        .from("profiles")
        .select("id, full_name, email, role")
        .order("full_name", { ascending: true }),
    ]);

    const tList = Array.isArray(trainerRows) ? trainerRows : [];
    const nonTrainers = (Array.isArray(allProfiles) ? allProfiles : []).filter(
      (p) => p.role !== "trainer"
    );

    setTrainers(tList);
    setCandidates(nonTrainers);
    setSelectedCandidateId((prev) =>
      nonTrainers.some((c) => String(c.id) === String(prev)) ? prev : nonTrainers[0]?.id || ""
    );
    setLoading(false);
  }

  useEffect(() => {
    loadTrainers();
  }, []);

  async function handlePromoteToTrainer(profileId) {
    if (!supabase || !profileId) return;
    const { error } = await supabase
      .from("profiles")
      .update({ role: "trainer" })
      .eq("id", profileId);

    if (error) {
      setStatusMsg(`Could not update role: ${error.message}`);
      return;
    }
    setStatusMsg("User promoted to trainer.");
    await loadTrainers();
  }

  return (
    <div className="space-y-6">
      <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs">
        <div className="flex flex-wrap items-center justify-between gap-2 mb-4">
          <div>
            <h3 className="text-base font-bold text-slate-900">
              Signed-Up Trainers ({trainers.length})
            </h3>
            <p className="text-xs text-slate-500">
              Trainers with role &quot;trainer&quot; appear here automatically or can be promoted below.
            </p>
          </div>
          <button
            type="button"
            onClick={loadTrainers}
            className="rounded-xl border border-slate-300 px-3 py-1.5 text-xs font-medium text-slate-700 hover:bg-slate-900 hover:text-white"
          >
            Refresh List
          </button>
        </div>

        {statusMsg && (
          <div className="mb-4 rounded-xl border border-emerald-200 bg-emerald-50 px-3.5 py-2 text-xs font-semibold text-emerald-900">
            {statusMsg}
          </div>
        )}

        {candidates.length > 0 && (
          <div className="mb-4 flex flex-wrap items-center gap-2 rounded-xl border border-slate-200 bg-slate-50 p-3 text-xs">
            <span className="font-semibold text-slate-700">Promote user to Trainer:</span>
            <select
              value={selectedCandidateId}
              onChange={(e) => setSelectedCandidateId(e.target.value)}
              className="rounded-lg border border-slate-300 bg-white px-2.5 py-1.5 text-xs text-slate-900"
            >
              {candidates.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.full_name || c.email} ({c.role || "user"})
                </option>
              ))}
            </select>
            <button
              type="button"
              onClick={() => handlePromoteToTrainer(selectedCandidateId)}
              className="rounded-lg bg-slate-900 px-3 py-1.5 text-xs font-semibold text-white hover:bg-slate-800"
            >
              Make Trainer
            </button>
          </div>
        )}

        {loading ? (
          <p className="text-xs text-slate-500">Loading trainers...</p>
        ) : trainers.length === 0 ? (
          <p className="text-xs text-slate-500">
            No trainers signed up yet. Once a trainer signs up and signs in, their details will show here.
          </p>
        ) : (
          <div className="divide-y divide-slate-100">
            {trainers.map((t) => (
              <div
                key={t.id}
                className="py-3 flex flex-col sm:flex-row sm:items-center justify-between gap-2 text-xs"
              >
                <div>
                  <p className="font-semibold text-slate-900">{t.full_name || "Unnamed Trainer"}</p>
                  <p className="text-slate-600">
                    {t.email}
                    {t.phone ? ` • ${t.phone}` : ""}
                  </p>
                </div>
                <span className="rounded-full bg-slate-100 px-3 py-1 text-[11px] font-medium text-slate-700">
                  {t.expertise || "Trainer"}
                </span>
              </div>
            ))}
          </div>
        )}
      </div>

      <CourseTrainerAssigner trainers={trainers} />
    </div>
  );
}