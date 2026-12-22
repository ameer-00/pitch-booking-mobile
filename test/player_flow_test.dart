import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pitch_booking_mobile/main.dart';
import 'package:pitch_booking_mobile/screens/profile_gate.dart';

import 'fake_server.dart';
import 'load_fonts.dart';

Future<void> openApp(WidgetTester tester, FakeServer server) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    AppShell(home: ProfileGate(api: server.api, onSignOut: () async {})),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new player enters a name, then sees the games', (tester) async {
    final server = FakeServer(hasProfile: false);
    await openApp(tester, server);
    expect(find.text('شو اسمك؟'), findsOneWidget);

    await tester.tap(find.text('احفظ وشوف الألعاب'));
    await tester.pumpAndSettle();
    expect(find.text('اكتب اسمك، حرفين على الأقل.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'أمير');
    await tester.tap(find.text('احفظ وشوف الألعاب'));
    await tester.pumpAndSettle();
    expect(server.fullName, 'أمير');
    expect(find.text('ألعاب الليلة'), findsOneWidget);
    expect(find.text('7 من 12'), findsOneWidget);
    expect(find.text('ضايل مكانين'), findsOneWidget);
    expect(find.text('اكتملت'), findsOneWidget);
  });

  testWidgets('a player registers for a game and cancels it', (tester) async {
    final server = FakeServer();
    await openApp(tester, server);

    await tester.tap(find.text('8:00 م'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('سجّلني باللعبة'));
    await tester.pumpAndSettle();
    expect(server.registered, isTrue);
    expect(find.text('8 من 12 لاعب'), findsOneWidget);

    await tester.tap(find.text('إلغاء التسجيل'));
    await tester.pumpAndSettle();
    expect(server.registered, isTrue, reason: 'must ask first');
    await tester.tap(find.text('إلغاء التسجيل').last);
    await tester.pumpAndSettle();
    expect(server.registered, isFalse);
    expect(find.text('سجّلني باللعبة'), findsOneWidget);
  });

  testWidgets('a refused registration explains why', (tester) async {
    final server = FakeServer()..registerError = (409, 'You can have at most 2 upcoming games');
    await openApp(tester, server);

    await tester.tap(find.text('8:00 م'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('سجّلني باللعبة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('عندك لعبتين جايات'), findsOneWidget);
    expect(server.registered, isFalse);
  });

  testWidgets('choosing an area filters the games', (tester) async {
    final server = FakeServer();
    await openApp(tester, server);
    await tester.tap(find.text('الحصن'));
    await tester.pumpAndSettle();
    expect(server.requests.last, contains('area_id=2'));
  });

  testWidgets('fields, my games and account open from the bottom bar', (tester) async {
    final server = FakeServer()..registered = true;
    await openApp(tester, server);

    await tester.tap(find.text('الملاعب'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    expect(server.requests.last, 'POST /me/favorites/2');

    await tester.tap(find.text('ملعب القمة'));
    await tester.pumpAndSettle();
    expect(find.text('اتصل بالملعب'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ألعابي'));
    await tester.pumpAndSettle();
    expect(find.text('إلغاء التسجيل'), findsOneWidget);

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    expect(find.text('+962790000001'), findsOneWidget);
  });

  testWidgets('an owner is told that this is not a player account', (tester) async {
    await openApp(tester, FakeServer(role: 'owner'));
    expect(find.textContaining('مش حساب لاعب'), findsOneWidget);
  });

  testWidgets('screens fit a small phone with large text', (tester) async {
    await tester.runAsync(loadAppFonts);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final server = FakeServer()..registered = true;
    await openApp(tester, server);
    tester.view.physicalSize = const Size(320, 640);
    await tester.pumpAndSettle();
    for (final tab in ['الملاعب', 'ألعابي', 'حسابي', 'الألعاب']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
}
