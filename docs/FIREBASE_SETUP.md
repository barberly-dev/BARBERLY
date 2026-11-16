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

These are client configuration identifiers, not service-account credentials. Restrict the API key in Google Cloud where applicable. The workflow injects them at build time. When app IDs are missing, the APK intentionally displays a setup notice rather than fake login controls.

## 3. Email verification, Firestore rules and Cloud Functions

The app calls `sendEmailVerification()` after registration and offers a resend action. A user must open the link in their email app and return to BARBERLY to refresh the verification state. Both Firestore rules and callable backend operations reject accounts whose Firebase `email_verified` claim is not true. The profile stores a normalized Algerian phone number for private contact only.

To activate the updated security policy and backend guard, deploy the rules and functions only after explicitly reviewing and approving the deployment:

Run these commands from a trusted machine with Firebase CLI access:

    firebase login
    firebase use barberly-1f089
    npm --prefix functions install
    npm --prefix functions run build
    firebase deploy --only firestore:rules,functions

Cloud Functions deployment may require the Firebase project to be on the Blaze billing plan. Review the current pricing and set budget alerts before enabling billing. No service deployment or billing-plan change is performed by this repository commit.

## 4. Stable Android release signing

The workflow supports one stable signing key shared by both Android apps. Create and keep this key yourself on a trusted computer. Do not commit it, upload it to this repository, or send the keystore/password to anyone.

Create the keystore (choose a strong password and keep a secure offline backup):

    keytool -genkeypair -v -keystore barberly-upload-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias barberly

Read its certificate fingerprints:

    keytool -list -v -keystore barberly-upload-key.jks -alias barberly

Add the displayed **SHA-1** and **SHA-256** fingerprints to BOTH Firebase Android app registrations:

- Customer: `com.barberly.barberly_customer`
- Barber: `com.barberly.barberly_barber`

Then encode the keystore as one base64 line. On Windows PowerShell:

    [Convert]::ToBase64String([IO.File]::ReadAllBytes("barberly-upload-key.jks"))

On Linux:

    base64 -w 0 barberly-upload-key.jks

Open BARBERLY > Settings > Secrets and variables > Actions > Secrets and create these four repository secrets:

- `ANDROID_KEYSTORE_BASE64` — the one-line base64 output.
- `ANDROID_KEYSTORE_PASSWORD` — the keystore password.
- `ANDROID_KEY_ALIAS` — `barberly` (or the alias you selected).
- `ANDROID_KEY_PASSWORD` — the key password.

The workflow configures this key for both apps when all four secrets are present. It fails closed if only some signing secrets are configured. When none are configured, CI still builds test APKs using Flutter's default debug signing and displays a warning; those APKs are not suitable for production updates. Never put passwords in repository variables or source files.

The signing key is separate from Firebase credentials. Do not enable billing or deploy Firebase services as part of this signing setup.

## 5. APK size and deployment boundaries

The workflow builds optimized ABI-split Release APKs. Install only the APK matching the phone CPU; most modern Android phones use arm64-v8a. The workflow does not publish a GitHub Release or deploy Firestore Rules / Cloud Functions. Firebase deployment remains a separately approved step and may require the Blaze billing plan.
