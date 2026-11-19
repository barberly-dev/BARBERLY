# BARBERLY Android updates

The two Android apps read release metadata from Firestore documents:

- \`appUpdates/barber\`
- \`appUpdates/customer\`

The mobile clients can read these documents only after email verification. Client-side writes are denied. Update publishing is an administrator operation.

## Document schema

Example for the barber application:

```json
{
  "enabled": true,
  "applicationId": "com.barberly.barberly_barber",
  "version": "1.1.0",
  "buildNumber": 3,
  "minimumSupportedBuildNumber": 3,
  "downloadUrl": "https://YOUR-PUBLIC-HOST/barberly-barber-universal.apk",
  "sha256": "64-character-lowercase-sha256-of-the-apk",
  "releaseNotes": "تحسينات الطابور والإشعارات وإصلاحات عامة."
}
```

For the customer app, use document ID \`customer\`, package ID
\`com.barberly.barberly_customer\`, and its own public universal APK URL and SHA-256.
The app rejects non-HTTPS URLs, mismatched application IDs, incomplete metadata,
oversized files, and APK files whose SHA-256 checksum does not match the manifest.

## Publishing a release

1. Increase the \`version\` and Android build number in both app pubspec files.
2. Build the universal APK for each app. ABI-split APKs remain available for manual installation.
3. Upload each universal APK to a **public HTTPS file host** that supports direct binary downloads.
4. Calculate each APK's SHA-256 checksum and update its matching Firestore document.
5. Verify the download and install on a test Android phone before announcing the release.

The source BARBERLY repository is private. Its GitHub Actions artifacts and private release assets
are not public download URLs and must not be embedded in the apps. Do not put a GitHub token,
Firebase service-account key, or any other secret in the mobile app.

Firebase Hosting and Cloud Storage on the project's Spark plan block hosting new APK files.
A public binary host (or a separately authorized public release repository) is therefore required
before end-user in-app downloads can be enabled.

## Android installation and signing

Android always shows its own package-installer confirmation; a regular app cannot silently
install or replace itself. The user may need to allow installation from BARBERLY in Android
settings once.

Every update must use the same Android application ID and the same signing certificate as the
installed app, and its version/build number must be higher. The current CI build logs showed that
no stable release-keystore secrets were configured; those APKs were debug-signed for testing only.
Do not publish them as production updates. Configure the same long-term keystore for both apps
before enabling production update documents. If the signing certificate changes, Android will
reject the update and a one-time uninstall/reinstall may be required.
