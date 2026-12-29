import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../models/kendaraan.dart';
import '../services/api_client.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/app_alert.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/update_dialog.dart';

class KendaraanFormPage extends StatefulWidget {
  const KendaraanFormPage({super.key, required this.appState, this.kendaraan});

  final AppState appState;
  final Kendaraan? kendaraan;

  @override
  State<KendaraanFormPage> createState() => _KendaraanFormPageState();
}

class _KendaraanFormPageState extends State<KendaraanFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _controllers;
  bool _saving = false;
  File? _foto;

  bool get _isEdit => widget.kendaraan != null;

  @override
  void initState() {
    super.initState();
    final k = widget.kendaraan;
    _controllers = {
      'nomor_polisi': TextEditingController(text: k?.nomorPolisi ?? ''),
      'pabrikan': TextEditingController(text: k?.pabrikan ?? ''),
      'merk': TextEditingController(text: k?.merk ?? ''),
      'seri': TextEditingController(text: k?.seri ?? ''),
      'cc': TextEditingController(text: k != null ? '${k.cc}' : ''),
      'no_stnk': TextEditingController(text: k?.noStnk ?? ''),
      'no_mesin': TextEditingController(text: k?.noMesin ?? ''),
      'no_rangka': TextEditingController(text: k?.noRangka ?? ''),
      'harga_beli': TextEditingController(text: k != null ? '${k.hargaBeli}' : ''),
      'harga_perbaiki': TextEditingController(text: k != null ? '${k.hargaPerbaiki}' : ''),
      'harga_jual': TextEditingController(text: k != null ? '${k.hargaJual}' : ''),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickFoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 80,
    );
    if (picked == null) return;
    final file = File(picked.path);
    final size = await file.length();
    if (size > 500 * 1024) {
      if (!mounted) return;
      await showAppAlert(
        context,
        type: AlertType.warning,
        title: 'Foto terlalu besar',
        message: 'Ukuran foto maksimal 500 KB.',
      );
      return;
    }
    setState(() => _foto = file);
  }

  Future<void> _submit() async {
    if (_saving) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final fields = <String, String>{
      for (final entry in _controllers.entries) entry.key: entry.value.text.trim(),
    };

    try {
      if (_isEdit) {
        await widget.appState.api.multipart(
          'PUT',
          '/api/kendaraan/${widget.kendaraan!.id}',
          fields,
          foto: _foto,
        );
      } else {
        await widget.appState.api.multipart(
          'POST',
          '/api/kendaraan',
          fields,
          foto: _foto,
        );
      }
      if (!mounted) return;
      await showAppAlert(
        context,
        type: AlertType.success,
        title: 'Berhasil',
        message: 'Data kendaraan tersimpan.',
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 426) {
        await handleUpdateRequired(error);
        return;
      }
      await showAppAlert(
        context,
        type: AlertType.error,
        title: 'Gagal menyimpan',
        message: error.message,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(String key, String label, {bool number = false, int maxLength = 100}) {
    return TextFormField(
      controller: _controllers[key],
      keyboardType: number ? TextInputType.number : TextInputType.text,
      maxLength: number ? null : maxLength,
      decoration: InputDecoration(labelText: label, counterText: ''),
      validator: (value) {
        final text = value?.trim() ?? '';
        if (text.isEmpty) return '$label wajib diisi.';
        if (number && int.tryParse(text) == null) return '$label harus berupa angka.';
        return null;
      },
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kSlate900),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _gap() => const SizedBox(height: 12);

  @override
  Widget build(BuildContext context) {
    final existingFoto = widget.kendaraan?.fotoUrl;
    return AppScaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit kendaraan' : 'Tambah kendaraan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _section('Identitas kendaraan', [
              _field('nomor_polisi', 'Nomor polisi', maxLength: 20),
              _gap(),
              _field('pabrikan', 'Pabrikan'),
              _gap(),
              _field('merk', 'Merk'),
              _gap(),
              _field('seri', 'Seri'),
              _gap(),
              _field('cc', 'Kapasitas mesin (cc)', number: true),
            ]),
            _section('Dokumen kendaraan', [
              _field('no_stnk', 'Nomor STNK'),
              _gap(),
              _field('no_mesin', 'Nomor mesin'),
              _gap(),
              _field('no_rangka', 'Nomor rangka'),
            ]),
            _section('Harga kendaraan', [
              _field('harga_beli', 'Harga beli (Rp)', number: true),
              _gap(),
              _field('harga_perbaiki', 'Harga perbaikan (Rp)', number: true),
              _gap(),
              _field('harga_jual', 'Harga jual (Rp)', number: true),
            ]),
            _section('Foto kendaraan', [
              if (_foto != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(_foto!, height: 160, fit: BoxFit.cover),
                ),
                const SizedBox(height: 10),
              ] else if (existingFoto != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    existingFoto,
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              OutlinedButton.icon(
                onPressed: _saving ? null : _pickFoto,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(_foto != null ? 'Ganti foto' : 'Pilih foto'),
              ),
              const SizedBox(height: 6),
              const Text(
                'JPG, PNG, atau WebP · maksimal 500 KB',
                style: TextStyle(fontSize: 12, color: kSlate600),
              ),
            ]),
            FilledButton(
              key: const Key('save-kendaraan-button'),
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Simpan kendaraan'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _saving ? null : () => Navigator.of(context).pop(),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }
}
