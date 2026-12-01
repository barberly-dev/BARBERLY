# BARBERLY

Arabic-first queue and appointment management for barbershops.

## Version 2.0.0

Both Android applications move together to version `2.0.0` (build `9`). The redesigned shared interface uses a vivid blue/orange palette, larger readable Arabic RTL controls, clearly outlined rounded fields, and lightweight local Flutter-drawn haircut inspiration cards. No remote photos or background downloads are required. Existing Firebase accounts, private QR invitations, reservations, live queue and shop controls are retained.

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

GitHub Actions runs lightweight validation for both Flutter apps, the shared core, backend security tests and the admin dashboard. Validation does not build release APKs. The separate manual release workflow builds the barber and customer APKs in parallel, verifies their signatures and checksums, and publishes only after explicit opt-in. Firebase deployment is separate and never runs as part of CI.

## In-app Android updates

Both apps read public JSON release manifests from `barberly-dev/BARBERLY-Updates`,
validate the application ID and version, download over HTTPS, verify the APK SHA-256,
then open Android's installer for explicit confirmation. Manifest requests use cache-busting
to avoid stale CDN copies. See `docs/APP_UPDATES.md` for the publishing and device-test process.

The public manifest must stay disabled until its exact APK binary is uploaded and its
checksum and direct download URL are verified.
