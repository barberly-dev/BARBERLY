# BARBERLY Admin Dashboard

Arabic RTL owner console connected to the existing Firebase project `barberly-1f089`.

## Firebase connection

The registered Firebase Web app is **BARBERLY Admin Dashboard**. Its public web configuration is prefilled as safe defaults in `src/firebase.js`, so local development and the production build do not require a separate `.env` file. You may override these values with the variables shown in `.env.example`.

## Initial release scope

- Firebase Email/Password sign-in; verified email is mandatory.
- Access only when the signed-in UID has a manually provisioned `admins/{uid}` Firestore document.
- Read-only platform overview, profiles, shops, and recent reservation records.
- Searchable account/shop/reservation tables and links to the Android release channel.

## Setup

1. In Firebase Authentication, enable the Email/Password provider.
2. Create the owner account in Firebase Authentication and verify its email.
3. In Firestore Console create `admins/{UID}` with `{ "role": "owner" }`. Use the UID from Authentication.
4. From the admin directory run `npm install`, then `npm run dev`. Use `npm run build` for production output.

## Security

Firestore rules grant platform-wide read access only to verified users with a manually created `admins/{uid}` record. Clients cannot create or change admin records. Existing write restrictions remain intact. The first release is read-only: account suspension, shop suspension, subscription changes, and release publishing require a trusted server-side administrative layer. Never place a service-account key in this web application.

## Data limits

The first release loads at most 500 profiles, 300 shops, and 300 reservation documents. Displayed metrics are counts of loaded records, not lifetime totals if a collection exceeds its limit.
