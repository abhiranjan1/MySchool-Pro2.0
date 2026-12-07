import * as admin from "firebase-admin";

/**
 * Shared FCM delivery helper used by every Firestore-trigger notification
 * function below. Centralised here so every trigger agrees on:
 *  - how a user's device tokens are read (the `fcmTokens` array field that
 *    NotificationService.syncTokenForUser() writes on the client, not a
 *    separate subcollection — keeping the client-side change minimal),
 *  - how a stale/unregistered token gets cleaned up automatically, and
 *  - that a missing or empty token list is a no-op, never a thrown error
 *    (a user who has never opened the app on a push-capable platform, or
 *    who is in demo mode, simply gets no push — local-notification /
 *    in-app surfaces still work for them).
 */

const db = () => admin.firestore();
const messaging = () => admin.messaging();

export interface PushPayload {
  title: string;
  body: string;
  /** Merged into the FCM `data` payload; values must be strings. */
  data?: Record<string, string>;
}

/** Reads the `fcmTokens` array off one or more `users/{uid}` docs. */
async function tokensForUserIds(userIds: string[]): Promise<Map<string, string[]>> {
  const uniqueIds = [...new Set(userIds)].filter(Boolean);
  const result = new Map<string, string[]>();
  if (uniqueIds.length === 0) return result;

  // Firestore has no "get many docs by id" beyond 300 refs per getAll call,
  // which comfortably covers one class section / one notice's audience in
  // a single round trip; chunk defensively for larger school-wide notices.
  const chunks: string[][] = [];
  for (let i = 0; i < uniqueIds.length; i += 300) {
    chunks.push(uniqueIds.slice(i, i + 300));
  }

  for (const chunk of chunks) {
    const refs = chunk.map((id) => db().collection("users").doc(id));
    const snaps = await db().getAll(...refs);
    for (const snap of snaps) {
      if (!snap.exists) continue;
      const tokens = (snap.get("fcmTokens") as string[] | undefined) ?? [];
      if (tokens.length > 0) result.set(snap.id, tokens);
    }
  }
  return result;
}

/** Sends [payload] to every device token belonging to [userIds]. */
export async function sendPushToUsers(
  userIds: string[],
  payload: PushPayload
): Promise<void> {
  const tokensByUser = await tokensForUserIds(userIds);
  const allTokens = [...tokensByUser.values()].flat();
  if (allTokens.length === 0) return;

  // sendEachForMulticast caps at 500 tokens per call.
  for (let i = 0; i < allTokens.length; i += 500) {
    const batch = allTokens.slice(i, i + 500);
    const response = await messaging().sendEachForMulticast({
      tokens: batch,
      notification: { title: payload.title, body: payload.body },
      data: payload.data ?? {},
      android: { notification: { channelId: "educonnect_general" } },
    });

    // Prune tokens FCM reports as unregistered/invalid so the array doesn't
    // grow unboundedly with dead devices over time.
    const deadTokens: string[] = [];
    response.responses.forEach((r, idx) => {
      if (
        !r.success &&
        (r.error?.code === "messaging/registration-token-not-registered" ||
          r.error?.code === "messaging/invalid-registration-token")
      ) {
        deadTokens.push(batch[idx]);
      }
    });
    if (deadTokens.length > 0) {
      await pruneDeadTokens(tokensByUser, deadTokens);
    }
  }
}

async function pruneDeadTokens(
  tokensByUser: Map<string, string[]>,
  deadTokens: string[]
): Promise<void> {
  const deadSet = new Set(deadTokens);
  const writes: Promise<unknown>[] = [];
  for (const [userId, tokens] of tokensByUser.entries()) {
    const stillDead = tokens.filter((t) => deadSet.has(t));
    if (stillDead.length === 0) continue;
    writes.push(
      db()
        .collection("users")
        .doc(userId)
        .update({ fcmTokens: admin.firestore.FieldValue.arrayRemove(...stillDead) })
        .catch(() => undefined)
    );
  }
  await Promise.all(writes);
}

/**
 * Resolves which `users/{uid}` ids should be notified for a class/section,
 * by joining through `students` (a student's own account, plus every
 * parent linked via `parentIds`). Used by the homework and notice triggers.
 */
export async function userIdsForClassSection(params: {
  schoolId: string;
  classId?: string;
  sectionId?: string;
}): Promise<string[]> {
  let query: FirebaseFirestore.Query = db()
    .collection("students")
    .where("schoolId", "==", params.schoolId);
  if (params.classId) query = query.where("classId", "==", params.classId);
  if (params.sectionId) query = query.where("sectionId", "==", params.sectionId);

  const snapshot = await query.get();
  const userIds: string[] = [];
  snapshot.forEach((doc) => {
    const data = doc.data();
    if (data.userId) userIds.push(data.userId as string);
    const parentIds = (data.parentIds as string[] | undefined) ?? [];
    userIds.push(...parentIds);
  });
  return userIds;
}

/** Resolves notified user ids for a school-wide notice, honouring targetRoles. */
export async function userIdsForNotice(params: {
  schoolId: string;
  targetRoles: string[];
  targetClassIds: string[];
}): Promise<string[]> {
  if (params.targetClassIds.length > 0) {
    // Firestore `in` caps at 10 values; a notice targeting more classes than
    // that is rare enough to just split into sequential batches.
    const userIds: string[] = [];
    for (let i = 0; i < params.targetClassIds.length; i += 10) {
      const batch = params.targetClassIds.slice(i, i + 10);
      const snapshot = await db()
        .collection("students")
        .where("schoolId", "==", params.schoolId)
        .where("classId", "in", batch)
        .get();
      snapshot.forEach((doc) => {
        const data = doc.data();
        const wantsStudents =
          params.targetRoles.length === 0 || params.targetRoles.includes("student");
        const wantsParents =
          params.targetRoles.length === 0 || params.targetRoles.includes("parent");
        if (wantsStudents && data.userId) userIds.push(data.userId as string);
        if (wantsParents) {
          userIds.push(...((data.parentIds as string[] | undefined) ?? []));
        }
      });
    }
    return userIds;
  }

  // No class filter: broadcast to every user in the school, optionally
  // filtered by role.
  let query: FirebaseFirestore.Query = db()
    .collection("users")
    .where("schoolId", "==", params.schoolId);
  if (params.targetRoles.length === 1) {
    // Single-role is a plain equality filter (indexed by default);
    // multi-role falls back to whereIn below.
    query = query.where("role", "==", params.targetRoles[0]);
  } else if (params.targetRoles.length > 1 && params.targetRoles.length <= 10) {
    query = query.where("role", "in", params.targetRoles);
  }
  const snapshot = await query.get();
  return snapshot.docs.map((d) => d.id);
}
