import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../services/api_client.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/app_alert.dart';
import '../widgets/app_scaffold.dart';
import 'dashboard_page.dart';
import 'server_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _captchaController = TextEditingController();

  bool _obscurePassword = true;
  bool _loading = false;
  bool _loadingCaptcha = false;
  String? _captchaId;
  String? _captchaImage;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.appState.baseUrl.isNotEmpty) {
      _loadCaptcha();
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    _captchaController.dispose();
    super.dispose();
  }

  Future<void> _loadCaptcha() async {
    setState(() {
      _loadingCaptcha = true;
      _error = null;
    });
    try {
      final json = await ApiClient(baseUrl: widget.appState.baseUrl).get('/api/captcha');
      if (!mounted) return;
      setState(() {
        _captchaId = json['captcha_id'] as String?;
        _captchaImage = json['image'] as String?;
        _captchaController.clear();
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _captchaId = null;
        _captchaImage = null;
        _error = error.message;
      });
    } finally {
      if (mounted) setState(() => _loadingCaptcha = false);
    }
  }

  Future<void> _submit() async {
    if (_loading) return;
    final identifier = _identifierController.text.trim();
    final password = _passwordController.text;
    final captcha = _captchaController.text.trim();
    if (identifier.isEmpty || password.isEmpty || captcha.isEmpty) {
      await showAppAlert(
        context,
        type: AlertType.warning,
        title: 'Data belum lengkap',
        message: 'Isi identitas, kata sandi, dan kode pada gambar.',
      );
      return;
    }
    if (_captchaId == null) {
      await showAppAlert(
        context,
        type: AlertType.error,
        title: 'Kode verifikasi belum siap',
        message: 'Tekan "Ganti kode" untuk memuat kode baru.',
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final json = await ApiClient(baseUrl: widget.appState.baseUrl).post(
        '/api/login',
        {
          'identifier': identifier,
          'password': password,
          'captcha_id': _captchaId,
          'captcha': captcha,
        },
      );
      final token = json['access_token'] as String? ?? '';
      if (token.isEmpty) {
        throw ApiException('Respons server tidak berisi token.');
      }
      await widget.appState.saveSession(
        token: token,
        name: identifier.contains('@') ? identifier.split('@').first : identifier,
        email: identifier.contains('@') ? identifier : '',
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => DashboardPage(appState: widget.appState)),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
      await showAppAlert(
        context,
        type: AlertType.error,
        title: 'Gagal masuk',
        message: error.message,
        confirmText: 'Coba lagi',
      );
      await _loadCaptcha();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  ImageProvider? _captchaProvider() {
    final image = _captchaImage;
    if (image == null || image.isEmpty) return null;
    try {
      final base64Part = image.contains(',') ? image.split(',').last : image;
      return MemoryImage(base64Decode(base64Part));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasServer = widget.appState.baseUrl.isNotEmpty;
    return AppScaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
                  boxShadow: const [
                    BoxShadow(color: Color(0x110F766E), blurRadius: 24, offset: Offset(0, 8)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Armada.',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: kSlate900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Masuk ke Armada',
                      style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: kSlate900),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Gunakan akun Anda untuk membuka inventaris.',
                      style: TextStyle(color: kSlate600),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.dns_outlined, size: 18, color: kSlate600),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasServer ? widget.appState.baseUrl : 'Alamat server belum diatur',
                              style: const TextStyle(color: kSlate600, fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ServerPage(appState: widget.appState),
                                ),
                              );
                              if (!mounted) return;
                              setState(() {});
                              if (widget.appState.baseUrl.isNotEmpty) {
                                await _loadCaptcha();
                              }
                            },
                            child: Text(hasServer ? 'Ubah' : 'Atur'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (hasServer) ...[
                      TextField(
                        key: const Key('identifier-field'),
                        controller: _identifierController,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nama pengguna, email, atau nomor HP',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const Key('password-field'),
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Kata sandi',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Container(
                            width: 160,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F8F4),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFA4CDC8)),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: _loadingCaptcha
                                ? const Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                  )
                                : (_captchaProvider() != null
                                    ? Image(image: _captchaProvider()!, fit: BoxFit.cover)
                                    : const Center(
                                        child: Text('Kode tidak tersedia', style: TextStyle(fontSize: 12)),
                                      )),
                          ),
                          const SizedBox(width: 12),
                          TextButton.icon(
                            onPressed: _loadingCaptcha ? null : _loadCaptcha,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Ganti kode'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        key: const Key('captcha-field'),
                        controller: _captchaController,
                        maxLength: 6,
                        autocorrect: false,
                        enableSuggestions: false,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(
                          labelText: 'Kode pada gambar',
                          prefixIcon: Icon(Icons.verified_user_outlined),
                          counterText: '',
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _error!,
                          style: const TextStyle(color: Color(0xFFB91C1C), fontSize: 13),
                        ),
                      ],
                      const SizedBox(height: 14),
                      FilledButton(
                        key: const Key('login-button'),
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Masuk'),
                      ),
                    ] else ...[
                      FilledButton.icon(
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ServerPage(appState: widget.appState),
                            ),
                          );
                          if (!mounted) return;
                          setState(() {});
                          if (widget.appState.baseUrl.isNotEmpty) {
                            await _loadCaptcha();
                          }
                        },
                        icon: const Icon(Icons.dns_outlined),
                        label: const Text('Atur Alamat Server'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
