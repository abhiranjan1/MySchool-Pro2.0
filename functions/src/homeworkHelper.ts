import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { defineSecret, defineString } from "firebase-functions/params";
import * as logger from "firebase-functions/logger";

/**
 * AI homework helper: a student (or their parent) asks a question about a
 * specific homework item, and this function proxies to an LLM with the
 * homework's own context — never a free-floating chatbot with no guardrail
 * on what it's being asked about.
 *
 * The API key never ships in the app (same pattern as Razorpay's secret):
 * it's read from Secret Manager via `defineSecret`, set with
 * `firebase functions:secrets:set ANTHROPIC_API_KEY` — see
 * docs/FIREBASE_GO_LIVE.md §9.
 *
 * Every call is logged to `homework_helper_logs` (question + a short
 * excerpt of the answer, not the full homework content) so a teacher can
 * see the tool is being used for understanding, not just copy-pasted
 * answers — nothing here stops a student from misusing it, but a visible
 * log is the same accountability mechanism the rest of the app already
 * leans on via `audit_logs`.
 */

const anthropicApiKey = defineSecret("ANTHROPIC_API_KEY");
// Not a secret — just configurable without a code change/redeploy if
// Anthropic ships a newer model you'd rather default to.
const anthropicModel = defineString("ANTHROPIC_MODEL", {
  default: "claude-3-5-sonnet-latest",
});

const db = () => admin.firestore();

interface AskHomeworkHelperRequest {
  homeworkId: string;
  question: string;
}

const SYSTEM_PROMPT = `You are a patient, encouraging homework helper built into a school app, for one specific assignment at a time.

Rules you always follow:
- Explain the underlying concept and walk through the reasoning or method step by step.
- Use a worked EXAMPLE that is similar to, but not identical to, the actual assignment, so the student still has to apply the method themselves.
- Never simply state the final answer to the specific assignment question as graded — your job is to help the student understand how to get there themselves, not to do it for them.
- Keep the tone warm and age-appropriate for a school student, and keep answers concise (a few short paragraphs or a short list, not an essay).
- If the question is unrelated to the homework subject, gently redirect to the assignment.`;

export const askHomeworkHelper = onCall(
  { secrets: [anthropicApiKey] },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Sign in required.");
    }
    const { homeworkId, question } = request.data as AskHomeworkHelperRequest;
    if (!homeworkId || !question || question.trim().length === 0) {
      throw new HttpsError("invalid-argument", "homeworkId and a non-empty question are required.");
    }
    if (question.length > 1000) {
      throw new HttpsError("invalid-argument", "Question is too long (max 1000 characters).");
    }

    const apiKey = anthropicApiKey.value();
    if (!apiKey) {
      throw new HttpsError(
        "failed-precondition",
        "The homework helper isn't configured yet. Run `firebase functions:secrets:set ANTHROPIC_API_KEY` and redeploy functions."
      );
    }

    const homeworkSnap = await db().collection("homework").doc(homeworkId).get();
    if (!homeworkSnap.exists) {
      throw new HttpsError("not-found", `Homework ${homeworkId} does not exist.`);
    }
    const homework = homeworkSnap.data()!;

    // Authorize: caller must be the assigned teacher/an admin, or a
    // student/parent actually in that class section — resolved from their
    // own uid, never from anything the client claims about itself.
    const uid = request.auth.uid;
    let authorized = false;

    const studentQuery = await db()
      .collection("students")
      .where("userId", "==", uid)
      .limit(1)
      .get();
    if (
      !studentQuery.empty &&
      studentQuery.docs[0].data().classId === homework.classId &&
      studentQuery.docs[0].data().sectionId === homework.sectionId
    ) {
      authorized = true;
    }

    if (!authorized) {
      const asParentQuery = await db()
        .collection("students")
        .where("parentIds", "array-contains", uid)
        .where("classId", "==", homework.classId)
        .where("sectionId", "==", homework.sectionId)
        .limit(1)
        .get();
      if (!asParentQuery.empty) authorized = true;
    }

    if (!authorized) {
      const userSnap = await db().collection("users").doc(uid).get();
      const role = userSnap.data()?.role;
      if (role === "admin" || role === "teacher" || role === "principal") {
        authorized = true;
      }
    }

    if (!authorized) {
      throw new HttpsError(
        "permission-denied",
        "This homework item isn't linked to your account."
      );
    }

    const userMessage = [
      `Assignment title: ${homework.title ?? "Untitled"}`,
      homework.description ? `Assignment description: ${homework.description}` : null,
      `Subject: ${homework.subjectId ?? "unspecified"}`,
      `Student's question: ${question}`,
    ]
      .filter(Boolean)
      .join("\n");

    const response = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "x-api-key": apiKey,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
      },
      body: JSON.stringify({
        model: anthropicModel.value(),
        max_tokens: 700,
        system: SYSTEM_PROMPT,
        messages: [{ role: "user", content: userMessage }],
      }),
    });

    if (!response.ok) {
      const errorBody = await response.text();
      logger.error("Anthropic API call failed", errorBody);
      throw new HttpsError("internal", "The homework helper is temporarily unavailable. Try again shortly.");
    }

    const result = (await response.json()) as {
      content: { type: string; text?: string }[];
    };
    const answer = result.content
      .filter((block) => block.type === "text")
      .map((block) => block.text ?? "")
      .join("\n")
      .trim();

    await db()
      .collection("homework_helper_logs")
      .add({
        homeworkId,
        askedBy: uid,
        question,
        answerExcerpt: answer.slice(0, 200),
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      })
      .catch((err) => logger.warn("Failed to log homework helper usage", err));

    return { answer };
  }
);
