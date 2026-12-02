-- Tuftly — Row Level Security, public quote lookup, and Storage buckets
--
-- Access model:
--   • Anyone (anon):  read published products + sizes, submit an inquiry,
--                     look up a single quote by id via get_quote().
--   • Admins:         full access to everything (rows in public.admin_users).

-- ─────────────────────────────────────────────────────────────
-- Admin check
-- ─────────────────────────────────────────────────────────────
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.admin_users where user_id = (select auth.uid())
  );
$$;

revoke execute on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- ─────────────────────────────────────────────────────────────
-- Enable RLS
-- ─────────────────────────────────────────────────────────────
alter table public.admin_users   enable row level security;
alter table public.products      enable row level security;
alter table public.product_sizes enable row level security;
alter table public.quotes        enable row level security;
alter table public.inquiries     enable row level security;
alter table public.orders        enable row level security;

-- admin_users: an admin can see the admin list; changes are made from the dashboard / SQL.
create policy "Admins can view admin list"
  on public.admin_users for select
  to authenticated
  using ((select public.is_admin()));

-- products
create policy "Public can view published products"
  on public.products for select
  to anon, authenticated
  using (is_published or (select public.is_admin()));

create policy "Admins can insert products"
  on public.products for insert to authenticated
  with check ((select public.is_admin()));

create policy "Admins can update products"
  on public.products for update to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy "Admins can delete products"
  on public.products for delete to authenticated
  using ((select public.is_admin()));

-- product_sizes
create policy "Public can view sizes of published products"
  on public.product_sizes for select
  to anon, authenticated
  using (
    exists (
      select 1 from public.products p
      where p.id = product_sizes.product_id
        and (p.is_published or (select public.is_admin()))
    )
  );

create policy "Admins can insert sizes"
  on public.product_sizes for insert to authenticated
  with check ((select public.is_admin()));

create policy "Admins can update sizes"
  on public.product_sizes for update to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy "Admins can delete sizes"
  on public.product_sizes for delete to authenticated
  using ((select public.is_admin()));

-- quotes: admin-only table access (public reads go through get_quote)
create policy "Admins manage quotes"
  on public.quotes for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

-- inquiries: anyone may submit a fresh inquiry; only admins can read/manage
create policy "Anyone can submit an inquiry"
  on public.inquiries for insert
  to anon, authenticated
  with check (status = 'new');

create policy "Admins can view inquiries"
  on public.inquiries for select to authenticated
  using ((select public.is_admin()));

create policy "Admins can update inquiries"
  on public.inquiries for update to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

create policy "Admins can delete inquiries"
  on public.inquiries for delete to authenticated
  using ((select public.is_admin()));

-- orders: admin only
create policy "Admins manage orders"
  on public.orders for all to authenticated
  using ((select public.is_admin())) with check ((select public.is_admin()));

-- ─────────────────────────────────────────────────────────────
-- Public quote lookup for the Floor Space Viewer (/preview?qid=...)
-- Returns one quote by exact id without exposing the phone number
-- or allowing anyone to list all quotes.
-- ─────────────────────────────────────────────────────────────
create or replace function public.get_quote(p_quote_id text)
returns table (
  id            text,
  customer_name text,
  width_cm      integer,
  height_cm     integer,
  price_kes     integer,
  delivery_time text,
  notes         text,
  rug_image_url text,
  palette       text[],
  valid_until   date
)
language sql
stable
security definer
set search_path = ''
as $$
  select q.id, q.customer_name, q.width_cm, q.height_cm, q.price_kes,
         q.delivery_time, q.notes, q.rug_image_url, q.palette, q.valid_until
  from public.quotes q
  where q.id = p_quote_id;
$$;

revoke execute on function public.get_quote(text) from public;
grant execute on function public.get_quote(text) to anon, authenticated;

-- ─────────────────────────────────────────────────────────────
-- Storage buckets
--   product-images: catalog photos uploaded from Studio Admin
--   quote-images:   rug previews generated by the Tufting Toolkit
-- Both are public-read (served by URL); only admins can write.
-- ─────────────────────────────────────────────────────────────
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('product-images', 'product-images', true, 5242880,
     array['image/jpeg', 'image/png', 'image/webp']),
  ('quote-images',   'quote-images',   true, 5242880,
     array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

create policy "Admins can list Tuftly images"
  on storage.objects for select to authenticated
  using (bucket_id in ('product-images', 'quote-images') and (select public.is_admin()));

create policy "Admins can upload Tuftly images"
  on storage.objects for insert to authenticated
  with check (bucket_id in ('product-images', 'quote-images') and (select public.is_admin()));

create policy "Admins can update Tuftly images"
  on storage.objects for update to authenticated
  using (bucket_id in ('product-images', 'quote-images') and (select public.is_admin()))
  with check (bucket_id in ('product-images', 'quote-images') and (select public.is_admin()));

create policy "Admins can delete Tuftly images"
  on storage.objects for delete to authenticated
  using (bucket_id in ('product-images', 'quote-images') and (select public.is_admin()));
