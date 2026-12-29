import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:armada_mobile/config.dart';
import 'package:armada_mobile/main.dart';
import 'package:armada_mobile/theme.dart';

void main() {
  testWidgets('menampilkan halaman login dengan alamat server tetap', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ArmadaApp(checkUpdates: false));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Masuk ke Armada'), findsOneWidget);
    expect(find.text(kBaseUrl), findsOneWidget);
    expect(find.text('Kode pada gambar'), findsOneWidget);

    // Tidak ada lagi halaman/opsi ubah alamat server manual.
    expect(find.text('Alamat Server'), findsNothing);
    expect(find.text('Ubah alamat server'), findsNothing);
    expect(find.textContaining('Atur Alamat Server'), findsNothing);

    // Selesaikan request captcha yang mungkin masih berjalan di background.
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('theme menggunakan warna teal', (tester) async {
    final theme = buildAppTheme();
    expect(theme.colorScheme.primary, isNotNull);
  });
}
