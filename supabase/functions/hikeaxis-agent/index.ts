import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const APPROVED_COURSES = [
  {
    title: "IT Project Management – Professional",
    duration: "10–12 Weeks",
    url: "/courses/it-project-management-professional",
    summary:
      "End-to-end SDLC delivery, Agile and Scrum execution, project planning, stakeholder management, and practical project documentation.",
    syllabus: [
      "Project Management Fundamentals & SDLC",
      "Agile Methodology & Scrum Framework",
      "Project Planning, Scheduling & Risk/Change Management",
      "Jira, Confluence, Trello, Asana, Monday.com & MS Project",
      "RAID Logs, Stakeholder Alignment, AWS, DevOps & AI Concepts for PM",
    ],
    fees: {
      "Group (5-10)": "₹6,999",
      "Group (2-4)": "₹9,999",
      "One-to-One": "₹14,999",
    },
  },
  {
    title: "Jira & Confluence",
    duration: "3–4 Weeks",
    url: "/courses/jira-and-confluence",
    summary:
      "Hands-on Jira project configuration, Scrum and Kanban boards, sprint workflows, issue tracking, and Confluence team documentation.",
    syllabus: [
      "Jira Fundamentals & Project Setup",
      "Scrum & Kanban Boards, Backlogs & Sprint Planning",
      "Workflows, Issue Types, Permissions & Tracking",
      "Confluence Spaces, Pages, Templates & Team Collaboration",
    ],
    fees: {
      "Group (5-10)": "₹4,999",
      "Group (2-4)": "₹6,999",
      "One-to-One": "₹11,999",
    },
  },
  {
    title: "Frontend Development",
    duration: "8 Weeks",
    url: "/courses/frontend-development",
    summary:
      "Modern responsive interfaces using HTML, CSS, JavaScript, and React with practical component-driven builds.",
    syllabus: [
      "Semantic HTML5 & Modern CSS3 / Responsive Layouts",
      "JavaScript Fundamentals & DOM Manipulation",
      "React Components, State, Props & Routing",
      "Practical Frontend Web Application Projects",
    ],
    fees: {
      "Group (5-10)": "₹4,999",
      "Group (2-4)": "₹6,999",
      "One-to-One": "₹14,999",
    },
  },
  {
    title: "Backend Development",
    duration: "8–10 Weeks",
    url: "/courses/backend-development",
    summary:
      "Server-side engineering, REST APIs, authentication, and database design with practical backend projects.",
    syllabus: [
      "Server-Side Architecture & RESTful API Design",
      "Relational & Non-Relational Database Fundamentals",
      "API Integration, Validation & Error Handling",
      "Practical Backend Service & API Projects",
    ],
    fees: {
      "Group (5-10)": "₹5,999",
      "Group (2-4)": "₹7,999",
      "One-to-One": "₹13,999",
    },
  },
  {
    title: "Java Programming",
    duration: "6–8 Weeks",
    url: "/courses/java-programming",
    summary:
      "Core Java syntax, object-oriented programming, collections, exception handling, and practical coding exercises.",
    syllabus: [
      "Java Basics, Data Types, Control Flow & Methods",
      "Object-Oriented Programming (OOP) Principles",
      "Collections Framework, Generics & Exception Handling",
      "Practical Core Java Console & Application Tasks",
    ],
    fees: {
      "Group (5-10)": "₹4,999",
      "Group (2-4)": "₹6,999",
      "One-to-One": "₹11,999",
    },
  },
  {
    title: "Data Structures & Algorithms",
    duration: "8–10 Weeks",
    url: "/courses/data-structures-and-algorithms",
    summary:
      "Problem-solving foundations across arrays, strings, recursion, trees, graphs, sorting, searching, and interview practice.",
    syllabus: [
      "Time & Space Complexity, Arrays, Strings & Recursion",
      "Stacks, Queues, Linked Lists & Hashing",
      "Trees, Heaps, Graphs & Searching/Sorting Algorithms",
      "Structured Problem-Solving & Coding Interview Practice",
    ],
    fees: {
      "Group (5-10)": "₹5,999",
      "Group (2-4)": "₹7,999",
      "One-to-One": "₹13,999",
    },
  },
];

