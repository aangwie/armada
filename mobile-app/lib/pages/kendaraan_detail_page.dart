import 'package:material_ui/material_ui.dart';

import '../models/kendaraan.dart';
import '../theme.dart';
import '../utils/format.dart';

class KendaraanDetailPage extends StatelessWidget {
  const KendaraanDetailPage({super.key, required this.kendaraan});

  final Kendaraan kendaraan;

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
        appBar: AppBar(title: const Text('Detail Kendaraan')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0D9488), Color(0xFF0891B2)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kendaraan.nomorPolisi,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${kendaraan.merk} ${kendaraan.seri}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${kendaraan.pabrikan} · ${kendaraan.cc} cc',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            if (kendaraan.fotoUrl != null) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.network(
                    kendaraan.fotoUrl!,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            _DetailSection(
              title: 'Identitas kendaraan',
              rows: [
                ('Nomor polisi', kendaraan.nomorPolisi),
                ('Pabrikan', kendaraan.pabrikan),
                ('Merk', kendaraan.merk),
                ('Seri', kendaraan.seri),
                ('Kapasitas mesin', '${kendaraan.cc} cc'),
              ],
            ),
            const SizedBox(height: 14),
            _DetailSection(
              title: 'Dokumen kendaraan',
              rows: [
                ('Nomor STNK', kendaraan.noStnk),
                ('Nomor mesin', kendaraan.noMesin),
                ('Nomor rangka', kendaraan.noRangka),
              ],
            ),
            const SizedBox(height: 14),
            _DetailSection(
              title: 'Harga kendaraan',
              rows: [
                ('Harga beli', formatRupiah(kendaraan.hargaBeli)),
                ('Harga perbaikan', formatRupiah(kendaraan.hargaPerbaiki)),
                ('Harga jual', formatRupiah(kendaraan.hargaJual)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.rows});

  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: kSlate900,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 16, color: Color(0x1A0F766E)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 132,
                  child: Text(
                    rows[i].$1,
                    style: const TextStyle(
                      fontSize: 13,
                      color: kSlate600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    rows[i].$2,
                    style: const TextStyle(
                      fontSize: 14,
                      color: kSlate900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
