# Tuftly — Bespoke Tufting Atelier Website

A warm, editorial luxury storefront for **Tuftly**, showcasing hand-tufted sculptural rugs, gallery wall art, and artisan women's handbags with transparent pricing in **Kenyan Shillings (KSh)** and direct **WhatsApp & Instagram DM** ordering.

## Quick Start (Run Locally)

```powershell
npm install
npm run dev
```

Open **http://localhost:5173/** in your browser. To preview on your phone over the same Wi-Fi network:

```powershell
npm run dev -- --host
```

## Database (Supabase)

The catalog, client quotes, website inquiries and orders live in the **Tuftly** Supabase project.

- Schema & security rules: `supabase/migrations/` (apply in filename order)
- Starter catalog: `supabase/seed.sql` (safe to re-run)
- The site reads two public settings from `.env.local` (not committed):

```
VITE_SUPABASE_URL=https://zfsrwwnsbwirstsoqevv.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
```

**On Vercel:** add the same two variables under *Project → Settings → Environment Variables*, then redeploy. Without them the storefront shows the built-in starter catalog and the admin can't sign in.

New inquiries (from the Bespoke Estimator) and saved quotes can be viewed in the Supabase dashboard → *Table Editor*.

## Studio Admin (Add, Edit & Remove Products)

Open **http://localhost:5173/admin** (or click **Studio Admin** in the footer of the site):

- Enter your studio email and tap **Email Me a Sign-in Link**, then open the link in the email. Only emails listed in the `admin_users` table can sign in — new sign-ups are turned off.
- Add new rugs, wall art, or handbags with multiple sizes, `KSh` prices, yarn colour swatches, and real photo uploads (stored in Supabase Storage).
- Edit or remove any piece — changes go live for every visitor immediately.
- Client quotes are saved online when you save, print or share them, so the QR code's "see it on your floor" preview works on the customer's phone.
- Use **Export JSON** to back up your catalog and **Import JSON** to restore one.

To add another admin: create the user in Supabase → *Authentication → Users → Add user*, then run
`insert into admin_users (user_id) select id from auth.users where email = 'their@email.com';` in the SQL editor.

## Updating Contact Details, Prices & Products

All business details, prices, rug size tiers, and products live in one file:

- `src/data/tuftlyConfig.js`
  - `BRAND_CONFIG.whatsappNumber` — already set to `254118899336` (`0118899336`)
  - `BRAND_CONFIG.instagramHandle` — update to your real Instagram username (without `@`)
  - `BRAND_CONFIG.email` — update to your studio email
  - `PRODUCTS` — the starter catalog (used only when the database isn't connected; edit live pieces in Studio Admin)
  - `RUG_PRICING_TIERS` & `OTHER_PRICING_SUMMARY` — update your studio rate card

## Replacing Placeholder Photography with Your Own Pieces

All images live in `public/images/`. When you photograph your own finished rugs, wall art, or handbags, drop them into `public/images/` and either keep the same filenames or update the `image` paths in `src/data/tuftlyConfig.js`.

## Hosting on Vercel (Free)

This project is pre-configured for Vercel via `vercel.json` (Vite build settings, SPA `/admin` route rewrites, and image caching).

### Option A — Deploy via GitHub + Vercel Dashboard (Recommended)
1. Push this folder to a GitHub repository.
2. Sign in at [vercel.com](https://vercel.com) → **Add New Project** → import your `tuftly` repo.
3. Vercel automatically detects **Vite** (`npm run build` → `dist`). Click **Deploy**.
4. Add the two `VITE_SUPABASE_*` environment variables (see **Database** above) before deploying.
5. Once live, your storefront is at `https://your-project.vercel.app` and your Studio Admin is at `https://your-project.vercel.app/admin`.

### Option B — Deploy Directly from Terminal (No GitHub Needed)
```powershell
npx vercel
```
Follow the quick prompts to log in and deploy, then run `npx vercel --prod` whenever you want to publish updates live.

