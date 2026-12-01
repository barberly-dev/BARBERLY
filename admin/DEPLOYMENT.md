# BARBERLY Admin Dashboard

The production dashboard is hosted by Firebase Hosting in the existing `barberly-1f089` project.

The application is built from this directory with `npm run build` and verified before every deployment; Firebase Hosting serves the generated `dist/` directory. Deployment uses the protected `FIREBASE_SERVICE_ACCOUNT_BARBERLY_1F089` GitHub Actions secret and the existing Hosting configuration in the repository root.

Do not place service-account JSON, API keys, passwords, or other secrets in this directory. Live deployments must be performed only through the protected deployment workflow.
