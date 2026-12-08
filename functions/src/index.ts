import * as admin from "firebase-admin";

admin.initializeApp();

export { onNoticeCreated, onHomeworkCreated, onExamResultCreated } from "./notifications";
export { createRazorpayOrder, verifyRazorpayPayment } from "./payments";
export { markAttendanceByQr } from "./attendance";
export { askHomeworkHelper } from "./homeworkHelper";
export { createSchoolAdmin } from "./schoolAdmin";
export { createSchoolUser } from "./schoolUser";
export { resetUserPassword, setUserDisabled } from "./userManagement";
