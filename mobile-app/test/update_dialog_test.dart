import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:armada_mobile/models/app_update.dart';
import 'package:armada_mobile/widgets/update_dialog.dart';

void main() {
  AppUpdateInfo info() => AppUpdateInfo.fromJson({
        'latest_version': '26.12.4',
        'latest_version_code': 261204,
        'min_version': '26.12.3',
        'min_version_code': 261203,
        'release_notes': 'Perbaikan bug terbaru.',
        'apk': {
          'arm64-v8a': {
            'name': 'app-arm64-v8a-release.apk',
            'url': 'https://example.test/arm64.apk',
            'size': 100,
          },
        },
      });

  testWidgets('dialog pembaruan opsional menampilkan versi & bisa ditutup', (tester) async {
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  await showUpdateDialog(context, info: info());
                  closed = true;
                },
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    expect(find.text('Pembaruan tersedia'), findsOneWidget);
    expect(find.textContaining('26.12.4'), findsWidgets);
    expect(find.text('Perbaikan bug terbaru.'), findsOneWidget);
    expect(find.text('Nanti'), findsOneWidget);
    expect(find.text('Perbarui Sekarang'), findsOneWidget);

    await tester.tap(find.text('Nanti'));
    await tester.pumpAndSettle();
    expect(find.text('Pembaruan tersedia'), findsNothing);
    expect(closed, isTrue);
  });

  testWidgets('dialog pembaruan wajib tidak menampilkan tombol Nanti', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    showUpdateDialog(context, info: info(), force: true),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();

    expect(find.text('Pembaruan wajib'), findsOneWidget);
    expect(find.text('Nanti'), findsNothing);
    expect(find.text('Perbarui Sekarang'), findsOneWidget);
    expect(find.textContaining('diperlukan agar aplikasi dapat terhubung'), findsOneWidget);
  });
}
