# NOSH — A Culinary Kitchen

Restaurant-focused responsive website for NOSH in Qazi Bagh, KP Road, Anantnag. React + Vite frontend and a dedicated Supabase Postgres/Auth/Storage backend.

## Website features
- Restaurant landing page, story, menu, video, visit details and directions
- Menu category filtering and search; add-to-bag controls
- Cart and WhatsApp order handoff
- Supabase email/password sign-up and sign-in
- Customer order persistence for signed-in users, with database-side price calculation
- Table request flow (WhatsApp confirmation; database record for signed-in users)
- Public enquiry form with database persistence and WhatsApp follow-up
- Full 72-item public-listing menu seeded into Supabase (prices and availability must be verified by the owner)
- Staff/admin dashboard for reviewing orders, table requests and customer enquiries; updating their statuses; and managing menu prices and availability, plus adding menu items
- Supabase Storage bucket for restaurant media
- RLS policies for profiles, menu, orders, reservations, settings, promotions and activity

## Run
- Install Node.js 20+
- `npm install`
- Copy `.env.example` to `.env.local` and add the NOSH Supabase URL and publishable key
- `npm run dev`
- `npm run build` for production output in `dist/`

## Supabase
Dedicated project ref: `hbsazmdslhqzogryhoqh` (Asia South / Mumbai region). The database schema and order RPC have already been applied to this project. The migration files are included for reproducibility. Supabase Auth uses email/password. The publishable key is intended for browser use; never add a service-role/secret key to the client.

### Create first admin
Follow `ADMIN_SETUP.md` after the owner signs up. Admin promotion is a manual owner-controlled database action; role cannot be self-edited through the website.

## Deploy
Connect the GitHub repo to Cloudflare Pages using Git integration. Production branch: `main`; build command: `npm run build`; output directory: `dist`. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` to the Cloudflare Pages environment settings. Add the production domain to Supabase Auth redirect URLs. Cloudflare account authorization and first project creation must be completed by the account owner in the Cloudflare dashboard; this repository connection alone does not deploy the site.

## Owner verification before launch
The 72-item menu was transcribed from a public third-party listing last updated 16 Oct 2026; verify every item, price, dietary tag and image with the restaurant before launch. The menu's dish images are illustrative stock photos, not verified NOSH food photography. Verify phone numbers, opening hours, address, booking policy and social accounts. Public listings disagree on hours; the website therefore asks visitors to call. Replace sample stock food imagery with actual restaurant photography. Orders and table requests need direct restaurant confirmation; no payment gateway is configured.