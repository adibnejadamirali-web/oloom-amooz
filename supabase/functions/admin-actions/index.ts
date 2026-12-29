// ============================================================================
// OloomAmooz (علوم‌آموز) — Secure Admin Actions Edge Function
// Verifies admin_roles strictly server-side before moderation/analytics actions.
// ============================================================================

import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

serve(async (req: Request) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") ?? "";
    const authHeader = req.headers.get("Authorization");

    if (!authHeader) return json({ error: "Missing Authorization" }, 401);

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: authData, error: authErr } = await userClient.auth.getUser();
    if (authErr || !authData.user) return json({ error: "Unauthorized" }, 401);

    const adminClient = createClient(supabaseUrl, serviceRoleKey);
    const { data: roleRow } = await adminClient
      .from("admin_roles")
      .select("role")
      .eq("user_id", authData.user.id)
      .maybeSingle();

    if (!roleRow) return json({ error: "Forbidden: admin role required" }, 403);

    const body = await req.json();
    const action = body.action as string;

    if (action === "dashboard_stats") {
      const [users, chapters, books, pendingPosts, reports, quizzes] = await Promise.all([
        adminClient.from("profiles").select("id", { count: "exact", head: true }),
        adminClient.from("chapters").select("id", { count: "exact", head: true }),
        adminClient.from("science_books").select("id", { count: "exact", head: true }),
        adminClient.from("community_posts").select("id", { count: "exact", head: true }).eq("moderation_status", "pending"),
        adminClient.from("community_reports").select("id", { count: "exact", head: true }).eq("status", "open"),
        adminClient.from("quizzes").select("id", { count: "exact", head: true }),
      ]);

      return json({
        users: users.count ?? 0,
        chapters: chapters.count ?? 0,
        books: books.count ?? 0,
        pendingPosts: pendingPosts.count ?? 0,
        openReports: reports.count ?? 0,
        quizzes: quizzes.count ?? 0,
      }, 200);
    }

    if (action === "moderate_post") {
      const { postId, status, note } = body;
      if (!postId || !["approved", "rejected"].includes(status)) {
        return json({ error: "Invalid moderation payload" }, 400);
      }
      const { error } = await adminClient
        .from("community_posts")
        .update({ moderation_status: status, moderator_note: note ?? "" })
        .eq("id", postId);
      if (error) return json({ error: error.message }, 400);

      await adminClient.from("audit_logs").insert({
        actor_id: authData.user.id,
        action: `moderate_post_${status}`,
        entity_type: "community_post",
        entity_id: postId,
        metadata: { note: note ?? "" },
      });

      return json({ ok: true }, 200);
    }

    return json({ error: "Unknown action" }, 400);
  } catch (err) {
    console.error("admin-actions error:", err);
    return json({ error: "Internal server error" }, 500);
  }
});

function json(data: unknown, status: number) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
