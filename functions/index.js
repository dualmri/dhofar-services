/**
 * Cloud Function: notify the citizen when their report status changes.
 *
 * Runs on Google's servers (not in the app). Triggered automatically every
 * time a document in `reports` is updated. Using the Admin SDK here is safe
 * because this code never ships inside the APK.
 */
const {onDocumentUpdated} = require("firebase-functions/v2/firestore");
const {setGlobalOptions} = require("firebase-functions/v2");
const logger = require("firebase-functions/logger");
const {initializeApp} = require("firebase-admin/app");
const {getFirestore, FieldValue} = require("firebase-admin/firestore");
const {getMessaging} = require("firebase-admin/messaging");

initializeApp();

// Must match your Firestore database location (see GUIDE.md step 2).
// nam5 (US) Firestore -> us-central1. For production in Oman you could use
// a Middle East region (e.g. me-central2) for data residency.
setGlobalOptions({region: "us-central1", maxInstances: 5});

const STATUS_TEXT = {
  new: {en: "New", ar: "جديد"},
  in_progress: {en: "In progress", ar: "قيد المعالجة"},
  done: {en: "Done", ar: "تم الحل"},
};

exports.notifyStatusChange = onDocumentUpdated(
  "reports/{reportId}",
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();

    // Only react when the status really changed.
    if (!before || !after || before.status === after.status) return;

    const userRef = getFirestore().doc(`users/${after.userId}`);
    const userDoc = await userRef.get();
    const tokens = userDoc.get("fcmTokens") || [];
    if (tokens.length === 0) {
      logger.info("No FCM tokens for user", after.userId);
      return;
    }

    const status = STATUS_TEXT[after.status] || {en: after.status, ar: after.status};
    const response = await getMessaging().sendEachForMulticast({
      tokens,
      notification: {
        title: "تحديث البلاغ / Report update",
        body: `${status.ar} / ${status.en}`,
      },
      data: {reportId: event.params.reportId, status: after.status},
      android: {priority: "high"},
    });

    // Clean up tokens that are no longer valid (app uninstalled, etc.).
    const invalid = [];
    response.responses.forEach((r, i) => {
      const code = r.error && r.error.code;
      if (code === "messaging/registration-token-not-registered" ||
          code === "messaging/invalid-registration-token") {
        invalid.push(tokens[i]);
      }
    });
    if (invalid.length > 0) {
      await userRef.update({fcmTokens: FieldValue.arrayRemove(...invalid)});
    }
    logger.info(`Sent ${response.successCount}, failed ${response.failureCount}`);
  },
);
