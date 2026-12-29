
import 'package:material_ui/material_ui.dart';

import '../services/api_client.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/app_alert.dart';
import '../widgets/app_scaffold.dart';

class ServerPage extends StatefulWidget {
  const ServerPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<ServerPage> createState() => _ServerPageState();
}

class _ServerPageState extends State<ServerPage> {
  late final TextEditingController _controller;
  bool _testing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.appState.baseUrl);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    final url = ApiClient.normalizeBaseUrl(_controller.text);
    if (url.isEmpty) {
      setState(() => _error = 'Alamat server wajib diisi.');
      return;
    }
    setState(() {
      _testing = true;
      _error = null;
    });
    try {
      await ApiClient(baseUrl: url).ping();
      if (!mounted) return;
      await widget.appState.saveServerUrl(url);
      if (!mounted) return;
      await showAppAlert(
        context,
        type: AlertType.success,
        title: 'Terhubung',
        message: 'Server $url dapat diakses.',
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
      await showAppAlert(
        context,
        type: AlertType.error,
        title: 'Gagal terhubung',
        message: error.message,
        confirmText: 'Coba lagi',
      );
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _save() async {
    final url = ApiClient.normalizeBaseUrl(_controller.text);
    if (url.isEmpty) {
      setState(() => _error = 'Alamat server wajib diisi.');
      return;
    }
    await widget.appState.saveServerUrl(url);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ServerPage(appState: widget.appState),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('Alamat Server')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            const Text(
              'Hubungkan ke backend Laravel Armada',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: kSlate900),
            ),
            const SizedBox(height: 6),
            const Text(
              'Masukkan alamat host/URL backend. Contoh: http://192.168.1.10:8000 atau http://10.0.2.2:8000 untuk emulator Android.',
              style: TextStyle(color: kSlate600, height: 1.4),
            ),
            const SizedBox(height: 20),
            TextField(
              key: const Key('server-url-field'),
              controller: _controller,
              keyboardType: TextInputType.url,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _testConnection(),
              decoration: InputDecoration(
                labelText: 'Alamat server (URL)',
                hintText: 'http://10.0.2.2:8000',
                prefixIcon: const Icon(Icons.dns_outlined),
                errorText: _error,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _testing ? null : _testConnection,
              icon: _testing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.wifi_tethering),
              label: Text(_testing ? 'Menguji koneksi...' : 'Uji Koneksi'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _testing ? null : _save,
              child: const Text('Simpan Alamat Server'),
            ),
          ],
        ),
      ),
    );
  }
}
