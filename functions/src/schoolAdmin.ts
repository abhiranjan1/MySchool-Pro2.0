import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import { msg91AuthKey, sendCredentialsSms } from "./sms";

/**
 * Creates the first Admin login for a school tenant.
 *
 * Why this exists: the Super Admin "Add School" screen only ever wrote a
 * `schools/{id}` document (name, plan, billing, etc.) — nothing in the
 * app created a user who could actually sign in and manage that school.
 * After adding a school there was no way to log into it short of manually
 * creating a Firebase Auth user and a matching `users/{uid}` Firestore doc
 * by hand (e.g. via functions/seed.js, which is demo-data tooling, not a
 * real onboarding flow).
 *
 * This callable does both steps atomically from the Super Admin's own
 * session: creates (or re-links) the Firebase Auth user, then creates the
 * `users/{uid}` doc with role "admin" and the new school's id, so the
 * person can log in immediately with the email/password the Super Admin
 * just set.
 */

interface CreateSchoolAdminRequest {
  schoolId: string;
  schoolName: string;
  adminName: string;
  adminEmail: string;
  adminPassword: string;
  adminPhone?: string;
  sendSms?: boolean;
}

const db = () => admin.firestore();
const auth = () => admin.auth();

export const createSchoolAdmin = onCall(
  { secrets: [msg91AuthKey] },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }

    // Only a Super Admin may provision a login for another school.
    const callerDoc = await db().collection("users").doc(request.auth.uid).get();
    const callerRole = callerDoc.data()?.role;
    if (callerRole !== "superAdmin") {
      throw new HttpsError(
        "permission-denied",
        "Only the Super Admin can create a school's first login."
      );
    }

    const data = request.data as Partial<CreateSchoolAdminRequest>;
    const schoolId = (data.schoolId ?? "").trim();
    const schoolName = (data.schoolName ?? "").trim();
    const adminName = (data.adminName ?? "").trim();
    const adminEmail = (data.adminEmail ?? "").trim().toLowerCase();
    const adminPassword = data.adminPassword ?? "";
    const adminPhone = data.adminPhone?.trim();

    if (!schoolId || !schoolName || !adminName || !adminEmail || !adminPassword) {
      throw new HttpsError(
        "invalid-argument",
        "schoolId, schoolName, adminName, adminEmail, and adminPassword are all required."
      );
    }
    if (adminPassword.length < 6) {
      throw new HttpsError("invalid-argument", "Password must be at least 6 characters.");
    }

    const schoolDoc = await db().collection("schools").doc(schoolId).get();
    if (!schoolDoc.exists) {
      throw new HttpsError("not-found", `School ${schoolId} does not exist.`);
    }

    let uid: string;
    try {
      const created = await auth().createUser({
        email: adminEmail,
        password: adminPassword,
        displayName: adminName,
        disabled: false,
      });
      uid = created.uid;
    } catch (err: any) {
      if (err?.code === "auth/email-already-exists") {
        throw new HttpsError(
          "already-exists",
          `${adminEmail} is already registered. Use a different email for this school's admin.`
        );
      }
      logger.error("createSchoolAdmin: auth.createUser failed", err);
      throw new HttpsError("internal", "Could not create the admin account.");
    }

    try {
      await db()
        .collection("users")
        .doc(uid)
        .set({
          email: adminEmail,
          displayName: adminName,
          phone: adminPhone || null,
          role: "admin",
          schoolId,
          schoolName,
          photoUrl: null,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
        });
    } catch (err) {
      // Firestore write failed after the Auth user was created — remove the
      // orphaned Auth user rather than leaving a login with no profile.
      await auth().deleteUser(uid).catch(() => undefined);
      logger.error("createSchoolAdmin: users doc write failed", err);
      throw new HttpsError("internal", "Could not finish setting up the admin account.");
    }

    if (data.sendSms && adminPhone) {
      await sendCredentialsSms({
        phone: adminPhone,
        name: adminName,
        loginEmail: adminEmail,
        password: adminPassword,
        schoolName,
      });
    }

    return { uid, email: adminEmail };
  }
);
