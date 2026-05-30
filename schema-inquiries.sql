-- ============================================
-- Inquiries table - add-on to SignalMoto schema
-- Run this in Supabase SQL Editor
-- ============================================

create table if not exists inquiries (
  id bigserial primary key,
  name text not null,
  phone text not null,
  email text default '',
  message text not null,
  created_at timestamptz default now()
);

alter table inquiries enable row level security;

-- Anyone can submit
drop policy if exists p_insert_inquiries on inquiries;
create policy p_insert_inquiries on inquiries for insert with check (true);

-- Only admins can read/delete
drop policy if exists p_admin_inquiries_read on inquiries;
create policy p_admin_inquiries_read on inquiries for select
  using ((auth.jwt() ->> 'email') in (select email from admin_emails));

drop policy if exists p_admin_inquiries_del on inquiries;
create policy p_admin_inquiries_del on inquiries for delete
  using ((auth.jwt() ->> 'email') in (select email from admin_emails));
