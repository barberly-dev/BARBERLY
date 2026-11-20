import 'package:barberly_core/app_update.dart';
import 'package:flutter_test/flutter_test.dart';

const _validSha256 = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

void main() {
  group('compareBarberlyVersions', () {
    test('compares numeric components rather than text', () {
      expect(compareBarberlyVersions('1.10.0', '1.9.9'), greaterThan(0));
      expect(compareBarberlyVersions('2.0.0', '1.99.99'), greaterThan(0));
      expect(compareBarberlyVersions('1.2.3', '1.2.3'), 0);
    });

    test('accepts an optional v prefix and build suffix', () {
      expect(compareBarberlyVersions('v1.2.3+8', '1.2.2'), greaterThan(0));
    });
  });

  group('BarberlyUpdateManifest.fromMap', () {
    Map<String, dynamic> validManifest({
      String applicationId = 'com.barberly.barberly_barber',
      String downloadUrl = 'https://example.com/barber.apk',
      String sha256 = _validSha256,
    }) =>
        {
          'applicationId': applicationId,
          'version': '1.2.0',
          'buildNumber': 5,
          'minimumSupportedBuildNumber': 4,
          'downloadUrl': downloadUrl,
          'sha256': sha256,
          'releaseNotes': 'تحسينات وإصلاحات.',
        };

    test('parses a complete manifest', () {
      final manifest = BarberlyUpdateManifest.fromMap(
        'barber',
        validManifest(),
      );

      expect(manifest.applicationId, 'com.barberly.barberly_barber');
      expect(manifest.version, '1.2.0');
      expect(manifest.buildNumber, 5);
      expect(manifest.minimumSupportedBuildNumber, 4);
      expect(manifest.downloadUrl.scheme, 'https');
      expect(manifest.sha256, _validSha256);
    });

    test('rejects unknown application identifiers', () {
      expect(
        () => BarberlyUpdateManifest.fromMap('admin', validManifest()),
        throwsFormatException,
      );
    });

    test('rejects non-HTTPS download URLs', () {
      expect(
        () => BarberlyUpdateManifest.fromMap(
          'barber',
          validManifest(downloadUrl: 'http://example.com/barber.apk'),
        ),
        throwsFormatException,
      );
    });

    test('rejects malformed SHA-256 checksums', () {
      expect(
        () => BarberlyUpdateManifest.fromMap(
          'barber',
          validManifest(sha256: 'not-a-checksum'),
        ),
        throwsFormatException,
      );
    });

    test('rejects incomplete manifests', () {
      expect(
        () => BarberlyUpdateManifest.fromMap('barber', {'version': '1.2.0'}),
        throwsFormatException,
      );
    });
  });
}
