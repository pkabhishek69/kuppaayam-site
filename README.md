# Kuppaayam Clothing Company

Interactive storefront (clothing rail, lookbook, fitting room, shop, bag) plus an admin panel at `/admin.html`. Static HTML, CSS and JS: no build step.

## Admin panel setup (one time, about 10 minutes)

1. Create a free project at https://supabase.com.
2. Supabase → **SQL Editor** → New query. Paste in `supabase/setup.sql`, change `owner@example.com` on the last line to the shop owner's email, and click **Run**.
3. Supabase → **Authentication → Users → Add user**. Use the same email and choose a password. Under **Authentication → Sign In / Providers**, turn off "Allow new users to sign up".
4. Supabase → **Project Settings → API**. Copy the **Project URL** and the **anon public** key into `config.js`.
5. Push to GitHub. Vercel redeploys on its own.
6. Open `https://your-site/admin.html`, sign in, and click **Import the current demo products** if you want to start from what the site shows now.

## How the admin works

- Add a product: name, category, price, optional old price and badge, description, fabric and fit.
- Sizes: tick the sizes sold. Quantity per size is optional. Empty means not tracked, 0 shows that size as sold out. When every size is tracked and 3 or fewer are left, the site shows an "ONLY N LEFT" badge on its own.
- Colours: upload one photo per colour. The background is removed in the browser, stray bits and stands are cleaned up, a thin hook at the top is trimmed, and the shirt is previewed on a hanger. Use the **Trim the top** slider to remove a store hanger, or tick **Keep the original background** if a cut-out goes wrong.
- Until Supabase is connected, or while it has no products, the site shows the built-in demo products.

## Notes

- Background removal uses `@imgly/background-removal` (AGPL-3.0), loaded from a CDN. This repo is public, which keeps that licence satisfied. If the repo is made private, check the licence terms or buy IMG.LY's commercial licence.
- Supabase free projects pause after about a week with no visits. Resume them from the Supabase dashboard.
- Shirt photos were supplied by the client. Tee and lookbook photos are from Pexels: dayong tien, Marina Podrez, Hanna Pad, Antonio Bracho, Souhityo Das, MART PRODUCTION, the Amritdev.
