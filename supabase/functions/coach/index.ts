// The AI coach: the weekly assessment of a check-in and the coach chat, and
// reading photos of meals ("meal") and food labels ("label").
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
//   OPENAI_MODEL     optional, default "gpt-6.2-sol" (must accept images)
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

const MEAL_TASK = `
The photo shows a meal. List every food and drink you can actually see, each component separately (rice,
chicken, sauce, visible oil or butter), and estimate the weight in grams as served, using the plate,
cutlery and hands for scale. Never invent foods that are not visible. If there is no food in the photo,
return an empty list. Answer with a JSON object only:
{"items": [{"name": "<short English name, e.g. 'Chicken breast, grilled'>", "grams": n, "confidence": 0-1,
"per100g": {"kcal": n, "protein": n, "carbs": n, "fat": n}}]}
per100g is the typical nutrition of that food as prepared, per 100 g. At most 15 items.
`;

const LABEL_TASK = `
The photo shows food packaging, in any language and script. Read the nutrition values: they may be in a
table or in plain running text (for example Russian "Пищевая ценность в 100 г: белки – 12 г, жиры – 5 г,
углеводы – 60 г, 340 ккал"). Only report what is printed; never guess or fill in typical values: use null
for anything you cannot read. Give values per 100 g (or 100 ml). If only values per serving are printed and
the serving weight is printed too, convert them to 100 g. If the serving weight is missing, return the
values as null. If only kJ is printed, kcal = kJ / 4.184. "carbs" is total carbohydrate, "fat" total fat.
Answer with a JSON object only: {"name": "<product name as printed, or null>", "brand": "<or null>",
"kcal": n, "protein": n, "carbs": n, "fat": n, "sugar": n, "fiber": n}
`;

/** A failure the user should hear about, in plain words. */
class AiError extends Error {}

// deno-lint-ignore no-explicit-any
async function askModel(key: string, model: string, messages: any[], asJson: boolean, effort: string) {
  // Supabase ends a request after 150 s: give up just before that, with a
  // clear message instead of a bare timeout.
  const signal = AbortSignal.timeout(140_000);
  // Not every model knows every option: one it refuses is left out.
  let withEffort = /^(gpt-[5-9]|o\d)/.test(model);
  let withJson = asJson;
  const call = () =>
    fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      signal,
      headers: { Authorization: `Bearer ${key}`, "Content-Type": "application/json" },
      body: JSON.stringify({
        model,
        messages,
        ...(withEffort ? { reasoning_effort: effort } : {}),
        ...(withJson ? { response_format: { type: "json_object" } } : {}),
      }),
    });
  try {
    let ai = await call();
    let problem = ai.ok ? "" : await ai.text();
    for (let i = 0; i < 2 && ai.status === 400; i++) {
      if (withEffort && problem.includes("reasoning_effort")) withEffort = false;
      else if (withJson && problem.includes("response_format")) withJson = false;
      else break;
      ai = await call();
      problem = ai.ok ? "" : await ai.text();
    }
    if (!ai.ok) {
      console.error("AI provider", ai.status, problem);
      if (ai.status === 401) throw new AiError("The AI provider refused the server's API key.");
      if (problem.includes("insufficient_quota")) throw new AiError("The AI provider account has no credit left.");
      if (ai.status === 429) throw new AiError("The AI is busy. Please try again in a minute.");
      if (ai.status === 404 || ai.status === 403) throw new AiError(`The AI model "${model}" is not available.`);
      throw new AiError(`The AI could not answer just now (${ai.status}).`);
    }
    const out = await ai.json();
    const text = String(out.choices?.[0]?.message?.content ?? "").trim();
    if (!text) throw new AiError("The AI sent an empty answer. Please try again.");
    // JSON sometimes comes wrapped in a ``` block.
    return asJson ? text.replace(/^```(?:json)?\s*|\s*```$/g, "") : text;
  } catch (e) {
    if (e instanceof AiError) throw e;
    console.error("AI call", e);
    if ((e as Error).name === "TimeoutError") throw new AiError("The AI took too long. Please try again.");
    throw new AiError("The AI could not be reached. Please try again.");
  }
}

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
  const model = Deno.env.get("OPENAI_MODEL") ?? "gpt-6.2-sol";

  let body: {
    mode: "review" | "chat" | "meal" | "label";
    image?: string;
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

  if (body.mode === "meal" || body.mode === "label") {
    if (!body.image?.startsWith("data:image/")) return json({ error: "The photo is missing." }, 400);
    try {
      const text = await askModel(
        key,
        model,
        [{
          role: "user",
          content: [
            { type: "text", text: body.mode === "meal" ? MEAL_TASK : LABEL_TASK },
            { type: "image_url", image_url: { url: body.image, detail: "high" } },
          ],
        }],
        true,
        "low",
      );
      return json(JSON.parse(text));
    } catch (e) {
      return json({ error: e instanceof AiError ? e.message : "The AI could not read this photo." }, 502);
    }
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

  let text: string;
  try {
    text = await askModel(key, model, messages, body.mode === "review", "low");
  } catch (e) {
    return json({ error: (e as Error).message }, 502);
  }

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
