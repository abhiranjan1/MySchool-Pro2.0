import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import { msg91AuthKey, sendCredentialsSms } from "./sms";

/**
 * Creates a login (Firebase Auth user + `users/{uid}` Firestore doc) for a
 * student, parent, teacher, or staff member within the CALLER'S OWN school.
 *
 * Why this exists: every "add a student" / "add a teacher" flow in the
 * admin panel only ever wrote a domain-entity document (students/{id},
 * teachers/{id}, ...) with a placeholder `userId` like 'user_student_123'
 * that was never a real account. Nobody admitted through the app could
 * actually sign in — only the hand-seeded demo accounts (functions/seed.js)
 * had real logins. This callable is the general-purpose version of
 * createSchoolAdmin (which is Super-Admin-only, for creating a school's
 * first Admin); this one is for a school's own Admin/Principal to use when
 * admitting students or hiring staff.
 */

interface CreateSchoolUserRequest {
  role: "student" | "parent" | "teacher" | "staff" | "librarian" | "accountant" | "transportManager";
  name: string;
  email: string;
  password: string;
  phone?: string;
  sendSms?: boolean;
}

const db = () => admin.firestore();
const auth = () => admin.auth();

const ALLOWED_ROLES = [
  "student",
  "parent",
  "teacher",
  "staff",
  "librarian",
  "accountant",
  "transportManager",
];

export const createSchoolUser = onCall(
  { secrets: [msg91AuthKey] },
  async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }

  const callerDoc = await db().collection("users").doc(request.auth.uid).get();
  const caller = callerDoc.data();
  const callerRole = caller?.role;
  const callerSchoolId = caller?.schoolId;

  if (callerRole !== "admin" && callerRole !== "principal") {
    throw new HttpsError(
      "permission-denied",
      "Only an Admin or Principal can create logins for their school."
    );
  }
  if (!callerSchoolId) {
    throw new HttpsError("failed-precondition", "Your account has no school assigned.");
  }

  const data = request.data as Partial<CreateSchoolUserRequest>;
  const role = data.role;
  const name = (data.name ?? "").trim();
  const email = (data.email ?? "").trim().toLowerCase();
  const password = data.password ?? "";
  const phone = data.phone?.trim();

  if (!role || !ALLOWED_ROLES.includes(role)) {
    throw new HttpsError(
      "invalid-argument",
      `role must be one of: ${ALLOWED_ROLES.join(", ")}`
    );
  }
  if (!name || !email || !password) {
    throw new HttpsError("invalid-argument", "name, email, and password are all required.");
  }
  if (password.length < 6) {
    throw new HttpsError("invalid-argument", "Password must be at least 6 characters.");
  }

  // The school the login is being created for is always the CALLER's own
  // school — an Admin can never provision a login for a different school,
  // whatever schoolId a (never-trusted) client might send.
  const schoolId = callerSchoolId as string;
  const schoolDoc = await db().collection("schools").doc(schoolId).get();
  const schoolName = (schoolDoc.data()?.name as string | undefined) ?? "";

  let uid: string;
  try {
    const created = await auth().createUser({
      email,
      password,
      displayName: name,
      disabled: false,
    });
    uid = created.uid;
  } catch (err: any) {
    if (err?.code === "auth/email-already-exists") {
      throw new HttpsError(
        "already-exists",
        `${email} is already registered. Use a different email.`
      );
    }
    logger.error("createSchoolUser: auth.createUser failed", err);
    throw new HttpsError("internal", "Could not create the account.");
  }

  try {
    await db()
      .collection("users")
      .doc(uid)
      .set({
        email,
        displayName: name,
        phone: phone || null,
        role,
        schoolId,
        schoolName,
        photoUrl: null,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });
  } catch (err) {
    await auth().deleteUser(uid).catch(() => undefined);
    logger.error("createSchoolUser: users doc write failed", err);
    throw new HttpsError("internal", "Could not finish setting up the account.");
  }

  if (data.sendSms && phone) {
    await sendCredentialsSms({
      phone,
      name,
      loginEmail: email,
      password,
      schoolName,
    });
  }

  return { uid, email, schoolId };
  }
);
