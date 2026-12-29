import 'package:flutter_test/flutter_test.dart';

import 'package:armada_mobile/models/app_update.dart';

void main() {
  group('compareAppVersions', () {
    test('membandingkan versi dengan panjang berbeda', () {
      expect(compareAppVersions('26.12.3', '26.12.2'), greaterThan(0));
      expect(compareAppVersions('26.12.2', '26.12.3'), lessThan(0));
      expect(compareAppVersions('26.12.3', '26.12.3'), 0);
      expect(compareAppVersions('v26.12.3', '26.12.3'), 0);
      expect(compareAppVersions('26.12', '26.12.0'), 0);
      expect(compareAppVersions('27.0.0', '26.99.99'), greaterThan(0));
    });
  });

  group('AppUpdateInfo', () {
    AppUpdateInfo fromJson(Map<String, dynamic> overrides) {
      return AppUpdateInfo.fromJson({
        'latest_version': '26.12.3',
        'latest_version_code': 261203,
        'min_version': '26.12.3',
        'min_version_code': 261203,
        'release_notes': 'Perbaikan bug.',
        'apk': {
          'arm64-v8a': {
            'name': 'app-arm64-v8a-release.apk',
            'url': 'https://example.test/arm64.apk',
            'size': 100,
          },
          'armeabi-v7a': {
            'name': 'app-armeabi-v7a-release.apk',
            'url': 'https://example.test/arm32.apk',
            'size': 90,
          },
        },
        ...overrides,
      });
    }

    test('memilih APK sesuai ABI perangkat', () {
      final info = fromJson({});
      expect(info.selectApk(['arm64-v8a'])?.url, 'https://example.test/arm64.apk');
      expect(info.selectApk(['armeabi-v7a', 'armeabi'])?.url, 'https://example.test/arm32.apk');
      // Fallback ke arm64-v8a bila ABI tidak dikenali.
      expect(info.selectApk(['x86_64'])?.url, 'https://example.test/arm64.apk');
    });

    test('mendeteksi versi lebih baru dan versi wajib', () {
      final info = fromJson({});
      expect(info.isNewerThan('26.12.2', 261202), isTrue);
      expect(info.isNewerThan('26.12.3', 261203), isFalse);
      expect(info.isNewerThan('26.12.4', 261204), isFalse);
      expect(info.isRequiredFor('26.12.2', 261202), isTrue);
      expect(info.isRequiredFor('26.12.3', 261203), isFalse);
      expect(info.isRequiredFor('27.0.0', 270000), isFalse);
    });

    test('menghormati flag update_available & update_required dari server', () {
      final info = fromJson({
        'latest_version': '26.12.3',
        'latest_version_code': 261203,
        'min_version': '26.12.3',
        'min_version_code': 261203,
        'update_available': true,
        'update_required': true,
      });
      expect(info.isNewerThan('26.12.3', 261203), isTrue);
      expect(info.isRequiredFor('26.12.3', 261203), isTrue);
    });

    test('mengabaikan aset APK tanpa URL', () {
      final info = fromJson({
        'apk': {
          'arm64-v8a': {'name': 'rusak.apk', 'url': ''},
        },
      });
      expect(info.apk, isEmpty);
      expect(info.selectApk(['arm64-v8a']), isNull);
    });
  });
}
