# Fitness App – Flutter proof of concept

A cross-platform (iOS + Android) fitness app: food and macro tracking, a
workout builder with a rest timer, weekly progress check-ins with charts,
recipes, Apple Health / Health Connect activity, and a paid AI coach.

This is a **proof of concept**: all data is stored on the device and the AI
coach and subscription are demo stand-ins. The code is structured so each
stand-in can be replaced by the production service without touching the UI.

## What the PoC covers

| # | Requirement | Status in PoC | Where |
|---|---|---|---|
| 1 | Progress tracker: weight, waist, hips, arm, thigh, photos, energy/sleep/hunger/stress, notes | ✅ | `lib/screens/progress/` |
| 1 | AI assessment of progress photos | 🔶 interface + rule-based demo, real AI needs backend | `lib/services/coach_service.dart` |
| 2 | Food diary, default Breakfast/Lunch/Dinner + unlimited custom meals | ✅ | `lib/screens/diary/` |
| 2 | Product template: brand, name, macros, optional fibre, sugar, vitamins | ✅ | `lib/screens/foods/product_form_screen.dart` |
| 3 | Exercise library, routine builder (sets, reps, time, rest) | ✅ (videos: placeholders until content exists) | `lib/screens/workouts/` |
| 3 | Rest timer after each set, 2 min default, banner notification | ✅ local notification fires when the phone is locked | `lib/services/notification_service.dart` |
| 4 | Barcode scan → Open Food Facts lookup → saved to library | ✅ | `food_search_screen.dart`, `open_food_facts.dart` |
| 4 | Nutrition label photo → OCR → editable form | ✅ on-device ML Kit + parser (EN/DE/FR/IT/ES keywords) | `label_scanner.dart`, `label_parser.dart` |
| 4 | Standard food library (~30 foods, USDA values) + user products, optionally shared | ✅ | `lib/data/seed_data.dart` |
| 5 | Recipes: featured (yours), community, private | ✅ (sharing is local until backend exists) | `lib/screens/recipes/` |
| 6 | AI coach subscription, weekly review, coach + life coach chat | 🔶 paywall and UI done; purchase and AI are demo | `lib/screens/coach/` |
| 7 | Apple Health / Health Connect active calories and steps | ✅ (needs a real device) | `lib/services/health_service.dart` |
| 8 | Guest mode; registration with scroll-to-accept Terms + Privacy, explicit health-data consent, optional AI/marketing consent, versioned consent record, account deletion | ✅ | `lib/screens/onboarding/`, `lib/models/account.dart` |
| 9 | Weekly check-in charts, macro goals (kcal, protein, fat, carbs) | ✅ | `progress_charts.dart`, Settings |

Guest users can browse foods, recipes and exercises and build and run
workouts. The food diary, check-ins, health sync and the AI coach need an
account. This rule lives in one widget (`lib/widgets/requires_registration.dart`)
if you want to change what guests can do.

## Tech stack

### PoC (in this repo)

| Area | Package |
|---|---|
| Framework | Flutter 3.50 / Dart 3.14, Material 3 (`material_ui`) |
| State management | `flutter_riverpod` 3 |
| Local storage | `shared_preferences` (JSON) |
| Charts | `fl_chart` |
| Barcode scanning | `mobile_scanner` |
| Label OCR | `google_mlkit_text_recognition` |
| Food database | Open Food Facts API (barcodes), USDA FoodData Central values (standard foods) |
| Photos | `image_picker`, `path_provider` |
| Rest-timer notifications | `flutter_local_notifications`, `timezone` |
| Watch / health data | `health` (HealthKit + Health Connect) |
| Exercise videos | `video_player` |

### Recommended for production

