import { onDocumentCreated } from "firebase-functions/v2/firestore";
import * as logger from "firebase-functions/logger";
import { sendPushToUsers, userIdsForClassSection, userIdsForNotice } from "./push";

/**
 * Server-side push triggers. These exist because the app's client-side
 * NotificationService can only show a LOCAL notification on the device
 * that's running — there was previously nothing that could push to a
 * different person's phone when a notice/homework/result was created.
 *
 * Each trigger fires once per document create, reads who it's for, and
 * fans the push out via `sendPushToUsers`. A failure to resolve an
 * audience (e.g. a malformed doc) is logged and swallowed rather than
 * thrown — a bad push is not worth retrying/crashing the write path over.
 */

export const onNoticeCreated = onDocumentCreated(
  "notices/{noticeId}",
  async (event) => {
    const notice = event.data?.data();
    if (!notice) return;

    try {
      const userIds = await userIdsForNotice({
        schoolId: notice.schoolId,
        targetRoles: (notice.targetRoles as string[] | undefined) ?? [],
        targetClassIds: (notice.targetClassIds as string[] | undefined) ?? [],
      });
      await sendPushToUsers(userIds, {
        title: notice.title ?? "New notice",
        body: notice.body ?? "",
        data: { route: "/notices", noticeId: event.params.noticeId },
      });
    } catch (err) {
      logger.error("onNoticeCreated push failed", err);
    }
  }
);

export const onHomeworkCreated = onDocumentCreated(
  "homework/{homeworkId}",
  async (event) => {
    const homework = event.data?.data();
    if (!homework) return;

    try {
      const userIds = await userIdsForClassSection({
        schoolId: homework.schoolId,
        classId: homework.classId,
        sectionId: homework.sectionId,
      });
      await sendPushToUsers(userIds, {
        title: `New homework: ${homework.title ?? ""}`,
        body: homework.description ?? "Check the app for details.",
        data: { route: "/homework", homeworkId: event.params.homeworkId },
      });
    } catch (err) {
      logger.error("onHomeworkCreated push failed", err);
    }
  }
);

export const onExamResultCreated = onDocumentCreated(
  "results/{resultId}",
  async (event) => {
    const result = event.data?.data();
    if (!result) return;
    // Results are often bulk-inserted without a publish step; only push
    // once the result actually has a `publishedAt`, otherwise a teacher
    // saving a draft/placeholder row would spam the student immediately.
    if (!result.publishedAt) return;

    try {
      const studentSnap = await event.data!.ref.firestore
        .collection("students")
        .where("userId", "==", result.studentId)
        .limit(1)
        .get();

      // `studentId` on a result is usually the students/{id} doc id, not the
      // linked userId — try a direct doc lookup first, falling back to the
      // userId-based query above for either convention.
      let userIds: string[] = [];
      const directDoc = await event.data!.ref.firestore
        .collection("students")
        .doc(result.studentId)
        .get();
      if (directDoc.exists) {
        const data = directDoc.data()!;
        userIds = [data.userId, ...((data.parentIds as string[] | undefined) ?? [])];
      } else if (!studentSnap.empty) {
        const data = studentSnap.docs[0].data();
        userIds = [data.userId, ...((data.parentIds as string[] | undefined) ?? [])];
      }

      await sendPushToUsers(userIds.filter(Boolean), {
        title: `Result published: ${result.subject ?? "Exam"}`,
        body: `Scored ${result.marksObtained}/${result.totalMarks}.`,
        data: { route: "/results", resultId: event.params.resultId },
      });
    } catch (err) {
      logger.error("onExamResultCreated push failed", err);
    }
  }
);
