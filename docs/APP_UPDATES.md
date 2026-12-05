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

BARBERLY 2.0.0 is being prepared as a **fresh installation**, not as an in-place
upgrade from 1.1.4. The previous release signing certificate is intentionally not used
for this first public 2.0.0 installation. Devices that currently have a privately installed
1.1.4 test build must uninstall it before installing 2.0.0 because Android does not allow
an APK signed by a different certificate to replace an existing app. This decision does not
delete or modify the historical backup repositories or their old release assets.

The 2.0.0 release uses a newly generated, separately backed-up Android keystore. The release
workflow verifies that both APKs are signed by the certificate derived from the protected
keystore secrets; it no longer downloads or compares against 1.1.4 APKs.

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
installation. Production publishing requires all four protected secrets (`ANDROID_KEYSTORE_BASE64`,
`ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD`). The exact
APK certificate must match the certificate inside that newly generated keystore. The update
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
or replace itself. Every future update after BARBERLY 2.0.0 must retain the 2.0.0 application IDs and new signing
certificate. The first 2.0.0 installation is fresh; an older differently signed test copy
must be uninstalled first.

Firestore security rules must remain restrictive. Do not enable client-side writes to
`appUpdates` merely to publish update metadata.
