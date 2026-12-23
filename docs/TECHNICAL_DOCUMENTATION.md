# BonniFit – Technical Documentation

Status: 7 December 2026, branch `claude/cool-einstein-smkqmn`.
Covers the Flutter app (`lib/`, ~23,000 lines), the Supabase back end (`supabase/`) and the iOS and Android projects.

This document describes what is built. Section 14 lists what is a stand-in (mock) or not finished yet. Read it before quoting any feature externally.

---

## 1. Overview

BonniFit is a fitness and nutrition tracker for iOS and Android with a paid AI coach.

| Area | What the user can do |
|---|---|
| Food | Food diary with meals, macros and water. Search a food library. Scan a barcode or a nutrition label. Create products. Use recipes. |
| Workouts | Strength routines with live sessions, rest timer and personal records. Cardio logging. Automatic import of steps and watch workouts from Apple Health / Health Connect. |
| Progress | Weekly check-in: weight, measurements, photos and ratings. Charts, photo comparison, PDF report and CSV export. |
| Library | Free workout programmes and recipes from the app owner. User recipes, shared with the community if the user chooses. |
| Coach | **AI coach** (subscription, US$7.99/month): weekly assessment of the check-in, adjusted targets, chat. The **Live coach** tab is "Coming soon". |
| Settings | Goals, targets, appearance, subscription, consents and consent log, support, legal texts, account deletion. |

Identifiers:

| | iOS | Android |
|---|---|---|
| App name | BonniFit | BonniFit |
| Bundle / package | `com.bonnifit.app` | `com.fitnessapp.fitness_app` |
| Subscription product | `bonnifit_ai_monthly_v2` | `bonnifit_ai_monthly_v2` |

Back end: Supabase project `cnjbvzadidvrrybemabf` (Auth, Postgres, Storage, Edge Functions). AI provider: OpenAI (default model `gpt-6.2-sol`).

---

## 2. Technology stack

| Layer | Technology |
|---|---|
| UI | Flutter 3.50, Material 3, custom neon dark theme (`lib/theme.dart`), light / dark / system mode |
| State | Riverpod 3 (`Notifier`, `AsyncNotifier`, `Provider`) |
| Local storage | `shared_preferences`, wrapped by `LocalStore` (JSON per key) |
| Back end | `supabase_flutter`; Supabase Auth, Postgres with RLS, Storage, Deno Edge Functions |
| Payments | `in_app_purchase` (StoreKit 2 on iOS, Google Play Billing on Android) |
| Health | `health` package: Apple HealthKit / Android Health Connect |
| Camera and scanning | `camera`, `mobile_scanner` (barcodes), Apple Vision through a platform channel (iOS labels), Google ML Kit text recognition (Android labels), `image_picker` |
| Food database | Open Food Facts (barcode lookup, ODbL) |
| Notifications | `flutter_local_notifications` with time zones |
| Charts and reports | `fl_chart`, `pdf` + `printing` / `share_plus` |
| Technique demonstrator | Custom 3D mannequin drawn with `CustomPainter`; one video clip (`video_player`) |

Formatting: `dart format --line-length 120`. Lints: `flutter analyze` must stay clean.

---

## 3. Architecture

### 3.1 Start-up (`lib/main.dart`)

1. `SharedPreferences` is loaded and wrapped in `LocalStore`.
2. If `SUPABASE_URL` and `SUPABASE_KEY` were given at build time, `SupabaseBackend.initialize()` runs. Otherwise the app uses `OfflineBackend`: nothing is signed in and nothing syncs.
3. `ProviderScope` overrides `localStoreProvider` and `backendProvider`, then runs `FitnessApp`.

### 3.2 App shell (`lib/app.dart`)

- `FitnessApp` picks the first screen:
  - `TermsGateScreen` if the current Terms and Privacy Policy are not accepted.
  - `WelcomeScreen` if onboarding is not finished.
  - `HomeShell` otherwise.
- `HomeShell` has five bottom tabs: **Food, Workouts, Progress, Library, Coach**.
- On start it:
  - schedules the weekly check-in reminder (registered users);
  - schedules the weekly "your data is only on this phone" reminder (guests who have logged data);
  - shows the guest sign-up prompt (once at the start, then at most every 3 days);
  - asks the server for the subscription status (`subscriptionProvider.refresh()`);
  - shows a pop-up when a new AI assessment is ready.

### 3.3 Folder layout

