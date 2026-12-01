# BARBERLY Android updates

## Official update channel

The official public update repository is
[`barberly-dev/BARBERLY-Updates`](https://github.com/barberly-dev/BARBERLY-Updates).

The in-app updater reads these public JSON manifests:

- Barber: `https://raw.githubusercontent.com/barberly-dev/BARBERLY-Updates/main/barber.json`
- Customer: `https://raw.githubusercontent.com/barberly-dev/BARBERLY-Updates/main/customer.json`

The client performs a fresh HTTPS manifest request, validates the JSON fields and Android
package ID, compares version/build numbers, downloads the APK, and verifies its SHA-256
before opening Android's package installer. A malformed manifest, wrong package ID,
non-HTTPS download link, oversized APK, or checksum mismatch stops installation.

## Current release status

The app source candidate is `2.0.0+9` for both applications. This is a source candidate,
not a published or verified release.

The new update repository has now been initialized with `barber.json` and `customer.json`
set to `enabled: false`. It still has no verified baseline APKs or release assets. Do not
enable either manifest, create a public release/tag, or claim that in-app updating is ready
until the exact APKs and their signing compatibility have been verified.

Existing installations are reported to be on `1.1.4+8`. For a safe in-place update,
the 2.0.0 APKs must use the same signing certificate as the APKs already installed on
customers' and barbers' devices. The publishing workflow therefore checks the previous
release assets in the official update repository before it will publish. That check will
fail safely until the verified 1.1.4 baseline APKs are present in that repository.

## Manifest schema

An enabled manifest uses this shape:

```json
{
  "enabled": true,
  "applicationId": "com.barberly.barberly_barber",
  "version": "2.0.0",
  "buildNumber": 9,
  "minimumSupportedBuildNumber": 0,
  "downloadUrl": "https://PUBLIC-HOST/barberly-barber.apk",
  "sha256": "64-character-lowercase-sha256-of-the-exact-apk",
  "releaseNotes": "تحسينات وإصلاحات عامة."
}
```

The customer manifest uses `customer` and
`com.barberly.barberly_customer`, with its own APK URL and SHA-256. Never publish a
placeholder URL or fabricated checksum. Manifests must remain disabled until the exact
signed APKs are publicly available and independently checked.

## Workflow safety

`.github/workflows/publish-android-update.yml` can build temporary test APK artifacts when
changes are pushed to the protected work branch. These artifacts use debug signing when the
release keystore is unavailable and are not suitable for updating existing installations.
The workflow also supports manual dispatch; `publish_release` defaults to `false`, and
public release/tag/manifest publication is skipped unless an operator explicitly opts in.
Temporary workflow artifacts are not public download links.

The live Firebase Hosting workflow runs only after the dashboard CI succeeds on a push to
`main` or `release/2.0.0-integrated`. It deploys the exact bundle produced by that successful
CI run; pull requests and work-branch pushes never deploy to live. The deployment requires
the protected `FIREBASE_SERVICE_ACCOUNT_BARBERLY_1F089` secret.

The Android release keystore secrets are optional for test-only artifacts; when absent,
Flutter uses its debug signing key and the APK must not be used to update an existing
installation. Production publishing requires all four `ANDROID_KEYSTORE_*` secrets, the
Firebase build variables, and a verified previous-release signing baseline. The update
workflow also requires `BARBERLY_UPDATES_TOKEN` with Contents read/write access to the
official update repository. Never place secret values in source files.

## Legacy updater transition

Older installed app builds may use Firestore documents
`appUpdates/barber` and `appUpdates/customer`. Those builds do not automatically know
about the public GitHub manifest channel. The first transition to a build containing the
new updater must be tested on physical devices; do not claim migration is complete until
that test succeeds.

## Android installation and signing

Android displays its own package-installer confirmation; the app does not silently install
or replace itself. Every update must retain the exact Android application ID and signing
certificate used by the installed copy. If the signing certificate changes, Android rejects
an in-place update and a one-time uninstall/reinstall may be required.

Firestore security rules must remain restrictive. Do not enable client-side writes to
`appUpdates` merely to publish update metadata.