| Area | Choice | Why |
|---|---|---|
| Backend | **Supabase** (EU region): Postgres, Auth, Storage, Edge Functions, cron | Relational data fits foods/meals/recipes; row-level security handles private vs shared content and paid features; keeps API keys off the phone |
| Auth | Supabase Auth: email, Sign in with Apple, Google | Apple requires Sign in with Apple if you offer other social logins |
| Offline database | `drift` (SQLite) replacing `shared_preferences` | Fast search over thousands of foods, offline logging, sync later |
| Navigation | `go_router` | Deep links (e.g. push notification → weekly review) |
| Subscriptions | **RevenueCat** (`purchases_flutter`) | One API over App Store + Google Play billing, webhooks to Supabase |
| AI | Claude API (vision + text), called only from a Supabase Edge Function | Label reading, photo progress review, weekly reviews, coach chat |
| Push notifications | Firebase Cloud Messaging (`firebase_messaging`) | Weekly review ready, reminders |
| Video hosting | Mux or Cloudflare Stream | Adaptive streaming for the exercise library |
| Lock-screen rest timer (iOS) | `live_activities` + a small native widget extension | Countdown on the lock screen and Dynamic Island |
| Crash reporting / analytics | Sentry + PostHog (EU hosting) | |
| CI / builds | Codemagic or GitHub Actions + fastlane | Builds and signs iOS in the cloud, no Mac needed for CI |

## Running the app

### What you need installed

| To run on | You need |
|---|---|
| Android phone or emulator | Flutter SDK + **Android Studio** (for the Android SDK and emulator). Works on Windows, macOS or Linux. |
| iPhone or iOS simulator | Flutter SDK + **Xcode** + CocoaPods. **Only on a Mac.** |
| App Store release without a Mac | Codemagic or another cloud macOS builder, plus an Apple Developer account ($99/year) |

Apple Health, Health Connect, the camera scanners and notifications need a
real phone; the simulator/emulator is fine for everything else.

### Commands

```bash
flutter pub get
```

```bash
flutter run
```

```bash
flutter test
```

### One-off native setup

Already done in this repo:
- Android: Health Connect permissions and privacy-policy alias, notification
  receivers, camera permission, `minSdk 26`, core library desugaring,
  `MainActivity` extends `FlutterFragmentActivity`.
- iOS: camera, photo library and HealthKit usage texts in `Info.plist`,
  HealthKit entitlement (`ios/Runner/Runner.entitlements`).

Still to do on a Mac in Xcode:
1. Set your Team and bundle identifier under *Signing & Capabilities*, and
   confirm the **HealthKit** capability is listed.
2. ML Kit text recognition on iOS: download `LatinOCRResources.bundle` (see
   the `google_mlkit_text_recognition` README) and add it to the Runner target
   under *Build Phases → Copy Bundle Resources*.

## Project structure

```
lib/
  main.dart, app.dart            app start, theme, bottom navigation
  models/                        food, workout, progress/recipes, account + consent
  data/                          seed data (foods, exercises, recipes), local store, Riverpod providers
  services/                      label OCR + parser, Open Food Facts, notifications, health, AI coach
  screens/                       onboarding, diary, foods, workouts, progress, recipes, coach, settings
  widgets/                       shared widgets (registration gate, macro bars)
test/                            parser tests, data-layer tests, registration and rest-timer widget tests
```

## Before going to production

- **Legal texts** in `lib/screens/onboarding/legal_texts.dart` are
  placeholders. Bump `termsVersion` / `privacyVersion` in
  `lib/models/account.dart` whenever they change, so users accept again.
- **Consent records** must be stored server-side (user id, versions,
  timestamp, each consent) so you can demonstrate consent (GDPR Art. 7).
- **Progress photos** must go to a private storage bucket with short-lived
  signed URLs; AI processing only with the separate AI consent.
- **Community content** (shared products and recipes) needs moderation and
  report/block tools (Apple guideline 1.2). The PoC has a report button only.
- **Open Food Facts** data is ODbL-licensed: attribute it and keep OFF-derived
  rows separate from your own database.
- **Exercise videos** need to be filmed or licensed; set `videoUrl` on each
  exercise in `seed_data.dart` (later: in the database).
