/// Membandingkan dua versi semver sederhana, mis. `26.12.3` vs `26.12.2`.
/// Mengembalikan negatif bila [a] < [b], 0 bila sama, positif bila [a] > [b].
int compareAppVersions(String a, String b) {
  List<int> parts(String version) {
    final cleaned = version.trim().replaceFirst(RegExp(r'^[vV]'), '');
    return cleaned.split('.').map((part) {
      final match = RegExp(r'^\d+').stringMatch(part);
      return match == null ? 0 : (int.tryParse(match) ?? 0);
    }).toList();
  }

  final pa = parts(a);
  final pb = parts(b);
  final length = pa.length > pb.length ? pa.length : pb.length;
  for (var i = 0; i < length; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}

class ApkAsset {
  const ApkAsset({required this.name, required this.url, this.size = 0});

  final String name;
  final String url;
  final int size;

  factory ApkAsset.fromJson(Map<String, dynamic> json) {
    return ApkAsset(
      name: (json['name'] as String?) ?? '',
      url: (json['url'] as String?) ?? '',
      size: (json['size'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Informasi rilis aplikasi dari endpoint `/api/app/version`.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.latestVersion,
    required this.latestVersionCode,
    this.minVersion,
    this.minVersionCode = 0,
    this.releaseName = '',
    this.releaseNotes = '',
    this.releaseUrl = '',
    this.publishedAt,
    this.apk = const {},
    this.serverUpdateAvailable = false,
    this.serverUpdateRequired = false,
  });

  final String latestVersion;
  final int latestVersionCode;
  final String? minVersion;
  final int minVersionCode;
  final String releaseName;
  final String releaseNotes;
  final String releaseUrl;
  final String? publishedAt;
  final Map<String, ApkAsset> apk;
  final bool serverUpdateAvailable;
  final bool serverUpdateRequired;

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    final rawApk = json['apk'];
    final assets = <String, ApkAsset>{};
    if (rawApk is Map) {
      rawApk.forEach((key, value) {
        if (value is Map) {
          final asset = ApkAsset.fromJson(Map<String, dynamic>.from(value));
          if (asset.url.isNotEmpty) assets[key.toString()] = asset;
        }
      });
    }

    return AppUpdateInfo(
      latestVersion: ((json['latest_version'] as String?) ?? '').trim(),
      latestVersionCode: (json['latest_version_code'] as num?)?.toInt() ?? 0,
      minVersion: (json['min_version'] as String?)?.trim(),
      minVersionCode: (json['min_version_code'] as num?)?.toInt() ?? 0,
      releaseName: (json['release_name'] as String?) ?? '',
      releaseNotes: (json['release_notes'] as String?) ?? '',
      releaseUrl: (json['release_url'] as String?) ?? '',
      publishedAt: json['published_at'] as String?,
      apk: assets,
      serverUpdateAvailable: json['update_available'] == true,
      serverUpdateRequired: json['update_required'] == true,
    );
  }

  /// Apakah versi terpasang masih di bawah versi minimum server.
  bool isRequiredFor(String currentVersion, int currentVersionCode) {
    if (serverUpdateRequired) return true;
    if (minVersion != null && minVersion!.isNotEmpty) {
      if (compareAppVersions(currentVersion, minVersion!) < 0) return true;
    }
    if (minVersionCode > 0 && currentVersionCode < minVersionCode) return true;
    return false;
  }

  /// Apakah ada versi lebih baru dari versi terpasang.
  bool isNewerThan(String currentVersion, int currentVersionCode) {
    if (serverUpdateAvailable) return true;
    if (latestVersionCode > 0 && currentVersionCode < latestVersionCode) {
      return true;
    }
    if (latestVersion.isNotEmpty &&
        compareAppVersions(latestVersion, currentVersion) > 0) {
      return true;
    }
    return false;
  }

  /// Pilih APK yang sesuai dengan ABI perangkat.
  ApkAsset? selectApk(List<String> supportedAbis) {
    if (apk.isEmpty) return null;
    for (final abi in supportedAbis) {
      final match = apk[abi];
      if (match != null) return match;
    }
    return apk['arm64-v8a'] ?? apk['armeabi-v7a'] ?? apk.values.first;
  }
}
