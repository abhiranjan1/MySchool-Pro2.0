import * as logger from "firebase-functions/logger";
import { defineSecret } from "firebase-functions/params";

/**
 * MSG91 transactional SMS (India) — used to text a newly-created login's
 * email/password, and a freshly reset password, to the person's phone so
 * they don't have to wait for the admin to relay it verbally.
 *
 * Credentials are never shipped in code, same pattern as the Razorpay and
 * Anthropic secrets: `firebase functions:secrets:set MSG91_AUTH_KEY`, plus
 * two non-secret values (a DLT-approved template id and an approved sender
 * id — both required by Indian telecom regulation for transactional SMS,
 * and both only obtainable from your own MSG91 dashboard). These two are
 * deliberately read as plain `process.env` values rather than declared via
 * `defineString` (a Firebase CLI "param"): a declared param with no stored
 * value makes every `firebase deploy` stop and prompt for one interactively,
 * which blocks unattended/scripted deploys. Set them with
 * `firebase functions:config:set` is deprecated in favor of a real .env —
 * add `MSG91_TEMPLATE_ID=...` / `MSG91_SENDER_ID=...` directly to
 * `functions/.env` yourself when you have real values (not done here,
 * since this file never writes to .env).
 *
 * Until all three are set to real values, [sendCredentialsSms] is a no-op
 * that only logs — it never throws, and never blocks the caller's own
 * operation (account creation, password reset, enable/disable). SMS
 * delivery is a best-effort convenience on top of those, not the thing the
 * caller actually asked to do.
 */

export const msg91AuthKey = defineSecret("MSG91_AUTH_KEY");

interface SendCredentialsSmsParams {
  phone: string;
  name: string;
  loginEmail: string;
  password: string;
  schoolName: string;
}

/**
 * Normalizes to MSG91's expected "countrycode+number, digits only" format.
 * Assumes India (91) when given a bare 10-digit number, since that's this
 * app's primary market; an already-prefixed number is passed through as-is.
 */
function normalizePhone(phone: string): string {
  const digits = phone.replace(/[^0-9]/g, "");
  if (digits.length === 10) return `91${digits}`;
  return digits;
}

export async function sendCredentialsSms(
  params: SendCredentialsSmsParams
): Promise<void> {
  const authKey = msg91AuthKey.value();
  const templateId = process.env.MSG91_TEMPLATE_ID ?? "";
  const senderId = process.env.MSG91_SENDER_ID ?? "";

  if (!params.phone || !authKey || !templateId || !senderId) {
    logger.info(
      "sendCredentialsSms: skipped (no phone on file, or MSG91 not configured yet — " +
        "set MSG91_AUTH_KEY/MSG91_TEMPLATE_ID/MSG91_SENDER_ID to enable real delivery)",
      { hasPhone: Boolean(params.phone) }
    );
    return;
  }

  try {
    const mobile = normalizePhone(params.phone);
    const response = await fetch("https://control.msg91.com/api/v5/flow/", {
      method: "POST",
      headers: {
        authkey: authKey,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        template_id: templateId,
        sender: senderId,
        short_url: "0",
        mobiles: mobile,
        // Template variable names depend on how the template was authored
        // in the MSG91 dashboard — VAR1..VAR4 is MSG91's own convention for
        // an unnamed/generic template; rename these to match your actual
        // approved template's placeholders if they differ.
        VAR1: params.name,
        VAR2: params.schoolName,
        VAR3: params.loginEmail,
        VAR4: params.password,
      }),
    });
    if (!response.ok) {
      const body = await response.text().catch(() => "");
      logger.warn("sendCredentialsSms: MSG91 request failed", {
        status: response.status,
        body,
      });
    }
  } catch (err) {
    logger.warn("sendCredentialsSms: MSG91 request threw", err as Error);
  }
}
