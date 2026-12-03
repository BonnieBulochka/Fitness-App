# Cloud backend (Supabase)

Phase 1: accounts, sync of personal data between phones, the consent log,
and account deletion. Without a project the app runs offline exactly as before.

## One-time setup (Supabase dashboard)

1. **Create the project** at supabase.com → New project.
   - Region: **Central EU (Frankfurt)**: the app stores health data.
   - Save the database password in your password manager.
2. **Create the tables**: SQL Editor → New query → paste
   `migrations/20261203000000_phase1_accounts_sync.sql` → Run. Then do the
   same with `migrations/20261203010000_api_grants.sql` (newer projects don't
   let signed-in users reach new tables until they are granted).
3. **Deploy account deletion**: Edge Functions → Deploy a new function →
   via editor → name it `delete-account` → paste
   `functions/delete-account/index.ts` → Deploy.
   Keep "Verify JWT" on.
4. **Email codes instead of passwords**: Authentication → Sign In / Providers → Email.
   - Keep "Confirm email" on.
   - Email OTP Expiration: 600 seconds is fine.
   - Then go to Authentication → Emails → Templates and replace the body of
     **both** "Confirm signup" (sent to new emails) and "Magic link" (sent to
     existing accounts) with:

     ```html
     <h2>Your BeFit code</h2>
     <p>Enter this code in the app:</p>
     <p style="font-size:28px;font-weight:700;letter-spacing:6px">{{ .Token }}</p>
     <p>It works once and expires in 10 minutes. If you didn't ask for it, ignore this email.</p>
     ```

     Subject for both: `Your BeFit code: {{ .Token }}`.
   - Authentication → URL Configuration → Redirect URLs → add
     `com.befit.fitnessapp://login-callback`, so a link in the email (if a
     template still has one) opens the app and signs in.
   - Before real users: Authentication → Emails → SMTP Settings → connect your
     own email sender (e.g. Resend or Postmark). The built-in sender only
     delivers to your project team's addresses and only a few emails an hour.
5. **Keys for the app**: Project Settings → API Keys. Copy:
   - the **Project URL**,
   - the **publishable** key (`sb_publishable_…`, or the legacy `anon` key).

   Never put the **secret** / `service_role` key in the app or in chat.

## Building the app with the cloud

Create `supabase.env.json` in the project root. It is git-ignored.

```json
{ "SUPABASE_URL": "https://YOUR-PROJECT.supabase.co", "SUPABASE_KEY": "sb_publishable_..." }
```

Then:

```bash
flutter build ios --release --dart-define-from-file=supabase.env.json
```

## What's stored where

| Table | Contents | Who can access it |
|---|---|---|
| `profiles` | Name and premium flag, created at sign-up | Only the owner. The premium flag is set by the server only. |
| `user_documents` | One JSON document per app data key (diary, routines, workout logs, check-ins, …) | Only the owner. An older write never replaces a newer one (`put_documents`). |
| `consent_events` | Append-only consent log | The owner can read and add lines. Nobody can edit or delete them. Lines are kept after account deletion as legal proof, with the user link removed. |

These stay on each phone and are not synced:
- notification times, theme and the onboarding flag;
- the coach marketplace (phase 3);
- photo files (phase 2). Check-ins sync, but their photos stay on the phone that took them until phase 2.
