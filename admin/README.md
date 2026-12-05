# BARBERLY Admin Dashboard

Arabic RTL owner console connected to the existing Firebase project `barberly-1f089`.

## Firebase connection

The registered Firebase Web app is **BARBERLY Admin Dashboard**. Its public web configuration is prefilled as safe defaults in `src/firebase.js`, so local development and the production build do not require a separate `.env` file. You may override these values with the variables shown in `.env.example`.

## Initial release scope

- Firebase Email/Password sign-in; verified email is mandatory.
- Secure password-reset email flow from the owner sign-in screen.
- Access only when the signed-in UID has a manually provisioned `admins/{uid}` Firestore document.
- Read-only platform overview, profiles, shops, and recent reservation records.
- Searchable account/shop/reservation tables and links to the Android release channel.

## Setup

1. In Firebase Authentication, enable the Email/Password provider.
2. Create the owner account in Firebase Authentication and verify its email.
3. In Firestore Console create `admins/{UID}` with `{ "role": "owner" }`. Use the UID from Authentication.
4. From the admin directory run `npm install`, then `npm run dev`. Use `npm run build` for production output.

## Security

Firestore rules grant verified, manually provisioned owners read access only to the dashboard datasets: profiles, shop documents, and reservations. Invitation tokens, memberships, queue metadata, public queue pointers, active-reservation pointers, and other tenant-private records remain inaccessible to platform admins. Admin records cannot be listed or changed by clients. Existing write restrictions remain intact. The first release is read-only: account suspension, shop suspension, subscription changes, and release publishing require a trusted server-side administrative layer. Never place a service-account key in this web application.

## Data limits

The first release loads at most 500 profiles, 300 shops, and 300 reservation documents. Displayed metrics are counts of loaded records, not lifetime totals if a collection exceeds its limit.


## Firebase Hosting deployment

The production dashboard is hosted at `https://barberly-1f089.web.app`. The dashboard
build is validated by `BARBERLY Admin Dashboard CI`; the live deployment workflow then
publishes the exact validated bundle. It can also be started manually from GitHub Actions
with the explicit `confirm_live` input enabled.

### Required GitHub deployment credential

The repository `barberly-dev/Barberly` must contain this Actions secret:

`FIREBASE_SERVICE_ACCOUNT_BARBERLY_1F089`

Its value is the complete JSON key for a dedicated Google Cloud service account. Grant only
the permissions required for:
- Firebase Hosting Admin, to publish the dashboard.
- Cloud Datastore Index Admin, to create the reservation index used by the owner console.
- Service Usage Consumer only if the project requires it for Firebase CLI operations.

Do not grant Rules Admin for this workflow. Do not commit the JSON key or paste it into chat.
Add it under GitHub → Settings → Secrets and variables → Actions.

### Firestore index required by the dashboard

The reservations page sorts the newest 300 records across all shop reservation subcollections
by `createdAt`. The matching collection-group index is defined in
`firebase/firestore.indexes.json`. The deploy workflow applies only these index definitions
before publishing Hosting. It does not deploy Firestore security rules, Cloud Functions, or
modify reservation data. Confirm the index reaches **READY** in Firebase Console before
using the newest-reservations view.

### Owner access

The dashboard requires a verified Firebase Authentication account and a matching
`admins/{uid}` Firestore document with `{ "role": "owner" }`. The browser is read-only:
account suspension, shop suspension, subscription changes, and publishing controls remain
outside this release until they are implemented behind trusted server-side authorization.
