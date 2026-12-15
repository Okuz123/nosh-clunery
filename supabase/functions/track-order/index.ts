import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return new Response(JSON.stringify({ error: "Method not allowed" }), { status: 405, headers: corsHeaders });
  try {
    const body = await req.json();
    const orderNumber = Number(body?.orderNumber);
    const trackingCode = String(body?.trackingCode ?? "").trim().toUpperCase();
    if (!Number.isSafeInteger(orderNumber) || orderNumber < 1 || !/^[A-F0-9]{12}$/.test(trackingCode)) {
      return new Response(JSON.stringify({ error: "Enter a valid order number and 12-character tracking code." }), { status: 400, headers: corsHeaders });
    }
    const url = Deno.env.get("SUPABASE_URL");
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
    if (!url || !serviceKey) return new Response(JSON.stringify({ error: "Tracking service is not configured." }), { status: 500, headers: corsHeaders });
    const admin = createClient(url, serviceKey, { auth: { persistSession: false, autoRefreshToken: false } });
    const { data, error } = await admin.from("orders").select("order_number,status,order_type,created_at,updated_at,total_amount").eq("order_number", orderNumber).eq("tracking_code", trackingCode).maybeSingle();
    if (error) return new Response(JSON.stringify({ error: "Unable to check order status right now." }), { status: 500, headers: corsHeaders });
    if (!data) return new Response(JSON.stringify({ error: "No matching order was found. Check both details and try again." }), { status: 404, headers: corsHeaders });
    return new Response(JSON.stringify({ order: data }), { status: 200, headers: corsHeaders });
  } catch {
    return new Response(JSON.stringify({ error: "Invalid request." }), { status: 400, headers: corsHeaders });
  }
});