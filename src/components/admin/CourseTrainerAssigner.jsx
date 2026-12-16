import React, { useEffect, useState } from "react";
import { supabase } from "../../lib/supabase";

const FALLBACK_COURSES = [
  { slug: "it-project-management-professional", title: "IT Project Management - Professional", duration_label: "7-8 weeks" },
  { slug: "jira-and-confluence", title: "Jira & Confluence", duration_label: "3-4 weeks" },
  { slug: "frontend-development", title: "Frontend Development", duration_label: "8 weeks" },
  { slug: "backend-development", title: "Backend Development", duration_label: "7-8 weeks" },
  { slug: "java-programming", title: "Java Programming", duration_label: "6-8 weeks" },
  { slug: "data-structures-and-algorithms", title: "Data Structures & Algorithms", duration_label: "7-8 weeks" },
  { slug: "java-plus-dsa", title: "Java + DSA", duration_label: "7-8 weeks" },
  { slug: "aws-and-devops", title: "AWS & DevOps", duration_label: "6-8 weeks" },
  { slug: "sql-and-database-management", title: "SQL & Database Management", duration_label: "4-6 weeks" },
  { slug: "data-analytics-excel-sql-power-bi", title: "Data Analytics - Excel, SQL & Power BI", duration_label: "7-8 weeks" },
  { slug: "advanced-excel-and-power-bi", title: "Advanced Excel & Power BI", duration_label: "4-6 weeks" },
  { slug: "ai-tools-and-automation", title: "AI Tools & Automation", duration_label: "3-4 weeks" },
  { slug: "ai-and-generative-ai-fundamentals", title: "AI & Generative AI Fundamentals", duration_label: "4-6 weeks" },
  { slug: "git-and-github", title: "Git & GitHub", duration_label: "1-2 weeks" },
];

export default function CourseTrainerAssigner({ trainers = [] }) {
  const [courses, setCourses] = useState(FALLBACK_COURSES);
  const [assignments, setAssignments] = useState({});
  const [savingSlug, setSavingSlug] = useState("");
  const [statusMsg, setStatusMsg] = useState("");

  async function loadData() {
    if (!supabase) return;
    const [{ data: courseRows }, { data: assignmentRows }] = await Promise.all([
      supabase
        .from("courses")
        .select("id, slug, title, duration_label, display_order")
        .eq("is_active", true)
        .order("display_order", { ascending: true }),
      supabase.from("course_trainers").select("*"),
    ]);

    if (Array.isArray(courseRows) && courseRows.length > 0) {
      setCourses(courseRows);
    }

    if (Array.isArray(assignmentRows)) {
      const map = {};
      for (const row of assignmentRows) {
        map[row.course_slug] = row;
      }
      setAssignments(map);
    }
  }

  useEffect(() => {
    loadData();
  }, []);

  async function handleAssign(course, trainerId) {
    if (!supabase) return;
    setSavingSlug(course.slug);
    setStatusMsg("");

    if (!trainerId) {
      const { error } = await supabase
        .from("course_trainers")
        .delete()
        .eq("course_slug", course.slug);

      if (error) {
        setStatusMsg(`Failed to unassign trainer: ${error.message}`);
      } else {
        setAssignments((prev) => {
          const next = { ...prev };
          delete next[course.slug];
          return next;
        });
        setStatusMsg(`Removed trainer assignment for ${course.title}.`);
      }
      setSavingSlug("");
      return;
    }

    let trainer = trainers.find((t) => String(t.id) === String(trainerId));
    if (!trainer) {
      const { data: profileRow } = await supabase
        .from("profiles")
        .select("id, full_name, email")
        .eq("id", trainerId)
        .maybeSingle();
      trainer = profileRow || null;
    }

    if (!trainer) {
      setSavingSlug("");
      return;
    }

    const payload = {
      course_slug: course.slug,
      course_title: course.title,
      trainer_id: trainer.id,
      trainer_name: trainer.full_name || trainer.name || trainer.email || "Trainer",
      trainer_email: trainer.email || "",
    };

    const { error } = await supabase
      .from("course_trainers")
      .upsert(payload, { onConflict: "course_slug" });

    if (error) {
      setStatusMsg(`Failed to assign trainer: ${error.message}`);
    } else {
      setAssignments((prev) => ({ ...prev, [course.slug]: payload }));
      setStatusMsg(`Assigned ${payload.trainer_name} to ${course.title}.`);
    }
    setSavingSlug("");
  }

  return (
    <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-xs">
      <div className="flex flex-wrap items-center justify-between gap-2 mb-4">
        <div>
          <h3 className="text-base font-bold text-slate-900">Course-to-Trainer Assignment</h3>
          <p className="text-xs text-slate-500">
            Assign a trainer to each course so trial bookings and AI Mentor schedules route to the right calendar.
          </p>
        </div>
        {statusMsg && (
          <span className="rounded-lg border border-emerald-200 bg-emerald-50 px-3 py-1 text-xs font-medium text-emerald-800">
            {statusMsg}
          </span>
        )}
      </div>

      <div className="divide-y divide-slate-100">
        {courses.map((course) => {
          const current = assignments[course.slug];
          return (
            <div
              key={course.slug}
              className="py-3 flex flex-col sm:flex-row sm:items-center justify-between gap-2"
            >
              <div>
                <p className="text-sm font-semibold text-slate-900">{course.title}</p>
                <p className="text-xs text-slate-500">
                  {course.duration_label ? `${course.duration_label} • ` : ""}
                  {current ? `Trainer: ${current.trainer_name}` : "Unassigned"}
                </p>
              </div>
              <select
                disabled={savingSlug === course.slug}
                value={current?.trainer_id || ""}
                onChange={(e) => handleAssign(course, e.target.value)}
                className="rounded-xl border border-slate-300 bg-white px-3 py-2 text-xs sm:text-sm text-slate-800 focus:border-slate-900 focus:outline-none"
              >
                <option value="">Unassigned / Select Trainer...</option>
                {trainers.map((t) => (
                  <option key={t.id} value={t.id}>
                    {t.full_name || t.name || t.email}
                  </option>
                ))}
              </select>
            </div>
          );
        })}
      </div>
    </div>
  );
}