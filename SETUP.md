# SignalMoto — Setup Guide (Supabase Backend)

Your site is now full-stack: real database, real auth, persists across all visitors and devices.
**Cost: $0** on Supabase free tier (500 MB DB, 50k monthly users, 1 GB storage).

## 1. Create a Supabase project (3 min)

1. Go to https://supabase.com and **Sign up** (use GitHub login for speed).
2. Click **New project**.
   - Name: `signalmoto`
   - Database password: pick anything strong (save it somewhere).
   - Region: pick the closest to you.
3. Wait ~1 minute for the project to provision.

## 2. Create the database (1 min)

1. In your Supabase project, click **SQL Editor** (left sidebar).
2. Click **+ New query**.
3. Open the file `schema.sql` (in this folder), copy ALL of it, paste into the editor.
4. Click **Run** (bottom right). You should see "Success. No rows returned."

This creates: `products`, `categories`, `brands`, `orders`, `order_items`, `admin_emails` — with proper security so only admins can edit.

## 3. Make yourself an admin (1 min)

1. In Supabase, go to **Authentication → Users → Add user → Create new user**.
2. Enter your email + a password. Check "Auto Confirm User".
3. Then go back to **SQL Editor**, run:
   ```sql
   insert into admin_emails (email) values ('YOUR_EMAIL_HERE');
   ```

## 4. Connect the site (1 min)

1. In Supabase, click **Project Settings → API**.
2. Copy the two values:
   - **Project URL** (e.g. `https://abcd1234.supabase.co`)
   - **anon public key** (a long string starting with `eyJ...`)
3. Open `index.html`, find these lines near the top of the `<script>`:
   ```js
   const SUPABASE_URL = 'YOUR_SUPABASE_URL';
   const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';
   ```
4. Replace with your actual values.
5. Save the file.

## 5. Push live

```bash
cd /Users/abhaychaudhary/orders-website
git add . && git commit -m "Connect Supabase backend" && git push
```

Wait ~30 seconds and your live site at https://achaudhary-or.github.io/glow-ride/ will be running on the real database.

## Logging in
Click **Admin Login** on the site → use the email + password you created in step 3.

## Adding more admins
Run in SQL Editor:
```sql
insert into admin_emails (email) values ('another@example.com');
```
Then create that auth user in Authentication → Users.

## Image uploads (optional, later)
Supabase **Storage** lets you upload product photos directly (no URLs needed). Tell me when you want this and I'll add the upload UI.
