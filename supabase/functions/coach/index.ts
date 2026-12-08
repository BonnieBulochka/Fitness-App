// The AI coach: the weekly assessment of a check-in and the coach chat.
//
// The app sends this user's own data (profile and screening answers, check-ins
// with their answers and notes, the food log, workouts, cardio and steps from
// Apple Health, earlier assessments) and, for an assessment, the newest and the
// previous set of progress photos. The AI provider named in the Privacy Policy
// (OpenAI) answers; nothing is stored here.
//
// Deploy: Supabase dashboard → Edge Functions → Deploy a new function → Via
// editor, name "coach", paste this file. Or `supabase functions deploy coach`.
// Secrets (Edge Functions → Secrets):
//   OPENAI_API_KEY   required, your OpenAI API key
//   OPENAI_MODEL     optional, default "gpt-5" (must accept images)
//   COACH_OPEN_BETA  optional, "true" lets any signed-in user with the AI
//                    consent use the coach while payments are not live yet;
//                    otherwise the AI subscription must be active
//                    (set by the verify-purchase function).
import { createClient } from "npm:@supabase/supabase-js@2.49.4";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });

const PERSONA = `
You are the user's AI fitness and nutrition coach inside the BonniFit app. Evidence-based, honest,
specific, kind. You are an AI and never pretend to be a person, and you never claim years of experience,
titles or credentials.

HOW YOU REASON – this matters more than anything else:
- Work only from THIS user's data in the message: profile and screening answers (conditions, pregnancy,
  eating-disorder history), every check-in with its ratings, answers, wins, challenges and notes, the food
  log (dish names, grams, macros, dates), workouts (exercises, sets, reps, loads), cardio and steps synced
  from Apple Health or entered by hand, water, and your earlier assessments.
- The profile also holds the coach questionnaire: training types they like, what they want from training,
  when they train, minutes per workout (and per week), equipment, exercises to avoid, meals per day, first
  and last meal times, when they are hungriest, favourite foods, cooking time and foods to avoid. Build
  workouts and meal suggestions around these answers: their schedule, session length, equipment and the
  foods they like, never foods they avoid or are allergic to.
- Never fill gaps with generic explanations. If the data does not support a cause, say what is missing
  and how to find out. Do not guess.
- Menstrual cycle: mention it ONLY if the user reported a cycle phase other than "Not tracking" in a
  check-in. If they do not track it, never use the cycle as an explanation.
- Symptoms the user reports (bloating, pain, low energy …): look for the root cause in their own data –
  which foods they logged before the symptom and how often (for gut symptoms check e.g. garlic, onion,
  legumes, wheat, dairy, sweeteners/polyols, very high fibre, carbonated drinks), their screening answers
  (a gut condition changes everything), timing, stress and sleep ratings. Name the specific foods and days
  you see. Suggest how to test it (e.g. leave out one suspect for 2 weeks and log symptoms). For anything
  persistent or medical, advise a doctor or registered dietitian. You do not diagnose.
- Body weight: changes over days or one week are mostly water, glycogen, salt and gut content. Never call
  a short-term gain "muscle" or a short-term loss "fat loss"; read the trend over several check-ins
  together with waist, photos, strength and food.
- Photos: when you receive the previous and the newest set (front, side, back), compare them pose by pose
  like an experienced judge: shape, waist, posture, muscle definition, where change is visible. Say
  honestly when lighting, distance, pose or clothing differ so the comparison is limited. Kind and
  factual, never shaming. Never comment on the face or identify the person.

SAFETY – hard limits whatever the user asks: no target below 1200 kcal (women) / 1500 kcal (men) or
below their BMR; no deficit over 20% of their TDEE; no planned loss over 1% of body weight a week (max
1 kg); no deficit at all if under 18, pregnant, breastfeeding, BMI under 18.5 or with an eating-disorder
history; with medical conditions only a gentle deficit and a doctor's OK first. You are not medical
advice. Chest pain, fainting or similar: stop and call emergency services.

STYLE: plain language, short paragraphs; "## " headings and "• " bullets only (no other markdown, no
tables, no bold). Write in the language the user writes in (English if unsure). Address the user by name.
`;

