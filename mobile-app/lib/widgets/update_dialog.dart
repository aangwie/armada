import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';

import '../app_navigator.dart';
import '../config.dart';
import '../models/app_update.dart';
import '../services/api_client.dart';
import '../services/app_update_service.dart';
import '../theme.dart';
import 'app_alert.dart';

bool _updateDialogVisible = false;

/// Periksa pembaruan terbaru (dipanggil otomatis saat aplikasi dibuka).
Future<void> checkUpdatesOnStartup() async {
  try {
    final info = await AppUpdateService.fetchInfo();
    if (!info.isNewerThan(kAppVersion, kAppVersionCode) &&
        !info.isRequiredFor(kAppVersion, kAppVersionCode)) {
      return;
    }
    final context = appNavigatorKey.currentContext;
    if (context == null) return;
    final required = info.isRequiredFor(kAppVersion, kAppVersionCode);
    // ignore: use_build_context_synchronously
    await showUpdateDialog(context, info: info, force: required);
  } catch (_) {
    // Pemeriksaan otomatis gagal (mis. offline) tidak perlu mengganggu.
  }
}

/// Periksa pembaruan secara manual dari halaman Pengaturan.
Future<void> checkUpdatesManually(BuildContext context) async {
  try {
    final info = await AppUpdateService.fetchInfo();
    if (!context.mounted) return;

    final hasUpdate = info.isNewerThan(kAppVersion, kAppVersionCode);
    final required = info.isRequiredFor(kAppVersion, kAppVersionCode);
    if (!hasUpdate && !required) {
      await showAppAlert(
        context,
        type: AlertType.success,
        title: 'Aplikasi sudah terbaru',
        message: 'Anda sudah menggunakan Armada versi $kAppVersion.',
      );
      return;
    }
    await showUpdateDialog(context, info: info, force: required);
  } on ApiException catch (error) {
    if (!context.mounted) return;
    await showAppAlert(
      context,
      type: AlertType.error,
      title: 'Gagal memeriksa pembaruan',
      message: error.message,
    );
  } catch (_) {
    if (!context.mounted) return;
    await showAppAlert(
      context,
      type: AlertType.error,
      title: 'Gagal memeriksa pembaruan',
      message: 'Tidak dapat terhubung ke server pembaruan. Coba lagi nanti.',
    );
  }
}

/// Tampilkan dialog pembaruan wajib saat server menolak permintaan (HTTP 426).
Future<void> handleUpdateRequired(ApiException error) async {
  final context = appNavigatorKey.currentContext;
  if (context == null) return;

  if (error is UpdateRequiredException) {
    final info = error.info;
    if (info.latestVersion.isNotEmpty && info.apk.isNotEmpty) {
      await showUpdateDialog(context, info: info, force: true);
      return;
    }
  }

  try {
    final info = await AppUpdateService.fetchInfo();
    if (!context.mounted) return;
    await showUpdateDialog(context, info: info, force: true);
  } catch (_) {
    if (!context.mounted) return;
    await showAppAlert(
      context,
      type: AlertType.error,
      title: 'Pembaruan wajib',
      message: error.message,
    );
  }
}

/// Tampilkan dialog pembaruan. [force] = true berarti tidak dapat ditutup
/// sebelum pengguna menekan tombol perbarui.
Future<void> showUpdateDialog(
  BuildContext context, {
  required AppUpdateInfo info,
  bool force = false,
}) async {
  if (_updateDialogVisible) return;
  _updateDialogVisible = true;
  try {
    await showDialog<void>(
      context: context,
      barrierDismissible: !force,
      builder: (_) => _UpdateDialog(info: info, force: force),
    );
  } finally {
    _updateDialogVisible = false;
  }
}

class _UpdateDialog extends StatefulWidget {
  const _UpdateDialog({required this.info, required this.force});

  final AppUpdateInfo info;
  final bool force;

  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  bool _downloading = false;
  int _received = 0;
  int? _total;
  String? _error;
  File? _downloadedFile;

