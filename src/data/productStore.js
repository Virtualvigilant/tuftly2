import { PRODUCTS as DEFAULT_PRODUCTS } from './tuftlyConfig';
import { PRODUCT_IMAGES_BUCKET, isSupabaseConfigured, supabase } from '../lib/supabase';

// Last catalog fetched from Supabase, so repeat visitors see it instantly.
const CACHE_KEY = 'tuftly_catalog_cache_v2';
// Where the old browser-only admin saved the catalog before the database existed.
const LEGACY_STORAGE_KEY = 'tuftly_catalog_products_v1';

export const CATEGORY_LABELS = {
  rugs: 'Sculptural Rug',
  'wall-art': 'Gallery Wall Art',
  handbags: "Women's Handbag",
};

function rowToProduct(row) {
  const sizes = [...(row.product_sizes || [])]
    .sort((a, b) => a.sort_order - b.sort_order)
    .map((s) => ({ label: s.label, price: s.price_kes }));
  return {
    id: row.id,
    name: row.name,
    category: row.category,
    categoryLabel: CATEGORY_LABELS[row.category] || 'Tuftly Piece',
    badge: row.badge || '',
    image: row.image_url,
    leadTime: row.lead_time || '',
    pile: row.pile || '',
    materials: row.materials || '',
    description: row.description || '',
    palette: row.palette || [],
    sizes,
  };
}

/** Instant first paint: cached database catalog, else the built-in starter catalog. */
export function getInitialCatalog() {
  try {
    const raw = window.localStorage.getItem(CACHE_KEY);
    const parsed = raw ? JSON.parse(raw) : null;
    if (Array.isArray(parsed) && parsed.length) return parsed;
  } catch {
    // ignore unavailable or corrupted cache
  }
  return DEFAULT_PRODUCTS;
}

/** Loads the live catalog from Supabase (published pieces, or all pieces for admins). */
export async function fetchCatalogProducts() {
  if (!isSupabaseConfigured) return DEFAULT_PRODUCTS;
  const { data, error } = await supabase
    .from('products')
    .select('*, product_sizes(label, price_kes, sort_order)')
    .order('sort_order', { ascending: true })
    .order('created_at', { ascending: true });
  if (error) throw error;
  const products = data.map(rowToProduct);
  try {
    window.localStorage.setItem(CACHE_KEY, JSON.stringify(products));
  } catch {
    // cache is optional
  }
  return products;
}

/** Creates or updates one product and replaces its sizes (admin only). */
export async function saveProduct(product, { sortOrder } = {}) {
  const payload = {
    id: product.id,
    name: product.name,
    category: product.category,
    badge: product.badge,
    image: product.image,
    leadTime: product.leadTime,
    pile: product.pile,
    materials: product.materials,
    description: product.description,
    palette: product.palette || [],
    sizes: (product.sizes || []).map((s) => ({ label: s.label, price: Number(s.price) })),
  };
  if (Number.isFinite(sortOrder)) payload.sortOrder = sortOrder;
  const { error } = await supabase.rpc('save_product', { p_product: payload });
  if (error) throw error;
}

export async function deleteProduct(productId) {
  const { error } = await supabase.from('products').delete().eq('id', productId);
  if (error) throw error;
}

function slugify(text) {
  return (
    String(text || 'piece')
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/(^-|-$)/g, '')
      .slice(0, 48) || 'piece'
  );
}

export function dataUrlToBlob(dataUrl) {
  const [meta, base64] = dataUrl.split(',');
  const mime = /data:([^;]+)/.exec(meta)?.[1] || 'image/jpeg';
  const bytes = atob(base64);
  const arr = new Uint8Array(bytes.length);
  for (let i = 0; i < bytes.length; i += 1) arr[i] = bytes.charCodeAt(i);
  return new Blob([arr], { type: mime });
}

/** Uploads an image (Blob or data URL) to a public bucket and returns its public URL. */
export async function uploadPublicImage(bucket, path, image) {
  const blob = typeof image === 'string' ? dataUrlToBlob(image) : image;
  const { error } = await supabase.storage.from(bucket).upload(path, blob, {
    contentType: blob.type || 'image/jpeg',
    cacheControl: '31536000',
    upsert: true,
  });
  if (error) throw error;
  return supabase.storage.from(bucket).getPublicUrl(path).data.publicUrl;
}

/** Compresses a photo from the admin's device and uploads it to Supabase Storage. */
export async function uploadProductPhoto(file, productName) {
  const dataUrl = await compressImageFile(file, 1600, 0.85);
  const path = `${slugify(productName)}-${Date.now().toString(36)}.jpg`;
  return uploadPublicImage(PRODUCT_IMAGES_BUCKET, path, dataUrl);
}

/**
 * Saves a list of products into the database, keeping their order. Photos that
 * were stored inside the browser (data URLs) are uploaded to Storage first.
 */
export async function importProducts(products, onProgress) {
  let done = 0;
  for (const [index, raw] of products.entries()) {
    if (!raw?.id || !raw?.name || !Array.isArray(raw.sizes) || raw.sizes.length === 0) {
      continue;
    }
    const product = { ...raw };
    if (typeof product.image === 'string' && product.image.startsWith('data:')) {
      product.image = await uploadPublicImage(
        PRODUCT_IMAGES_BUCKET,
        `${slugify(product.name)}-${Date.now().toString(36)}.jpg`,
        product.image
      );
    }
    await saveProduct(product, { sortOrder: (index + 1) * 10 });
    done += 1;
    onProgress?.(done);
  }
  return done;
}

/** Products saved by the old browser-only admin on this device, if any. */
export function readLegacyLocalCatalog() {
  try {
    const raw = window.localStorage.getItem(LEGACY_STORAGE_KEY);
    const parsed = raw ? JSON.parse(raw) : null;
    return Array.isArray(parsed) && parsed.length ? parsed : null;
  } catch {
    return null;
  }
}

export function clearLegacyLocalCatalog() {
  try {
    window.localStorage.removeItem(LEGACY_STORAGE_KEY);
  } catch {
    // ignore
  }
}

/**
 * Compresses an uploaded image file client-side to a crisp JPEG data URL
 * so studio photos load fast.
 */
export function compressImageFile(file, maxDimension = 960, quality = 0.82) {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onerror = () => reject(new Error('Could not read the selected image file.'));
    reader.onload = () => {
      const img = new Image();
      img.onerror = () => reject(new Error('Unsupported or corrupted image file.'));
      img.onload = () => {
        let { width, height } = img;
        if (width > maxDimension || height > maxDimension) {
          if (width >= height) {
            height = Math.round((height * maxDimension) / width);
            width = maxDimension;
          } else {
            width = Math.round((width * maxDimension) / height);
            height = maxDimension;
          }
        }
        const canvas = document.createElement('canvas');
        canvas.width = width;
        canvas.height = height;
        const ctx = canvas.getContext('2d');
        ctx.drawImage(img, 0, 0, width, height);
        const dataUrl = canvas.toDataURL('image/jpeg', quality);
        resolve(dataUrl);
      };
      img.src = reader.result;
    };
    reader.readAsDataURL(file);
  });
}
