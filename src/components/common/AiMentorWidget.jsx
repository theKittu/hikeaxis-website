import React, { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { useLocation, useNavigate } from "react-router-dom";
import { supabase } from "../../lib/supabase";

const STORAGE_KEY = "hikeaxis_ai_mentor_session_v1";

const STATES = {
  WELCOME: "welcome",
  COLLECT_NAME: "collect_name",
  COLLECT_BACKGROUND: "collect_background",
  COLLECT_LEARNING_GOAL: "collect_learning_goal",
  SELECT_COURSE: "select_course",
  SELECT_BATCH_FORMAT: "select_batch_format",
  SHOW_COURSE_DETAILS: "show_course_details",
  ASK_TRIAL_CONFIRMATION: "ask_trial_confirmation",
  SELECT_TRIAL_DATE: "select_trial_date",
  SELECT_TRIAL_TIME: "select_trial_time",
  CONFIRM_TRIAL_DETAILS: "confirm_trial_details",
  BOOKING_SUCCESS: "booking_success",
  NOT_INTERESTED: "not_interested",
  GENERAL_COURSE_QUESTIONS: "general_course_questions",
};

const ALL_COURSES = [
  {
    slug: "it-project-management-professional",
    title: "IT Project Management - Professional",
    duration: "7-8 weeks",
    url: "/courses/it-project-management-professional",
    description:
      "PM fundamentals, Agile, Scrum, Jira, Confluence, Trello, Asana, Monday.com, MS Project, AWS, DevOps and AI concepts",
    fees: { "Group (5-10)": "₹6,999", "Group (3-4)": "₹9,999", "One-to-One": "₹14,999" },
  },
  {
    slug: "jira-and-confluence",
    title: "Jira & Confluence",
    duration: "3-4 weeks",
    url: "/courses/jira-and-confluence",
    description:
      "Workflows, Scrum boards, sprint planning, dashboards and project documentation",
    fees: { "Group (5-10)": "₹4,999", "Group (3-4)": "₹6,999", "One-to-One": "₹11,999" },
  },
  {
    slug: "frontend-development",
    title: "Frontend Development",
    duration: "8 weeks",
    url: "/courses/frontend-development",
    description: "HTML, CSS, JavaScript, React and responsive web development",
    fees: { "Group (5-10)": "₹4,999", "Group (3-4)": "₹6,999", "One-to-One": "₹14,999" },
  },
  {
    slug: "backend-development",
    title: "Backend Development",
    duration: "7-8 weeks",
    url: "/courses/backend-development",
    description: "Python, Flask, FastAPI, REST APIs and database connectivity",
    fees: { "Group (5-10)": "₹5,999", "Group (3-4)": "₹7,999", "One-to-One": "₹13,999" },
  },
  {
    slug: "java-programming",
    title: "Java Programming",
    duration: "6-8 weeks",
    url: "/courses/java-programming",
    description: "Core Java, OOP, collections and exception handling",
    fees: { "Group (5-10)": "₹4,999", "Group (3-4)": "₹6,999", "One-to-One": "₹11,999" },
  },
  {
    slug: "data-structures-and-algorithms",
    title: "Data Structures & Algorithms",
    duration: "7-8 weeks",
    url: "/courses/data-structures-and-algorithms",
    description: "Arrays, strings, linked lists, trees, graphs and problem-solving",
    fees: { "Group (5-10)": "₹5,999", "Group (3-4)": "₹7,999", "One-to-One": "₹13,999" },
  },
  {
    slug: "java-plus-dsa",
    title: "Java + DSA",
    duration: "7-8 weeks",
    url: "/courses/java-plus-dsa",
    description: "Java programming and DSA combined with coding practice",
    fees: { "Group (5-10)": "₹8,999", "Group (3-4)": "₹11,999", "One-to-One": "₹19,999" },
  },
  {
    slug: "aws-and-devops",
    title: "AWS & DevOps",
    duration: "6-8 weeks",
    url: "/courses/aws-and-devops",
    description: "AWS services, cloud infrastructure, Docker, CI/CD and deployment",
    fees: { "Group (5-10)": "₹4,999", "Group (3-4)": "₹6,999", "One-to-One": "₹11,999" },
  },
  {
    slug: "sql-and-database-management",
    title: "SQL & Database Management",
    duration: "4-6 weeks",
    url: "/courses/sql-and-database-management",
    description: "SQL queries, database concepts, joins and data management",
    fees: { "Group (5-10)": "₹3,999", "Group (3-4)": "₹5,999", "One-to-One": "₹9,999" },
  },
  {
    slug: "data-analytics-excel-sql-power-bi",
    title: "Data Analytics - Excel, SQL & Power BI",
    duration: "7-8 weeks",
    url: "/courses/data-analytics-excel-sql-power-bi",
    description: "Data cleaning, SQL, dashboards and reporting",
    fees: { "Group (5-10)": "₹5,999", "Group (3-4)": "₹7,999", "One-to-One": "₹12,999" },
  },
  {
    slug: "advanced-excel-and-power-bi",
    title: "Advanced Excel & Power BI",
    duration: "4-6 weeks",
    url: "/courses/advanced-excel-and-power-bi",
    description: "Advanced Excel, formulas, pivot tables and interactive dashboards",
    fees: { "Group (5-10)": "₹3,999", "Group (3-4)": "₹5,999", "One-to-One": "₹9,999" },
  },
  {
    slug: "ai-tools-and-automation",
    title: "AI Tools & Automation",
    duration: "3-4 weeks",
    url: "/courses/ai-tools-and-automation",
    description: "AI tools, prompt engineering and workflow automation",
    fees: { "Group (5-10)": "₹3,999", "Group (3-4)": "₹5,999", "One-to-One": "₹9,999" },
  },
  {
    slug: "ai-and-generative-ai-fundamentals",
    title: "AI & Generative AI Fundamentals",
    duration: "4-6 weeks",
    url: "/courses/ai-and-generative-ai-fundamentals",
    description: "LLMs, generative AI, RAG and practical AI applications",
    fees: { "Group (5-10)": "₹3,999", "Group (3-4)": "₹5,999", "One-to-One": "₹9,999" },
  },
  {
    slug: "git-and-github",
    title: "Git & GitHub",
    duration: "1-2 weeks",
    url: "/courses/git-and-github",
    description: "Version control, repositories, branching and collaboration",
    fees: { "Group (5-10)": "₹1,999", "Group (3-4)": "₹2,999", "One-to-One": "₹4,999" },
  },
];

const BACKGROUND_RECOMMENDATIONS = {
  Student: [
    "Java Programming",
    "Java + DSA",
    "Data Structures & Algorithms",
    "Frontend Development",
    "SQL & Database Management",
    "AI Tools & Automation",
    "Git & GitHub",
    "AI & Generative AI Fundamentals",
  ],
  Fresher: [
    "Java Programming",
    "Java + DSA",
    "Frontend Development",
    "Backend Development",
    "Data Structures & Algorithms",
    "SQL & Database Management",
    "Git & GitHub",
    "AWS & DevOps",
    "AI Tools & Automation",
    "AI & Generative AI Fundamentals",
  ],
  "Working Professional (IT)": [
    "IT Project Management - Professional",
    "Jira & Confluence",
    "AWS & DevOps",
    "Backend Development",
    "AI & Generative AI Fundamentals",
    "AI Tools & Automation",
    "Data Analytics - Excel, SQL & Power BI",
    "Git & GitHub",
  ],
  "Working Professional (Non-IT)": [
    "IT Project Management - Professional",
    "Jira & Confluence",
    "Advanced Excel & Power BI",
    "Data Analytics - Excel, SQL & Power BI",
    "AI Tools & Automation",
    "AI & Generative AI Fundamentals",
    "SQL & Database Management",
  ],
  "Other/Not Sure": [
    "IT Project Management - Professional",
    "Jira & Confluence",
    "Frontend Development",
    "Backend Development",
    "Java Programming",
    "AWS & DevOps",
    "Data Analytics - Excel, SQL & Power BI",
    "AI Tools & Automation",
  ],
};

const BACKGROUND_INTROS = {
  Student:
    "Building practical technical skills can help you prepare for your career. Here are some courses you can explore.",
  Fresher:
    "Since you're starting your professional journey, I recommend courses that build strong technical foundations and practical project experience.",
  "Working Professional (IT)":
    "You can upgrade your existing skills or explore new technologies to support your career growth.",
  "Working Professional (Non-IT)":
    "You can explore technology and management skills to expand your career opportunities, even if your current background is non-IT.",
  "Other/Not Sure":
    "No worries! I'll help you explore some popular courses so you can identify what interests you.",
};

const BACKGROUND_OPTIONS = Object.keys(BACKGROUND_RECOMMENDATIONS);
const LEARNING_GOAL_OPTIONS = [
  "Upgrade existing skills",
  "Learn a new technology",
  "Prepare for a career change",
  "Improve job opportunities",
];
const BATCH_MODES = ["Group (5-10)", "Group (3-4)", "One-to-One"];

const MODE_KEY_MAP = {
  group_5_10: "Group (5-10)",
  "Group (5-10)": "Group (5-10)",
  group_2_4: "Group (3-4)",
  group_3_4: "Group (3-4)",
  "Group (3-4)": "Group (3-4)",
  one_to_one: "One-to-One",
  "One-to-One": "One-to-One",
};

function makeMsg(role, text, extra = {}) {
  return {
    id: `${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
    role,
    text,
    options: extra.options || [],
    courseCard: extra.courseCard || null,
  };
}

function createWelcomeMessage() {
  return makeMsg(
    "assistant",
    "Hi! Welcome to HikeAxis. I'm your AI Learning Mentor. I can help you find a course that matches your goals.\n\nWhat's your name?",
    { options: ["Enter Name", "Skip"] }
  );
}

function cleanText(str) {
  return String(str || "")
    .replace(/\*\*/g, "")
    .replace(/\[[^\]]+\]/g, "")
    .replace(/Group\s*\(\s*5\s*[-–—]\s*8\s*\)/gi, "Group (5-10)")
    .replace(/Group\s*\(\s*2\s*[-–—]\s*4\s*\)/gi, "Group (3-4)")
    .trim();
}

function formatInr(amount) {
  if (amount == null || amount === "") return null;
  const num = Number(String(amount).replace(/[^0-9.]/g, ""));
  if (Number.isNaN(num)) return String(amount);
  return `₹${num.toLocaleString("en-IN")}`;
}

function parseNameFromInput(text) {
  const cleaned = String(text || "")
    .trim()
    .replace(/^(my name is|i am|i'm|im|call me|it's|its)\s+/i, "")
    .replace(/[^a-zA-Z\s.'-]/g, "")
    .trim();
  return cleaned;
}

export default function AiMentorWidget() {
  const location = useLocation();
  const navigate = useNavigate();

  const [open, setOpen] = useState(false);
  const [input, setInput] = useState("");
  const [loading, setLoading] = useState(false);
  const submitLockRef = useRef(false);

  const [sessionId, setSessionId] = useState(() => `sess-${Math.random().toString(36).slice(2, 12)}`);
  const [conversationState, setConversationState] = useState(STATES.WELCOME);
  const [visitorName, setVisitorName] = useState("");
  const [awaitingNameInput, setAwaitingNameInput] = useState(false);
  const [background, setBackground] = useState("");
  const [learningGoal, setLearningGoal] = useState("");
  const [catalogCourses, setCatalogCourses] = useState(ALL_COURSES);
  const [selectedCourse, setSelectedCourse] = useState(null);
  const [selectedBatch, setSelectedBatch] = useState("");
  const [trialAskedForCourse, setTrialAskedForCourse] = useState(false);

  const [showCalendar, setShowCalendar] = useState(false);
  const [openSlots, setOpenSlots] = useState([]);
  const [selectedDate, setSelectedDate] = useState("");
  const [selectedSlot, setSelectedSlot] = useState(null);
  const [bookingRef, setBookingRef] = useState("");
  const [trialBookingStatus, setTrialBookingStatus] = useState("none");

  const [awaitingConsultantPhone, setAwaitingConsultantPhone] = useState(false);
  const [pendingConsultantPhone, setPendingConsultantPhone] = useState("");
  const [awaitingConsultantConsent, setAwaitingConsultantConsent] = useState(false);

  const [messages, setMessages] = useState(() => [createWelcomeMessage()]);

  const bottomRef = useRef(null);
  const inputRef = useRef(null);
  const visitorTimezone = useMemo(
    () => Intl.DateTimeFormat().resolvedOptions().timeZone || "Asia/Kolkata",
    []
  );
  const todayIso = useMemo(() => new Date().toISOString().slice(0, 10), []);

  useEffect(() => {
    let active = true;
    async function loadCatalog() {
      if (!supabase) return;
      try {
        const [{ data: dbCourses }, { data: dbPricing }] = await Promise.all([
          supabase
            .from("courses")
            .select("id, slug, title, duration_label, short_description, is_published")
            .eq("is_published", true)
            .order("display_order", { ascending: true }),
          supabase.from("course_pricing").select("course_id, training_mode, original_price"),
        ]);

        if (!active || !Array.isArray(dbCourses) || dbCourses.length === 0) return;

        const pricingByCourseId = new Map();
        for (const p of dbPricing || []) {
          const modeLabel = MODE_KEY_MAP[p.training_mode];
          if (!modeLabel || p.original_price == null) continue;
          const current = pricingByCourseId.get(p.course_id) || {};
          current[modeLabel] = formatInr(p.original_price);
          pricingByCourseId.set(p.course_id, current);
        }

        const merged = dbCourses.map((c) => {
          const fallback = ALL_COURSES.find((f) => f.slug === c.slug) || ALL_COURSES[0];
          const dbFees = pricingByCourseId.get(c.id) || {};
          return {
            id: c.id,
            slug: c.slug,
            title: c.title,
            duration: c.duration_label || fallback.duration,
            url: `/courses/${c.slug}`,
            description: c.short_description || fallback.description,
            fees: {
              "Group (5-10)": dbFees["Group (5-10)"] || fallback.fees["Group (5-10)"],
              "Group (3-4)": dbFees["Group (3-4)"] || fallback.fees["Group (3-4)"],
              "One-to-One": dbFees["One-to-One"] || fallback.fees["One-to-One"],
            },
          };
        });

        if (merged.length > 0) setCatalogCourses(merged);
      } catch {
        // Keep static catalog if offline or table schema differs
      }
    }
    loadCatalog();
    return () => {
      active = false;
    };
  }, []);

  useEffect(() => {
    try {
      const raw = sessionStorage.getItem(STORAGE_KEY);
      if (!raw) return;
      const saved = JSON.parse(raw);
      if (saved?.sessionId) setSessionId(saved.sessionId);
      if (saved?.conversationState) setConversationState(saved.conversationState);
      if (typeof saved?.visitorName === "string") setVisitorName(saved.visitorName);
      if (typeof saved?.background === "string") setBackground(saved.background);
      if (typeof saved?.learningGoal === "string") setLearningGoal(saved.learningGoal);
      if (saved?.selectedCourse) setSelectedCourse(saved.selectedCourse);
      if (typeof saved?.selectedBatch === "string") setSelectedBatch(saved.selectedBatch);
      if (typeof saved?.trialAskedForCourse === "boolean") {
        setTrialAskedForCourse(saved.trialAskedForCourse);
      }
      if (saved?.selectedDate) setSelectedDate(saved.selectedDate);
      if (saved?.selectedSlot) setSelectedSlot(saved.selectedSlot);
      if (saved?.bookingRef) setBookingRef(saved.bookingRef);
      if (saved?.trialBookingStatus) setTrialBookingStatus(saved.trialBookingStatus);
      if (Array.isArray(saved?.messages) && saved.messages.length > 0) {
        setMessages(saved.messages);
      }
    } catch {
      // Ignore storage errors
    }
  }, []);

  useEffect(() => {
    try {
      sessionStorage.setItem(
        STORAGE_KEY,
        JSON.stringify({
          sessionId,
          conversationState,
          visitorName,
          background,
          learningGoal,
          selectedCourse,
          selectedBatch,
          trialAskedForCourse,
          selectedDate,
          selectedSlot,
          bookingRef,
          trialBookingStatus,
          messages: messages.slice(-30),
        })
      );
    } catch {
      // Ignore storage errors
    }
  }, [
    sessionId,
    conversationState,
    visitorName,
    background,
    learningGoal,
    selectedCourse,
    selectedBatch,
    trialAskedForCourse,
    selectedDate,
    selectedSlot,
    bookingRef,
    trialBookingStatus,
    messages,
  ]);

  useEffect(() => {
    if (open) {
      inputRef.current?.focus();
      bottomRef.current?.scrollIntoView({ behavior: "smooth" });
    }
  }, [open, messages, loading, showCalendar]);

  const availableDates = useMemo(() => {
    const set = new Set();
    for (const s of openSlots) {
      if (s.slot_date && s.slot_date >= todayIso && s.status === "open") {
        set.add(s.slot_date);
      }
    }
    return Array.from(set).sort();
  }, [openSlots, todayIso]);

  const slotsForSelectedDate = useMemo(() => {
    if (!selectedDate) return [];
    return openSlots.filter((s) => s.slot_date === selectedDate && s.status === "open");
  }, [openSlots, selectedDate]);

  const appendTurn = useCallback((userText, assistantMsg) => {
    setMessages((prev) => {
      const next = userText ? [...prev, makeMsg("user", userText)] : [...prev];
      const last = next[next.length - 1];
      if (
        last &&
        last.role === "assistant" &&
        last.text === assistantMsg.text &&
        JSON.stringify(last.options) === JSON.stringify(assistantMsg.options)
      ) {
        return next;
      }
      return [...next, assistantMsg];
    });
  }, []);

  const promptBackgroundStep = useCallback(
    (nameToUse, userLabel) => {
      setAwaitingNameInput(false);
      setConversationState(STATES.COLLECT_BACKGROUND);
      const greeting = nameToUse
        ? `Hi ${nameToUse}! Nice to meet you. What best describes your current background?`
        : "No problem! What best describes your current background?";
      appendTurn(
        userLabel,
        makeMsg("assistant", greeting, { options: BACKGROUND_OPTIONS })
      );
    },
    [appendTurn]
  );

  const promptLearningGoalStep = useCallback(
    (bgValue, userLabel) => {
      setBackground(bgValue);
      setConversationState(STATES.COLLECT_LEARNING_GOAL);
      const intro = BACKGROUND_INTROS[bgValue] || BACKGROUND_INTROS["Other/Not Sure"];
      appendTurn(
        userLabel,
        makeMsg(
          "assistant",
          `${intro}\n\nWhat is your main learning goal right now?`,
          { options: LEARNING_GOAL_OPTIONS }
        )
      );
    },
    [appendTurn]
  );

  const promptCourseSelectionStep = useCallback(
    (goalValue, userLabel, forceAll = false) => {
      if (goalValue) setLearningGoal(goalValue);
      setConversationState(STATES.SELECT_COURSE);
      const activeBg = background || "Other/Not Sure";
      const recs = forceAll
        ? catalogCourses.map((c) => c.title)
        : (BACKGROUND_RECOMMENDATIONS[activeBg] || BACKGROUND_RECOMMENDATIONS["Other/Not Sure"]).filter(
            (title) => catalogCourses.some((c) => c.title.toLowerCase() === title.toLowerCase())
          );
      const listTitles = recs.length > 0 ? recs : catalogCourses.map((c) => c.title);

      appendTurn(
        userLabel,
        makeMsg(
          "assistant",
          forceAll
            ? `Here are all ${listTitles.length} published HikeAxis courses. Select one to view its duration, batch formats, and fees:`
            : "Based on your background and goal, which course would you like to explore?",
          {
            options: forceAll
              ? listTitles
              : [...listTitles, "Explore All Courses", "Change My Background"],
          }
        )
      );
    },
    [appendTurn, background, catalogCourses]
  );

  const handleCourseChosen = useCallback(
    (courseTitle, userLabel) => {
      const course =
        catalogCourses.find((c) => c.title.toLowerCase() === courseTitle.toLowerCase()) ||
        catalogCourses[0];
      setSelectedCourse(course);
      setSelectedBatch("");
      setTrialAskedForCourse(false);
      setShowCalendar(false);
      setConversationState(STATES.SELECT_BATCH_FORMAT);

      appendTurn(
        userLabel,
        makeMsg(
          "assistant",
          `You selected ${course.title} (${course.duration}).\n${course.description}\n\nWhich batch format would you prefer?`,
          {
            options: BATCH_MODES,
            courseCard: { title: course.title, duration: course.duration, url: course.url },
          }
        )
      );
    },
    [appendTurn, catalogCourses]
  );

  const handleBatchChosen = useCallback(
    (batchMode, userLabel) => {
      const course = selectedCourse || catalogCourses[0];
      setSelectedBatch(batchMode);
      setShowCalendar(false);

      const fee = course.fees[batchMode] || course.fees["Group (5-10)"];
      const summary = [
        `Here are your course details:`,
        `Course Name: ${course.title}`,
        `Course Duration: ${course.duration}`,
        `Batch Format: ${batchMode}`,
        `Course Fee: ${fee}`,
        `Discount: No extra discount currently active`,
      ].join("\n");

      const askTrial = !trialAskedForCourse;
      if (askTrial) {
        setTrialAskedForCourse(true);
      }
      setConversationState(
        askTrial ? STATES.ASK_TRIAL_CONFIRMATION : STATES.SHOW_COURSE_DETAILS
      );

      appendTurn(
        userLabel,
        makeMsg(
          "assistant",
          askTrial
            ? `${summary}\n\nWould you like to book a free 30-minute trial for ${course.title}?`
            : summary,
          {
            options: askTrial
              ? ["Book Free Trial", "Not Now", "View Course Details", "Talk to a Consultant"]
              : ["View Course Details", "Talk to a Consultant", "Explore All Courses"],
            courseCard: { title: course.title, duration: course.duration, url: course.url },
          }
        )
      );
    },
    [appendTurn, catalogCourses, selectedCourse, trialAskedForCourse]
  );

  async function loadLiveCalendarSlots(course) {
    setShowCalendar(true);
    setSelectedDate("");
    setSelectedSlot(null);
    setConversationState(STATES.SELECT_TRIAL_DATE);

    let query = supabase
      .from("trainer_trial_slots")
      .select("id, trainer_id, trainer_name, course_slug, slot_date, start_time, end_time, status")
      .eq("status", "open")
      .gte("slot_date", todayIso)
      .order("slot_date", { ascending: true })
      .order("start_time", { ascending: true });

    if (course?.slug) {
      const { data: assigned } = await supabase
        .from("course_trainers")
        .select("trainer_id")
        .eq("course_slug", course.slug)
        .maybeSingle();

      if (assigned?.trainer_id) {
        query = query.eq("trainer_id", assigned.trainer_id);
      }
    }

    const { data } = await query;
    const rows = Array.isArray(data) ? data : [];
    setOpenSlots(rows);

    const uniqueDates = Array.from(
      new Set(rows.filter((s) => s.slot_date && s.slot_date >= todayIso).map((s) => s.slot_date))
    ).sort();

    if (uniqueDates.length === 0) {
      setShowCalendar(false);
      setMessages((prev) => [
        ...prev,
        makeMsg(
          "assistant",
          "No open 30-minute trial dates are available right now. Would you like to speak with a consultant or view the course page?",
          { options: ["Talk to a Consultant", "View Course Details", "Explore All Courses"] }
        ),
      ]);
      return;
    }

    setMessages((prev) => [
      ...prev,
      makeMsg(
        "assistant",
        `Please pick an available date below (${visitorTimezone} / Asia/Kolkata).`,
        { options: uniqueDates }
      ),
    ]);
  }

  async function handleDateSelected(dateIso, userLabel) {
    setSelectedDate(dateIso);
    setSelectedSlot(null);
    const matching = openSlots.filter((s) => s.slot_date === dateIso && s.status === "open");

    if (matching.length === 0) {
      setConversationState(STATES.SELECT_TRIAL_DATE);
      appendTurn(
        userLabel,
        makeMsg(
          "assistant",
          `No open slots remain on ${dateIso}. Please choose another available date.`,
          { options: availableDates }
        )
      );
      return;
    }

    setConversationState(STATES.SELECT_TRIAL_TIME);
    const timeLabels = matching.map((s) => String(s.start_time).slice(0, 5));
    appendTurn(
      userLabel,
      makeMsg(
        "assistant",
        `Available 30-minute trial slots on ${dateIso} (${visitorTimezone}):`,
        { options: [...timeLabels, "Choose Another Date"] }
      )
    );
  }

  function handleTimeSelected(timeStr, userLabel) {
    const slot = slotsForSelectedDate.find(
      (s) => String(s.start_time).slice(0, 5) === String(timeStr).slice(0, 5)
    );
    if (!slot) return;

    setSelectedSlot(slot);
    setShowCalendar(false);
    setConversationState(STATES.CONFIRM_TRIAL_DETAILS);

    const course = selectedCourse || catalogCourses[0];
    const batch = selectedBatch || "Group (5-10)";
    const detailsText = [
      "Please review your trial booking details:",
      `Student Name: ${visitorName || "Guest Learner"}`,
      `Course: ${course.title}`,
      `Batch Format: ${batch}`,
      `Date: ${selectedDate}`,
      `Time: ${timeStr} (${visitorTimezone})`,
      `Trainer: ${slot.trainer_name || "Assigned HikeAxis Trainer"}`,
      "Duration: 30 minutes",
    ].join("\n");

    appendTurn(
      userLabel,
      makeMsg("assistant", detailsText, {
        options: ["Confirm Booking", "Change Date/Time", "Cancel"],
      })
    );
  }

  async function finalizeTrialBooking(userLabel) {
    const course = selectedCourse || catalogCourses[0];
    const batch = selectedBatch || "Group (5-10)";
    const dateVal = selectedDate || selectedSlot?.slot_date;
    const timeVal = selectedSlot ? String(selectedSlot.start_time).slice(0, 5) : "";

    if (!dateVal || !timeVal) return;

    setLoading(true);
    try {
      let slotReserved = true;
      if (selectedSlot?.id) {
        const { data: updated } = await supabase
          .from("trainer_trial_slots")
          .update({ status: "booked" })
          .eq("id", selectedSlot.id)
          .eq("status", "open")
          .select("id")
          .maybeSingle();
        slotReserved = Boolean(updated);
      }

      if (!slotReserved) {
        setConversationState(STATES.SELECT_TRIAL_DATE);
        appendTurn(
          userLabel,
          makeMsg(
            "assistant",
            "That time slot was just booked by someone else. Please pick another available date.",
            { options: availableDates.length > 0 ? availableDates : ["Talk to a Consultant"] }
          )
        );
        await loadLiveCalendarSlots(course);
        return;
      }

      const refCode = `HA-${Math.floor(100000 + Math.random() * 900000)}`;
      const courseRowRes = await supabase
        .from("courses")
        .select("id")
        .eq("slug", course.slug)
        .maybeSingle();

      const { error } = await supabase.from("trial_bookings").insert({
        booking_id: refCode,
        slot_id: selectedSlot?.id || null,
        trainer_id: selectedSlot?.trainer_id || null,
        trainer_name: selectedSlot?.trainer_name || "HikeAxis Trainer",
        visitor_name: visitorName || null,
        course_id: courseRowRes.data?.id || null,
        course_title: course.title,
        batch_type: batch,
        trial_date: dateVal,
        trial_time: timeVal,
        timezone: visitorTimezone,
        booking_status: "Confirmed",
      });

      if (error) {
        if (selectedSlot?.id) {
          await supabase.from("trainer_trial_slots").update({ status: "open" }).eq("id", selectedSlot.id);
        }
        throw error;
      }

      setBookingRef(refCode);
      setTrialBookingStatus("confirmed");
      setConversationState(STATES.BOOKING_SUCCESS);

      appendTurn(
        userLabel,
        makeMsg(
          "assistant",
          [
            "Your free 30-minute trial has been successfully booked! You will receive a confirmation message with your session details.",
            `Booking Reference: ${refCode}`,
            `Course Name: ${course.title}`,
            `Date and Time: ${dateVal} at ${timeVal} (${visitorTimezone})`,
            `Trainer Name: ${selectedSlot?.trainer_name || "Assigned HikeAxis Trainer"}`,
          ].join("\n"),
          {
            options: ["Visit Course Page", "Explore All Courses", "Start New Conversation"],
            courseCard: { title: course.title, duration: course.duration, url: course.url },
          }
        )
      );
    } catch {
      appendTurn(
        userLabel,
        makeMsg(
          "assistant",
          "Could not save your booking right now. Please try again or speak with our consultant.",
          { options: ["Confirm Booking", "Change Date/Time", "Talk to a Consultant"] }
        )
      );
    } finally {
      setLoading(false);
    }
  }

  async function saveConsultantLead(phoneVal, userLabel) {
    setLoading(true);
    try {
      const { error } = await supabase.from("consultant_leads").insert({
        visitor_name: visitorName || null,
        phone: String(phoneVal).trim(),
        course_interest: selectedCourse?.title || null,
        background: background || null,
        consent_given: true,
      });
      if (error) throw error;

      setAwaitingConsultantPhone(false);
      setAwaitingConsultantConsent(false);
      setPendingConsultantPhone("");
      appendTurn(
        userLabel,
        makeMsg(
          "assistant",
          `Thank you${visitorName ? `, ${visitorName}` : ""}! Your details have been shared with our team. Our consultant will contact you.`,
          { options: ["Explore All Courses", "Book Free Trial"] }
        )
      );
    } catch {
      appendTurn(
        userLabel,
        makeMsg(
          "assistant",
          "Unable to submit your request right now. Please try again.",
          { options: ["Yes, Share My Details", "No, Continue with AI"] }
        )
      );
    } finally {
      setLoading(false);
    }
  }

  const handleReset = useCallback(() => {
    try {
      sessionStorage.removeItem(STORAGE_KEY);
    } catch {
      // Ignore storage errors
    }
    setSessionId(`sess-${Math.random().toString(36).slice(2, 12)}`);
    setConversationState(STATES.WELCOME);
    setVisitorName("");
    setAwaitingNameInput(false);
    setBackground("");
    setLearningGoal("");
    setSelectedCourse(null);
    setSelectedBatch("");
    setTrialAskedForCourse(false);
    setShowCalendar(false);
    setOpenSlots([]);
    setSelectedDate("");
    setSelectedSlot(null);
    setBookingRef("");
    setTrialBookingStatus("none");
    setAwaitingConsultantPhone(false);
    setPendingConsultantPhone("");
    setAwaitingConsultantConsent(false);
    setMessages([createWelcomeMessage()]);
  }, []);

  async function handleAction(rawVal) {
    const val = cleanText(rawVal);
    if (!val || loading || submitLockRef.current) return;
    submitLockRef.current = true;

    try {
      if (val === "Start New Conversation") {
        handleReset();
        return;
      }

      const nameUpdateMatch = val.match(/^(?:my name is|change (?:my )?name (?:to)?|call me)\s+(.+)$/i);
      if (nameUpdateMatch) {
        const updatedName = parseNameFromInput(nameUpdateMatch[1]);
        if (updatedName) {
          setVisitorName(updatedName);
          setAwaitingNameInput(false);
          setInput("");
          appendTurn(
            val,
            makeMsg(
              "assistant",
              `Got it—I've updated your name to ${updatedName}. How would you like to continue?`,
              {
                options: selectedCourse
                  ? ["Book Free Trial", "View Course Details", "Explore All Courses"]
                  : BACKGROUND_OPTIONS,
              }
            )
          );
          return;
        }
      }

      if (val === "Enter Name") {
        setAwaitingNameInput(true);
        setConversationState(STATES.COLLECT_NAME);
        appendTurn(val, makeMsg("assistant", "Please type your name below.", { options: ["Skip"] }));
        return;
      }

      if (val === "Skip") {
        promptBackgroundStep("", val);
        return;
      }

      if (
        awaitingNameInput ||
        (conversationState === STATES.WELCOME &&
          !visitorName &&
          !BACKGROUND_OPTIONS.includes(val) &&
          !catalogCourses.some((c) => c.title.toLowerCase() === val.toLowerCase()))
      ) {
        const parsedName = parseNameFromInput(val);
        if (parsedName) {
          setVisitorName(parsedName);
          setInput("");
          promptBackgroundStep(parsedName, val);
          return;
        }
      }

      if (val === "Change My Background") {
        setShowCalendar(false);
        setConversationState(STATES.COLLECT_BACKGROUND);
        appendTurn(
          val,
          makeMsg("assistant", "Which option best describes your current background?", {
            options: BACKGROUND_OPTIONS,
          })
        );
        return;
      }

      if (BACKGROUND_OPTIONS.includes(val)) {
        promptLearningGoalStep(val, val);
        return;
      }

      if (LEARNING_GOAL_OPTIONS.includes(val)) {
        promptCourseSelectionStep(val, val, false);
        return;
      }

      if (val === "Explore All Courses") {
        setShowCalendar(false);
        promptCourseSelectionStep(learningGoal || "", val, true);
        return;
      }

      const matchedCourseObj = catalogCourses.find(
        (c) => c.title.toLowerCase() === val.toLowerCase()
      );
      if (matchedCourseObj) {
        handleCourseChosen(matchedCourseObj.title, val);
        return;
      }

      if (BATCH_MODES.includes(val)) {
        handleBatchChosen(val, val);
        return;
      }

      const activeCourse = selectedCourse || catalogCourses[0];

      if (val === "View Course Details" || val === "Visit Course Page") {
        setOpen(false);
        navigate(activeCourse.url);
        return;
      }

      if (val === "Not Now") {
        setShowCalendar(false);
        setConversationState(STATES.NOT_INTERESTED);
        const batch = selectedBatch || "Group (5-10)";
        const fee = activeCourse.fees[batch] || activeCourse.fees["Group (5-10)"];
        appendTurn(
          val,
          makeMsg(
            "assistant",
            `No problem! Here is your summary for ${activeCourse.title} (${activeCourse.duration}, ${batch}, ${fee}). What else can I help you with?`,
            {
              options: ["Talk to a Consultant", "View Course Details", "Explore All Courses"],
              courseCard: {
                title: activeCourse.title,
                duration: activeCourse.duration,
                url: activeCourse.url,
              },
            }
          )
        );
        return;
      }

      if (val === "Book Free Trial") {
        appendTurn(
          val,
          makeMsg("assistant", `Opening available 30-minute trial dates for ${activeCourse.title}...`)
        );
        await loadLiveCalendarSlots(activeCourse);
        return;
      }

      if (val === "Change Date/Time" || val === "Choose Another Date") {
        appendTurn(
          val,
          makeMsg("assistant", `Select another available date (${visitorTimezone}):`, {
            options: availableDates,
          })
        );
        setShowCalendar(true);
        setConversationState(STATES.SELECT_TRIAL_DATE);
        return;
      }

      if (val === "Cancel") {
        setShowCalendar(false);
        setSelectedSlot(null);
        setConversationState(STATES.NOT_INTERESTED);
        appendTurn(
          val,
          makeMsg(
            "assistant",
            "Trial booking cancelled. Would you like to view the course page or talk to a consultant?",
            { options: ["View Course Details", "Talk to a Consultant", "Explore All Courses"] }
          )
        );
        return;
      }

      if (availableDates.includes(val)) {
        await handleDateSelected(val, val);
        return;
      }

      if (slotsForSelectedDate.some((s) => String(s.start_time).slice(0, 5) === val)) {
        handleTimeSelected(val, val);
        return;
      }

      if (val === "Confirm Booking") {
        await finalizeTrialBooking(val);
        return;
      }

      if (val === "Talk to a Consultant" || val === "No, Continue with AI") {
        if (val === "No, Continue with AI") {
          setAwaitingConsultantPhone(false);
          setAwaitingConsultantConsent(false);
          setConversationState(STATES.GENERAL_COURSE_QUESTIONS);
          appendTurn(
            val,
            makeMsg("assistant", "Happy to continue here! What would you like to check next?", {
              options: ["View Course Details", "Book Free Trial", "Explore All Courses"],
            })
          );
          return;
        }

        setAwaitingConsultantPhone(true);
        setAwaitingConsultantConsent(false);
        appendTurn(
          val,
          makeMsg(
            "assistant",
            `Of course! Our consultant can help you with ${activeCourse.title}.\n\nMay I have your phone number so our team can contact you?`
          )
        );
        return;
      }

      if (awaitingConsultantPhone) {
        setPendingConsultantPhone(val);
        setAwaitingConsultantPhone(false);
        setAwaitingConsultantConsent(true);
        setInput("");
        appendTurn(
          val,
          makeMsg(
            "assistant",
            "Would you like to share these details with our team so they can contact you?",
            { options: ["Yes, Share My Details", "No, Continue with AI"] }
          )
        );
        return;
      }

      if (val === "Yes, Share My Details" && awaitingConsultantConsent) {
        await saveConsultantLead(pendingConsultantPhone, val);
        return;
      }

      setConversationState(STATES.GENERAL_COURSE_QUESTIONS);
      const updated = [...messages, makeMsg("user", val)];
      setMessages(updated);
      setInput("");
      setLoading(true);

      try {
        const { data, error } = await supabase.functions.invoke("hikeaxis-agent", {
          body: {
            sessionId,
            messages: updated.map((m) => ({ role: m.role, text: m.text })),
            pageContext: { path: location.pathname },
            state: {
              conversationState,
              visitorName: visitorName || null,
              background: background || null,
              learningGoal: learningGoal || null,
              selectedCourse: activeCourse.title,
              selectedCourseSlug: activeCourse.slug,
              selectedBatch: selectedBatch || null,
              trialBookingStatus,
              bookingRef: bookingRef || null,
              timezone: visitorTimezone,
            },
          },
        });
        if (error) throw error;
        const parsed = typeof data === "string" ? JSON.parse(data) : data;
        setMessages((prev) => [
          ...prev,
          makeMsg(
            "assistant",
            cleanText(parsed?.reply || "How can I assist you with your course choice?"),
            {
              options: Array.isArray(parsed?.options) ? parsed.options.map(cleanText) : [],
              courseCard: parsed?.courseCard || null,
            }
          ),
        ]);
      } catch {
        setMessages((prev) => [
          ...prev,
          makeMsg(
            "assistant",
            "Would you like to explore courses, book a free trial, or speak with a consultant?",
            { options: ["Explore All Courses", "Book Free Trial", "Talk to a Consultant"] }
          ),
        ]);
      } finally {
        setLoading(false);
      }
    } finally {
      submitLockRef.current = false;
    }
  }

  const lastAssistant = [...messages].reverse().find((m) => m.role === "assistant");
  const optionsToRender =
    !loading && Array.isArray(lastAssistant?.options)
      ? Array.from(new Set(lastAssistant.options.filter(Boolean)))
      : [];

  return (
    <div className="fixed bottom-4 right-4 sm:bottom-6 sm:right-6 z-50 flex flex-col items-end">
      {open && (
        <div className="mb-3 w-[calc(100vw-2rem)] sm:w-[25rem] max-h-[84dvh] flex flex-col rounded-2xl border border-slate-200 bg-white shadow-2xl overflow-hidden">
          <div className="flex items-center justify-between bg-slate-900 px-4 py-3 text-white shrink-0">
            <div className="flex items-center gap-2.5 min-w-0">
              <span className="h-2.5 w-2.5 shrink-0 rounded-full bg-emerald-400" />
              <div className="truncate">
                <p className="text-sm font-bold truncate">HikeAxis AI Mentor</p>
                <p className="text-[11px] text-slate-300 truncate">
                  {visitorName ? `${visitorName} • ${visitorTimezone}` : visitorTimezone}
                </p>
              </div>
            </div>
            <div className="flex items-center gap-1.5 shrink-0">
              <button
                type="button"
                onClick={handleReset}
                className="rounded-md px-2 py-1 text-[11px] text-slate-300 hover:bg-slate-800 hover:text-white"
              >
                Start New Conversation
              </button>
              <button
                type="button"
                onClick={() => setOpen(false)}
                aria-label="Close AI Mentor"
                className="rounded-md px-2 py-1 text-sm text-slate-300 hover:bg-slate-800 hover:text-white"
              >
                ×
              </button>
            </div>
          </div>

          <div className="flex-1 min-h-[16rem] max-h-[27rem] overflow-y-auto p-3.5 space-y-2.5 text-sm bg-slate-50/60">
            {messages.map((m) => (
              <div key={m.id} className="space-y-2">
                <div
                  className={
                    m.role === "user"
                      ? "ml-8 rounded-2xl rounded-br-sm bg-slate-900 px-3.5 py-2.5 text-white whitespace-pre-line break-words"
                      : "mr-3 rounded-2xl rounded-bl-sm bg-white border border-slate-200 px-3.5 py-2.5 text-slate-800 whitespace-pre-line break-words"
                  }
                >
                  {cleanText(m.text)}
                </div>

                {m.role === "assistant" && m.courseCard && (
                  <div className="mr-3 rounded-xl border border-slate-200 bg-white p-3">
                    <div className="flex items-center justify-between gap-2">
                      <p className="text-xs font-bold text-slate-900">{m.courseCard.title}</p>
                      <span className="text-[11px] text-slate-500 shrink-0">
                        {m.courseCard.duration}
                      </span>
                    </div>
                    <button
                      type="button"
                      onClick={() => {
                        setOpen(false);
                        navigate(m.courseCard.url);
                      }}
                      className="mt-2 inline-flex items-center rounded-lg bg-slate-900 px-3 py-1.5 text-xs font-medium text-white hover:bg-slate-800"
                    >
                      Visit Course Page
                    </button>
                  </div>
                )}
              </div>
            ))}

            {showCalendar && (
              <div className="rounded-xl border border-slate-200 bg-white p-3 space-y-2.5">
                <div className="flex items-center justify-between">
                  <span className="text-xs font-bold text-slate-900">
                    Trial Calendar ({visitorTimezone})
                  </span>
                  <span className="text-[11px] text-slate-500">
                    {availableDates.length} available date(s)
                  </span>
                </div>
                {availableDates.length === 0 ? (
                  <p className="text-xs text-slate-600">
                    No open trial dates available right now. Please select &quot;Talk to a Consultant&quot;.
                  </p>
                ) : (
                  <div className="flex flex-wrap gap-2">
                    {availableDates.map((d) => (
                      <button
                        key={d}
                        type="button"
                        disabled={loading}
                        onClick={() => handleAction(d)}
                        className={`rounded-lg border px-2.5 py-1 text-xs font-medium disabled:opacity-50 ${
                          selectedDate === d
                            ? "border-slate-900 bg-slate-900 text-white"
                            : "border-emerald-300 bg-emerald-50 text-emerald-900 hover:bg-emerald-100"
                        }`}
                      >
                        {d}
                      </button>
                    ))}
                  </div>
                )}
              </div>
            )}

            {optionsToRender.length > 0 && (
              <div className="flex flex-wrap gap-2 pt-1" role="group" aria-label="Response options">
                {optionsToRender.map((opt) => (
                  <div key={opt} className="inline-flex">
                    <button
                      type="button"
                      disabled={loading}
                      onClick={() => handleAction(opt)}
                      className="inline-flex items-center rounded-full border border-slate-300 bg-white px-3.5 py-1.5 text-left text-xs font-medium text-slate-800 hover:border-slate-900 hover:bg-slate-900 hover:text-white disabled:opacity-50 transition-colors"
                    >
                      {opt}
                    </button>
                  </div>
                ))}
              </div>
            )}

            {loading && (
              <div className="mr-8 rounded-2xl rounded-bl-sm bg-white border border-slate-200 px-3.5 py-2 text-xs text-slate-500">
                Checking availability...
              </div>
            )}

            <div ref={bottomRef} />
          </div>

          <form
            onSubmit={(e) => {
              e.preventDefault();
              handleAction(input);
            }}
            className="border-t border-slate-200 bg-white p-2.5 flex items-center gap-2 shrink-0"
          >
            <input
              ref={inputRef}
              value={input}
              onChange={(e) => setInput(e.target.value)}
              placeholder="Type your reply..."
              className="flex-1 min-w-0 rounded-xl border border-slate-300 px-3 py-2 text-xs sm:text-sm focus:border-slate-900 focus:outline-none"
            />
            <button
              type="submit"
              disabled={loading || !input.trim()}
              className="rounded-xl bg-slate-900 px-3.5 py-2 text-xs sm:text-sm font-semibold text-white hover:bg-slate-800 disabled:opacity-50 shrink-0"
            >
              Send
            </button>
          </form>
        </div>
      )}

      <button
        type="button"
        onClick={() => setOpen((prev) => !prev)}
        aria-label="Open HikeAxis AI Mentor"
        title="HikeAxis AI Mentor"
        className="relative flex h-13 w-13 sm:h-14 sm:w-14 items-center justify-center rounded-full bg-slate-900 text-white shadow-xl hover:bg-slate-800 transition-transform hover:scale-105"
      >
        <span className="absolute top-0.5 right-0.5 h-3 w-3 rounded-full bg-emerald-400 ring-2 ring-white" />
        <svg
          xmlns="http://www.w3.org/2000/svg"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth="1.9"
          strokeLinecap="round"
          strokeLinejoin="round"
          className="h-7 w-7"
        >
          <path d="M12 8V4H8" />
          <rect width="16" height="12" x="4" y="8" rx="2" />
          <path d="M2 14h2" />
          <path d="M20 14h2" />
          <path d="M15 13v2" />
          <path d="M9 13v2" />
        </svg>
      </button>
    </div>
  );
}