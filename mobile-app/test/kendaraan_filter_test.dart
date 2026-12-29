import 'package:flutter_test/flutter_test.dart';

import 'package:armada_mobile/models/kendaraan.dart';
import 'package:armada_mobile/utils/kendaraan_filter.dart';

Kendaraan _kendaraan({
  required String nomorPolisi,
  required String pabrikan,
  required String noRangka,
  required String noMesin,
}) {
  return Kendaraan(
    id: 1,
    nomorPolisi: nomorPolisi,
    pabrikan: pabrikan,
    merk: 'Toyota',
    seri: 'Avanza',
    noStnk: 'S123',
    noMesin: noMesin,
    noRangka: noRangka,
    cc: 1300,
    hargaBeli: 100,
    hargaPerbaiki: 10,
    hargaJual: 120,
  );
}

void main() {
  final items = [
    _kendaraan(
      nomorPolisi: 'B 1234 ABC',
      pabrikan: 'Toyota',
      noRangka: 'MHFBA1234567890',
      noMesin: '1NRF123456',
    ),
    _kendaraan(
      nomorPolisi: 'D 5678 EFG',
      pabrikan: 'Honda',
      noRangka: 'MHRGM2345678901',
      noMesin: 'L15B234567',
    ),
  ];

  test('filter berdasarkan nomor polisi', () {
    final result = filterKendaraan(items, KendaraanFilterField.nomorPolisi, '1234');
    expect(result.map((e) => e.nomorPolisi), ['B 1234 ABC']);
  });

  test('filter berdasarkan nomor rangka', () {
    final result = filterKendaraan(items, KendaraanFilterField.noRangka, 'mhrgm');
    expect(result.map((e) => e.nomorPolisi), ['D 5678 EFG']);
  });

  test('filter berdasarkan nomor mesin', () {
    final result = filterKendaraan(items, KendaraanFilterField.noMesin, '1nrf');
    expect(result.map((e) => e.nomorPolisi), ['B 1234 ABC']);
  });

  test('filter berdasarkan pabrikan', () {
    final result = filterKendaraan(items, KendaraanFilterField.pabrikan, 'honda');
    expect(result.map((e) => e.nomorPolisi), ['D 5678 EFG']);
  });

  test('query kosong mengembalikan semua data', () {
    expect(filterKendaraan(items, KendaraanFilterField.pabrikan, '  ').length, 2);
  });
}
