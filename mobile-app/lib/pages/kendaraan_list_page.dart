import 'package:material_ui/material_ui.dart';

import '../models/kendaraan.dart';
import '../services/api_client.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../utils/kendaraan_filter.dart';
import '../widgets/app_alert.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/update_dialog.dart';
import 'kendaraan_detail_page.dart';
import 'kendaraan_form_page.dart';
import 'login_page.dart';
import 'scan_plate_page.dart';

class KendaraanListPage extends StatefulWidget {
  const KendaraanListPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<KendaraanListPage> createState() => _KendaraanListPageState();
}

class _KendaraanListPageState extends State<KendaraanListPage> {
  final _searchController = TextEditingController();
  late Future<List<Kendaraan>> _future;
  String _query = '';
  KendaraanFilterField _filterField = KendaraanFilterField.nomorPolisi;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Kendaraan>> _load() async {
    try {
      return await widget.appState.api.fetchAllKendaraan();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _forceLogin();
      } else if (error.statusCode == 426) {
        await handleUpdateRequired(error);
      }
      rethrow;
    }
  }

  Future<void> _forceLogin() async {
    await widget.appState.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginPage(appState: widget.appState)),
      (_) => false,
    );
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future.catchError((_) => <Kendaraan>[]);
  }

  Future<void> _delete(Kendaraan item) async {
    final confirmed = await showAppConfirm(
      context,
      title: 'Hapus kendaraan?',
      message: 'Kendaraan ${item.nomorPolisi} akan dihapus permanen.',
      confirmText: 'Ya, hapus',
      type: AlertType.warning,
    );
    if (!confirmed || !mounted) return;
    try {
      await widget.appState.api.delete('/api/kendaraan/${item.id}');
      if (!mounted) return;
      await showAppAlert(
        context,
        type: AlertType.success,
        title: 'Terhapus',
        message: 'Kendaraan ${item.nomorPolisi} berhasil dihapus.',
      );
      await _refresh();
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 426) {
        await handleUpdateRequired(error);
        return;
      }
      await showAppAlert(
        context,
        type: AlertType.error,
        title: 'Gagal menghapus',
        message: error.message,
      );
    }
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

  void _openDetail(Kendaraan item) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => KendaraanDetailPage(kendaraan: item)),
    );
  }

  Future<void> _openForm([Kendaraan? item]) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            KendaraanFormPage(appState: widget.appState, kendaraan: item),
      ),
    );
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(
        title: const Text('Data Kendaraan'),
        actions: [
          TextButton.icon(
            key: const Key('scan-plate-button'),
            onPressed: _openScan,
            icon: const Icon(Icons.document_scanner_outlined),
            label: const Text('Scan'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kTeal,
        foregroundColor: Colors.white,
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const Key('search-field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText:
                        'Cari berdasarkan ${_filterField.label.toLowerCase()}...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<KendaraanFilterField>(
                  key: const Key('filter-field'),
                  initialValue: _filterField,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Filter pencarian',
                    prefixIcon: Icon(Icons.filter_list),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: [
                    for (final field in KendaraanFilterField.values)
                      DropdownMenuItem(value: field, child: Text(field.label)),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _filterField = value);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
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
                  final all = snapshot.data ?? const <Kendaraan>[];
                  final items = filterKendaraan(all, _filterField, _query);
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _query.trim().isEmpty
                              ? '${all.length} kendaraan terdaftar'
                              : '${items.length} dari ${all.length} kendaraan cocok',
                          style: const TextStyle(
                            color: kSlate600,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: Text(
                              _query.trim().isEmpty
                                  ? 'Belum ada kendaraan terdaftar.'
                                  : 'Tidak ada kendaraan yang cocok.',
                              style: const TextStyle(color: kSlate600),
                            ),
                          ),
                        )
                      else
                        ...items.map(
                          (item) => _KendaraanCard(
                            item: item,
                            onTap: () => _openDetail(item),
                            onEdit: () => _openForm(item),
                            onDelete: () => _delete(item),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KendaraanCard extends StatelessWidget {
  const _KendaraanCard({
    required this.item,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Kendaraan item;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final fotoUrl = item.fotoUrl;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (fotoUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        fotoUrl,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  if (fotoUrl != null) const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.nomorPolisi,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: kSlate900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.merk} ${item.seri}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: kSlate900,
                          ),
                        ),
                        Text(
                          '${item.pabrikan} · ${item.cc} cc',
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
                      fontWeight: FontWeight.w800,
                      color: kTeal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: onTap,
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Detail'),
                  ),
                  TextButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFB91C1C),
                    ),
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Hapus'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
