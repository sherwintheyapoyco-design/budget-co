import 'package:budget_co/app.dart';
import 'package:budget_co/core/settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _startApp(WidgetTester tester, [Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  await tester.binding.setSurfaceSize(const Size(390, 844)); // an iPhone screen
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    child: const BudgetCoApp(),
  ));
  await tester.pumpAndSettle();
  return prefs;
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first run on one screen: Filipino, Barkada coach, Try muna, then the five top tabs', (tester) async {
    final prefs = await _startApp(tester);
    expect(find.text('Language'), findsOneWidget);
    expect(find.text('Budget Ko. Pera Ko. Diskarte Ko.'), findsOneWidget);

    await _tap(tester, find.text('Filipino'));
    expect(find.text('Wika'), findsOneWidget);
    expect(find.text('Paano ka kakausapin ng iyong Money Coach?'), findsOneWidget);

    await _tap(tester, find.text('Barkada'));
    await _tap(tester, find.text('Try muna'));

    for (final tab in ['Tahanan', 'Transaksyon', 'Badyet', 'Abono', 'Ako']) {
      expect(find.text(tab), findsOneWidget, reason: tab);
    }
    expect(find.text('Kumusta! Wala pang laman ang pitaka mo.'), findsOneWidget);
    expect(find.text('Puwedeng gastusin hanggang sweldo'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing, reason: 'nothing pinned to the bottom');
    expect(prefs.getBool('settings.onboarded'), isTrue);
    expect(prefs.getString('settings.language'), 'fil');
    expect(prefs.getString('settings.coach'), 'barkada');
  });

  testWidgets('settings are kept: the app opens on the empty pitaka in Taglish, with no made-up numbers', (tester) async {
    await _startApp(tester, {'settings.onboarded': true, 'settings.language': 'taglish'});
    expect(find.text('Language'), findsNothing);
    expect(find.text('Safe to Spend hanggang sweldo'), findsOneWidget);
    expect(find.text('₱ —'), findsOneWidget);
    for (final slot in ['Bank', 'E-wallet', 'Cash on hand']) {
      expect(find.text(slot), findsOneWidget, reason: slot);
    }
    expect(find.textContaining(RegExp(r'₱\d')), findsNothing);
  });

  testWidgets('the coach talks in the chosen style', (tester) async {
    await _startApp(tester, {'settings.onboarded': true, 'settings.coach': 'serious'});
    await tester.tap(find.byTooltip('Money Coach'));
    await tester.pumpAndSettle();
    expect(find.text('No data yet. Add your accounts and sweldo schedule to start.'), findsOneWidget);
  });

  testWidgets('Me: switch language and coach style, then start over', (tester) async {
    final prefs = await _startApp(tester, {'settings.onboarded': true});
    await _tap(tester, find.text('Me'));

    await _tap(tester, find.text('Taglish'));
    expect(find.text('Ako'), findsOneWidget);
    expect(prefs.getString('settings.language'), 'taglish');

    await _tap(tester, find.text('Seryoso'));
    expect(prefs.getString('settings.coach'), 'serious');

    await _tap(tester, find.text('Start over'));
    await _tap(tester, find.text('Burahin at start over'));
    expect(find.text('Language'), findsOneWidget);
    expect(prefs.getBool('settings.onboarded'), isNull);
  });

  testWidgets('every top tab opens', (tester) async {
    await _startApp(tester, {'settings.onboarded': true});
    for (final pair in [
      ['Transactions', 'No transactions yet'],
      ['Budget', 'No sobres yet'],
      ['Abono', 'Abono Buddy'],
      ['Me', 'My Journey'],
      ['Home', 'Kumusta! Your pitaka is empty.'],
    ]) {
      await tester.tap(find.text(pair[0]));
      await tester.pumpAndSettle();
      expect(find.text(pair[1]), findsOneWidget, reason: pair[0]);
    }
  });
}
