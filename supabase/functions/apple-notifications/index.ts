// App Store Server Notifications v2: Apple calls this on every renewal,
// expiry, billing problem, refund or revocation of the AI subscription, so
// the account's premium stays right even when the user no longer opens the
// app on an iPhone (for example after moving to Android).
//
// Apple POSTs { signedPayload }, a JWS signed with the same certificate chain
// as StoreKit transactions; it is verified against Apple's root certificate,
// so no secret is needed. Unknown or unsigned requests change nothing.
//
// Deploy: Dashboard → Edge Functions → Deploy a new function → Via editor,
// name "apple-notifications", paste this file, and turn OFF "Verify JWT"
// (Apple does not send a Supabase token). Or
// `supabase functions deploy apple-notifications --no-verify-jwt`.
// Then App Store Connect → the app → App Information → App Store Server
// Notifications: Production and Sandbox URL
//   https://<project>.supabase.co/functions/v1/apple-notifications
// Version 2.
//
// The JWS check is the same as in verify-purchase/index.ts; keep the two
// in step.
import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import * as x509 from "npm:@peculiar/x509@1.12.3";

const PRODUCT_ID = "bonnifit_ai_monthly";
const IOS_BUNDLE_ID = "com.befit.fitnessApp";
// SHA-256 of "Apple Root CA - G3".
const APPLE_ROOT_G3_SHA256 = "63343abfb89a6a03ebb57e9b3f5fa7be7c4f5c756f3017b3a8c488c3653e9179";

const enc = new TextEncoder();
const dec = new TextDecoder();
const b64urlToBytes = (s: string) => {
  const b = atob(s.replace(/-/g, "+").replace(/_/g, "/").padEnd(Math.ceil(s.length / 4) * 4, "="));
  return Uint8Array.from(b, (c) => c.charCodeAt(0));
};
const hex = (b: ArrayBuffer) => [...new Uint8Array(b)].map((x) => x.toString(16).padStart(2, "0")).join("");

class Rejected extends Error {}

/** The payload of a JWS signed by the App Store, or Rejected. */
// deno-lint-ignore no-explicit-any
async function verifyAppleJws(jws: string): Promise<any> {
  try {
    return await verifyAppleJwsUnchecked(jws);
  } catch (e) {
    // Malformed input (bad base64, JSON or certificate) is a rejection too.
    throw e instanceof Rejected ? e : new Rejected("Not a valid App Store signature.");
  }
}

// deno-lint-ignore no-explicit-any
async function verifyAppleJwsUnchecked(jws: string): Promise<any> {
  const parts = jws.split(".");
  if (parts.length !== 3) throw new Rejected("Not a signed App Store message.");
  const [h, p, s] = parts;
  const header = JSON.parse(dec.decode(b64urlToBytes(h)));
  const payload = JSON.parse(dec.decode(b64urlToBytes(p)));
  if (header.alg !== "ES256" || !Array.isArray(header.x5c) || header.x5c.length !== 3) {
    throw new Rejected("Unexpected App Store signature.");
  }
  const [leaf, intermediate, root] = header.x5c.map((c: string) => new x509.X509Certificate(c));
  if (hex(await crypto.subtle.digest("SHA-256", root.rawData)) !== APPLE_ROOT_G3_SHA256) {
    throw new Rejected("Not signed by Apple.");
  }
  const date = new Date(payload.signedDate ?? Date.now());
  const chainOk =
    (await leaf.verify({ publicKey: intermediate, date })) &&
    (await intermediate.verify({ publicKey: root, date })) &&
    (await root.verify({ publicKey: root, date }));
  if (!chainOk) throw new Rejected("The App Store certificate chain is not valid.");
  if (!leaf.getExtension("1.2.840.113635.100.6.11.1") || !intermediate.getExtension("1.2.840.113635.100.6.2.1")) {
    throw new Rejected("Not signed by the App Store.");
  }
  const key = await leaf.publicKey.export({ name: "ECDSA", namedCurve: "P-256" }, ["verify"]);
  const ok = await crypto.subtle.verify({ name: "ECDSA", hash: "SHA-256" }, key, b64urlToBytes(s), enc.encode(`${h}.${p}`));
  if (!ok) throw new Rejected("The App Store signature does not match.");
  return payload;
}

const reply = (status: number, text: string) => new Response(text, { status });

Deno.serve(async (req) => {
  if (req.method !== "POST") return reply(405, "Method not allowed");
  let signedPayload: string;
  try {
    signedPayload = (await req.json()).signedPayload;
  } catch {
    return reply(400, "Bad request");
  }
  if (typeof signedPayload !== "string") return reply(400, "Bad request");

  try {
    const note = await verifyAppleJws(signedPayload);
    // TEST notifications (sent from App Store Connect) only check the URL.
    if (note.notificationType === "TEST") return reply(200, "ok");
    const data = note.data ?? {};
    if (data.bundleId !== IOS_BUNDLE_ID || typeof data.signedTransactionInfo !== "string") {
      return reply(200, "ignored"); // another app, or nothing about a transaction
    }
    const t = await verifyAppleJws(data.signedTransactionInfo);
    if (t.productId !== PRODUCT_ID || t.bundleId !== IOS_BUNDLE_ID) return reply(200, "ignored");

    const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
      auth: { persistSession: false },
    });
    const originalId = String(t.originalTransactionId);
    const { data: row } = await admin
      .from("store_subscriptions")
      .select("user_id, expires_at")
      .eq("store", "apple")
      .eq("original_id", originalId)
      .maybeSingle();
    // Not linked to an account yet: the app links it with verify-purchase
    // when the purchase (or a restore) reaches it.
    if (!row) return reply(200, "unknown subscription");

    const revoked = !!t.revocationDate || note.notificationType === "REFUND" || note.notificationType === "REVOKE";
    let expires: Date | null = revoked || !t.expiresDate ? null : new Date(t.expiresDate);
    // Notifications can arrive out of order: an older one never shortens a
    // newer expiry, except a refund or revocation.
    if (!revoked && expires && row.expires_at && new Date(row.expires_at) > expires) expires = new Date(row.expires_at);

    const now = new Date();
    const { error } = await admin
      .from("store_subscriptions")
      .update({ expires_at: expires?.toISOString() ?? null, updated_at: now.toISOString() })
      .eq("store", "apple")
      .eq("original_id", originalId);
    if (error) throw new Error(error.message);

    // The account's premium from all its subscriptions (Apple and Google).
    const { data: subs } = await admin.from("store_subscriptions").select("expires_at").eq("user_id", row.user_id);
    let best: Date | null = null;
    for (const s of subs ?? []) {
      const e = s.expires_at ? new Date(s.expires_at) : null;
      if (e && (!best || e > best)) best = e;
    }
    await admin
      .from("profiles")
      .update({ premium: !!best && best > now, premium_until: best?.toISOString() ?? null })
      .eq("id", row.user_id);
    return reply(200, "ok");
  } catch (e) {
    // Not from Apple: changes nothing. A server error is 500, so Apple
    // retries later.
    if (e instanceof Rejected) return reply(400, "rejected");
    return reply(500, "error");
  }
});
