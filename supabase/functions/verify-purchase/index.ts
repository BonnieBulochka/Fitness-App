// Checks an AI subscription purchase with Apple or Google and switches the
// account's premium on (or off when it has expired). The app can't set
// premium itself; only this function can.
//
// POST { platform: "ios" | "android", productId, verificationData }
//   iOS: the signed StoreKit 2 transaction (JWS); checked against Apple's
//        root certificate, no secret needed.
//   Android: the purchase token; checked with the Google Play Developer API.
// POST { refresh: true }  → re-checks the stored subscriptions (renewals,
//   expiry) and returns the current status.
// Answer: { premium: boolean, expiresAt: string | null,
//          store: "apple" | "google" | null }  (where the latest subscription was bought)
//
// Deploy: `supabase functions deploy verify-purchase`, or Dashboard → Edge
// Functions → Deploy a new function → Via editor, name "verify-purchase".
// Secrets (Edge Functions → Secrets):
//   GOOGLE_SERVICE_ACCOUNT_JSON  required for Android: the JSON key of a
//     Google Cloud service account that Play Console has given
//     "View financial data" access to.
import { createClient } from "npm:@supabase/supabase-js@2.49.4";
import * as x509 from "npm:@peculiar/x509@1.12.3";

const PRODUCT_ID = "bonnifit_ai_monthly";
const IOS_BUNDLE_ID = "com.befit.fitnessApp";
const ANDROID_PACKAGE = "com.fitnessapp.fitness_app";
// SHA-256 of "Apple Root CA - G3", which signs App Store transactions.
const APPLE_ROOT_G3_SHA256 = "63343abfb89a6a03ebb57e9b3f5fa7be7c4f5c756f3017b3a8c488c3653e9179";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};
const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });

const enc = new TextEncoder();
const dec = new TextDecoder();
const b64urlToBytes = (s: string) => {
  const b = atob(s.replace(/-/g, "+").replace(/_/g, "/").padEnd(Math.ceil(s.length / 4) * 4, "="));
  return Uint8Array.from(b, (c) => c.charCodeAt(0));
};
const bytesToB64url = (b: ArrayBuffer | Uint8Array) =>
  btoa(String.fromCharCode(...new Uint8Array(b))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
const hex = (b: ArrayBuffer) => [...new Uint8Array(b)].map((x) => x.toString(16).padStart(2, "0")).join("");

class Rejected extends Error {}

// ------------------------------------------------------------------- Apple
// deno-lint-ignore no-explicit-any
async function verifyAppleTransaction(jws: string): Promise<any> {
  try {
    return await verifyAppleTransactionUnchecked(jws);
  } catch (e) {
    // Malformed input (bad base64, JSON or certificate) is a rejection too.
    throw e instanceof Rejected ? e : new Rejected("Not a valid App Store signature.");
  }
}

// deno-lint-ignore no-explicit-any
async function verifyAppleTransactionUnchecked(jws: string): Promise<any> {
  const parts = jws.split(".");
  if (parts.length !== 3) throw new Rejected("Not a signed App Store transaction.");
  const [h, p, s] = parts;
  const header = JSON.parse(dec.decode(b64urlToBytes(h)));
  const payload = JSON.parse(dec.decode(b64urlToBytes(p)));
  if (header.alg !== "ES256" || !Array.isArray(header.x5c) || header.x5c.length !== 3) {
    throw new Rejected("Unexpected App Store signature.");
  }
  const [leaf, intermediate, root] = header.x5c.map((c: string) => new x509.X509Certificate(c));
  if (hex(await crypto.subtle.digest("SHA-256", root.rawData)) !== APPLE_ROOT_G3_SHA256) {
    throw new Rejected("The transaction is not signed by Apple.");
  }
  // Certificates are checked at the time Apple signed the transaction.
  const date = new Date(payload.signedDate ?? Date.now());
  const chainOk =
    (await leaf.verify({ publicKey: intermediate, date })) &&
    (await intermediate.verify({ publicKey: root, date })) &&
    (await root.verify({ publicKey: root, date }));
  if (!chainOk) throw new Rejected("The App Store certificate chain is not valid.");
  // Apple's markers for App Store receipt signing certificates.
  if (!leaf.getExtension("1.2.840.113635.100.6.11.1") || !intermediate.getExtension("1.2.840.113635.100.6.2.1")) {
    throw new Rejected("The transaction is not signed by the App Store.");
  }
  const key = await leaf.publicKey.export({ name: "ECDSA", namedCurve: "P-256" }, ["verify"]);
  const ok = await crypto.subtle.verify(
    { name: "ECDSA", hash: "SHA-256" },
    key,
    b64urlToBytes(s),
    enc.encode(`${h}.${p}`),
  );
  if (!ok) throw new Rejected("The App Store signature does not match.");
  if (payload.bundleId !== IOS_BUNDLE_ID) throw new Rejected("This purchase is for another app.");
  return payload;
}

// ------------------------------------------------------------------ Google
async function googleAccessToken(): Promise<string> {
  const raw = Deno.env.get("GOOGLE_SERVICE_ACCOUNT_JSON");
  if (!raw) throw new Error("Google Play purchases are not set up on the server yet.");
  const sa = JSON.parse(raw);
  const now = Math.floor(Date.now() / 1000);
  const head = bytesToB64url(enc.encode(JSON.stringify({ alg: "RS256", typ: "JWT" })));
  const claim = bytesToB64url(
    enc.encode(
      JSON.stringify({
        iss: sa.client_email,
        scope: "https://www.googleapis.com/auth/androidpublisher",
        aud: "https://oauth2.googleapis.com/token",
        iat: now,
        exp: now + 3600,
      }),
    ),
  );
  const pem = (sa.private_key as string).replace(/-----[^-]+-----/g, "").replace(/\s/g, "");
  const key = await crypto.subtle.importKey(
    "pkcs8",
    Uint8Array.from(atob(pem), (c) => c.charCodeAt(0)),
    { name: "RSASSA-PKCS1-v1_5", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign("RSASSA-PKCS1-v1_5", key, enc.encode(`${head}.${claim}`));
  const r = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: `${head}.${claim}.${bytesToB64url(sig)}`,
    }),
  });
  const t = await r.json();
  if (!t.access_token) throw new Error("Could not sign in to Google Play.");
  return t.access_token;
}

