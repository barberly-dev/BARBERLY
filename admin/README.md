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

The dashboard is hosted separately from the Android apps at the Firebase Hosting site for project `barberly-1f089`. The Hosting target publishes only `admin/dist`; it does not deploy Cloud Functions or Firestore rules.

### One-time GitHub deployment credential

The workflow `.github/workflows/deploy-admin-dashboard.yml` builds the dashboard and deploys it to the **live** Hosting channel after changes reach `main`. It expects a repository Actions secret named:

`FIREBASE_SERVICE_ACCOUNT_BARBERLY_1F089`

Create a dedicated Google Cloud service account for deployment, grant it the Firebase Hosting Admin role (and Service Usage Consumer if required by the project), create a JSON key, then add the complete JSON as the repository secret under **GitHub → Settings → Secrets and variables → Actions**. Never commit the JSON key or paste it into chat. Restrict access to the repository and rotate/revoke the key if it is ever exposed.

After the secret is saved, run **GitHub → Actions → Deploy BARBERLY Admin Dashboard → Run workflow** on `main`. A successful run publishes the dashboard at:

`https://barberly-1f089.web.app`

The dashboard requires a verified Firebase Authentication account and the matching `admins/{uid}` document with `role: "owner"`.

This deployment workflow deploys Hosting only. Firestore rules and Functions are intentionally not deployed by it.
