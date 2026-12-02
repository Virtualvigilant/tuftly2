-- Tuftly — Seed catalog (generated from src/data/tuftlyConfig.js PRODUCTS)
-- Safe to re-run: products upsert by id; sizes are replaced per product.

insert into public.products (id, name, category, badge, image_url, lead_time, pile, materials, description, palette, sort_order) values
  ('savanna-contour-rug', 'Savanna Contour', 'rugs', 'Signature Piece', '/images/rug-savanna-contour.jpg', '10 – 14 days', '18mm Hand-Carved Cut Pile',
   'Premium wool-acrylic blend, natural monk’s cloth, non-slip cotton canvas backing',
   'An organic, free-form silhouette sculpted with layered 3D relief channels in warm ivory, oat linen, and muted olive moss.',
   array['#F7F2E8', '#D9CCB8', '#5D6632']::text[], 10),
  ('rose-atelier-rug', 'Blush Arch No. 02', 'rugs', 'Client Favourite', '/images/rug-rose-atelier.jpg', '10 – 16 days', '16mm Beveled Plush Pile',
   'Soft combed yarn, hand-sheared architectural arches, reinforced wool binding',
   'Architectural arches and gentle botanical waves rendered in our signature dusty rose, warm cream, and soft oat tones.',
   array['#C57D82', '#F8F3EB', '#DFB6B2']::text[], 20),
  ('boucle-dune-rug', 'Dune Ripple Runner & Rug', 'rugs', 'Minimalist Edition', '/images/rug-boucle-dune.jpg', '10 – 14 days', 'Dual-Height Cut & Loop Bouclé',
   'Textured high-low loop & cut yarn, breathable natural latex, cotton twill edge',
   'Monochrome tonal serenity. Sculpted topographic ridges create subtle shadow play across hallways and serene bedrooms.',
   array['#FBF8F2', '#EAE1D2', '#CBBFA9']::text[], 30),
  ('botanical-relief-wallart', 'Moss & Linen Relief', 'wall-art', '3D Sculpture', '/images/wallart-botanical-relief.jpg', '7 – 12 days', 'Multi-Depth 12mm – 26mm Relief',
   'Varied wool textures, concealed solid timber hanging cleat, archival felt back',
   'A gallery-scale textile landscape combining plush moss-olive ridges, creamy bouclé dunes, and whisper-soft dusty rose accents.',
   array['#5D6632', '#F4EDE2', '#C57D82']::text[], 40),
  ('rose-horizon-wallart', 'Rose Horizon Tondo', 'wall-art', 'Oak Framed', '/images/wallart-rose-horizon.jpg', '7 – 10 days', '15mm Sculpted Velvet Cut',
   'Hand-tufted yarn inlaid inside a slim natural white oak circular frame',
   'A serene circular textile medallion capturing sunset dunes in blush rose, warm ivory, and sand — ready to hang out of the box.',
   array['#C57D82', '#F8F4EC', '#D6C7B2']::text[], 50),
  ('rose-cloud-tote', 'The Rose Cloud Tote', 'handbags', 'Limited Batch', '/images/bag-rose-cloud.jpg', '5 – 8 days', 'Dense 10mm Micro-Tuft',
   'Hand-tufted wool body, structured camel leather handles, satin-cotton lining, magnetic brass clasp',
   'Playful yet unmistakably poised. A structured mini tote featuring swirling dusty rose and cream wool contours with tailored leather handles.',
   array['#C57D82', '#FBF8F3', '#A6754B']::text[], 60),
  ('olive-atelier-clutch', 'The Olive Atelier Shoulder Bag', 'handbags', 'Evening Edit', '/images/bag-olive-atelier.jpg', '5 – 8 days', 'Carved 10mm Checker-Wave Pile',
   'Sculpted olive & ivory tuft, tan leather piping, detachable brushed gold chain, interior zip pocket',
   'Designed for gallery openings and effortless dinners. Tactile olive and ivory wool relief framed with warm leather trim and a gold chain.',
   array['#5D6632', '#F6F1E7', '#B8955A']::text[], 70)
on conflict (id) do update set
  name = excluded.name, category = excluded.category, badge = excluded.badge,
  image_url = excluded.image_url, lead_time = excluded.lead_time, pile = excluded.pile,
  materials = excluded.materials, description = excluded.description,
  palette = excluded.palette, sort_order = excluded.sort_order;

delete from public.product_sizes where product_id in ('savanna-contour-rug', 'rose-atelier-rug', 'boucle-dune-rug', 'botanical-relief-wallart', 'rose-horizon-wallart', 'rose-cloud-tote', 'olive-atelier-clutch');

insert into public.product_sizes (product_id, label, price_kes, sort_order) values
  ('savanna-contour-rug', 'Accent · 80 × 120 cm', 11500, 1),
  ('savanna-contour-rug', 'Studio · 120 × 180 cm', 21000, 2),
  ('savanna-contour-rug', 'Living · 160 × 230 cm', 34500, 3),
  ('savanna-contour-rug', 'Grand · 200 × 300 cm', 52000, 4),
  ('rose-atelier-rug', 'Accent · 80 × 120 cm', 10500, 1),
  ('rose-atelier-rug', 'Studio · 120 × 180 cm', 19500, 2),
  ('rose-atelier-rug', 'Living · 160 × 230 cm', 32000, 3),
  ('rose-atelier-rug', 'Grand · 200 × 300 cm', 48500, 4),
  ('boucle-dune-rug', 'Runner · 70 × 200 cm', 14500, 1),
  ('boucle-dune-rug', 'Studio · 120 × 180 cm', 20500, 2),
  ('boucle-dune-rug', 'Living · 160 × 230 cm', 33500, 3),
  ('boucle-dune-rug', 'Grand · 200 × 300 cm', 50000, 4),
  ('botanical-relief-wallart', 'Medium · 50 × 70 cm', 8500, 1),
  ('botanical-relief-wallart', 'Gallery · 70 × 100 cm', 14500, 2),
  ('botanical-relief-wallart', 'Statement · 90 × 130 cm', 22500, 3),
  ('rose-horizon-wallart', 'Compact · 45 cm Diameter', 7200, 1),
  ('rose-horizon-wallart', 'Gallery · 65 cm Diameter', 12800, 2),
  ('rose-horizon-wallart', 'Feature · 85 cm Diameter', 18500, 3),
  ('rose-cloud-tote', 'Mini Tote · 24 × 20 × 10 cm', 6800, 1),
  ('rose-cloud-tote', 'Day Tote · 32 × 26 × 12 cm', 9200, 2),
  ('olive-atelier-clutch', 'Shoulder Clutch · 25 × 15 × 7 cm', 5800, 1),
  ('olive-atelier-clutch', 'Evening Medium · 29 × 18 × 8 cm', 7500, 2);