| Folder | Content |
|---|---|
| `lib/models/` | Plain data classes with `toJson` / `fromJson`: account and consent, profile, food, workout, progress (check-in, recipe), coach messages, trainer |
| `lib/data/` | `LocalStore`, all Riverpod providers (`providers.dart`), seed data (foods, programmes, recipes, exercise catalogue, trainers), debug demo data |
| `lib/backend/` | `Backend` interface, `SupabaseBackend`, `OfflineBackend`, `SyncEngine`, `SyncController` |
| `lib/services/` | Business logic: coach, subscription, health sync, label parsing and scanning, nutrition safety, plan generator, records, reports, notifications, export |
| `lib/screens/` | One folder per area: coach, diary, foods, library, onboarding, progress, recipes, settings, workouts |
| `lib/widgets/` | Shared widgets: macro rings and bars, registration gates, technique demonstrator, keyboard "Done" bar |
| `supabase/` | SQL migrations and Edge Functions |
| `test/` | Unit and widget tests |

### 3.4 State and persistence

- Every piece of user data is a Riverpod notifier that reads and writes through `LocalStore`.
- `PersistedList<T>` is the base for list data. It stores one JSON list under one key and supports add, update, remove, insert at an index and move by id.
- `LocalStore.onChanged` fires after each write. The sync engine listens to it.
- Main providers:

| Provider | Holds |
|---|---|
| `accountProvider` | Email, display name, consent record, `premium` flag |
| `consentLogProvider` | Append-only consent log |
| `profileProvider` | Questionnaire answers (`UserProfile`) |
| `goalsProvider`, `activityGoalsProvider` | Calorie and macro targets; steps, water and cardio goals |
| `foodLibraryProvider` | Standard foods (seed) plus the user's own products |
| `mealSlotsProvider`, `diaryProvider`, `completedMealsProvider`, `mealClipboardProvider`, `selectedDayProvider` | Food diary |
| `waterProvider`, `stepsProvider` | Daily counters |
| `routinesProvider`, `workoutLogsProvider`, `cardioProvider` | Workouts |
| `checkInsProvider` | Weekly check-ins |
| `recipesProvider`, `communityRecipesProvider` | Own and community recipes |
| `coachMessagesProvider` | AI assessments and chat |
| `checkInReminderProvider` | Check-in day and time |
| `subscriptionProvider` | Store price, purchase state |
| `syncProvider`, `healthSyncProvider` | Cloud sync and Health import state |

---

## 4. Accounts, onboarding and consent

### 4.1 Account types

| Type | Data location | Features |
|---|---|---|
| Guest | This phone only | Food, workouts, progress, library |
| Registered (free) | This phone only | Guest features plus community recipe sharing, check-in reminders, the AI coach paywall |
| Registered + AI subscription | Phone and cloud (synced) | Everything, including the AI coach and cloud backup |

### 4.2 First launch

1. **Terms gate** (`terms_gate.dart`). The Terms and Conditions and the Privacy Policy (version of 7 December 2026, in `legal_texts.dart`) are shown as scroll-to-accept documents. The bottom button scrolls a page at a time and becomes "I have read and accept" at the end. Below them is one required tick: consent to process personal and health data, photos included. This is the only place these are asked, for guests and accounts alike. Each answer is written to the consent log with the document version. The gate comes back if the data consent is withdrawn. Changing a document requires bumping `termsVersion` / `privacyVersion` in `models/account.dart`, which makes everyone accept again.
2. **Welcome** (`welcome_screen.dart`):
   - Create account
   - Continue as guest
   - I already have an account
   - Try demo account (debug builds only)
3. **Basics questionnaire** (`questionnaire_screen.dart`): goal, sex, age, height, weight, target weight, activity level, experience, training days and place, target areas, and a health screening (pregnancy, eating-disorder history, conditions). It ends with a starting plan (section 7.1).

### 4.3 Registration and sign-in

