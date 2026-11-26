# Firebase setup for BARBERLY

The Firebase project used by this app is barberly-1f089. No service-account key or private credential is committed to this repository.

## 1. Register the Android apps

In Firebase Console, open project barberly-1f089 and add these Android apps with the exact package names:

- Customer: com.barberly.barberly_customer
- Barber: com.barberly.barberly_barber

Copy each Android Firebase App ID. The Web API key and Messaging Sender ID are in Project settings > General.

Enable Authentication > Email/Password (Email link verification is sent after account creation) and create the Cloud Firestore database. BARBERLY signs users in with an email address and password, then requires the Firebase email-verification link before opening the app. The phone number is collected only as private contact information; it is not used for sign-in or SMS verification. Google and Phone providers are not used by the current app sign-in screen.

## 2. Add GitHub Actions repository variables

Open BARBERLY > Settings > Secrets and variables > Actions > Variables and add:

- FIREBASE_API_KEY — Firebase Web API key.
- FIREBASE_MESSAGING_SENDER_ID — numeric Sender ID.
- FIREBASE_PROJECT_ID — barberly-1f089.
- FIREBASE_CUSTOMER_APP_ID — App ID for com.barberly.barberly_customer.
- FIREBASE_BARBER_APP_ID — App ID for com.barberly.barberly_barber.

These are client configuration identifiers, not service-account credentials. Restrict the API key in Google Cloud where applicable. The workflow injects them at build time and validates that each Android App ID matches the numeric Sender ID and the configured BARBERLY project. It fails before APK build if the API key, Sender ID or app-specific App ID is missing or malformed; it does not produce a nonfunctional APK. If FIREBASE_PROJECT_ID is omitted, the documented project ID barberly-1f089 is used.

## 3. Email verification and Spark-compatible Firestore backend

BARBERLY production currently targets the Firebase Spark plan and does not deploy Cloud Functions. The two Android apps use Firebase Authentication (Email/Password with email verification) and Cloud Firestore transactions directly. Shop creation, private one-time invitations, customer reservations, walk-in entries, queue transitions, and shop open/closed status are guarded by `firebase/firestore.rules`.

The app does not use Phone Auth or SMS. The phone number is required profile/contact information only. Users must verify their email before profile, shop, invitation, or queue operations are allowed.

The GitHub Actions workflow at `.github/workflows/firebase-deploy.yml` is validation-only despite its legacy filename. It runs the TypeScript build and Auth/Firestore/Functions emulator tests on relevant changes or manual dispatch. It does not authenticate to Google Cloud, read a service-account secret, deploy Firestore rules, deploy Cloud Functions, or change billing. No Firebase resource is deployed by CI. Any future production deployment requires explicit approval from the project owner and a separate, deliberate operation.

Cloud Functions source under `functions/` is retained for local emulator tests and future optional server-side work. It is not called by the production Android apps. Firebase documents that deploying Cloud Functions requires the Blaze plan and a billing account; do not upgrade the project unless the owner explicitly changes the no-billing requirement.

## 4. Stable Android release signing

The workflow supports one stable signing key shared by both Android apps. Create and keep this key on a trusted device. Do not commit it, upload it to this repository, or send the keystore/password to anyone. The former one-time GitHub key-generation workflow is disabled because it placed the private keystore and its passwords together in a downloadable artifact. If the four signing secrets are already configured and CI verifies both APK signatures, keep that same key and do not regenerate it. Delete the old temporary signing artifact from its Actions run; it expires automatically after one day if not deleted sooner.

Create the keystore (choose a strong password and keep a secure offline backup):

    keytool -genkeypair -v -keystore barberly-upload-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias barberly

Read its certificate fingerprints only when you need them for a separate Android/Firebase integration:

    keytool -list -v -keystore barberly-upload-key.jks -alias barberly

Email/password authentication does not require adding SHA-1 or SHA-256 fingerprints to Firebase. Then encode the keystore as one base64 line. On Windows PowerShell:

    [Convert]::ToBase64String([IO.File]::ReadAllBytes("barberly-upload-key.jks"))

On Linux:

    base64 -w 0 barberly-upload-key.jks

Open BARBERLY > Settings > Secrets and variables > Actions > Secrets and create these four repository secrets:

- `ANDROID_KEYSTORE_BASE64` — the one-line base64 output.
- `ANDROID_KEYSTORE_PASSWORD` — the keystore password.
- `ANDROID_KEY_ALIAS` — `barberly` (or the alias you selected).
- `ANDROID_KEY_PASSWORD` — the key password.

The workflow configures this key for both apps and requires all four signing secrets for Release APK builds. It fails closed when any signing secret is missing or invalid; it never uploads a debug-signed APK as a Release artifact. Never put passwords in repository variables or source files.

The signing key is separate from Firebase credentials. Do not enable billing or deploy Firebase services as part of this signing setup.

## 5. APK size and deployment boundaries

The workflow builds a universal Release APK for each app and stores successful outputs as private, temporary GitHub Actions artifacts for manual testing. These artifacts are not public download links. CI does not publish a GitHub Release or Tag and does not deploy Firestore Rules or Cloud Functions. Firebase deployment remains disabled unless the project owner explicitly approves a separate deployment.