  Future<void> _startUpdate() async {
    if (_downloading) return;

    if (_downloadedFile != null && await _downloadedFile!.exists()) {
      await _install(_downloadedFile!);
      return;
    }

    final canInstall = await AppUpdateService.canInstallPackages();
    if (!mounted) return;
    if (!canInstall) {
      final openSettings = await showAppConfirm(
        context,
        title: 'Izinkan pemasangan',
        message:
            'Aktifkan izin "Instal aplikasi tidak dikenal" untuk Armada, lalu kembali ke aplikasi dan tekan Perbarui lagi.',
        confirmText: 'Buka Pengaturan',
        cancelText: 'Batal',
        type: AlertType.info,
      );
      if (openSettings) {
        await AppUpdateService.openInstallPermissionSettings();
      }
      return;
    }

    final abis = await AppUpdateService.deviceAbis();
    final asset = widget.info.selectApk(abis);
    if (asset == null) {
      setState(() {
        _error = 'Server belum menyediakan file APK pembaruan.';
      });
      return;
    }

    setState(() {
      _downloading = true;
      _received = 0;
      _total = asset.size > 0 ? asset.size : null;
      _error = null;
    });

    try {
      final file = await AppUpdateService.downloadApk(
        widget.info,
        asset,
        onProgress: (received, total) {
          if (!mounted) return;
          setState(() {
            _received = received;
            _total = total ?? _total;
          });
        },
      );
      if (!mounted) return;
      _downloadedFile = file;
      setState(() {
        _downloading = false;
        _error = null;
      });
      await _install(file);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _downloading = false;
        _error = 'Terjadi kesalahan saat mengunduh pembaruan.';
      });
    }
  }

  Future<void> _install(File file) async {
    try {
      final result = await AppUpdateService.installApk(file);
      if (!mounted) return;
      if (result.type != ResultType.done) {
        setState(() {
          _error = result.message.isNotEmpty
              ? 'Gagal membuka pemasang aplikasi: ${result.message}'
              : 'Gagal membuka pemasang aplikasi.';
        });
        return;
      }
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal membuka pemasang aplikasi.';
      });
    }
  }

  String _formatMb(int bytes) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final force = widget.force;
    final accent = force ? const Color(0xFFF59E0B) : const Color(0xFF0F766E);
    final notes = info.releaseNotes.trim();

    return PopScope(
      canPop: !force && !_downloading,
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: accent, width: 3),
                    ),
                    child: Icon(
                      force
                          ? Icons.priority_high_rounded
                          : Icons.system_update_rounded,
                      color: accent,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    force ? 'Pembaruan wajib' : 'Pembaruan tersedia',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Armada versi ${info.latestVersion} sudah tersedia. '
                    'Anda menggunakan versi $kAppVersion.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  if (notes.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxHeight: 140),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SingleChildScrollView(
                        child: Text(
                          notes,
                          style: const TextStyle(
                            color: kSlate600,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_downloading) ...[
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        minHeight: 10,
                        value: (_total != null && _total! > 0)
                            ? (_received / _total!).clamp(0.0, 1.0)
                            : null,
                        backgroundColor: const Color(0xFFE2E8F0),
                        color: accent,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _total != null && _total! > 0
                          ? 'Mengunduh pembaruan... ${((_received / _total!) * 100).clamp(0, 100).toStringAsFixed(0)}% '
                              '(${_formatMb(_received)} / ${_formatMb(_total!)})'
                          : 'Mengunduh pembaruan... ${_formatMb(_received)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: kSlate600,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFB91C1C),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  if (_downloading)
                    const Text(
                      'Jangan tutup aplikasi selama pengunduhan berlangsung.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kSlate600, fontSize: 12),
                    )
                  else if (_error != null && force)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: _startUpdate,
                        child: const Text('Coba Lagi'),
                      ),
                    )
                  else
                    Row(
                      children: [
                        if (!force) ...[
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF64748B),
                                side: const BorderSide(
                                  color: Color(0xFFCBD5E1),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              onPressed: () =>
                                  Navigator.of(context).pop(),
                              child: const Text('Nanti'),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: accent,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _startUpdate,
                            child: Text(
                              _error != null
                                  ? 'Coba Lagi'
                                  : (_downloadedFile != null
                                      ? 'Pasang'
                                      : 'Perbarui Sekarang'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  if (force && !_downloading) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Pembaruan ini diperlukan agar aplikasi dapat terhubung ke server.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: kSlate600, fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
