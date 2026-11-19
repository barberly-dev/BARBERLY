# BARBERLY

Arabic-first queue and appointment management for barbershops.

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

Both apps include an update checker that reads version metadata from Firestore,
downloads only from HTTPS, verifies the APK SHA-256 checksum, then opens Android's
system installer for the user's confirmation. See `docs/APP_UPDATES.md`.

The source repository is private, and the Firebase Spark project is not an APK file
host. A separate public HTTPS binary host and a stable Android release signing key
must be configured before production in-app updates can be published.
