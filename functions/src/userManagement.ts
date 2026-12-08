import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import { msg91AuthKey, sendCredentialsSms } from "./sms";

/**
 * Admin-side account management for any login created through this app
 * (student, parent, teacher, staff, accountant, librarian, transport
 * manager): resetting a forgotten password, and enabling/disabling a login
 * when someone leaves the school. Both are Firebase-Auth-level operations
 * (not just a Firestore flag), so a disabled user is actually rejected by
 * Firebase Auth at sign-in, and a reset password actually takes effect
 * immediately — neither depends on, or can be bypassed by, client code.
 */

const db = () => admin.firestore();
const auth = () => admin.auth();

const ADMIN_ROLES = ["admin", "principal", "superAdmin"];

interface CallerContext {
  uid: string;
  role: string;
  schoolId: string | null;
}

async function requireAdminCaller(authUid: string): Promise<CallerContext> {
  const callerDoc = await db().collection("users").doc(authUid).get();
  const caller = callerDoc.data();
  const role = caller?.role as string | undefined;
  if (!role || !ADMIN_ROLES.includes(role)) {
    throw new HttpsError(
      "permission-denied",
      "Only an Admin, Principal, or Super Admin can manage other logins."
    );
  }
  return { uid: authUid, role, schoolId: (caller?.schoolId as string | undefined) ?? null };
}

/** Admin/Principal may only touch accounts in their own school; Super Admin may touch any. */
async function requireTargetInScope(
  caller: CallerContext,
  targetUid: string
): Promise<FirebaseFirestore.DocumentData> {
  const targetDoc = await db().collection("users").doc(targetUid).get();
  if (!targetDoc.exists) {
    throw new HttpsError("not-found", "That login does not exist.");
  }
  const target = targetDoc.data()!;
  if (caller.role !== "superAdmin" && target.schoolId !== caller.schoolId) {
    throw new HttpsError(
      "permission-denied",
      "You can only manage logins within your own school."
    );
  }
  if (target.role === "superAdmin") {
    throw new HttpsError(
      "permission-denied",
      "A Super Admin login cannot be managed this way."
    );
  }
  return target;
}

function generatePassword(): string {
  const chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789";
  let out = "";
  for (let i = 0; i < 10; i++) {
    out += chars[Math.floor(Math.random() * chars.length)];
  }
  return out;
}

interface ResetPasswordRequest {
  uid: string;
  newPassword?: string;
  sendSms?: boolean;
}

/**
 * Resets another user's password. If `newPassword` isn't given, generates a
 * random one. Always returns the new password in the response (so the admin
 * can relay it even when SMS isn't configured yet) and, when `sendSms` is
 * true and the target has a phone on file, also texts it via MSG91.
 */
export const resetUserPassword = onCall(
  { secrets: [msg91AuthKey] },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }
    const caller = await requireAdminCaller(request.auth.uid);

    const data = request.data as Partial<ResetPasswordRequest>;
    const uid = (data.uid ?? "").trim();
    if (!uid) {
      throw new HttpsError("invalid-argument", "uid is required.");
    }
    const target = await requireTargetInScope(caller, uid);

    const newPassword = (data.newPassword ?? "").trim() || generatePassword();
    if (newPassword.length < 6) {
      throw new HttpsError("invalid-argument", "Password must be at least 6 characters.");
    }

    try {
      await auth().updateUser(uid, { password: newPassword });
    } catch (err) {
      logger.error("resetUserPassword: auth.updateUser failed", err);
      throw new HttpsError("internal", "Could not reset this login's password.");
    }

    if (data.sendSms && target.phone) {
      await sendCredentialsSms({
        phone: target.phone as string,
        name: (target.displayName as string | undefined) ?? "",
        loginEmail: (target.email as string | undefined) ?? "",
        password: newPassword,
        schoolName: (target.schoolName as string | undefined) ?? "",
      });
    }

    return { email: target.email, newPassword };
  }
);

interface SetUserDisabledRequest {
  uid: string;
  disabled: boolean;
}

/**
 * Enables or disables a login. A disabled account is rejected by Firebase
 * Auth itself at sign-in (independent of any client-side check), and the
 * mirrored `users/{uid}.isActive` flag lets the admin's own list screens
 * (Teachers/Students/Parents/Staff) show the current status without a
 * second round-trip.
 */
export const setUserDisabled = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }
  const caller = await requireAdminCaller(request.auth.uid);

  const data = request.data as Partial<SetUserDisabledRequest>;
  const uid = (data.uid ?? "").trim();
  const disabled = Boolean(data.disabled);
  if (!uid) {
    throw new HttpsError("invalid-argument", "uid is required.");
  }
  if (uid === request.auth.uid) {
    throw new HttpsError("failed-precondition", "You cannot disable your own login.");
  }
  await requireTargetInScope(caller, uid);

  try {
    await auth().updateUser(uid, { disabled });
  } catch (err) {
    logger.error("setUserDisabled: auth.updateUser failed", err);
    throw new HttpsError("internal", "Could not update this login's status.");
  }

  await db()
    .collection("users")
    .doc(uid)
    .set({ isActive: !disabled }, { merge: true });

  return { uid, disabled };
});
