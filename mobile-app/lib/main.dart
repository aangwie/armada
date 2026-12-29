import 'package:material_ui/material_ui.dart';

import 'pages/dashboard_page.dart';
import 'pages/login_page.dart';
import 'pages/server_page.dart';
import 'state/app_state.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ArmadaApp());
}

class ArmadaApp extends StatefulWidget {
  const ArmadaApp({super.key});

  @override
  State<ArmadaApp> createState() => _ArmadaAppState();
}

class _ArmadaAppState extends State<ArmadaApp> {
  final AppState _appState = AppState();

  @override
  void initState() {
    super.initState();
    _appState.init();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Armada',
          debugShowCheckedModeBanner: false,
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
    if (_appState.baseUrl.isEmpty) {
      return ServerPage(appState: _appState);
    }
    if (!_appState.isLoggedIn) {
      return LoginPage(appState: _appState);
    }
    return DashboardPage(appState: _appState);
  }
}
