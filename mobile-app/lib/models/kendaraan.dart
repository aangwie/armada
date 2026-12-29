class Kendaraan {
  const Kendaraan({
    required this.id,
    required this.nomorPolisi,
    required this.pabrikan,
    required this.merk,
    required this.seri,
    required this.noStnk,
    required this.noMesin,
    required this.noRangka,
    required this.cc,
    required this.hargaBeli,
    required this.hargaPerbaiki,
    required this.hargaJual,
    this.fotoUrl,
  });

  final int id;
  final String nomorPolisi;
  final String pabrikan;
  final String merk;
  final String seri;
  final String noStnk;
  final String noMesin;
  final String noRangka;
  final int cc;
  final int hargaBeli;
  final int hargaPerbaiki;
  final int hargaJual;
  final String? fotoUrl;

  factory Kendaraan.fromJson(Map<String, dynamic> json) {
    return Kendaraan(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nomorPolisi: json['nomor_polisi'] as String? ?? '',
      pabrikan: json['pabrikan'] as String? ?? '',
      merk: json['merk'] as String? ?? '',
      seri: json['seri'] as String? ?? '',
      noStnk: json['no_stnk'] as String? ?? '',
      noMesin: json['no_mesin'] as String? ?? '',
      noRangka: json['no_rangka'] as String? ?? '',
      cc: (json['cc'] as num?)?.toInt() ?? 0,
      hargaBeli: (json['harga_beli'] as num?)?.toInt() ?? 0,
      hargaPerbaiki: (json['harga_perbaiki'] as num?)?.toInt() ?? 0,
      hargaJual: (json['harga_jual'] as num?)?.toInt() ?? 0,
      fotoUrl: (json['foto_url'] as String?)?.isNotEmpty == true
          ? json['foto_url'] as String
          : null,
    );
  }
}
