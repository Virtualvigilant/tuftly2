-- Tuftly — Atomic product save for Studio Admin
-- Upserts a product and replaces its sizes in one transaction.
-- Runs as the caller (security invoker), so RLS still applies.
--
-- p_product shape (matches the app's product objects):
--   { id, name, category, badge, image, leadTime, pile, materials,
--     description, palette: [hex...], sizes: [{label, price}...],
--     sortOrder? (optional; new pieces go to the top when omitted) }

create or replace function public.save_product(p_product jsonb)
returns text
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_id   text := nullif(trim(p_product->>'id'), '');
  v_sort integer := (p_product->>'sortOrder')::integer;
begin
  if not public.is_admin() then
    raise exception 'Only Tuftly studio admins can save products' using errcode = '42501';
  end if;
  if v_id is null then
    raise exception 'Product id is required';
  end if;
  if jsonb_typeof(p_product->'sizes') is distinct from 'array'
     or jsonb_array_length(p_product->'sizes') = 0 then
    raise exception 'At least one size with a KSh price is required';
  end if;

  insert into public.products (
    id, name, category, badge, image_url, lead_time, pile, materials,
    description, palette, sort_order
  )
  values (
    v_id,
    p_product->>'name',
    p_product->>'category',
    p_product->>'badge',
    p_product->>'image',
    p_product->>'leadTime',
    p_product->>'pile',
    p_product->>'materials',
    p_product->>'description',
    coalesce(
      array(select jsonb_array_elements_text(
        case when jsonb_typeof(p_product->'palette') = 'array'
             then p_product->'palette' else '[]'::jsonb end)),
      '{}'
    ),
    coalesce(v_sort, (select coalesce(min(sort_order), 0) - 10 from public.products))
  )
  on conflict (id) do update set
    name        = excluded.name,
    category    = excluded.category,
    badge       = excluded.badge,
    image_url   = excluded.image_url,
    lead_time   = excluded.lead_time,
    pile        = excluded.pile,
    materials   = excluded.materials,
    description = excluded.description,
    palette     = excluded.palette,
    sort_order  = coalesce(v_sort, public.products.sort_order);

  delete from public.product_sizes where product_id = v_id;

  insert into public.product_sizes (product_id, label, price_kes, sort_order)
  select v_id, trim(s->>'label'), round((s->>'price')::numeric)::integer, t.ord
  from jsonb_array_elements(p_product->'sizes') with ordinality as t(s, ord);

  return v_id;
end;
$$;

revoke execute on function public.save_product(jsonb) from public, anon;
grant execute on function public.save_product(jsonb) to authenticated;
