import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'app_navigator.dart';
import 'pages/dashboard_page.dart';
import 'pages/login_page.dart';
import 'state/app_state.dart';
import 'theme.dart';
import 'widgets/update_dialog.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ArmadaApp());
}

class ArmadaApp extends StatefulWidget {
  const ArmadaApp({super.key, this.checkUpdates = true});

  /// Nonaktifkan pemeriksaan pembaruan otomatis (mis. saat pengujian).
  final bool checkUpdates;

  @override
  State<ArmadaApp> createState() => _ArmadaAppState();
}

class _ArmadaAppState extends State<ArmadaApp> {
  final AppState _appState = AppState();
  bool _updateChecked = false;

  @override
  void initState() {
    super.initState();
    _appState.init().then((_) {
      if (mounted && widget.checkUpdates) _checkUpdatesOnce();
    });
  }

  Future<void> _checkUpdatesOnce() async {
    if (_updateChecked || !Platform.isAndroid) return;
    _updateChecked = true;
    // Beri waktu agar frame pertama & navigator siap sebelum dialog tampil.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    await checkUpdatesOnStartup();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Armada',
          debugShowCheckedModeBanner: false,
          navigatorKey: appNavigatorKey,
          theme: buildAppTheme(),
          home: _buildHome(),
        );
      },
    );
  }

  Widget _buildHome() {
    if (!_appState.loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (!_appState.isLoggedIn) {
      return LoginPage(appState: _appState);
    }
    return DashboardPage(appState: _appState);
  }
}
