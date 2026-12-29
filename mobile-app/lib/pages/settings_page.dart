import 'package:material_ui/material_ui.dart';

import '../config.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/app_alert.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/update_dialog.dart';
import 'login_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.appState});

  final AppState appState;

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showAppConfirm(
      context,
      title: 'Keluar',
      message: 'Anda yakin ingin keluar dari akun ini?',
      confirmText: 'Ya, keluar',
      type: AlertType.warning,
    );
    if (!confirmed || !context.mounted) return;
    await appState.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginPage(appState: appState)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Akun',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kSlate900),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: kTeal,
                      foregroundColor: Colors.white,
                      child: Icon(Icons.person),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appState.userName.isEmpty ? 'Pengguna' : appState.userName,
                            style: const TextStyle(fontWeight: FontWeight.w700, color: kSlate900),
                          ),
                          if (appState.userEmail.isNotEmpty)
                            Text(
                              appState.userEmail,
                              style: const TextStyle(fontSize: 12, color: kSlate600),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Server',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kSlate900),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.lock_outline, size: 18, color: kSlate600),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        kBaseUrl,
                        style: const TextStyle(color: kSlate600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Alamat server dikelola oleh aplikasi dan tidak dapat diubah.',
                  style: TextStyle(fontSize: 12, color: kSlate600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pembaruan aplikasi',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: kSlate900),
                ),
                const SizedBox(height: 8),
                Text(
                  'Armada versi $kAppVersion (build $kAppVersionCode). '
                  'Pembaruan baru akan diunduh dan dipasang langsung dari aplikasi.',
                  style: const TextStyle(color: kSlate600, height: 1.4),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('check-update-button'),
                  onPressed: () => checkUpdatesManually(context),
                  icon: const Icon(Icons.system_update_rounded),
                  label: const Text('Periksa pembaruan'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB91C1C)),
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}
