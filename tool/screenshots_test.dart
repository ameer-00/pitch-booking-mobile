// Draws the main screens to PNG files, for review:
//   flutter test --update-goldens tool/screenshots_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pitch_booking_mobile/main.dart';
import 'package:pitch_booking_mobile/screens/login_screen.dart';
import 'package:pitch_booking_mobile/screens/profile_gate.dart';

import '../test/fake_server.dart';

Future<void> _loadFonts() async {
  Future<void> load(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(File(path).readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }

  final icons = '${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  await load('Changa', ['assets/fonts/Changa-700.ttf']);
  await load('ReadexPro', [for (final w in [400, 500, 600]) 'assets/fonts/ReadexPro-$w.ttf']);
  if (File(icons).existsSync()) await load('MaterialIcons', [icons]);
}

void main() {
  testWidgets('screenshots', (tester) async {
    await tester.runAsync(_loadFonts);
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    Future<void> shoot(String name) async {
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('screenshots/$name.png'));
    }

    await tester.pumpWidget(const AppShell(home: LoginScreen()));
    await shoot('1_login');

    final server = FakeServer(hasProfile: false);
    await tester.pumpWidget(
      AppShell(key: UniqueKey(), home: ProfileGate(api: server.api, onSignOut: () async {})),
    );
    await shoot('2_name');
    await tester.enterText(find.byType(TextField), 'أمير');
    await tester.tap(find.text('احفظ وشوف الألعاب'));
    await shoot('3_games');
    await tester.tap(find.text('8:00 م'));
    await shoot('4_game');
    await tester.tap(find.text('سجّلني باللعبة'));
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await shoot('5_registered');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الملاعب'));
    await shoot('6_fields');
    await tester.tap(find.text('ملعب القمة'));
    await shoot('7_field');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ألعابي'));
    await shoot('8_my_games');
    await tester.tap(find.text('حسابي'));
    await shoot('9_account');
  });
}
