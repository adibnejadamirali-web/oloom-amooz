// ============================================================================
// OloomAmooz (علوم‌آموز) — Secure Server-Side AI Tutor Edge Function
// Keeps API keys strictly on the server (never inside the Android APK).
// Deploy with: supabase functions deploy ai-tutor
// Required secrets: GEMINI_API_KEY (or OPENAI_API_KEY)
// ============================================================================

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

interface RequestBody {
  message?: string;
  gradeId?: number;
  language?: "fa" | "en";
  chapterTitle?: string;
  history?: Array<{ role: "user" | "assistant"; content: string }>;
}

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseAnonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const authHeader = req.headers.get("Authorization");

    if (!authHeader) {
      return jsonResponse({ error: "Missing authorization header" }, 401);
    }

    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const { data: userData, error: userErr } = await supabase.auth.getUser();
    if (userErr || !userData.user) {
      return jsonResponse({ error: "Unauthorized user" }, 401);
    }

    const body = (await req.json()) as RequestBody;
    const message = (body.message ?? "").trim();
    if (!message || message.length > 2000) {
      return jsonResponse({ error: "Invalid message length (1..2000 chars)." }, 400);
    }

    const gradeId = Math.min(9, Math.max(1, Number(body.gradeId ?? 7)));
    const language = body.language === "en" ? "en" : "fa";
    const chapterContext = body.chapterTitle ? `Current chapter: ${body.chapterTitle}.` : "";

    const systemPrompt =
      language === "fa"
        ? `تو «دستیار هوشمند علوم‌آموز» هستی، یک معلم صمیمی، علمی و دقیق برای دانش‌آموز پایه ${gradeId} در درس علوم تجربی. ${chapterContext} به زبان فارسی ساده، مرحله‌به‌مرحله، تشویق‌کننده و مطابق با سطح علمی پایه ${gradeId} پاسخ بده. از ارائه مطالب خطرناک آزمایشگاهی خودداری کن، اگر چیزی خارج از درس علوم است مؤدبانه هدایت کن و هرگز اطلاعات شخصی دانش‌آموز را نخواه.`
        : `You are the OloomAmooz AI Science Tutor, a friendly, accurate science teacher for a Grade ${gradeId} student. ${chapterContext} Answer clearly, step-by-step, age-appropriately, safely, and encouragingly. Avoid unsafe experiment instructions and never ask for personal data.`;

    const geminiKey = Deno.env.get("GEMINI_API_KEY");
    const openAiKey = Deno.env.get("OPENAI_API_KEY");

    if (geminiKey) {
      const contents = [
        ...(body.history ?? []).slice(-8).map((h) => ({
          role: h.role === "assistant" ? "model" : "user",
          parts: [{ text: h.content }],
        })),
        { role: "user", parts: [{ text: message }] },
      ];

      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${encodeURIComponent(geminiKey)}`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: systemPrompt }] },
            contents,
            generationConfig: { temperature: 0.5, maxOutputTokens: 1024 },
          }),
        }
      );

      if (!res.ok) {
        const errText = await res.text();
        console.error("Gemini API error:", errText);
        return jsonResponse({ error: "AI upstream error" }, 502);
      }

      const data = await res.json();
      const reply =
        data?.candidates?.[0]?.content?.parts?.[0]?.text ??
        (language === "fa"
          ? "متأسفم، پاسخی دریافت نشد. لطفاً دوباره تلاش کن."
          : "Sorry, no response was generated. Please try again.");

      return jsonResponse({ reply, provider: "gemini" }, 200);
    }

    if (openAiKey) {
      const messages = [
        { role: "system", content: systemPrompt },
        ...(body.history ?? []).slice(-8),
        { role: "user", content: message },
      ];

      const res = await fetch("https://api.openai.com/v1/chat/completions", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${openAiKey}`,
        },
        body: JSON.stringify({
          model: "gpt-4o-mini",
          messages,
          temperature: 0.5,
          max_tokens: 900,
        }),
      });

      if (!res.ok) {
        const errText = await res.text();
        console.error("OpenAI API error:", errText);
        return jsonResponse({ error: "AI upstream error" }, 502);
      }

      const data = await res.json();
      const reply = data?.choices?.[0]?.message?.content ?? "";
      return jsonResponse({ reply, provider: "openai" }, 200);
    }

    return jsonResponse(
      {
        error: "AI_KEY_NOT_CONFIGURED",
        message: "Configure GEMINI_API_KEY or OPENAI_API_KEY in Supabase Edge Function secrets.",
      },
      503
    );
  } catch (err) {
    console.error("ai-tutor error:", err);
    return jsonResponse({ error: "Internal server error" }, 500);
  }
});

function jsonResponse(payload: unknown, status: number): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
