# NOSH — A Culinary Kitchen

Responsive, multi-page restaurant website for NOSH in Qazi Bagh, KP Road, Anantnag. React + Vite frontend with Supabase Postgres/Auth/Storage and a Cloudflare Worker deployment.

## Public pages
- Home, Our Story, Full Menu, one page per menu category, Gallery, Reviews, Contact
- Order Online, customer account/order history, order tracking, table reservation requests
- Continuous maintenance/testing notice and call/WhatsApp contact: +91 84938 30840

## Ordering and operations
- Menu reads from Supabase; current database contains 72 menu items across active categories.
- Customer sign-in is required to place orders. Prices are calculated server-side from the live menu.
- Delivery orders require browser location and are server-validated within a 5 km radius of the listed NOSH coordinates (33.73738, 75.15018). Pickup is also available.
- Each order gets a private 12-character tracking code. Customers use order number + tracking code; the public tracking Edge Function returns only status, order type, timestamps and total.
- Table requests and enquiries can be submitted without signing in; staff must confirm requests.
- Role-separated NOSH Control Centre: staff/admin accounts manage orders, table requests, enquiries, menu items, combos and reports; owner/superowner accounts receive a separate Owner Command Centre for team governance, customer insights, audit history, discounts and website controls.
- No payment gateway or live driver GPS is integrated. Delivery charges and final acceptance are confirmed by NOSH.

## Run locally
- Node.js 20+
- `npm install`
- Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` in `.env.local`
- `npm run dev`
- `npm run build` outputs to `dist/`

## Supabase
Project ref: `hbsazmdslhqzogryhoqh` (Mumbai region). Database migrations are in `supabase/migrations`. The `track-order` Edge Function is in `supabase/functions/track-order/index.ts`; the secured `owner-console` Edge Function is in `supabase/functions/owner-console/index.ts`. Both are deployed to the linked project. Never put a Supabase service-role key in frontend code; the public site uses only the publishable key.

### First owner
Create a customer account using the restaurant owner's email, then promote that profile to the protected `owner` role using `ADMIN_SETUP.md`. The owner can invite administrators from the Owner Command Centre. The website does not allow customers to change their own role.

## Cloudflare
The current deployment log showed the project running as a Cloudflare Worker at `nosh-clunery.ovais230823.workers.dev`, rather than a Pages project. Git pushes trigger the connected Cloudflare build/deploy integration. The site uses SPA fallback for nested routes.

## Owner verification before public launch
- The 72 menu items were transcribed from third-party public listings; the restaurant must confirm every dish, price, dietary tag and availability.
- Dish and gallery images currently use illustrative stock photography. They are not verified original NOSH photographs. Replace them with restaurant-owned/approved photos before launch.
- Public business listings have differing details for phone numbers and hours. This website uses the new contact number supplied by the owner and advises callers to confirm operating hours.
- The 5 km delivery check is centred on the public listing coordinates. Confirm the exact restaurant pin and delivery boundary with the owner.
- Orders and table requests remain requests until NOSH confirms them. No payment gateway or live courier GPS is configured.
- Keep the maintenance/testing banner visible until the owner has verified the menu, photos, contact details, service area and admin account.