/** The expiry of a Google Play subscription, or null if it isn't valid. */
async function googleExpiry(token: string): Promise<Date | null> {
  const r = await fetch(
    `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${ANDROID_PACKAGE}` +
      `/purchases/subscriptionsv2/tokens/${encodeURIComponent(token)}`,
    { headers: { Authorization: `Bearer ${await googleAccessToken()}` } },
  );
  if (r.status === 404 || r.status === 400 || r.status === 410) throw new Rejected("Google Play doesn't know this purchase.");
  if (!r.ok) throw new Error(`Google Play could not check the purchase (${r.status}).`);
  const sub = await r.json();
  // deno-lint-ignore no-explicit-any
  const item = (sub.lineItems ?? []).find((i: any) => i.productId === PRODUCT_ID);
  if (!item) throw new Rejected("This purchase is not the AI subscription.");
  const valid = [
    "SUBSCRIPTION_STATE_ACTIVE",
    "SUBSCRIPTION_STATE_IN_GRACE_PERIOD",
    "SUBSCRIPTION_STATE_CANCELED", // cancelled, but paid until expiry
  ].includes(sub.subscriptionState);
  return valid && item.expiryTime ? new Date(item.expiryTime) : null;
}

// ------------------------------------------------------------------ server
Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const jwt = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  if (!jwt) return json({ error: "Not signed in" }, 401);
  const admin = createClient(Deno.env.get("SUPABASE_URL")!, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, {
    auth: { persistSession: false },
  });
  const { data: who, error: authError } = await admin.auth.getUser(jwt);
  if (authError || !who.user) return json({ error: "Not signed in" }, 401);
  const uid = who.user.id;

  let body: { refresh?: boolean; platform?: string; productId?: string; verificationData?: string };
  try {
    body = await req.json();
  } catch {
    return json({ error: "Bad request" }, 400);
  }

  try {
    if (!body.refresh) {
      if (body.productId !== PRODUCT_ID || !body.verificationData) throw new Rejected("Unknown product.");
      let store: "apple" | "google", originalId: string, expires: Date | null;
      if (body.platform === "ios") {
        const t = await verifyAppleTransaction(body.verificationData);
        if (t.productId !== PRODUCT_ID) throw new Rejected("This purchase is not the AI subscription.");
        store = "apple";
        originalId = String(t.originalTransactionId);
        expires = t.revocationDate || !t.expiresDate ? null : new Date(t.expiresDate);
      } else if (body.platform === "android") {
        store = "google";
        originalId = body.verificationData;
        expires = await googleExpiry(originalId);
      } else {
        throw new Rejected("Unknown platform.");
      }
      // A store subscription belongs to one account at a time: restoring it
      // on another account moves it there.
      const { data: before } = await admin
        .from("store_subscriptions")
        .select("user_id, expires_at")
        .eq("store", store)
        .eq("original_id", originalId)
        .maybeSingle();
      // Never let an older transaction shorten a newer, already stored expiry.
      if (before && before.user_id === uid && before.expires_at && expires && new Date(before.expires_at) > expires) {
        expires = new Date(before.expires_at);
      }
      const { error } = await admin.from("store_subscriptions").upsert({
        store,
        original_id: originalId,
        user_id: uid,
        product_id: PRODUCT_ID,
        expires_at: expires?.toISOString() ?? null,
        updated_at: new Date().toISOString(),
      });
      if (error) throw new Error(error.message);
      if (before && before.user_id !== uid) await settle(admin, before.user_id, false);
    }
    return json(await settle(admin, uid, true));
  } catch (e) {
    if (e instanceof Rejected) return json({ error: e.message }, 422);
    return json({ error: (e as Error).message ?? "Server error" }, 500);
  }
});

/** Works out the account's premium from its stored subscriptions (asking
 * Google again for ones that look expired) and saves it on the profile. */
// deno-lint-ignore no-explicit-any
async function settle(admin: any, uid: string, recheckGoogle: boolean) {
  const { data: subs } = await admin
    .from("store_subscriptions")
    .select("store, original_id, expires_at")
    .eq("user_id", uid);
  const now = new Date();
  let best: Date | null = null;
  let bestStore: string | null = null;
  for (const s of subs ?? []) {
    let exp: Date | null = s.expires_at ? new Date(s.expires_at) : null;
    if (recheckGoogle && s.store === "google" && (!exp || exp <= now)) {
      try {
        exp = await googleExpiry(s.original_id);
        await admin
          .from("store_subscriptions")
          .update({ expires_at: exp?.toISOString() ?? null, updated_at: now.toISOString() })
          .eq("store", "google")
          .eq("original_id", s.original_id);
      } catch (_) {
        // keep what we had
      }
    }
    if (exp && (!best || exp > best)) {
      best = exp;
      bestStore = s.store;
    }
  }
  const premium = !!best && best > now;
  await admin
    .from("profiles")
    .update({ premium, premium_until: best?.toISOString() ?? null })
    .eq("id", uid);
  return { premium, expiresAt: best?.toISOString() ?? null, store: bestStore };
}