function formatCatalogText(
  liveCourses: Array<Record<string, unknown>>,
  livePricing: Array<Record<string, unknown>>
): string {
  const byTitle = new Map<string, Record<string, string>>();

  for (const c of APPROVED_COURSES) {
    byTitle.set(c.title.toLowerCase(), { ...c.fees });
  }

  if (Array.isArray(liveCourses) && liveCourses.length > 0 && Array.isArray(livePricing)) {
    const idToTitle = new Map<string, string>();
    for (const c of liveCourses) {
      if (c.is_active === false || c.active === false) continue;
      const rawTitle = String(c.title || c.name || "").trim();
      if (!rawTitle) continue;
      idToTitle.set(String(c.id), rawTitle);
      if (!byTitle.has(rawTitle.toLowerCase())) {
        byTitle.set(rawTitle.toLowerCase(), {
          "Group (5-10)": "₹4,999",
          "Group (2-4)": "₹6,999",
          "One-to-One": "₹11,999",
        });
      }
    }

    for (const p of livePricing) {
      const courseTitle = idToTitle.get(String(p.course_id));
      if (!courseTitle) continue;
      const modeRaw = String(p.training_mode || p.mode || "").toLowerCase();
      const tier =
        modeRaw.includes("one") || modeRaw.includes("1")
          ? "One-to-One"
          : modeRaw.includes("2")
          ? "Group (2-4)"
          : "Group (5-10)";
      const amount = p.effective_price ?? p.price ?? p.amount;
      if (amount !== undefined && amount !== null && String(amount).trim() !== "") {
        const current = byTitle.get(courseTitle.toLowerCase()) || {};
        current[tier] = String(amount).startsWith("₹") ? String(amount) : `₹${amount}`;
        byTitle.set(courseTitle.toLowerCase(), current);
      }
    }
  }

  return APPROVED_COURSES.map((course) => {
    const fees = byTitle.get(course.title.toLowerCase()) || course.fees;
    return [
      `Course: ${course.title} | Duration: ${course.duration} | URL: ${course.url}`,
      `Summary: ${course.summary}`,
      `Fees: Group (5-10): ${fees["Group (5-10)"]} | Group (2-4): ${fees["Group (2-4)"]} | One-to-One: ${fees["One-to-One"]}`,
      `Syllabus: ${course.syllabus.join("; ")}`,
    ].join("\n");
  }).join("\n\n");
}

async function pickActiveGroqModel(apiKey: string): Promise<string> {
  const res = await fetch("https://api.groq.com/openai/v1/models", {
    headers: { Authorization: `Bearer ${apiKey}` },
  });
  const data = await res.json().catch(() => ({}));
  const models: Array<{ id?: string; active?: boolean }> = Array.isArray(data?.data) ? data.data : [];

  const chatModels = models
    .filter((m) => m.id && m.active !== false)
    .map((m) => m.id as string)
    .filter((id) => !/whisper|guard|tts|embed|vision-preview/i.test(id));

  const preferredOrder = [
    /llama-3\.3-70b/i,
    /llama-3\.1-70b/i,
    /llama-3\.1-8b/i,
    /llama3-70b/i,
    /qwen/i,
    /gemma/i,
    /mixtral/i,
    /llama/i,
  ];

  for (const pattern of preferredOrder) {
    const match = chatModels.find((id) => pattern.test(id));
    if (match) return match;
  }

  if (chatModels.length > 0) return chatModels[0];
  throw new Error("No active chat models found on this Groq API key.");
}

function sanitizeReplyText(text: string): string {
  return String(text || "")
    .replace(/\[\[(?:BOOK_DEMO|COUNSELLOR_HANDOVER):[\s\S]*?\]\]/g, "")
    .replace(/\[[^\]]+\]/g, "")
    .replace(/Group\s*\(\s*5\s*[-–—]\s*8\s*\)/gi, "Group (5-10)")
    .replace(/Group\s*\(\s*3\s*[-–—]\s*4\s*\)/gi, "Group (2-4)")
    .replace(/^\s*(?:[-*•]|\d+[.)])\s+.*$/gm, "")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

