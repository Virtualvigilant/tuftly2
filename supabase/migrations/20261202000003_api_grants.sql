-- Tuftly — Data API grants
-- This project does not auto-grant new tables to the API roles, so grant
-- exactly what each role needs. RLS policies still decide which rows apply.

-- Public website visitors (publishable / anon key)
grant select on public.products, public.product_sizes to anon;
grant insert on public.inquiries to anon;

-- Signed-in users (RLS limits every write — and most reads — to admins)
grant select on public.products, public.product_sizes to authenticated;
grant insert on public.inquiries to authenticated;
grant select on public.admin_users to authenticated;
grant insert, update, delete on public.products, public.product_sizes to authenticated;
grant select, insert, update, delete on public.quotes, public.orders to authenticated;
grant select, update, delete on public.inquiries to authenticated;

grant usage on sequence public.order_number_seq to authenticated;
grant usage on sequence public.product_sizes_id_seq to authenticated;
