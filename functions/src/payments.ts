import * as admin from "firebase-admin";
import * as crypto from "crypto";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { defineSecret } from "firebase-functions/params";
import * as logger from "firebase-functions/logger";

/**
 * Server-side Razorpay order creation + signature verification.
 *
 * Why this exists: before this, the client opened Razorpay Checkout with
 * no `order_id` at all and, on the SDK's local success callback, called
 * `FeeRepository.recordPayment()` directly — i.e. the *client* decided a
 * fee was paid, with nothing checking that any money actually moved. A
 * tampered APK (or just a modified request replaying an old
 * `razorpay_payment_id`) could mark any fee as fully paid for free.
 *
 * The real flow Razorpay's own docs describe, implemented here:
 *   1. App calls `createRazorpayOrder` (this file) → we create an Order
 *      via Razorpay's Orders API using the account's *secret* key (never
 *      shipped in the app) and record a `payments/{orderId}` doc as
 *      "created".
 *   2. App opens Razorpay Checkout with that `order_id`.
 *   3. On success, Razorpay hands the client `razorpay_payment_id`,
 *      `razorpay_order_id`, and `razorpay_signature`.
 *   4. App calls `verifyRazorpayPayment` (this file) with those three
 *      values. We recompute the HMAC-SHA256 signature server-side with the
 *      secret key and compare — only a real Razorpay-signed response can
 *      match. If (and only if) it matches do we mark the `payments` doc
 *      verified and update the `fees` doc's paid amount/status, inside a
 *      transaction so a double-submit can't double-credit a fee.
 *
 * Both secrets are read from Secret Manager via `defineSecret` (set with
 * `firebase functions:secrets:set RAZORPAY_KEY_ID` /
 * `RAZORPAY_KEY_SECRET` — see docs/FIREBASE_GO_LIVE.md §8). Until you set
 * them, both functions throw a clear "not configured" error rather than
 * silently doing nothing.
 */

const razorpayKeyId = defineSecret("RAZORPAY_KEY_ID");
const razorpayKeySecret = defineSecret("RAZORPAY_KEY_SECRET");

const db = () => admin.firestore();

interface CreateOrderRequest {
  feeId: string;
  amountInRupees: number;
}

interface VerifyPaymentRequest {
  feeId: string;
  razorpayOrderId: string;
  razorpayPaymentId: string;
  razorpaySignature: string;
}

