// One-off admin seed script: creates Firebase Auth demo accounts and writes
// seed_data.json (produced by `flutter test test/export_mock_data_test.dart`
// at the project root) straight into live Firestore, using the Admin SDK —
// which bypasses security rules entirely, so this is the only practical way
// to populate real data for users that don't yet exist.
//
// One-time setup before running this:
//   1. Firebase Console → Project settings (gear icon) → Service accounts
//      → "Generate new private key" → save the downloaded file as
//      service-account.json in the PROJECT ROOT (one level above this
//      functions/ folder, next to pubspec.yaml). It's already covered by
//      .gitignore — never commit it.
//   2. From the functions/ folder: node seed.js
//
// Safe to re-run: existing Auth users are reused (not recreated), and every
// Firestore write is a plain overwrite of the same doc id, so running this
// twice just re-seeds the same data.
const fs = require("fs");
const path = require("path");
const admin = require("firebase-admin");

const serviceAccountPath = path.join(__dirname, "..", "service-account.json");
if (!fs.existsSync(serviceAccountPath)) {
  console.error(
    "Missing " + serviceAccountPath + "\n" +
    "Download it from Firebase Console -> Project settings -> Service accounts " +
    "-> Generate new private key, and save it as service-account.json in the " +
    "project root (next to pubspec.yaml)."
  );
  process.exit(1);
}

const seedDataPath = path.join(__dirname, "..", "seed_data.json");
if (!fs.existsSync(seedDataPath)) {
  console.error(
    "Missing " + seedDataPath + "\n" +
    "Run `flutter test test/export_mock_data_test.dart` from the project root first."
  );
  process.exit(1);
}

admin.initializeApp({
  credential: admin.credential.cert(require(serviceAccountPath)),
});
const db = admin.firestore();
const auth = admin.auth();

const seedData = JSON.parse(fs.readFileSync(seedDataPath, "utf8"));

// ISO8601 datetime strings (what every *Model.toJson()/toFirestore()
// produces for DateTime fields) look like 2026-04-01T00:00:00.000 — promote
// those back to real Firestore Timestamps so range/order queries (e.g.
// attendance's date-range query) work exactly as they would from a live
// app write. Leave every other string (names, ids, emails...) untouched.
const ISO_DATETIME = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z?$/;

// Only revive dates in plain (non-array) nested objects — e.g. a document's
// own top-level fields, or a flat metadata map. Deliberately does NOT
// recurse into arrays: several models (e.g. SchoolModel.billingHistory)
// store a List<SomeRecord> whose elements are serialized with that record's
// own toJson()/fromJson() — a plain-JSON convention that expects date
// fields to stay ISO8601 *strings*, never Firestore Timestamps, even though
// the parent document's own top-level date fields do use real Timestamps
// (toFirestoreDateTime/parseDateTime). Reviving inside those arrays would
// silently violate that per-record contract and break every
// SomeRecord.fromJson() that does `DateTime.parse(json[...] as String)`.
function reviveTimestamps(value) {
  if (Array.isArray(value)) return value;
  if (value && typeof value === "object") {
    const out = {};
    for (const [k, v] of Object.entries(value)) out[k] = reviveTimestamps(v);
    return out;
  }
  if (typeof value === "string" && ISO_DATETIME.test(value)) {
    return admin.firestore.Timestamp.fromDate(new Date(value));
  }
  return value;
}

async function seedDemoUsers() {
  const demoUsers = seedData._demoUsers || [];
  console.log(`\n--- Auth + /users (${demoUsers.length} demo accounts) ---`);
  for (const u of demoUsers) {
    let uid;
    try {
      const existing = await auth.getUserByEmail(u.email);
      uid = existing.uid;
      console.log(`  exists:  ${u.email} (${uid})`);
    } catch (err) {
      if (err.code !== "auth/user-not-found") throw err;
      const created = await auth.createUser({
        email: u.email,
        password: u.password,
        displayName: u.displayName,
        disabled: false,
      });
      uid = created.uid;
      console.log(`  created: ${u.email} (${uid})`);
    }

    const { password, id, ...userDoc } = u; // drop mock id + password; uid is the real doc id
    await db
      .collection("users")
      .doc(uid)
      .set(reviveTimestamps(userDoc), { merge: true });
  }
}

async function seedCollections() {
  const skip = new Set(["_demoUsers"]);
  for (const [collection, docs] of Object.entries(seedData)) {
    if (skip.has(collection)) continue;
    if (!Array.isArray(docs) || docs.length === 0) continue;

    console.log(`\n--- ${collection} (${docs.length} docs) ---`);
    // Firestore batches cap at 500 writes; chunk defensively even though no
    // single collection here is anywhere near that.
    for (let i = 0; i < docs.length; i += 400) {
      const chunk = docs.slice(i, i + 400);
      const batch = db.batch();
      for (const doc of chunk) {
        const { id, ...fields } = doc;
        if (!id) {
          console.warn(`  skipping doc with no id in ${collection}`);
          continue;
        }
        batch.set(db.collection(collection).doc(id), reviveTimestamps(fields));
      }
      await batch.commit();
      console.log(`  wrote ${chunk.length} docs (offset ${i})`);
    }
  }
}

async function main() {
  await seedDemoUsers();
  await seedCollections();
  console.log("\n=== seed complete ===");
  process.exit(0);
}

main().catch((err) => {
  console.error("Seed failed:", err);
  process.exit(1);
});
