import '../models/kendaraan.dart';

enum KendaraanFilterField {
  nomorPolisi('Nomor Polisi'),
  noRangka('Nomor Rangka'),
  noMesin('Nomor Mesin'),
  pabrikan('Pabrikan');

  const KendaraanFilterField(this.label);

  final String label;

  String valueOf(Kendaraan item) {
    return switch (this) {
      KendaraanFilterField.nomorPolisi => item.nomorPolisi,
      KendaraanFilterField.noRangka => item.noRangka,
      KendaraanFilterField.noMesin => item.noMesin,
      KendaraanFilterField.pabrikan => item.pabrikan,
    };
  }
}

List<Kendaraan> filterKendaraan(
  List<Kendaraan> items,
  KendaraanFilterField field,
  String query,
) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return items;
  return items
      .where((item) => field.valueOf(item).toLowerCase().contains(q))
      .toList();
}