export const createRazorpayOrder = onCall(
  { secrets: [razorpayKeyId, razorpayKeySecret] },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }
    const { feeId, amountInRupees } = request.data as CreateOrderRequest;
    if (!feeId || !amountInRupees || amountInRupees <= 0) {
      throw new HttpsError("invalid-argument", "feeId and a positive amountInRupees are required.");
    }

    const keyId = razorpayKeyId.value();
    const keySecret = razorpayKeySecret.value();
    if (!keyId || !keySecret) {
      throw new HttpsError(
        "failed-precondition",
        "Razorpay keys are not configured for this project yet. " +
          "Run `firebase functions:secrets:set RAZORPAY_KEY_ID` and " +
          "`RAZORPAY_KEY_SECRET`, then redeploy functions."
      );
    }

    const feeDoc = await db().collection("fees").doc(feeId).get();
    if (!feeDoc.exists) {
      throw new HttpsError("not-found", `Fee ${feeId} does not exist.`);
    }
    const fee = feeDoc.data()!;
    const balance = (fee.amount as number) - (fee.paidAmount as number);
    // Trust the server-held balance, not whatever amount the client sends —
    // otherwise a client could request an order for ₹1 against a ₹50,000 fee
    // and, once verified, have that single rupee marked the fee fully paid.
    if (Math.abs(balance - amountInRupees) > 0.01) {
      throw new HttpsError(
        "failed-precondition",
        `Requested amount does not match the fee's outstanding balance (₹${balance}).`
      );
    }

    const amountInPaise = Math.round(amountInRupees * 100);
    const auth = Buffer.from(`${keyId}:${keySecret}`).toString("base64");

    const response = await fetch("https://api.razorpay.com/v1/orders", {
      method: "POST",
      headers: {
        Authorization: `Basic ${auth}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        amount: amountInPaise,
        currency: "INR",
        receipt: `fee_${feeId}_${Date.now()}`,
        notes: { feeId, requestedBy: request.auth.uid },
      }),
    });

    if (!response.ok) {
      const errorBody = await response.text();
      logger.error("Razorpay order creation failed", errorBody);
      throw new HttpsError("internal", "Could not create a Razorpay order. Try again shortly.");
    }

    const order = (await response.json()) as { id: string; amount: number; currency: string };

    await db().collection("payments").doc(order.id).set({
      feeId,
      schoolId: fee.schoolId ?? null,
      requestedBy: request.auth.uid,
      amountInPaise: order.amount,
      currency: order.currency,
      status: "created",
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    return { orderId: order.id, amountInPaise: order.amount, currency: order.currency, keyId };
  }
);

export const verifyRazorpayPayment = onCall(
  { secrets: [razorpayKeySecret] },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }
    const { feeId, razorpayOrderId, razorpayPaymentId, razorpaySignature } =
      request.data as VerifyPaymentRequest;
    if (!feeId || !razorpayOrderId || !razorpayPaymentId || !razorpaySignature) {
      throw new HttpsError("invalid-argument", "feeId, razorpayOrderId, razorpayPaymentId, and razorpaySignature are required.");
    }

    const keySecret = razorpayKeySecret.value();
    if (!keySecret) {
      throw new HttpsError("failed-precondition", "Razorpay key is not configured for this project yet.");
    }

    const expectedSignature = crypto
      .createHmac("sha256", keySecret)
      .update(`${razorpayOrderId}|${razorpayPaymentId}`)
      .digest("hex");

    if (expectedSignature !== razorpaySignature) {
      logger.warn("Razorpay signature mismatch", { razorpayOrderId, feeId, uid: request.auth.uid });
      throw new HttpsError("permission-denied", "Payment signature could not be verified.");
    }

    const paymentRef = db().collection("payments").doc(razorpayOrderId);
    const feeRef = db().collection("fees").doc(feeId);

    const newStatus = await db().runTransaction(async (tx) => {
      const [paymentSnap, feeSnap] = await Promise.all([tx.get(paymentRef), tx.get(feeRef)]);

      if (!paymentSnap.exists) {
        throw new HttpsError("not-found", "No matching order was created for this payment.");
      }
      const payment = paymentSnap.data()!;
      if (payment.feeId !== feeId) {
        throw new HttpsError("permission-denied", "Order does not belong to this fee.");
      }
      if (payment.status === "verified") {
        // Already processed (e.g. the client retried after a dropped
        // response) — return the fee's current status rather than
        // double-crediting it.
        return (feeSnap.data()?.status as string) ?? "paid";
      }

      if (!feeSnap.exists) {
        throw new HttpsError("not-found", `Fee ${feeId} does not exist.`);
      }
      const fee = feeSnap.data()!;
      const amount = (payment.amountInPaise as number) / 100;
      const newPaidAmount = (fee.paidAmount as number) + amount;
      const status =
        newPaidAmount >= (fee.amount as number)
          ? "paid"
          : newPaidAmount > 0
          ? "partial"
          : (fee.status as string);

      tx.update(feeRef, {
        paidAmount: newPaidAmount,
        status,
        receiptNumber: `RZP-${razorpayPaymentId}`,
        paidAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      tx.update(paymentRef, {
        status: "verified",
        razorpayPaymentId,
        verifiedAt: admin.firestore.FieldValue.serverTimestamp(),
      });
      return status;
    });

    return { success: true, status: newStatus };
  }
);
