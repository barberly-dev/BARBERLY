# BARBERLY

Arabic-first queue and appointment management for barbershops.

## Version 2.0.0

Both Android applications are versioned together as `2.0.0` (build `9`). The release UI uses a vivid blue/orange palette, large accessible controls, Arabic right-to-left layout, and local Flutter-drawn visual elements; it does not fetch remote photos or backgrounds. Existing customer invitations, QR linking, reservations, live queue, and barber shop controls remain part of the original applications.

## Applications

- Customer Android app: email/password sign-in with verified email, private QR invitation, reservation creation, live reservation status and cancellation.
- Barber Android app: shop creation, live queue management, walk-in entry, one-time customer invitation QR, and shop open/closed control.
- Backend: Firebase Authentication and Cloud Firestore with Spark-compatible client transactions and strict Firestore Security Rules.

There is no public shop directory or map. A customer can join only with a time-limited, single-use invitation issued by the barber.

## Repository

- apps/customer — customer Flutter app.
- apps/barber — barber Flutter app.
- packages/barberly_core — shared UI and Firebase client integration.
- functions — legacy callable backend retained for emulator tests and future migration; not used by the current Spark-first Android production path.
- firebase — Firestore security rules.
- docs — architecture and setup notes.

## Configure Firebase

Follow docs/FIREBASE_SETUP.md. The Android APK workflow requires repository variables for the two Firebase Android app IDs, API key, sender ID and project ID. It deliberately shows a setup notice if these values are absent.

## Build

GitHub Actions checks Dart formatting without modifying source, runs Flutter analysis and tests plus Cloud Functions emulator/security tests, then creates ABI-split optimized Release APKs for both applications. Firebase deployment is not part of CI. Each APK artifact contains arm64-v8a, armeabi-v7a and x86_64 variants.

## In-app Android updates

Both apps read public JSON release manifests from `boufatis-school-pass/BARBERLY-Updates`,
validate the application ID and version, download over HTTPS, verify the APK SHA-256,
then open Android's installer for explicit confirmation. Manifest requests use cache-busting
to avoid stale CDN copies. See `docs/APP_UPDATES.md` for the publishing and device-test process.

The public manifest must stay disabled until its exact APK binary is uploaded and its
checksum and direct download URL are verified.
