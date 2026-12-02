import { createClient } from '@supabase/supabase-js';

const SUPABASE_URL = import.meta.env.VITE_SUPABASE_URL;
const SUPABASE_KEY = import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

/**
 * True when the Supabase environment variables are present. Without them the
 * storefront falls back to the built-in catalog in tuftlyConfig.js and the
 * Studio Admin explains how to connect the database.
 */
export const isSupabaseConfigured = Boolean(SUPABASE_URL && SUPABASE_KEY);

export const supabase = isSupabaseConfigured
  ? createClient(SUPABASE_URL, SUPABASE_KEY, {
      auth: {
        persistSession: true,
        autoRefreshToken: true,
        detectSessionInUrl: true,
        // Implicit flow lets the emailed sign-in link work in whichever browser opens it.
        flowType: 'implicit',
      },
    })
  : null;

export const PRODUCT_IMAGES_BUCKET = 'product-images';
export const QUOTE_IMAGES_BUCKET = 'quote-images';
