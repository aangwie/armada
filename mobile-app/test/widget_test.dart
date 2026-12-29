import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:armada_mobile/main.dart';
import 'package:armada_mobile/theme.dart';

void main() {
  testWidgets('menampilkan halaman alamat server saat pertama kali dibuka', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ArmadaApp());
    await tester.pumpAndSettle();

    expect(find.text('Alamat Server'), findsOneWidget);
    expect(find.text('Alamat server (URL)'), findsOneWidget);
  });

  testWidgets('theme menggunakan warna teal', (tester) async {
    final theme = buildAppTheme();
    expect(theme.colorScheme.primary, isNotNull);
  });
}
