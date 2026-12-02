import { isSupabaseConfigured, supabase } from '../lib/supabase';

/**
 * Studio Admin sign-in uses Supabase email magic links. Only emails that
 * already exist as users (sign-ups are disabled) receive a link, and only
 * users listed in public.admin_users can change the catalog.
 */

/** Reads and clears a sign-in error that Supabase put in the URL hash. */
export function takeAuthErrorFromUrl() {
  const hash = window.location.hash.replace(/^#/, '');
  if (!hash.includes('error')) return '';
  const params = new URLSearchParams(hash);
  const code = params.get('error_code') || '';
  const description = params.get('error_description') || params.get('error') || '';
  if (!description) return '';
  window.history.replaceState({}, '', `${window.location.pathname}${window.location.search}`);
  if (code === 'otp_expired') {
    return 'That sign-in link has expired or was already used. Request a new one below.';
  }
  return description.replace(/\+/g, ' ');
}

/**
 * Subscribes to sign-in changes. Fires once right away with the current
 * session (including one restored from an emailed sign-in link).
 */
export function onAdminAuthChange(callback) {
  if (!isSupabaseConfigured) return () => {};
  const { data } = supabase.auth.onAuthStateChange((event, session) => {
    if (event === 'TOKEN_REFRESHED') return;
    // Defer so Supabase calls made by the callback never run inside the auth lock.
    window.setTimeout(() => callback(session), 0);
  });
  return () => data.subscription.unsubscribe();
}

export async function checkIsAdmin() {
  const { data, error } = await supabase.rpc('is_admin');
  if (error) throw error;
  return data === true;
}

export async function sendAdminSignInLink(email) {
  const { error } = await supabase.auth.signInWithOtp({
    email: email.trim().toLowerCase(),
    options: {
      shouldCreateUser: false,
      emailRedirectTo: `${window.location.origin}/admin`,
    },
  });
  if (!error) return;
  const msg = error.message || '';
  if (/signups? not allowed|user not found/i.test(msg)) {
    throw new Error("This email isn't registered as a Tuftly studio admin.");
  }
  if (/rate limit/i.test(msg)) {
    throw new Error(
      'Too many sign-in emails were sent recently. Please wait a little while and try again.'
    );
  }
  throw new Error(msg || 'Could not send the sign-in link. Please try again.');
}

export async function signOutAdmin() {
  if (!isSupabaseConfigured) return;
  await supabase.auth.signOut();
}
