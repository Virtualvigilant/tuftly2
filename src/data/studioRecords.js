import { QUOTE_IMAGES_BUCKET, isSupabaseConfigured, supabase } from '../lib/supabase';
import { uploadPublicImage } from './productStore';

/**
 * Saves a client quote (and its rug preview image) so the QR code on the
 * quote sheet opens the floor preview on any phone. Admin only.
 */
export async function saveClientQuote(quote) {
  if (!isSupabaseConfigured) throw new Error('Database is not connected.');

  let rugImageUrl = quote.publicImageUrl || null;
  if (quote.rugImageDataUrl?.startsWith('data:')) {
    rugImageUrl = await uploadPublicImage(
      QUOTE_IMAGES_BUCKET,
      `${quote.id}.jpg`,
      quote.rugImageDataUrl
    );
  }

  const validUntil = new Date();
  validUntil.setDate(validUntil.getDate() + (Number(quote.validDays) || 14));

  const { error } = await supabase.from('quotes').upsert({
    id: quote.id,
    customer_name: quote.customerName || null,
    product_id: quote.productId || null,
    width_cm: Math.round(quote.widthCm),
    height_cm: Math.round(quote.heightCm),
    price_kes: Math.round(quote.priceKES) || 0,
    delivery_time: quote.deliveryTime || null,
    notes: quote.notes || null,
    rug_image_url: rugImageUrl,
    palette: (quote.colors || []).map((c) => c.hex),
    yarn_breakdown: quote.yarnBreakdown || null,
    valid_until: validUntil.toISOString().slice(0, 10),
  });
  if (error) throw error;
  return rugImageUrl;
}

/** Public lookup used by the /preview floor viewer. Returns null if not found. */
export async function fetchClientQuote(quoteId) {
  if (!isSupabaseConfigured || !quoteId) return null;
  const { data, error } = await supabase.rpc('get_quote', { p_quote_id: quoteId });
  if (error) throw error;
  return data?.[0] || null;
}

/** Records a website brief (e.g. from the Bespoke Estimator) as a new inquiry. */
export async function submitInquiry(inquiry) {
  if (!isSupabaseConfigured) return;
  const { error } = await supabase.from('inquiries').insert({
    piece_type: inquiry.pieceType,
    size_description: inquiry.sizeDescription?.slice(0, 200) || null,
    width_cm: inquiry.widthCm || null,
    length_cm: inquiry.lengthCm || null,
    finish: inquiry.finish?.slice(0, 80) || null,
    palette: inquiry.palette?.slice(0, 120) || null,
    estimate_low_kes: inquiry.estimateLow ?? null,
    estimate_high_kes: inquiry.estimateHigh ?? null,
    notes: inquiry.notes?.slice(0, 2000) || null,
    source: inquiry.source || 'website',
  });
  if (error) throw error;
}