function extractOptionsFromModelText(text: string): string[] {
  const found: string[] = [];
  const seen = new Set<string>();

  for (const rawLine of String(text || "").split("\n")) {
    const line = rawLine.trim();
    const bracketMatch = line.match(/^\[([^\]]+)\]\s*$/);
    const listMatch = line.replace(/^[-*•]\s+/, "").match(/^(?:\d+[.)]\s+)?(.+)$/);
    const candidateRaw = bracketMatch ? bracketMatch[1].trim() : listMatch ? listMatch[1].trim() : "";
    const candidate = candidateRaw
      .replace(/Group\s*\(\s*5\s*[-–—]\s*8\s*\)/gi, "Group (5-10)")
      .replace(/Group\s*\(\s*3\s*[-–—]\s*4\s*\)/gi, "Group (2-4)");

    if (
      candidate &&
      candidate.length <= 48 &&
      !/^(course:|duration:|url:|summary:|fees:|syllabus:)/i.test(candidate) &&
      !candidate.endsWith("?") &&
      !candidate.endsWith(":") &&
      !seen.has(candidate.toLowerCase())
    ) {
      seen.add(candidate.toLowerCase());
      found.push(candidate);
    }
  }

  return found.slice(0, 6);
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const body = await req.json().catch(() => ({}));
    const messages = Array.isArray(body?.messages) ? body.messages : [];
    const pageContext =
      body?.pageContext && typeof body.pageContext === "object" ? body.pageContext : {};
    const state = body?.state && typeof body.state === "object" ? body.state : {};

    const supabaseUrl = Deno.env.get("SUPABASE_URL") || "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") || "";
    const groqApiKey = Deno.env.get("GROQ_API_KEY") || "";

    if (!groqApiKey) {
      return new Response(
        JSON.stringify({
          reply: "Our AI Learning Mentor is temporarily unavailable right now.",
          inputType: "none",
          options: ["Talk to Counsellor", "Explore Courses"],
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    let liveCourses: Array<Record<string, unknown>> = [];
    let livePricing: Array<Record<string, unknown>> = [];

    if (supabaseUrl && serviceRoleKey) {
      const sb = createClient(supabaseUrl, serviceRoleKey);
      const [{ data: cData }, { data: pData }] = await Promise.all([
        sb.from("courses").select("*"),
        sb.from("course_pricing").select("*"),
      ]);
      if (Array.isArray(cData)) liveCourses = cData;
      if (Array.isArray(pData)) livePricing = pData;
    }

    const catalogBlock = formatCatalogText(liveCourses, livePricing);

    const systemPrompt = [
      "You are the HikeAxis AI Learning Mentor, a friendly, clear, and responsive virtual education counsellor for HikeAxis—an online 1-on-1 and small-group technical training platform.",
      `Current page path: "${pageContext?.path || "/"}".`,
      `Known visitor state: ${JSON.stringify(state)}.`,
      "CRITICAL FORMATTING & UI RULES:",
      "1. NEVER output raw bracketed placeholders such as [Name], [Course Name], [View Fees], or [Button] in your text.",
      "2. NEVER repeat clickable options in your message text. When presenting choices, ask ONE short, natural question and put the clickable choices ONLY on separate lines at the end so the UI renders them as chips.",
      "3. Ask ONLY ONE question at a time. Never ask two questions in one message.",
      "4. Keep replies concise, warm, and conversational (1–3 sentences max unless presenting a course summary).",
      "5. Limit initial profile questions to AT MOST 3 questions for the visitor's background:",
      "   - Student: (1) What are you studying? [Diploma, Graduation, Post-Graduation, Other] (2) What's your technical level? [Beginner, Basic, Intermediate, Advanced] (3) What's your main goal? [Get an IT Job, Learn New Skills, Build Projects, Prepare for Interviews]",
      "   - Fresher: (1) What's your qualification? [Diploma, Bachelor's, Master's, Other] (2) What's your technical level? [Beginner, Basic, Intermediate, Advanced] (3) What's your main goal? [Get My First Job, Build Projects, Improve Skills, Prepare for Interviews]",
      "   - Working Professional (IT): (1) What's your current role? [Developer, Project Coordinator, IT Project Manager, QA / Tester, Other] (2) How much experience do you have? [Less than 1 Year, 1–3 Years, 3–5 Years, 5+ Years] (3) What do you want to learn? [IT Project Management, Jira & Confluence, Frontend Development, Backend Development, Java Programming, DSA]",
      "   - Working Professional (Non-IT): (1) What's your current field? [Banking / Finance, Sales / Marketing, HR / Administration, Operations, Other] (2) Do you have any technical knowledge? [Beginner, Basic, Some IT Experience] (3) What's your main goal? [Switch to IT, Learn Technical Skills, Explore a New Career]",
      "   - Other / Not Sure: (1) What describes your current status? [Studying, Working, Job Seeker, Exploring Options] (2) Which area interests you most? [Project Management, Web Development, Programming, Not Sure] (3) What's your main goal? [Get a Job, Learn New Skills, Career Growth]",
      "6. After the 3 questions, recommend the single best-fit course with duration and a concise summary, then offer choices: View Course Details, View Fees, Book Free Trial, Explore Other Courses, Talk to Counsellor.",
      "7. Use ONLY these training format names: Group (5-10), Group (2-4), One-to-One.",
      "8. STRICT PAYMENT PROHIBITION: NEVER ask about payment or payment status, NEVER collect payment information, NEVER display payment links or confirmation messages, and NEVER invent discounts or unverified schedules.",
      "9. When a free 30-minute trial is confirmed with name, course, date, and time/contact, append at the end:",
      '[[BOOK_DEMO:{"name":"NAME","phone":"PHONE","email":"EMAIL","course":"COURSE","mode":"group_5_10","slot":"DATE_TIME"}]]',
      "10. When a counsellor handover is confirmed after consent, append at the end:",
      '[[COUNSELLOR_HANDOVER:{"name":"NAME","phone":"PHONE","email":"EMAIL","course":"COURSE","notes":"SUMMARY"}]]',
      "Approved Course Catalog:",
      catalogBlock,
    ].join("\n");

    const openAiMessages = [
      { role: "system", content: systemPrompt },
      ...messages
        .filter((m: { text?: string }) => m && typeof m.text === "string" && m.text.trim().length > 0)
        .map((m: { role?: string; text: string }) => ({
          role: m.role === "assistant" ? "assistant" : "user",
          content: m.text.trim(),
        })),
    ];

    const selectedModel = await pickActiveGroqModel(groqApiKey);

    const res = await fetch("https://api.groq.com/openai/v1/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${groqApiKey}`,
      },
      body: JSON.stringify({
        model: selectedModel,
        messages: openAiMessages,
        temperature: 0.35,
        max_tokens: 380,
      }),
    });

    const data = await res.json().catch(() => ({}));
    if (!res.ok) {
      throw new Error(data?.error?.message || `Groq API returned HTTP ${res.status}`);
    }

    const rawContent: string = data?.choices?.[0]?.message?.content || "";
    if (!rawContent.trim()) {
      throw new Error("Empty model response.");
    }

    let demoBooked = false;
    let handoverLogged = false;

    const demoMatch = rawContent.match(/\[\[BOOK_DEMO:(\{[\s\S]*?\})\]\]/);
    if (demoMatch) {
      try {
        const booking = JSON.parse(demoMatch[1]);
        if (booking?.name && (booking?.phone || booking?.email) && supabaseUrl && serviceRoleKey) {
          const sb = createClient(supabaseUrl, serviceRoleKey);
          const { error: insertErr } = await sb.from("enquiries").insert({
            full_name: String(booking.name).trim(),
            email: String(booking.email || "").trim(),
            phone: String(booking.phone || "").trim(),
            course_interest: String(booking.course || "IT Project Management – Professional").trim(),
            preferred_mode: String(booking.mode || "group_5_10").trim(),
            notes: `Free 30-min trial | Slot: ${String(booking.slot || "TBD")}`,
          });
          if (!insertErr) demoBooked = true;
        }
      } catch {
        // Ignore malformed booking JSON
      }
    }

    const handoverMatch = rawContent.match(/\[\[COUNSELLOR_HANDOVER:(\{[\s\S]*?\})\]\]/);
    if (handoverMatch) {
      try {
        const lead = JSON.parse(handoverMatch[1]);
        if (lead?.name && (lead?.phone || lead?.email) && supabaseUrl && serviceRoleKey) {
          const sb = createClient(supabaseUrl, serviceRoleKey);
          const { error: leadErr } = await sb.from("enquiries").insert({
            full_name: String(lead.name).trim(),
            email: String(lead.email || "").trim(),
            phone: String(lead.phone || "").trim(),
            course_interest: String(lead.course || "Counsellor Support").trim(),
            preferred_mode: "counsellor_request",
            notes: `Counsellor Support: ${String(lead.notes || "Requested counsellor")}`,
          });
          if (!leadErr) handoverLogged = true;
        }
      } catch {
        // Ignore malformed handover JSON
      }
    }

    const options = extractOptionsFromModelText(rawContent);
    const cleanReply = sanitizeReplyText(rawContent);

    const matchedCourse = APPROVED_COURSES.find((c) =>
      cleanReply.toLowerCase().includes(c.title.toLowerCase())
    );

    return new Response(
      JSON.stringify({
        reply: cleanReply,
        inputType: options.length > 0 ? "none" : "text",
        options,
        courseCard: matchedCourse
          ? {
              title: matchedCourse.title,
              duration: matchedCourse.duration,
              url: matchedCourse.url,
            }
          : null,
        demoBooked,
        handoverLogged,
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err) {
    return new Response(
      JSON.stringify({
        reply: err instanceof Error ? err.message : "Unable to process your request right now.",
        inputType: "text",
        options: ["Talk to Counsellor", "Explore Courses"],
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});