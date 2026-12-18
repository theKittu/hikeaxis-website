import { serve } from "https://deno.land/std@0.177.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { name, email, phone, course, trainingPreference, message } = await req.json();

    if (!name || !email) {
      return new Response(JSON.stringify({ error: "Name and email are required." }), {
        status: 400,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const BREVO_API_KEY = Deno.env.get("BREVO_API_KEY");
    const ADMIN_EMAIL = Deno.env.get("ADMIN_EMAIL") || "hikeaxis@gmail.com";

    if (!BREVO_API_KEY) {
      throw new Error("Missing BREVO_API_KEY secret in Supabase.");
    }

    const sendEmail = async (payload: Record<string, unknown>) => {
      const res = await fetch("https://api.brevo.com/v3/smtp/email", {
        method: "POST",
        headers: {
          accept: "application/json",
          "api-key": BREVO_API_KEY,
          "content-type": "application/json",
        },
        body: JSON.stringify(payload),
      });
      if (!res.ok) {
        const errText = await res.text();
        throw new Error(`Brevo API error: ${errText}`);
      }
      return res.json();
    };

    // 1. Email to You (Admin)
    await sendEmail({
      sender: { name: "HikeAxis Website", email: ADMIN_EMAIL },
      to: [{ email: ADMIN_EMAIL, name: "HikeAxis Admin" }],
      replyTo: { email, name },
      subject: `New Enquiry: ${name}${course ? ` — ${course}` : ""}`,
      htmlContent: `
        <h2>New Website Enquiry</h2>
        <p><strong>Name:</strong> ${name}</p>
        <p><strong>Email:</strong> ${email}</p>
        <p><strong>Phone:</strong> ${phone || "Not provided"}</p>
        <p><strong>Course:</strong> ${course || "General Enquiry"}</p>
        <p><strong>Training Preference:</strong> ${trainingPreference || "Undecided"}</p>
        <p><strong>Message:</strong><br/>${message || "No message"}</p>
      `,
    });

    // 2. Confirmation Email to the Visitor
    await sendEmail({
      sender: { name: "HikeAxis", email: ADMIN_EMAIL },
      to: [{ email, name }],
      subject: "We received your enquiry — HikeAxis",
      htmlContent: `
        <p>Hi ${name},</p>
        <p>Thank you for reaching out to <strong>HikeAxis</strong>${course ? ` regarding <strong>${course}</strong>` : ""}.</p>
        <p>We have received your enquiry and our team will get back to you shortly.</p>
        <br/>
        <p>Best regards,<br/><strong>HikeAxis Team</strong><br/>Learn. Build. Grow.</p>
      `,
    });

    return new Response(JSON.stringify({ success: true }), {
      status: 200,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: (err as Error).message }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});
