# Firebase setup for BARBERLY

The Firebase project used by this app is barberly-1f089. No service-account key or private credential is committed to this repository.

## 1. Register the Android apps

In Firebase Console, open project barberly-1f089 and add these Android apps with the exact package names:

- Customer: com.barberly.barberly_customer
- Barber: com.barberly.barberly_barber

Copy each Android Firebase App ID. The Web API key and Messaging Sender ID are in Project settings > General.

Enable Authentication > Phone and create the Cloud Firestore database. Phone authentication also requires the SHA-1 and SHA-256 certificate fingerprints of the Android signing certificate. Add those fingerprints in each Firebase Android app settings before attempting live SMS verification.

## 2. Add GitHub Actions repository variables

Open BARBERLY > Settings > Secrets and variables > Actions > Variables and add:

- FIREBASE_API_KEY — Firebase Web API key.
- FIREBASE_MESSAGING_SENDER_ID — numeric Sender ID.
- FIREBASE_PROJECT_ID — barberly-1f089.
- FIREBASE_CUSTOMER_APP_ID — App ID for com.barberly.barberly_customer.
- FIREBASE_BARBER_APP_ID — App ID for com.barberly.barberly_barber.

These are client configuration identifiers, not service-account credentials. Restrict the API key in Google Cloud where applicable. The workflow injects them at build time. When app IDs are missing, the APK intentionally displays a setup notice rather than fake login controls.

## 3. Deploy Firestore rules and Cloud Functions

Run these commands from a trusted machine with Firebase CLI access:

    firebase login
    firebase use barberly-1f089
    npm --prefix functions install
    npm --prefix functions run build
    firebase deploy --only firestore:rules,functions

Cloud Functions deployment may require the Firebase project to be on the Blaze billing plan. Review the current pricing and set budget alerts before enabling billing. No service deployment or billing-plan change is performed by this repository commit.

## 4. APK size and signing

The workflow builds optimized ABI-split Release APKs instead of universal Debug APKs. Install only the APK matching the phone CPU; most modern Android phones use arm64-v8a. The CI signing key is for testing only. Production distribution requires a stable release keystore stored as protected GitHub Actions secrets.
