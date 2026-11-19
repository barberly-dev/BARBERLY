import 'package:barberly_core/app_update.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('compares semantic versions numerically, not alphabetically', () {
    expect(compareBarberlyVersions('1.10.0', '1.9.9'), greaterThan(0));
    expect(compareBarberlyVersions('v1.2.3', '1.2.3'), 0);
    expect(compareBarberlyVersions('2.0.0', '1.99.99'), greaterThan(0));
  });

  test('rejects malformed semantic versions', () {
    expect(
      () => compareBarberlyVersions('1.2', '1.2.0'),
      throwsFormatException,
    );
  });

  test('accepts complete HTTPS update metadata and its app identity', () {
    final manifest = BarberlyUpdateManifest.fromMap('customer', {
      'applicationId': 'com.barberly.barberly_customer',
      'version': '1.1.0',
      'buildNumber': 3,
      'minimumSupportedBuildNumber': 2,
      'downloadUrl': 'https://downloads.example.com/barberly-customer.apk',
      'sha256': List.filled(64, 'a').join(),
      'releaseNotes': 'تحسينات وإصلاحات.',
    });

    expect(manifest.appId, 'customer');
    expect(manifest.version, '1.1.0');
    expect(manifest.buildNumber, 3);
    expect(manifest.isMandatoryFor(1), isTrue);
    expect(manifest.isMandatoryFor(2), isFalse);
  });

  test('rejects non-HTTPS update URLs', () {
    expect(
      () => BarberlyUpdateManifest.fromMap('barber', {
        'applicationId': 'com.barberly.barberly_barber',
        'version': '1.1.0',
        'buildNumber': 3,
        'downloadUrl': 'http://downloads.example.com/barber.apk',
        'sha256': List.filled(64, 'a').join(),
      }),
      throwsFormatException,
    );
  });

  test('rejects invalid checksum and unknown app target', () {
    final common = {
      'applicationId': 'com.barberly.barberly_barber',
      'version': '1.1.0',
      'buildNumber': 3,
      'downloadUrl': 'https://downloads.example.com/barber.apk',
      'sha256': 'not-a-sha256',
    };

    expect(
      () => BarberlyUpdateManifest.fromMap('barber', common),
      throwsFormatException,
    );
    expect(
      () => BarberlyUpdateManifest.fromMap('admin', {
        ...common,
        'sha256': List.filled(64, 'a').join(),
      }),
      throwsFormatException,
    );
  });
}
