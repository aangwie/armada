import 'package:material_ui/material_ui.dart';

import '../models/kendaraan.dart';
import '../services/api_client.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/app_alert.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/update_dialog.dart';
import 'kendaraan_form_page.dart';
import 'kendaraan_list_page.dart';
import 'login_page.dart';
import 'scan_plate_page.dart';
import 'settings_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<Kendaraan>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Kendaraan>> _load() async {
    try {
      return await widget.appState.api.fetchAllKendaraan();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await widget.appState.logout();
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => LoginPage(appState: widget.appState),
            ),
            (_) => false,
          );
        }
      } else if (error.statusCode == 426) {
        await handleUpdateRequired(error);
      }
      rethrow;
    }
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future.catchError((_) => <Kendaraan>[]);
  }

  Future<void> _logout() async {
    final confirmed = await showAppConfirm(
      context,
      title: 'Keluar',
      message: 'Anda yakin ingin keluar dari akun ini?',
      confirmText: 'Ya, keluar',
      type: AlertType.warning,
    );
    if (!confirmed) return;
    try {
      await widget.appState.api.post('/api/logout', {});
    } on ApiException {
      // Tetap keluar secara lokal meskipun token sudah tidak berlaku.
    }
    await widget.appState.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginPage(appState: widget.appState)),
      (_) => false,
    );
  }

  Future<void> _openScan() async {
    List<Kendaraan> items;
    try {
      items = await _future;
    } catch (_) {
      items = const <Kendaraan>[];
    }
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ScanPlatePage(items: items)));
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text('Armada.'),
        actions: [
          IconButton(
            tooltip: 'Scan plat nomor',
            icon: const Icon(Icons.document_scanner_outlined),
            onPressed: _openScan,
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Armada.',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: kSlate900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      widget.appState.userName.isEmpty
                          ? 'Pengguna'
                          : widget.appState.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: kSlate900,
                      ),
                    ),
                    if (widget.appState.userEmail.isNotEmpty)
                      Text(
                        widget.appState.userEmail,
                        style: const TextStyle(fontSize: 12, color: kSlate600),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.dashboard_outlined, color: kTeal),
                title: const Text('Dashboard'),
                selected: true,
                selectedTileColor: kTeal.withValues(alpha: 0.12),
                onTap: () => Navigator.of(context).pop(),
              ),
              ListTile(
                leading: const Icon(
                  Icons.local_shipping_outlined,
                  color: kTeal,
                ),
                title: const Text('Data Kendaraan'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          KendaraanListPage(appState: widget.appState),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined, color: kTeal),
                title: const Text('Pengaturan'),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SettingsPage(appState: widget.appState),
                    ),
                  );
                },
              ),
              const Spacer(),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Color(0xFFB91C1C)),
                title: const Text(
                  'Keluar',
                  style: TextStyle(color: Color(0xFFB91C1C)),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _logout();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kTeal,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => KendaraanFormPage(appState: widget.appState),
            ),
          );
          _refresh();
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Kendaraan>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              final message = snapshot.error is ApiException
                  ? snapshot.error.toString()
                  : 'Gagal memuat data kendaraan.';
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 60),
                  const Icon(
                    Icons.cloud_off_outlined,
                    size: 56,
                    color: kSlate600,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kSlate600),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: FilledButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ),
                ],
              );
            }
            final items = snapshot.data ?? const <Kendaraan>[];
            final totalJual = items.fold<int>(
              0,
              (sum, item) => sum + item.hargaJual,
            );
            final totalBeli = items.fold<int>(
              0,
              (sum, item) => sum + item.hargaBeli,
            );
            final merek = items.map((item) => item.merk).toSet().length;
            final terbaru = items.take(5).toList();

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              children: [
                const Text(
                  'Dashboard',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: kSlate900,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ringkasan inventaris kendaraan Armada.',
                  style: TextStyle(color: kSlate600),
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.25,
                  children: [
                    _StatCard(
                      gradient: const [Color(0xFF0D9488), Color(0xFF0891B2)],
                      icon: Icons.local_shipping_outlined,
                      label: 'Total kendaraan',
                      value: '${items.length}',
                    ),
                    _StatCard(
                      gradient: const [Color(0xFF059669), Color(0xFF16A34A)],
                      icon: Icons.payments_outlined,
                      label: 'Total nilai jual',
                      value: formatRupiah(totalJual),
                      small: true,
                    ),
                    _StatCard(
                      gradient: const [Color(0xFF2563EB), Color(0xFF4F46E5)],
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Total nilai beli',
                      value: formatRupiah(totalBeli),
                      small: true,
                    ),
                    _StatCard(
                      gradient: const [Color(0xFFF59E0B), Color(0xFFEA580C)],
                      icon: Icons.sell_outlined,
                      label: 'Merek terdaftar',
                      value: '$merek',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Kendaraan terbaru',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: kSlate900,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => KendaraanListPage(
                                    appState: widget.appState,
                                  ),
                                ),
                              );
                            },
                            child: const Text('Lihat semua'),
                          ),
                        ],
                      ),
                      if (terbaru.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            'Belum ada kendaraan terdaftar.',
                            style: TextStyle(color: kSlate600),
                          ),
                        )
                      else
                        ...terbaru.map(
                          (item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                        '${item.merk} ${item.seri}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: kSlate900,
                                        ),
                                      ),
                                      Text(
                                        item.pabrikan,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: kSlate600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  formatRupiah(item.hargaJual),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: kSlate900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.gradient,
    required this.icon,
    required this.label,
    required this.value,
    this.small = false,
  });

  final List<Color> gradient;
  final IconData icon;
  final String label;
  final String value;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const Spacer(),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontSize: small ? 20 : 26,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
