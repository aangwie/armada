import 'package:flutter_test/flutter_test.dart';

import 'package:armada_mobile/models/kendaraan.dart';
import 'package:armada_mobile/utils/plate_scan.dart';

Kendaraan _kendaraan(int id, String nomorPolisi) {
  return Kendaraan(
    id: id,
    nomorPolisi: nomorPolisi,
    pabrikan: 'Toyota',
    merk: 'Avanza',
    seri: '1.3 G',
    noStnk: 'S123',
    noMesin: 'M123',
    noRangka: 'R123',
    cc: 1300,
    hargaBeli: 100,
    hargaPerbaiki: 10,
    hargaJual: 120,
  );
}

void main() {
  test('mengambil kandidat pelat dari teks OCR dengan spasi', () {
    final candidates = extractPlateCandidates(
      'NOMOR POLISI\nB 1234 ABC\nTOYOTA',
    );
    expect(candidates, contains('B 1234 ABC'));
  });

  test('mengambil kandidat pelat yang menempel tanpa spasi', () {
    expect(extractPlateCandidates('D5678EFG'), contains('D 5678 EFG'));
  });

  test('memperbaiki kesalahan OCR O/0 dan I/1', () {
    final candidates = extractPlateCandidates('8 1234 ABC');
    expect(candidates, contains('B 1234 ABC'));
  });

  test('mencocokkan pelat persis dengan data kendaraan', () {
    final items = [_kendaraan(1, 'B 1234 ABC'), _kendaraan(2, 'D 5678 EFG')];
    final result = matchPlateFromText(items, 'B 1234 ABC');
    expect(result.hasMatches, isTrue);
    expect(result.matches.map((e) => e.id), [1]);
  });

  test(
    'mencocokkan beberapa kendaraan sekaligus dan mengutamakan yang persis',
    () {
      final items = [
        _kendaraan(1, 'B 1234 ABC'),
        _kendaraan(2, 'B 1234'),
        _kendaraan(3, 'D 5678 EFG'),
      ];
      final result = matchPlateFromText(items, 'plat B 1234\nB 1234 ABC');
      expect(result.matches.first.id, 1);
      expect(result.matches.map((e) => e.id), containsAll([1, 2]));
      expect(result.matches.map((e) => e.id), isNot(contains(3)));
    },
  );

  test('teks tanpa pelat mengembalikan hasil kosong', () {
    final items = [_kendaraan(1, 'B 1234 ABC')];
    final result = matchPlateFromText(items, 'SELAMAT DATANG');
    expect(result.candidates, isEmpty);
    expect(result.matches, isEmpty);
  });

  test('teks kosong tidak menghasilkan kandidat', () {
    expect(extractPlateCandidates('   '), isEmpty);
    expect(
      matchPlateFromText([_kendaraan(1, 'B 1234 ABC')], '').hasMatches,
      isFalse,
    );
  });
}
