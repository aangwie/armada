import 'dart:async';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../config.dart';
import '../models/app_update.dart';
import 'api_client.dart';

/// Layanan pemeriksaan, pengunduhan, dan pemasangan pembaruan APK.
class AppUpdateService {
  static const MethodChannel _installerChannel =
      MethodChannel('id.armada.armada_mobile/installer');

  /// Ambil informasi rilis terbaru dari server.
  static Future<AppUpdateInfo> fetchInfo() async {
    final client = ApiClient();
    final json = await client.get(
      '/api/app/version',
      query: {
        'version': kAppVersion,
        'version_code': '$kAppVersionCode',
      },
    );
    return AppUpdateInfo.fromJson(json);
  }

  static Future<List<String>> deviceAbis() async {
    if (!Platform.isAndroid) return const [];
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      return info.supportedAbis;
    } catch (_) {
      return const [];
    }
  }

  static Future<bool> canInstallPackages() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _installerChannel.invokeMethod<bool>(
            'canRequestPackageInstalls',
          ) ??
          true;
    } catch (_) {
      // Bila method channel tidak tersedia biarkan sistem yang meminta izin.
      return true;
    }
  }

  static Future<void> openInstallPermissionSettings() async {
    if (!Platform.isAndroid) return;
    try {
      await _installerChannel.invokeMethod('openInstallPermissionSettings');
    } catch (_) {
      // Abaikan kegagalan membuka pengaturan.
    }
  }

  /// Unduh APK ke direktori aplikasi dengan pelaporan progres.
  static Future<File> downloadApk(
    AppUpdateInfo info,
    ApkAsset asset, {
    required void Function(int received, int? total) onProgress,
  }) async {
    final dir = await getApplicationDocumentsDirectory();
    final updateDir = Directory('${dir.path}/updates');
    if (await updateDir.exists()) {
      await for (final entity in updateDir.list()) {
        if (entity is File && entity.path.toLowerCase().endsWith('.apk')) {
          try {
            await entity.delete();
          } catch (_) {
            // Abaikan file lama yang gagal dihapus.
          }
        }
      }
    } else {
      await updateDir.create(recursive: true);
    }

    final baseName = asset.name.isEmpty
        ? 'armada-$kAppVersion.apk'
        : asset.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final fileName =
        baseName.toLowerCase().endsWith('.apk') ? baseName : '$baseName.apk';
    final file = File('${updateDir.path}/$fileName');

    final client = http.Client();
    IOSink? sink;
    try {
      final request = http.Request('GET', Uri.parse(asset.url));
      request.headers['User-Agent'] = 'Armada-Android/$kAppVersion';
      final response = await client
          .send(request)
          .timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        throw ApiException(
          'Gagal mengunduh pembaruan (HTTP ${response.statusCode}).',
        );
      }

      final total = (response.contentLength != null &&
              response.contentLength! > 0)
          ? response.contentLength
          : (asset.size > 0 ? asset.size : null);

      sink = file.openWrite();
      var received = 0;
      await for (final chunk
          in response.stream.timeout(const Duration(seconds: 120))) {
        sink.add(chunk);
        received += chunk.length;
        onProgress(received, total);
      }
      await sink.flush();
      await sink.close();
      sink = null;

      if (received == 0) {
        throw ApiException('File pembaruan kosong.');
      }
      if (total != null && total > 0 && received != total) {
        throw ApiException(
          'Unduhan pembaruan tidak lengkap. Silakan coba lagi.',
        );
      }
      return file;
    } catch (error) {
      try {
        await sink?.close();
      } catch (_) {}
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
      if (error is ApiException) rethrow;
      if (error is TimeoutException) {
        throw ApiException(
          'Unduhan pembaruan habis waktu. Periksa koneksi internet Anda.',
        );
      }
      if (error is SocketException || error is http.ClientException) {
        throw ApiException(
          'Tidak dapat mengunduh pembaruan. Periksa koneksi internet Anda.',
        );
      }
      throw ApiException('Gagal mengunduh pembaruan: $error');
    } finally {
      client.close();
    }
  }

  static Future<OpenResult> installApk(File file) {
    return OpenFilex.open(
      file.path,
      type: 'application/vnd.android.package-archive',
    );
  }
}
