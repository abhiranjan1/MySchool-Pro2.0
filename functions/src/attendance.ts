import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";

/**
 * QR-code attendance: server-verified so a student can only ever mark
 * *themselves* present, only for a session their own teacher actually
 * opened, only while it's still live, and only for their own class.
 *
 * Flow:
 *   1. A teacher creates an `attendance_sessions/{sessionId}` doc directly
 *      from the client (allowed by firestore.rules — teachers can already
 *      write attendance, and a session is just a time-boxed marker, not an
 *      attendance record itself) with a short `expiresAt`.
 *   2. The teacher's screen renders `sessionId` as a QR code.
 *   3. A student scans it and calls this function with that `sessionId`.
 *   4. This function checks the session is real, live, and matches the
 *      calling student's own class/section (via the `students` collection,
 *      looked up by the caller's uid — never trusted from client input),
 *      then writes the attendance record itself via the Admin SDK — the
 *      same reasoning as `verifyRazorpayPayment`: the thing that decides
 *      whether something "happened" must not be the client that benefits
 *      from it happening.
 *
 * Firestore's `attendance` collection rule only allows admin/teacher
 * writes, which is exactly why this can't be a direct client write even
 * for the student's own record — it has to go through here.
 */

const db = () => admin.firestore();

interface MarkAttendanceByQrRequest {
  sessionId: string;
}

function dateKey(date: Date): string {
  return `${date.getUTCFullYear()}-${String(date.getUTCMonth() + 1).padStart(2, "0")}-${String(
    date.getUTCDate()
  ).padStart(2, "0")}`;
}

export const markAttendanceByQr = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }
  const { sessionId } = request.data as MarkAttendanceByQrRequest;
  if (!sessionId) {
    throw new HttpsError("invalid-argument", "sessionId is required.");
  }

  const sessionSnap = await db().collection("attendance_sessions").doc(sessionId).get();
  if (!sessionSnap.exists) {
    throw new HttpsError(
      "not-found",
      "This QR code isn't recognised — ask your teacher to show a fresh one."
    );
  }
  const session = sessionSnap.data()!;

  if (session.active === false) {
    throw new HttpsError("failed-precondition", "This attendance session has been closed.");
  }
  const expiresAt = (session.expiresAt as admin.firestore.Timestamp | undefined)?.toDate();
  if (!expiresAt || expiresAt.getTime() < Date.now()) {
    throw new HttpsError(
      "failed-precondition",
      "This QR code has expired — ask your teacher to show a fresh one."
    );
  }

  // Resolve the CALLER's own student record — never trust a studentId the
  // client might send, there isn't one in the request at all for exactly
  // this reason.
  const studentQuery = await db()
    .collection("students")
    .where("userId", "==", request.auth.uid)
    .limit(1)
    .get();
  if (studentQuery.empty) {
    throw new HttpsError(
      "permission-denied",
      "No student profile is linked to this account."
    );
  }
  const studentDoc = studentQuery.docs[0];
  const student = studentDoc.data();

  if (
    student.schoolId !== session.schoolId ||
    student.classId !== session.classId ||
    student.sectionId !== session.sectionId
  ) {
    throw new HttpsError(
      "permission-denied",
      "This QR code is for a different class — it isn't yours to scan."
    );
  }

  const sessionDate = (session.date as admin.firestore.Timestamp | undefined)?.toDate() ?? new Date();
  const normalizedDate = new Date(
    Date.UTC(sessionDate.getUTCFullYear(), sessionDate.getUTCMonth(), sessionDate.getUTCDate())
  );
  const key = dateKey(normalizedDate);
  const docId = `${session.schoolId}_${session.classId}_${session.sectionId}_${key}_${studentDoc.id}`;

  await db().collection("attendance").doc(docId).set({
    studentId: studentDoc.id,
    classId: session.classId,
    sectionId: session.sectionId,
    schoolId: session.schoolId,
    date: admin.firestore.Timestamp.fromDate(normalizedDate),
    status: "present",
    markedBy: session.createdBy ?? null,
    markedAt: admin.firestore.FieldValue.serverTimestamp(),
    remarks: null,
    metadata: { method: "qr", sessionId },
  });

  return { success: true, date: key };
});
