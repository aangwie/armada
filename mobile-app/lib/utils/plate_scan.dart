import '../models/kendaraan.dart';

/// Hasil pencocokan teks OCR dengan data kendaraan.
class PlateScanResult {
  const PlateScanResult({
    required this.candidates,
    required this.matches,
    required this.recognizedText,
  });

  /// Kandidat nomor polisi yang terbaca dari gambar, urut kemunculan.
  final List<String> candidates;

  /// Kendaraan yang cocok dengan kandidat nomor polisi.
  final List<Kendaraan> matches;

  /// Teks mentah hasil OCR.
  final String recognizedText;

  bool get hasMatches => matches.isNotEmpty;
}

final RegExp _platePattern = RegExp(r'^[A-Z]{1,2}[0-9]{1,4}[A-Z]{0,3}$');

String compactPlate(String input) {
  return input.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
}

String _fixLetters(String value) {
  return value
      .replaceAll('0', 'O')
      .replaceAll('1', 'I')
      .replaceAll('2', 'Z')
      .replaceAll('5', 'S')
      .replaceAll('6', 'G')
      .replaceAll('8', 'B');
}

String _fixDigits(String value) {
  return value
      .replaceAll('O', '0')
      .replaceAll('Q', '0')
      .replaceAll('D', '0')
      .replaceAll('I', '1')
      .replaceAll('L', '1')
      .replaceAll('S', '5')
      .replaceAll('B', '8')
      .replaceAll('Z', '2')
      .replaceAll('G', '6')
      .replaceAll('T', '7');
}

String _formatPlate(String prefix, String digits, String suffix) {
  final parts = [prefix, digits, if (suffix.isNotEmpty) suffix];
  return parts.join(' ');
}

String? _candidateFrom(String prefix, String digits, String suffix) {
  final p = _fixLetters(prefix);
  final d = _fixDigits(digits);
  final s = _fixLetters(suffix);
  final compact = '$p$d$s';
  if (!_platePattern.hasMatch(compact)) return null;
  if (digits.isEmpty) return null;
  return _formatPlate(p, d, s);
}

/// Mengambil kandidat nomor polisi Indonesia dari teks hasil OCR.
/// Format pelat: 1-2 huruf wilayah + 1-4 angka + 0-3 huruf (mis. "B 1234 ABC").
List<String> extractPlateCandidates(String rawText) {
  final upper = rawText
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]+'), ' ')
      .trim();
  if (upper.isEmpty) return const [];

  final found = <String>[];
  void add(String? candidate) {
    if (candidate == null) return;
    if (!found.contains(candidate)) found.add(candidate);
  }

  // 1) Pola menempel / dengan spasi: B1234ABC, B 1234 ABC, B1234, 1234 ABC.
  for (final match in RegExp(
    r'(?<![A-Z0-9])([A-Z]{1,2})([0-9]{1,4})([A-Z]{0,3})(?![A-Z0-9])',
  ).allMatches(upper)) {
    add(_candidateFrom(match.group(1)!, match.group(2)!, match.group(3) ?? ''));
  }

  // 2) Pola per token: "B 1234 ABC" (OCR memisahkan tiap bagian atau ada noise).
  final tokens = upper.split(' ').where((t) => t.isNotEmpty).toList();
  for (var i = 0; i < tokens.length; i++) {
    final t1 = tokens[i];
    if (t1.length > 2) continue;
    // Dua token: "B 1234" atau "B1234 ABC".
    if (i + 1 < tokens.length) {
      final t2 = tokens[i + 1];
      if (t2.length <= 4) {
        add(_candidateFrom(t1, t2, ''));
        if (i + 2 < tokens.length) {
          final t3 = tokens[i + 2];
          if (t3.length <= 3) {
            add(_candidateFrom(t1, t2, t3));
          }
        }
      }
    }
    // Satu token gabungan "B1234ABC" yang gagal di regex karena noise (mis. O/0).
    if (t1.length >= 3 && t1.length <= 9 && RegExp(r'[0-9]').hasMatch(t1)) {
      // Coba beberapa titik potong huruf/angka (hanya token yang memuat angka).
      for (var split = 1; split <= 2 && split < t1.length; split++) {
        final prefix = t1.substring(0, split);
        final rest = t1.substring(split);
        for (
          var digitLen = 1;
          digitLen <= 4 && digitLen <= rest.length;
          digitLen++
        ) {
          final digits = rest.substring(0, digitLen);
          final suffix = rest.substring(digitLen);
          if (suffix.length > 3) continue;
          add(_candidateFrom(prefix, digits, suffix));
        }
      }
    }
  }

  return found;
}

/// Mencocokkan kandidat nomor polisi dari OCR dengan daftar kendaraan.
/// Kecocokan persis diutamakan, lalu kecocokan sebagian (plat terbaca sebagian).
PlateScanResult matchPlateFromText(List<Kendaraan> items, String rawText) {
  final candidates = extractPlateCandidates(rawText);
  final compactCandidates = candidates
      .map(compactPlate)
      .where((c) => c.length >= 4)
      .toList();

  final exactIds = <int>{};
  final exact = <Kendaraan>[];
  final partial = <Kendaraan>[];

  // Pass 1: kecocokan persis diutamakan.
  for (final item in items) {
    final plate = compactPlate(item.nomorPolisi);
    if (plate.isNotEmpty &&
        compactCandidates.contains(plate) &&
        exactIds.add(item.id)) {
      exact.add(item);
    }
  }

  // Pass 2: kecocokan sebagian (plat terbaca sebagian dari OCR).
  for (final item in items) {
    if (exactIds.contains(item.id)) continue;
    final plate = compactPlate(item.nomorPolisi);
    if (plate.isEmpty) continue;
    if (compactCandidates.any((c) => plate.contains(c))) {
      partial.add(item);
    }
  }

  return PlateScanResult(
    candidates: candidates,
    matches: [...exact, ...partial],
    recognizedText: rawText,
  );
}