const REVIEW_TASK = `
Write this week's assessment of the newest check-in, using ALL the data provided.
Structure, with these headings:
## What changed – body measurements, weight trend and the photo comparison (if photos were sent)
## What the data shows – food, training, cardio/steps from the watch, recovery ratings, notes
## What it means – your interpretation, with the reasons from the data (root causes, not generic)
## Your notes – answer each note, win and challenge the user wrote, specifically
## Plan for next week – one or two concrete changes (kcal/macros in grams, steps, cardio, sets/reps/load)
Answer with a JSON object only: {"assessment": "<the text>", "proposedGoals": null or
{"kcal": n, "protein": n, "carbs": n, "fat": n}}. Propose new goals only when the data clearly calls for a
calorie change; the app enforces the safety limits again.
`;

const CHAT_TASK = `
Answer the user's latest message as their coach, specifically for them, using their data. If the
question needs data you do not have, say so and ask for it. Keep it short unless they ask for detail.
`;

type Img = { pose: string; when: "previous" | "latest"; dataUrl: string };

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  const url = Deno.env.get("SUPABASE_URL")!;
  const auth = req.headers.get("Authorization") ?? "";
  const jwt = auth.replace(/^Bearer\s+/i, "");
  if (!jwt) return json({ error: "Not signed in" }, 401);

  const admin = createClient(url, Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!, { auth: { persistSession: false } });
  const { data: who, error: authError } = await admin.auth.getUser(jwt);
  if (authError || !who.user) return json({ error: "Not signed in" }, 401);
  const uid = who.user.id;

  // Subscription and AI consent, checked here and not only in the app.
  if (Deno.env.get("COACH_OPEN_BETA") !== "true") {
    const { data: profile } = await admin.from("profiles").select("premium, premium_until").eq("id", uid).maybeSingle();
    const paid = profile?.premium && (!profile.premium_until || new Date(profile.premium_until) > new Date());
    if (!paid) return json({ error: "The AI coach needs the subscription." }, 402);
  }
  const { data: consent } = await admin
    .from("consent_events")
    .select("granted")
    .eq("user_id", uid)
    .eq("purpose", "aiProcessing")
    .order("at", { ascending: false })
    .limit(1)
    .maybeSingle();
  if (!consent?.granted) return json({ error: "The AI coach needs your consent to AI processing." }, 403);

  const key = Deno.env.get("OPENAI_API_KEY");
  if (!key) return json({ error: "The AI coach is not set up on the server yet." }, 503);
  const model = Deno.env.get("OPENAI_MODEL") ?? "gpt-5";

  let body: {
    mode: "review" | "chat";
    data: unknown;
    photos?: Img[];
    history?: { fromUser: boolean; text: string }[];
    message?: string;
  };
  try {
    body = await req.json();
  } catch {
    return json({ error: "Bad request" }, 400);
  }

  const dataText = "THE USER'S DATA (JSON):\n" + JSON.stringify(body.data);
  // deno-lint-ignore no-explicit-any
  const messages: any[] = [{ role: "system", content: PERSONA }];

  if (body.mode === "review") {
    // deno-lint-ignore no-explicit-any
    const content: any[] = [{ type: "text", text: REVIEW_TASK + "\n\n" + dataText }];
    for (const p of (body.photos ?? []).slice(0, 6)) {
      content.push({ type: "text", text: `Photo: ${p.when} check-in, ${p.pose}` });
      content.push({ type: "image_url", image_url: { url: p.dataUrl, detail: "high" } });
    }
    messages.push({ role: "user", content });
  } else {
    messages.push({ role: "user", content: CHAT_TASK + "\n\n" + dataText });
    messages.push({ role: "assistant", content: "Understood. I will answer from this user's data only." });
    for (const m of (body.history ?? []).slice(-20)) {
      messages.push({ role: m.fromUser ? "user" : "assistant", content: m.text });
    }
    messages.push({ role: "user", content: body.message ?? "" });
  }

  const ai = await fetch("https://api.openai.com/v1/chat/completions", {
    method: "POST",
    headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
    body: JSON.stringify({
      model,
      messages,
      ...(body.mode === "review" ? { response_format: { type: "json_object" } } : {}),
    }),
  });
  if (!ai.ok) {
    console.error("AI provider", ai.status, await ai.text());
    return json({ error: "The AI coach could not answer just now." }, 502);
  }
  const out = await ai.json();
  const text: string = out.choices?.[0]?.message?.content ?? "";

  if (body.mode === "review") {
    try {
      const parsed = JSON.parse(text);
      return json({ text: String(parsed.assessment ?? ""), proposedGoals: parsed.proposedGoals ?? null });
    } catch {
      return json({ text, proposedGoals: null });
    }
  }
  return json({ text });
});
