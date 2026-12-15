# NOSH — A Culinary Kitchen

Restaurant-focused responsive website for NOSH in Qazi Bagh, KP Road, Anantnag. React + Vite frontend and a dedicated Supabase Postgres/Auth/Storage backend.

## Website features
- Restaurant landing page, story, menu, video, visit details and directions
- Menu category filtering and search; add-to-bag controls
- Cart and WhatsApp order handoff
- Supabase email/password sign-up and sign-in
- Customer order persistence for signed-in users, with database-side price calculation
- Table request flow (WhatsApp confirmation; database record for signed-in users)
- Staff/admin dashboard for viewing orders and reservations, changing order/booking status, and adding menu items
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
Connect the GitHub repo to Cloudflare Pages. Build command: `npm run build`; output directory: `dist`. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` to the Cloudflare Pages environment settings. Add the production domain to Supabase Auth redirect URLs.

## Owner verification before launch
The menu displayed without database content is a sample, not an authenticated full menu. Verify every item, price, dietary tag and image with the restaurant. Verify phone numbers, opening hours, address, booking policy and social accounts. Public listings disagree on hours; the website therefore asks visitors to call. Replace sample stock food imagery with actual restaurant photography. Orders and table requests need direct restaurant confirmation; no payment gateway is configured.