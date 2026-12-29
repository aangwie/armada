import 'dart:io';

import 'package:camera/camera.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:material_ui/material_ui.dart';

import '../models/kendaraan.dart';
import '../theme.dart';
import '../utils/plate_scan.dart';
import 'kendaraan_detail_page.dart';

/// Halaman scan kamera untuk membaca teks pada gambar lalu mencocokkan
/// nomor polisi kendaraan.
class ScanPlatePage extends StatefulWidget {
  const ScanPlatePage({super.key, required this.items});

  final List<Kendaraan> items;

  @override
  State<ScanPlatePage> createState() => _ScanPlatePageState();
}

class _ScanPlatePageState extends State<ScanPlatePage> {
  CameraController? _controller;
  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );
  bool _initializing = true;
  bool _busy = false;
  String? _error;
  String? _lastText;
  PlateScanResult? _result;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() {
          _initializing = false;
          _error = 'Kamera tidak tersedia pada perangkat ini.';
        });
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _initializing = false;
        _error = 'Gagal membuka kamera: $e';
      });
    }
  }

  Future<void> _captureAndScan() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
      _lastText = null;
    });
    try {
      final shot = await controller.takePicture();
      final file = File(shot.path);
      final input = InputImage.fromFilePath(file.path);
      final recognized = await _recognizer.processImage(input);
      if (!mounted) return;
      final result = matchPlateFromText(widget.items, recognized.text);
      setState(() {
        _lastText = recognized.text;
        _result = result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal memproses gambar: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _reset() {
    setState(() {
      _result = null;
      _lastText = null;
      _error = null;
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    _recognizer.close();
    super.dispose();
  }

  Widget _buildResult() {
    final result = _result;
    if (result == null) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (result.hasMatches) ...[
            Text(
              '${result.matches.length} kendaraan cocok',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: kSlate900,
              ),
            ),
            const SizedBox(height: 8),
            ...result.matches.map(
              (item) => InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => KendaraanDetailPage(kendaraan: item),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nomorPolisi,
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontWeight: FontWeight.w800,
                                color: kSlate900,
                              ),
                            ),
                            Text(
                              '${item.merk} ${item.seri} · ${item.pabrikan}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: kSlate600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: kTeal),
                    ],
                  ),
                ),
              ),
            ),
          ] else ...[
            const Text(
              'Nomor polisi tidak ditemukan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFFB91C1C),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pastikan pelat terlihat jelas dan pencahayaan cukup, lalu coba scan ulang. '
              'Anda juga bisa mengetik nomor polisi secara manual.',
              style: TextStyle(fontSize: 13, color: kSlate600),
            ),
          ],
          if (result.candidates.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Kandidat pelat terbaca: ${result.candidates.join(', ')}',
              style: const TextStyle(fontSize: 12, color: kSlate600),
            ),
          ],
          if ((_lastText ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: const Text(
                'Lihat teks OCR',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: kTeal,
                ),
              ),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _lastText!,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: kSlate900,
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _busy ? null : _reset,
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Scan ulang'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFCCFBF1), Color(0xFFF0F9FF), Color(0xFFE0E7FF)],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Scan Plat Nomor')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            const Text(
              'Arahkan kamera ke pelat nomor kendaraan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: kSlate900,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Teks pada gambar akan dibaca lalu dicocokkan dengan nomor polisi kendaraan yang terdaftar.',
              style: TextStyle(color: kSlate600, height: 1.4),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                height: 360,
                color: const Color(0xFF0F172A),
                child: _initializing
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : (_error != null && _controller == null)
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.no_photography_outlined,
                                size: 48,
                                color: Colors.white70,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          CameraPreview(_controller!),
                          IgnorePointer(
                            child: Center(
                              child: Container(
                                width: 300,
                                height: 110,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFF5EEAD4),
                                    width: 2.5,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (_busy)
                            Container(
                              color: Colors.black54,
                              child: const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                      color: Colors.white,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Membaca teks...',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            if (_error != null && _controller != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 13),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              key: const Key('scan-capture-button'),
              onPressed: (_controller == null || _busy)
                  ? null
                  : _captureAndScan,
              icon: const Icon(Icons.document_scanner_outlined),
              label: Text(_busy ? 'Memproses...' : 'Ambil Gambar & Scan'),
            ),
            _buildResult(),
          ],
        ),
      ),
    );
  }
}

/// Fallback untuk perangkat tanpa kamera: pakai foto dari galeri (opsional).
Future<PlateScanResult?> scanFromGalleryImage(
  File file,
  List<Kendaraan> items,
) async {
  final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    final recognized = await recognizer.processImage(
      InputImage.fromFilePath(file.path),
    );
    return matchPlateFromText(items, recognized.text);
  } finally {
    await recognizer.close();
  }
}
