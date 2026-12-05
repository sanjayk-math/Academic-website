# Atelier Personal Mentor Workspace — Version 3

A responsive, installable personal mentor dashboard built with HTML, CSS and JavaScript. It is designed for one personal account and access from both laptop and mobile.

## What's new in V3
- Supabase email/password authentication.
- Private cloud workspace row protected by Row Level Security (RLS).
- Automatic cloud synchronisation when college, student, task, event, contact or profile data changes.
- Realtime refresh when the same account updates the workspace on another device.
- Automatic rolling cloud snapshots (last 20) when the workspace row is updated.
- Offline indicator and pending-sync retry when the device reconnects.
- PWA manifest and service worker for an installable app experience.
- Sign out and password reset flow.

Existing V2 modules remain: college details, student records, tasks, calendar, contacts, mail integration information, settings, CSV export and local JSON backup.

## One-time setup — required before cloud sign-in works

### 1. Create a Supabase project
1. Open https://supabase.com and create a project.
2. Choose a region appropriate for your data residency requirements.
3. In Project Settings → API, copy the **Project URL** and **publishable/anon key**.
4. Open `config.js` and replace the two placeholder values:
   - `YOUR-PROJECT-REF` with your Supabase project URL.
   - `YOUR_SUPABASE_ANON_PUBLIC_KEY` with your project's public anon/publishable key.
5. Do not use or expose a `service_role` key in browser code.

### 2. Create the database and security policies
1. In Supabase, open SQL Editor.
2. Paste and run the complete contents of `supabase-setup.sql`.
3. Confirm the `mentor_workspaces` and `mentor_workspace_backups` tables exist.
4. Confirm RLS is enabled on both tables.
5. Enable Realtime for `mentor_workspaces` if the SQL script reports that the publication was not available.

The SQL creates a private row per authenticated user. Policies restrict reads and writes to `auth.uid() = user_id`. The trigger keeps up to 20 prior snapshots per account.

### 3. Configure authentication
1. In Supabase Authentication → URL Configuration, add your deployed website URL to the Site URL and Redirect URLs.
2. In Authentication → Providers, enable Email.
3. Decide whether email confirmation should be required. If enabled, confirm your email before signing in.
4. Use a strong, unique password.

### 4. Host the website over HTTPS
For PWA installation and service workers, host the folder using HTTPS (or localhost during development). You can use a static host such as Netlify, Vercel or Cloudflare Pages. Upload all files in this folder without changing their relative paths.

For local testing, run `python -m http.server 8000` in this folder and open `http://localhost:8000`.

### 5. Sign in on your devices
Open the deployed URL on your laptop and mobile browser, create your account once, and sign in using the same account on both devices. Changes sync to the same cloud workspace. On supported mobile browsers, use “Add to Home Screen” / “Install app”.

## Data model and privacy
This starter stores the workspace's application data as JSON in one `mentor_workspaces` row per account. It is a compact personal-workspace design, not a normalized institutional SIS. Supabase RLS protects the row by account. The rolling backup trigger stores up to 20 previous snapshots.

**Important:** The app handles personal and potentially sensitive student information. Before using real student records, review institutional policy, applicable privacy/data-protection requirements, Supabase region and retention settings, access security, and whether you are authorised to store each field in a third-party cloud. Use a strong account password and enable MFA in Supabase if available. Do not store medical, disability, financial, identity-document or other highly sensitive student information in this prototype.

Cloud sync is not a substitute for a tested disaster-recovery plan. Periodically use Settings → Download backup and keep the export in a secure location. The app's JSON backup currently includes workspace data; the rolling cloud snapshots are available in Supabase.

## Mail integration status
Gmail and Outlook buttons remain placeholders. Real inbox access and sending require separate Google/Microsoft OAuth app registration, provider API permissions, redirect configuration and a secure server-side token flow. This version does not ask for or store mailbox passwords.

## Limitations to know
- Cloud features are **not active until you complete the Supabase setup above**.
- The frontend uses the Supabase public key and relies on RLS; never put a service-role secret in `config.js`.
- The starter uses last-write-wins sync for a single workspace JSON document. Avoid editing the same data simultaneously on two devices.
- Automatic snapshots are created when an existing workspace row is updated; the first insert establishes the initial cloud copy.
- The browser's offline cache stores the app shell, not a guaranteed encrypted offline database.
