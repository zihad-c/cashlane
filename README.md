# Cashlane

An offline-first income and expense tracker, built from the "Money_Manager_November_2026" Google Sheet.
It runs in any browser, installs to a phone's home screen, and can be published on Google Play.

## Features
- One entry per income or expense: date, amount, category or source, and a note.
- Amounts accept sums: type `40+60+120` and it saves 220.
- **Month view:** opening balance, income, expense, balance in hand, safe-to-spend per day, savings rate, a running-balance chart with a low-balance line and the lowest point marked, spending by category against budget, income by source, and a searchable entry list with a running balance on every row.
- **Highlights:** dark red for large expenses, orange for a low balance, yellow for entries missing an amount, a tint on weekends, and today highlighted.
- **Year view:** 12 months on your own financial year (for example Oct–Sep), with income and expense bars, a closing-balance line, a month-by-month table, and category totals with budget, this month and amount left.
- **Settings:** currency (22 presets plus a custom symbol), lakh/crore or western number grouping, opening balance and date, thresholds, and the app name. Add, rename, reorder or remove categories and income sources. Renaming a category also updates past entries. Removing one asks where to move its entries.
- **Data:** export a JSON backup, export CSV, restore a backup, or paste rows straight from a Google Sheets or Excel month sheet.
- Works offline (service worker), has light and dark themes, and is mobile first. No account and no server.

## Hosting
Two copies are served from this repository's `main` branch. Both update automatically on every push.

| Address | Host | How it updates |
|---|---|---|
| https://cashlane.zihadchowdhury.com/ | Hostinger (site "cashlane.zihadchowdhury.com", folder `public_html`) | Hostinger Git auto-deployment through the Hostinger GitHub App, which can access only this repository |
| https://zihad-c.github.io/cashlane/ | GitHub Pages | GitHub Pages, from `main` / root |

The Android package (`com.zihadc.cashlane`) points at the GitHub Pages address. `assetlinks.json` is served from https://zihad-c.github.io/.well-known/ (repository `zihad-c.github.io`) and is also included here for the subdomain.
Data is stored per address in the browser, so each copy keeps its own entries. Move them between copies with Export backup and Import backup.

## Accounts and sync (optional)
Without signing in, data stays in the browser on that device. In Settings, people can create an account to keep their data in sync across devices. Sign-in, password resets and storage use the Supabase project `cpvhmwjfeybcyauaxkds` (region Singapore). The project URL and the *publishable* key are in `index.html` (`const SB`). They are public by design. Never put the secret key in this repository.

Each user has one row in `public.ledgers` holding their whole ledger as JSON. Row Level Security limits every user to their own row. `public.delete_my_account()` lets a signed-in user delete their account; Google Play requires this. In Supabase, under Authentication → URL Configuration, the Site URL is `https://cashlane.zihadchowdhury.com`. The redirect URLs allow both hosted copies. Before real users sign up, set up custom SMTP (for example the Hostinger mailbox), because Supabase's built-in email is for testing only. The free plan pauses after about a week without use.

### Sync and family sharing
Saves merge entry by entry. Each device keeps the last copy it agreed on with the server. When both sides changed, entries, notes, accounts, bills, loans, goals and favourites are merged one by one, and a save only lands if nobody else saved in between. So two phones adding entries at the same moment both keep theirs.

Family sharing lets an account owner invite people by email to use and edit the owner's ledger. It needs one more piece of database setup: open Supabase → SQL Editor → New query, paste `supabase/family-sharing.sql`, and Run. Until then the Family sharing section stays hidden. Access is matched on a *confirmed* email address, so keep "Confirm email" switched on under Authentication → Sign In / Providers → Email.

## Files
| File | Purpose |
|---|---|
| `index.html` | The whole app (HTML, CSS and JS, no build step) |
| `manifest.webmanifest` | App name, icons and colours for installing |
| `sw.js` | Offline cache. Bump `VERSION` every time you publish changes |
| `icons/` | App icons, including a maskable icon for Android |
| `supabase/family-sharing.sql` | Database setup for family sharing. Run once in the Supabase SQL Editor |
| `privacy.html` | Privacy policy template, required by Google Play. Fill in your email |

## Run it locally
```
python3 -m http.server 8080
```
Open http://localhost:8080.

## Put it on Google Play (no Android Studio needed)
1. **Host the folder on HTTPS.** GitHub Pages, Netlify or Cloudflare Pages all work and are free. Drag and drop the folder.
2. Open **https://www.pwabuilder.com**, enter your URL, then choose **Package for stores → Android**. Set the package ID (for example `com.zihadc.cashlane`) and download the package. It includes a signed `.aab` file, the signing key and `assetlinks.json`.
3. Upload `assetlinks.json` to `https://YOUR-SITE/.well-known/assetlinks.json`. This removes the browser address bar inside the app.
4. In the **Google Play Console** ($25 one-time developer fee):
   - Create the app and upload the `.aab`.
   - Add the privacy policy URL (`https://YOUR-SITE/privacy.html`).
   - Data safety: "No data collected, no data shared".
   - Category: Finance.
5. **Keep the signing key safe.** You need it for every update.

Updates: change the files, bump `VERSION` in `sw.js`, and re-upload to your host. Installed apps pick up the change automatically. You only need a new `.aab` if you change the package itself (name, icon or ID).

A fully native wrapper is also possible: `npx cap init` with Capacitor, then `npx cap add android`, then build in Android Studio. With Capacitor, file export needs the `@capacitor/filesystem` plugin.

## Rebranding for clients / resale
- App name: `manifest.webmanifest` (`name`, `short_name`), the `<title>` in `index.html`, and the "App name" field in Settings.
- Colours: the `:root` variables at the top of `index.html` (`--strip`, `--co`). Also update `theme_color` in the manifest.
- Default categories: `DEF_EXP` and `DEF_INC` near the top of the script.
- Icon: replace `icons/icon.svg` and regenerate the PNGs (192 and 512, plus a maskable 512 with about 10% padding).
- Each install keeps its own data on its own device unless the user signs in. For a client's own copy, create a separate Supabase project and change `const SB` in `index.html`.

## Your own data
Your Oct–Dec 2026 entries from the Google Sheet (231 entries, totals checked against the sheet) are in a separate backup file, `cashlane-backup-oct-dec-2026.json`, outside this folder. Load it with **Settings → Import backup**. Keep that file out of anything you distribute.
