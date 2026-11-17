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
- functions — trusted queue and invitation operations.
- firebase — Firestore security rules.
- docs — architecture and setup notes.

## Configure Firebase

Follow docs/FIREBASE_SETUP.md. The Android APK workflow requires repository variables for the two Firebase Android app IDs, API key, sender ID and project ID. It deliberately shows a setup notice if these values are absent.

## Build

GitHub Actions runs Dart formatting, Flutter analysis and tests, Cloud Functions TypeScript checks, then creates ABI-split optimized Release APKs for both applications. Each APK artifact contains arm64-v8a, armeabi-v7a and x86_64 variants.