- **Registration** (`register_screen.dart`): name and email, and an optional marketing-emails tick (not pre-ticked). The documents and data consents from first launch are kept, not asked again.
- **Email code, no passwords** (`email_code_screen.dart`). `Backend.sendCode` emails a one-time sign-in and creates the account if the email is new. Two modes, chosen by `EMAIL_SIGN_IN` at build time:
  - `link` (default, Supabase's built-in sender): the user taps the link in the email, the app opens through its URL scheme, signs in and closes the screen.
  - `code`: the user types the 6-digit code. Needs a custom SMTP sender whose template shows `{{ .Token }}`.
- **Sign in** (`sign_in_screen.dart`): same email flow. Anything already entered on the phone is kept and merged with the cloud copy.
- **Apple / Google buttons**: `MockSocialAuth` is a stand-in that simulates the system sheet. With the cloud on, these buttons wait for the developer setup. See section 14.

### 4.4 Consents (`models/account.dart`, `screens/onboarding/consent.dart`)

| Purpose | Mandatory | When asked |
|---|---|---|
| Terms and Conditions | Yes | First launch and after a new version |
| Privacy Policy | Yes | First launch and after a new version |
| Processing of personal and health data, photos included | Yes | First launch, one tick with the documents |
| Reading Apple Health / Health Connect | No | Recorded when connecting Health (the system permission screen is the prompt) |
| Sharing data and photos with the AI provider | No | When subscribing to the AI coach, with the disclosure of what is sent to OpenAI (`coach/ai_consent.dart`); again only after a withdrawal |
| Marketing emails | No | Registration |

How the consent log works:

- Every change appends a `ConsentLogEntry` with time, purpose, granted or withdrawn, document version, source screen and subject (email).
- The log is never edited or removed, not even when the account is deleted.
- Registered users' entries are also appended to the `consent_events` table on the server.
- **Settings → Consent log** shows the log read-only and exports it as JSON.
- Withdrawing the health-data consent stops tracking and disconnects Health. Withdrawing AI consent blocks the coach (the server checks this too).

### 4.5 Account deletion

**Settings → Delete account** ("Withdraws all consents and erases your data permanently") runs these steps in order:

1. The withdrawal of every consent is logged.
2. With the cloud, the log is sent and the `delete-account` Edge Function deletes the auth user. Profiles, documents and subscriptions cascade. Consent events are kept with the user link cleared, as proof of what was agreed.
3. Only after the server succeeds is the phone wiped. If the server fails, nothing local is deleted.

This also meets Apple's in-app account deletion requirement.

---

## 5. Cloud sync (`lib/backend/`)

### 5.1 Who syncs

- Cloud backup comes with the AI subscription (`SyncController`).
- Without the subscription, data stays on the phone. Only the consent log is sent, and the cloud copy is checked in case the subscription was bought on another phone. If it was, the full sync starts.

### 5.2 How it syncs (`SyncEngine`)

- One server document per storage key, in table `user_documents` (`user_id`, `key`, JSON `value`, device write time).
- Rules:
  - A key changed on one side only takes that side's copy.
  - A key changed on both sides keeps the newest write.
  - The first sync of a key that already exists on the server (for example, a guest who then signs in) merges lists item by item by `id`. Objects merge key by key and nulls don't overwrite. Nothing from either side is lost.
- Bookkeeping lives in the same store under a meta key: `{key: {l: last local write, s: last synced, d: pending}}`.
- When it runs: a few seconds after each change, when the app comes back to the foreground, and on demand.
- Keys that stay on the phone: notification times, theme, onboarding flag, the Health link, the profile photo file, and the trainer marketplace.
- **Sign out** sends pending changes, then removes the account's data from the phone; it stays in the cloud. Without the subscription the data exists only on the phone, so sign-out is refused to protect it.

### 5.3 Profile photo

The profile photo is stored as a file in the app's documents folder. It is not synced yet.

---

## 6. Food

### 6.1 Diary (`screens/diary/diary_screen.dart`)

- A day selector. While it shows today, it moves on by itself at midnight and when the app comes back after a new day has started.
- A calorie and macro summary (rings and bars) against the daily targets.
- A water counter.
- Meal slots (default Breakfast, Lunch, Dinner; more can be added). Each meal has an options menu:
  - Copy the meal, then Paste it into any meal on any day.
  - Copy to other days (skips exact duplicates).
  - Add a meal before or after.
  - Move up or down.
  - Rename.
  - Remove.
- Mark a meal as finished.
- Tap an entry to change its portion (`portion_dialog.dart`). Units are mass, volume or count. The food's current nutrition is used, or the logged macros are scaled if the food was deleted.
- Goal achievements (for example, reaching protein or water targets) are congratulated once per day (`services/achievements.dart`).

### 6.2 Adding food (`screens/foods/`)

| Control | How it works |
|---|---|
| Search | Standard foods (70 seeded items with full macros) plus the user's products. Pick, set the portion, log. |
| Scan barcode | `mobile_scanner` reads EAN/UPC. `OpenFoodFactsClient` looks the code up and pre-fills a product for review. |
| Scan label (live) | `label_scan_screen.dart` runs camera frames through text recognition (see below). Each value is decided by vote over many frames (`LabelVotes`). The scan finishes by itself once calories, protein, carbs and fat agree several times and roughly match 4/4/9 kcal per gram. The user then reviews the values in the product form. |
| Scan my plate (AI) | `meal_scan_screen.dart`. **Stand-in:** `MockMealRecognizer` always "sees" a typical balanced plate so the review-and-log flow can be tried. No AI meal recognition is connected yet. |
| New product | `product_form_screen.dart`: product name, brand, nutrition for a chosen amount and unit (g, ml, piece, serving), and the weight of one piece or serving. |

Label scanning platforms:

- iOS uses Apple Vision through a small platform channel. ML Kit's iOS models aborted the app when built with Swift Package Manager.
- Android uses ML Kit.
- `NutritionLabelParser` reads EU "per 100 g" and US layouts in English, German, French, Italian, Spanish, Portuguese and Dutch.
- It fixes OCR slips (O→0, l/I→1).
- It scores down ingredient-list lines and %RI columns, and prefers the per-100 g column.
- `LabelScanner` rebuilds table rows from loose text boxes.

---

## 7. Targets and nutrition safety

### 7.1 Starting plan (`services/plan_generator.dart`)

Built from the basics questionnaire with rules (Mifflin–St Jeor BMR × activity factor, then a goal adjustment). The plan contains:

- daily calories and protein, carbs and fat;
- a steps target and a water target;
- weekly cardio minutes and type;
- a training split with focus exercises;
- matching free programmes from the Library;
- short strategy notes;
- the safety limits applied and why.

It is not a generated day-by-day training programme or meal plan.

### 7.2 Hard safety limits (`services/nutrition_safety.dart`)

These apply to the starting plan, the AI coach's adjustments and any manual target:

- Calories are never below **1200 kcal** (female), **1500** (male) or **1350** (other).
- The deficit is at most **20 % of TDEE**, which the Terms promise in clause 5.4.
- The planned loss is at most **1 % of body weight per week**, capped at **1 kg**.
- **No deficit at all**, maintenance at most, for: pregnancy, breastfeeding, eating-disorder history, under 18, or underweight.
- A **protein cap** applies with kidney disease.
- Certain conditions show a "check with a doctor or dietitian" note prominently.
- **Settings → Daily calories & macros** warns with "That's below a safe minimum" when the user types a lower target.

---

## 8. Workouts

### 8.1 Strength (`screens/workouts/`)

- **Routines**: create and edit routines (`routine_editor_screen.dart`). Insert, move or remove exercises. Each exercise is set to Reps or Time, with sets, target reps or seconds, weight and rest.
- **Exercise library**: 86 exercises with muscle group, equipment, instructions and variations, searchable (`exercise_library_screen.dart`).
- **Warm-up screen** before a session.
- **Live session** (`workout_session_screen.dart`):
  - Log each set; add or remove sets; "previous" shows last time's numbers.
  - **Rest timer.** A scheduled local notification fires when rest is over, even with the phone locked.
  - **Personal record** dialog when a set beats the heaviest weight, does more reps at the same or heavier weight, or holds longer on a timed exercise. Not shown the first time an exercise is done (`services/records.dart`).
  - Finish or discard.
- **Strength progress** (`strength_progress_screen.dart`): a chart per exercise (heaviest weight, estimated 1RM, volume and similar), PR markers, export as an image or CSV.

### 8.2 Technique demonstrator (`widgets/technique_button.dart`, `widgets/technique/`)

- The "Technique" button on an exercise opens a 3D mannequin (`dummy.dart`) that performs the movement. It can be rotated 360° and lights up the working muscles: primary movers in red, helpers in orange, with a legend (`muscles.dart`).
- There are 91 movement definitions in `moves.dart`. Each is a set of `Pose` keyframes with absolute joint angles (0 = hanging down, positive = forward).
- A move is played as a back-and-forth cycle. `waypoints: true` moves through all keyframes on one smooth path, used for the Romanian deadlift so the bar stays on the legs.
- The barbell biceps curl also has a real video clip (`ex_barbell_curl_bonnie.mp4`). All other exercises use the mannequin only.

### 8.3 Cardio (`cardio_screen.dart`)

- Views: Today and Last 7 days.
- Manual entry: type (walk, run, stairmaster, cycling, elliptical, rowing, swimming, HIIT, other), minutes, distance and incline.
- Calories are estimated as MET × body weight × hours, with an incline adjustment, unless the watch provides them.
- "Import from watch / Health" pulls recorded workouts (section 9).

### 8.4 Library programmes (`screens/library/library_screen.dart`)

Four free programmes: Glute focus, Back focus, Posture focus, Full body starter. Adding a programme copies its workouts into the user's routines.

---

## 9. Health integration (`services/health_service.dart`, `health_sync.dart`)

- Connects to **Apple Health** (iOS) or **Health Connect** (Android). Data written there by Apple Watch, Wear OS, Garmin, Fitbit, Samsung and others can be read.
- Data read:
  - **steps**;
  - **workouts** (imported as cardio sessions, with distance and calories);
  - **active energy burned**.
- On Android, a workout's distance and calories are separate Health Connect records, so the app also asks for distance and total calories burned. Apple Health puts them on the workout itself.
- If a workout comes without calories, the app estimates them from type, duration and body weight (the same MET formula as manual cardio) and notes "calories estimated" on the entry.
- After the user allows access, import is automatic: when the app opens, when it returns to the front, and every 15 minutes while it is open.
- Each import covers steps for yesterday and today plus watch workouts from the last 7 days.
- A workout that was already imported, or that the user deleted, is never imported again.
- Disconnecting stops the import. With "withdraw", the consent is withdrawn and logged too. The permission is revoked where the platform allows it; on iPhone only the user can revoke it, in the Health app.
- The check-in form also shows the average steps, water and active calories over the 7 days before the check-in.

---

## 10. Progress

### 10.1 Weekly check-in (`screens/progress/checkin_form_screen.dart`)

| Section | Fields |
|---|---|
| Body | Weight; waist, hips, arm and thigh measurements |
| Photos | Front, side and back. Take a photo, choose from the library, or remove. |
| Ratings (1–5 sliders) | **Energy, Sleep quality, Hunger, Stress, Motivation, Digestion, Muscle soreness, Nutrition adherence, Training adherence** |
| Notes | Cycle phase (optional; "Not tracking" by default), wins, challenges, free notes |
| Activity | Average steps, water and active calories over the last 7 days, filled in automatically |

- Saved as `CheckIn` (`models/progress.dart`). Photos are stored as private files in the app.
- With an AI subscription, saving a check-in that has all required data starts the weekly AI assessment (section 11). If data such as photos is added later, the review runs the next time the app opens.
- **Reminder**: Settings → Weekly check-in day sets the weekday and time of a repeating local notification.

### 10.2 Progress screen (`progress_screen.dart`)

- Weight chart and measurements chart (`progress_charts.dart`).
- Check-in history.
- **Compare progress photos** (`photo_compare_screen.dart`): choose any two check-ins and a pose (front, side or back). View them side by side, or with a before/after slider.

### 10.3 Reports & export (`report_screen.dart`, `services/report*.dart`, `data_export.dart`)

- Choose a weekly or monthly period. The preview shows:
  - weight and measurement change;
  - average intake against targets;
  - steps, water, workouts and cardio;
  - exercise progress;
  - average self-ratings;
  - the AI assessments written in that period, kept apart from the raw data.
- **Share PDF report**, for example to send to a trainer.
- **Export all data (CSV)**: one CSV file per data type for the period.

---

## 11. AI coach (subscription)

### 11.1 What the user sees (`screens/coach/coach_screen.dart`)

- The Coach tab has two sub-tabs: **AI coach** and **Live coach**. Live coach shows "Coming soon".
- Without a subscription, the **paywall** lists what the coach does, shows the price (the store's localized price, or US$7.99 until the store answers), and has three buttons:
  - **Subscribe – {price} / month**
  - **Restore purchases**
  - **Unlock on this phone (debug builds only)**: shown only in debug builds, so the coach can be tested without the store.
- Under the buttons: renewal terms, and the Terms of Use and Privacy Policy links.
- Subscribing:
  1. Before the purchase, "How your AI coach works" explains what is sent to the AI provider and asks the AI-processing consent (a required tick). It is skipped if the consent is already given.
  2. The **coach intake** questionnaire follows: focus areas, sleep hours, stress level, diet style, meals per day, allergies, injuries and notes.
- Coach screen controls:
  - assessment and chat history;
  - **Get a review of my week now**;
  - **Ask your coach** chat box, with a "Coach is typing…" indicator.
- An assessment can propose new calorie and macro targets. The user applies them with one tap, and they are clamped again by the safety limits (section 7.2).
- A notification or pop-up says "Your weekly assessment is ready".

### 11.2 What is sent (`services/remote_coach_service.dart`)

- Profile and screening answers, including the coach intake.
- Every check-in with its ratings, answers and notes.
- Food log of the last 14 days.
- Workouts, personal records, cardio and steps.
- Water.
- Targets.
- Earlier assessments.
- For an assessment only: the newest and the previous photo sets, resized to 1024 px JPEG, at most 6 images.

### 11.3 Server side (`supabase/functions/coach/index.ts`)

1. Checks the user's Supabase session (JWT).
2. Checks the subscription: `profiles.premium` must be true and `premium_until` must be empty or in the future. Optional secret `COACH_OPEN_BETA=true` lets any signed-in user with AI consent use the coach, for testing before payments are live.
3. Checks that the latest AI-processing consent event is "granted".
4. Calls the OpenAI Chat Completions API (`OPENAI_MODEL`, default `gpt-6.2-sol`) with a fixed persona:
   - It reasons only from this user's data.
   - It doesn't guess causes.
   - It mentions the menstrual cycle only if the user tracks it.
   - It comments kindly on photos, never on the face.
   - It never claims to be a person or to have credentials.
   - It must respect the hard calorie and protein limits.
5. Returns the text; for an assessment it also returns the proposed targets as JSON. The server stores nothing. The app saves the reply.

The OpenAI key exists only as a Supabase secret (`OPENAI_API_KEY`) and never ships in the app.

### 11.4 Fallback

`MockCoachService` is a rule-based stand-in used only in builds without a server (development and tests).

---

## 12. Subscription and in-app purchase

### 12.1 Product

`bonnifit_ai_monthly_v2` is one auto-renewing monthly subscription at US$7.99. It covers the AI coach and cloud backup. It must be created in App Store Connect and Google Play Console (section 14).

### 12.2 App flow (`services/subscription.dart`)

1. **Subscribe**: `StoreGateway.buy()` opens the App Store or Google Play sheet. The result arrives on the purchase stream.
2. For a purchased or restored transaction, the app sends `{platform, productId, verificationData}` to the `verify-purchase` Edge Function:
   - iOS sends the signed StoreKit 2 transaction (JWS).
   - Android sends the purchase token.
3. Only if the server accepts it does the app turn premium on and **finish** the transaction. A rejected or unconfirmed purchase stays unfinished, so the store delivers it again and nothing paid is lost.
4. **Restore purchases** asks the store to replay purchases. If nothing comes back within 4 seconds, the app shows "No active subscription found".
5. **At every start and right after signing in**, `refresh()` asks the server for the current status, covering renewals and expiry, and updates the phone. Network errors keep the current state.
6. **Settings → AI coach subscription** shows "Active" or "Not subscribed – $7.99 / month". **Manage** opens the subscription page of the store it was bought in. For a purchase from the other platform the status says so ("Active · bought on Google Play" / "in the App Store"). Google Play's page opens on any phone. On Android, an App Store purchase shows how to manage it on an iPhone or iPad.

### 12.2a Changing phones and platforms

- The subscription belongs to the BonniFit account (Supabase user), not to the phone or the store.
- Signing in with the same email on any phone, iOS or Android, unlocks the coach: the server combines the account's Apple and Google subscriptions and uses the latest expiry.
- Google renewals are checked with Google on every refresh.
- Apple renewals, expiries, refunds and revocations reach the server through **App Store Server Notifications v2** (`apple-notifications` function), so they count even when the user no longer opens the app on an iPhone.
- A store subscription belongs to one BonniFit account at a time; restoring it on another account moves it there.

### 12.3 Server verification (`supabase/functions/verify-purchase/index.ts`)

**Apple:**

1. The JWS header must contain a 3-certificate `x5c` chain.
2. The root certificate's SHA-256 must equal Apple Root CA G3.
3. The chain is checked at the signing date.
4. The leaf and intermediate certificates must carry Apple's App Store OIDs.
5. The ES256 signature must be valid.
6. The bundle ID and product ID must match.
7. The expiry comes from `expiresDate`. A revoked transaction gives no access.

**Google:**

1. A service-account JWT (RS256) is exchanged for an OAuth token.
2. The function calls Play Developer API `purchases.subscriptionsv2`.
3. Active, grace-period and cancelled-but-paid states count until `expiryTime`.
4. This needs the secret `GOOGLE_SERVICE_ACCOUNT_JSON`.

**Then:**

- Upsert into `store_subscriptions`, with primary key (store, original transaction ID or token).
- One store subscription belongs to one account at a time. Restoring it on another account moves it there.
- An older transaction never shortens a newer stored expiry.
- `settle()` computes the latest expiry over the user's subscriptions, rechecking expired Google ones, and writes `profiles.premium` and `profiles.premium_until`.
- Answer: `{premium, expiresAt, store}`, where `store` is where the latest subscription was bought. A rejected purchase returns HTTP 422.

**Apple notifications** (`supabase/functions/apple-notifications/index.ts`):

- Apple POSTs `{signedPayload}` on renewals, expiry, billing problems, refunds and revocations. The function has JWT verification turned off, because Apple sends no Supabase token.
- The payload and the transaction inside it are verified the same way as purchases (Apple Root CA G3 chain, App Store OIDs, ES256, bundle and product ID). Anything not signed by Apple is refused with 400 and changes nothing.
- The matching `store_subscriptions` row gets the new expiry. A refund or revocation removes it. An older notification never shortens a newer expiry.
- The account's `premium` and `premium_until` are then recalculated from all its subscriptions.
- A subscription not linked to an account yet is ignored; the app links it through `verify-purchase`.
- Set-up: App Store Connect → App Information → App Store Server Notifications, Version 2, Production and Sandbox URL `https://<project>.supabase.co/functions/v1/apple-notifications`.

The app can never set `premium` itself.

---

## 13. Recipes and community

- **Recipes tab** in the Library: the app owner's cookbook (10 official recipes with photos and macros) plus the user's own recipes. Filter by category.
- **Recipe form** (`recipe_form_screen.dart`):
  - dish photo (camera or library);
  - title, category, servings, time;
  - ingredients, one per line; method, one step per line;
  - tip;
  - nutrition per serving;
  - visibility: **Only me** or **Community**. Community needs an account.
- **Sharing** (`services/community_recipes.dart`):
  - The recipe goes to the `community_recipes` table. Its photo is resized to 1200 px JPEG and uploaded to the `recipe-photos` storage bucket, in a folder named after the user.
  - Shared recipes are visible to everyone, guests included, with the author's display name.
  - If sharing fails, the recipe is kept on the phone as private.
  - **Stop sharing** or deleting removes the community copy.
- **Report**: a signed-in user can report a recipe, optionally with a reason. A database trigger hides a recipe after three reports until it is reviewed.
- **Block author**: the user can block the author of a shared recipe (`blockedAuthorsProvider`, key `blocked_authors`, synced with the account). Their recipes disappear from Community at once, and the recipe is reported with the reason "Author blocked by a user". Settings → Privacy → Blocked authors lists them, with Unblock.
- Shared recipes are the one kind of user data that leaves the phone without the subscription, because the user publishes them on purpose.

---

## 14. Known limitations, stand-ins and open set-up

| Item | State |
|---|---|
| Store products | `bonnifit_ai_monthly_v2` still has to be created in App Store Connect and Play Console (US$7.99, auto-renewing). Until then the store answers "not available" and the paywall shows the fallback price. |
| Google verification | The `GOOGLE_SERVICE_ACCOUNT_JSON` secret is not set. Android purchases can't be verified until it is. |
| Apple notifications URL | Must be entered in App Store Connect once the app record exists. |
| End-to-end purchase test | Not done yet. It needs sandbox / licence testers and a signed-in account. |
| AI meal scan ("Scan my plate") | **Mock.** `MockMealRecognizer` returns a fixed plate. Not connected to an AI model, and not covered by the subscription. |
| Apple / Google sign-in | **Mock** (`MockSocialAuth`). It needs Sign in with Apple capability, Google OAuth client IDs, and Supabase provider set-up. |
| Live coach marketplace | The tab shows "Coming soon". Code for trainer pages, filters, posts and requests exists (`find_coach.dart`), with seed trainers, local only. It is not reachable in the app. |
| Customer support chat | FAQ plus a chat kept on the phone with an automatic reply. Planned: a support platform SDK (for example Crisp). |
| Training programmes / meal plans | The app gives targets, a split, focus exercises and free programmes. It does **not** generate personalised day-by-day programmes or meal plans. |
| Profile photo | Phone only, not synced. |
| Check-in reminder | Local notification. After a daylight-saving change it can be an hour off until the app is opened again. |
| Sign-in link on Android | iOS opens the app from the email link through its URL scheme. Android has no matching intent filter yet, so on Android the link mode won't return to the app. Add the filter, or use `EMAIL_SIGN_IN=code`. |
| Demo data | "Load demo account" and "Try demo account" appear only in debug builds. |

---

## 15. Database (Supabase Postgres)

All tables have row-level security (RLS). Migrations are in `supabase/migrations/` and are applied in date order.

| Migration | Contents |
|---|---|
| `20261203000000_phase1_accounts_sync.sql` | `profiles` (one row per auth user, created by trigger `on_auth_user_created`; the user can read and update their own row, but `premium` is server-only); `user_documents` (synced keys; own rows only, `updated_at` trigger); `consent_events` (append-only, own read and insert); RPC `put_documents(docs jsonb)` for batched upserts |
| `20261203010000_api_grants.sql` | Explicit grants for the API roles |
| `20261204000000_health_connection_consent.sql` | Adds the `healthConnection` purpose to the consent check |
| `20261205000000_community_recipes.sql` | `community_recipes` (everyone reads; owners write); `recipe_reports` plus a trigger that hides a recipe after 3 reports; public storage bucket `recipe-photos` with per-user folder policies |
| `20261206000000_store_subscriptions.sql` | `profiles.premium_until`; `store_subscriptions` (RLS on, no policies, no API grants: only the service role inside `verify-purchase` reads or writes it) |

Edge Functions (Deno); all require the user's JWT except `apple-notifications`:

| Function | Purpose | Secrets |
|---|---|---|
| `coach` | AI assessment and chat | `OPENAI_API_KEY` (required), `OPENAI_MODEL`, `COACH_OPEN_BETA` |
| `verify-purchase` | Verify a store purchase; refresh status | `GOOGLE_SERVICE_ACCOUNT_JSON` (Android) |
| `delete-account` | Erase the account | none extra |
| `apple-notifications` | App Store Server Notifications v2 (called by Apple, no user JWT) | none extra |

`SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` are provided to functions automatically by Supabase. The service-role key never leaves the server.

---

## 16. Notifications (`services/notification_service.dart`)

| Notification | When |
|---|---|
| Rest is over (and "rest almost over") | During a workout session |
| Weekly check-in | User-chosen weekday and time; registered users |
| Assessment ready | When the AI coach's weekly assessment arrives |
| Data only on this phone | Weekly for guests who have logged data; stops after registration |

All are local notifications. A failure, such as a denied permission, never interrupts a workout.

---

## 17. Platform configuration

**iOS** (`ios/Runner/Info.plist`):

- Usage descriptions: camera (barcodes, labels, progress photos), photo library, Health read (`NSHealthShareUsageDescription`) and Health write. The app only reads from Health.
- HealthKit capability (`Runner.entitlements`).
- URL scheme for the sign-in link.
- In-App Purchase uses StoreKit 2 through the plugin.

**Android** (`android/app/src/main/AndroidManifest.xml`):

- Permissions: `INTERNET`, `CAMERA`, `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, Health Connect read permissions for steps, exercise, active calories, distance and total calories burned (the last two for imported workouts), and `BILLING` (added by the plugin).
- Intent filters for the launcher, Health Connect's permission rationale (`VIEW_PERMISSION_USAGE`) and rescheduling notifications after a reboot.
- No intent filter for the sign-in email link yet (see section 14).

**Icons:**

- Generated by `flutter_launcher_icons` from `assets/icon/bonnie.png`.
- Android adaptive icon uses `bonnie_foreground.png` on background `#040621`.

---

## 18. Configuration, build and deployment

### 18.1 Build-time configuration

`supabase.env.json` (not committed) holds:

```json
{"SUPABASE_URL": "https://<project>.supabase.co", "SUPABASE_KEY": "sb_publishable_…"}
```

- Optional `"EMAIL_SIGN_IN": "code"` switches to 6-digit codes.
- Only the publishable (anon) key goes into the app.
- Without the file, the app runs fully offline.

### 18.2 Build and install

iOS device (release):

```bash
export LANG=en_US.UTF-8 && flutter build ios --release --dart-define-from-file=supabase.env.json
```

```bash
xcrun devicectl device install app --device <UDID> build/ios/iphoneos/Runner.app
```

iOS simulator:

```bash
flutter build ios --simulator --debug --dart-define-from-file=supabase.env.json
```

Android (debug APK):

```bash
flutter build apk --debug --dart-define-from-file=supabase.env.json
```

```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

### 18.3 Server deployment

- Apply migrations in the Supabase SQL editor or with `supabase db push`.
- Deploy functions with `supabase functions deploy <name>`, or Dashboard → Edge Functions → editor.
- Set secrets under Edge Functions → Secrets.
- Add the app's URL scheme under Authentication → URL Configuration → Redirect URLs.

---

## 19. Testing

```bash
flutter analyze
```

```bash
flutter test
```

- 112 tests, all passing as of this document.
- Key test files:

| File | Covers |
|---|---|
| `test/app_flow_test.dart` | Onboarding, terms gate, guest and registration flows (widget tests) |
| `test/features_test.dart` | Diary, workouts, progress features |
| `test/label_parser_test.dart` | Nutrition label parsing in several languages |
| `test/sync_test.dart` | Sync rules, list merging, sign-out, deletion (with `FakeBackend`) |
| `test/round3_test.dart` … `round11_test.dart` | Features added in each development round; `round11` covers the subscription (price, server-verified purchase, rejected purchase not finished, expiry on refresh, offline refresh) |
| `test/tool/` | Asset tools (icon rendering, video prompts); not app logic |

- Services sit behind interfaces so tests swap in fakes: `Backend`, `StoreGateway`, `CoachService`, `MealRecognizer`, `SocialAuth`.
