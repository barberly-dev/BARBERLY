# BARBERLY Android updates

## Public update channel

The in-app updater reads public JSON manifests from the separate public repository
[`boufatis-school-pass/BARBERLY-Updates`](https://github.com/boufatis-school-pass/BARBERLY-Updates):

- Barber: `https://raw.githubusercontent.com/boufatis-school-pass/BARBERLY-Updates/main/barber.json`
- Customer: `https://raw.githubusercontent.com/boufatis-school-pass/BARBERLY-Updates/main/customer.json`

The client adds a unique cache-busting query parameter to each manifest request and makes a fresh HTTPS request, validates the JSON fields, checks the Android
package ID, compares the version/build number, downloads the APK, and verifies its SHA-256
before opening Android's package installer. A malformed manifest, wrong package ID,
non-HTTPS download link, oversized APK, or checksum mismatch stops installation.

The 1.1.3 release is being prepared. Keep each public manifest disabled until its matching
APK has been uploaded, its direct download URL has been tested, and its SHA-256 has been
calculated from that exact binary. Disabled manifests must not advertise a download or a fake checksum.

## Manifest schema

An enabled manifest uses this shape:

```json
{
  "enabled": true,
  "applicationId": "com.barberly.barberly_barber",
  "version": "1.2.0",
  "buildNumber": 5,
  "minimumSupportedBuildNumber": 4,
  "downloadUrl": "https://PUBLIC-HOST/barberly-barber.apk",
  "sha256": "64-character-lowercase-sha256-of-the-exact-apk",
  "releaseNotes": "تحسينات وإصلاحات عامة."
}
```

The customer manifest uses `customer` and
`com.barberly.barberly_customer`, with its own APK URL and SHA-256. The public repository
contains a JSON Schema and a GitHub Actions workflow that validates both manifests on
changes. The manifest must remain disabled until its APK is publicly available and checked.

## Important migration detail

Older installed app builds used Firestore documents `appUpdates/barber` and
`appUpdates/customer`. Those older clients do not know about the public GitHub manifests.
Only a build containing the new public-manifest updater can use this channel. Therefore
the first transition to that build must be installed through an already-working update
route or as a one-time manual APK installation. Do not claim old installations are migrated
until this transition has been tested on a device.

## Publishing a release

1. Increase the version and Android build number in both app pubspec files (1.1.3 uses build 6).
2. Build the universal release APK for each application.
3. Upload each APK to a stable public HTTPS host that provides direct binary downloads.
4. Calculate SHA-256 from the exact uploaded APK and verify the direct URL downloads that
   exact file.
5. Update only the matching app manifest and set `enabled: true`.
6. Test the update from an already-installed previous build on Android before announcing it.

The source repository is private. Its workflow artifacts are temporary and private; do not
put those artifact URLs into a public manifest. The workflow
`.github/workflows/publish-android-update.yml` is **manual-dispatch only**; ordinary commits
and app version changes never publish a release. When deliberately dispatched, it builds and
signs both APKs, verifies their shared signing certificate, creates a GitHub Release/tag in
BARBERLY-Updates, computes SHA-256 from the exact binaries, verifies public downloads, and
commits both enabled manifests there. This workflow is separate from normal CI and must not
be dispatched without explicit release approval. Configure the `BARBERLY_UPDATES_TOKEN`
repository secret in BARBERLY with a fine-grained token limited to BARBERLY-Updates and
Contents read/write permission. The existing four Android signing secrets and Firebase
Actions variables are also required. A failed build or signature check stops publication
before the public manifests are changed.

## Firestore

Firestore update documents are no longer the metadata source in the new updater. This avoids
requiring an administrator credential to publish public metadata. Firestore security rules
must remain restrictive; do not enable client-side writes to `appUpdates`.

## Android installation and signing

Android shows its own package-installer confirmation; a regular app cannot silently install
or replace itself. Every update must retain the exact Android application ID and the signing
certificate used by the installed copy. If the signing certificate changes, Android rejects
an in-place update and a one-time uninstall/reinstall may be required.

CI previously built both apps and verified that they share the configured signing certificate.
That check does not publish APKs or prove an update works on a physical device.
