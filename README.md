# Business Connect
A multi-business mobile landing page generator for QR and NFC products. One administrator, many businesses; each permanent URL uses `/b/slug`.

## Setup
1. Install Node.js 22 or newer. Create a Supabase project. In SQL Editor run `supabase/schema.sql` once on a fresh project.
2. In Supabase Authentication > Users, create a user with your email and password. Copy the user UUID. In SQL Editor run `insert into public.admins(id) values ('YOUR-USER-UUID');`. Disable public sign-ups in Auth settings. The admin allowlist is enforced by RLS even if other users exist.
3. Copy `.env.example` to `.env.local`. Enter your Supabase project URL and public anon key (never use the service-role key in a NEXT_PUBLIC variable).
4. Run `npm install` then `npm run dev`. Open http://localhost:3000/admin and sign in.
5. Create a business, add name/category/logo, choose theme, add links (Google review share link, Maps share link, Instagram URL, WhatsApp `https://wa.me/91XXXXXXXXXX`, etc.). Save and publish. Download QR PNG or copy the page URL.

## Deployment
Push the project to a private GitHub repository. Import into Vercel as a Next.js project, configure the two environment variables, and deploy. Use a hosting plan that permits commercial use. Connect your own domain in Vercel and DNS. Open the admin dashboard on the FINAL domain before generating any printed QR codes or programming NFC tags. The QR contains that exact URL. Slugs are locked after initial save by the save function; links can be edited without changing the printed code. Deleting/unpublishing a business disables public access. Keep your domain renewed.

## Functionality
- Secure admin allowlist and password sign-in, database row-level security, CRUD, search, draft/publish.
- Mobile business pages with 1–12 links, icons, optional subtitles, light/dark themes, accent color, logo upload, live preview.
- QR PNG (1000 px) and permanent URL; NFC tags should store the same URL.
- Page view and button-click counts, per-link analytics, aggregate stats. These are raw events, not unique visitors or completed reviews; bot traffic can inflate counts. No personal visitor identifiers are recorded by the app.
- Atomic business/link saves; removing a link retains historical click count at business level but loses its per-link attribution.

## Before production
Run `npm run build`, test authenticated and anonymous access, create and edit a sample business, scan the downloaded QR with two mobile devices, test each external URL, verify counts and draft access. Use a genuine Google review link, do not incentivize reviews or filter unhappy customers. Add rate limiting/bot mitigation to the public analytics endpoint and database RPC before high traffic. Back up the database, monitor storage, and remove unused uploaded logos periodically. Owner self-service accounts, billing, custom domains per client and payment integrations are not included; this is the master-admin MVP. No live Supabase credentials are bundled.
