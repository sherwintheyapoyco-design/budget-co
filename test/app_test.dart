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

void main() {
  testWidgets('first run: Filipino, Barkada coach, Try muna, then the five tabs', (tester) async {
    final prefs = await _startApp(tester);
    expect(find.text('Welcome to Budget Co.'), findsOneWidget);

    await tester.tap(find.text('Filipino'));
    await tester.pumpAndSettle();
    expect(find.text('Maligayang pagdating sa Budget Co.'), findsOneWidget);

    await tester.tap(find.text('Susunod'));
    await tester.pumpAndSettle();
    expect(find.text('Paano ka kakausapin ng iyong Money Coach?'), findsOneWidget);
    await tester.tap(find.text('Barkada'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Susunod'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Try muna'));
    await tester.pumpAndSettle();

    for (final tab in ['Tahanan', 'Transaksyon', 'Badyet', 'Abono', 'Ako']) {
      expect(find.text(tab), findsWidgets, reason: tab);
    }
    expect(find.textContaining('Puwedeng Gastusin'), findsOneWidget);
    expect(prefs.getBool('settings.onboarded'), isTrue);
    expect(prefs.getString('settings.language'), 'fil');
    expect(prefs.getString('settings.coach'), 'barkada');
  });

  testWidgets('settings are kept: the app opens on Home in Taglish', (tester) async {
    await _startApp(tester, {'settings.onboarded': true, 'settings.language': 'taglish'});
    expect(find.text('Welcome sa Budget Co.!'), findsNothing);
    expect(find.textContaining('Safe to Spend'), findsOneWidget);
    expect(find.text('Ipon'), findsOneWidget);
    expect(find.text('₱0.00'), findsNWidgets(3));
  });

  testWidgets('the coach talks in the chosen style', (tester) async {
    await _startApp(tester, {'settings.onboarded': true, 'settings.coach': 'serious'});
    await tester.tap(find.byTooltip('Money Coach'));
    await tester.pumpAndSettle();
    expect(find.text('No data yet. Add your accounts and pay schedule to start.'), findsOneWidget);
  });

  testWidgets('Me: switch language and coach style, then start over', (tester) async {
    final prefs = await _startApp(tester, {'settings.onboarded': true});
    await tester.tap(find.text('Me'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Taglish'));
    await tester.pumpAndSettle();
    expect(find.text('Ako'), findsWidgets);
    expect(prefs.getString('settings.language'), 'taglish');

    await tester.tap(find.text('Seryoso'));
    await tester.pumpAndSettle();
    expect(prefs.getString('settings.coach'), 'serious');

    await tester.ensureVisible(find.text('Start over'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start over'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Burahin at start over'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Budget Co.'), findsOneWidget);
    expect(prefs.getBool('settings.onboarded'), isNull);
  });

  testWidgets('every tab opens', (tester) async {
    await _startApp(tester, {'settings.onboarded': true});
    for (final pair in [
      ['Transactions', 'No transactions yet'],
      ['Budget', 'No budget yet'],
      ['Abono', 'Abono Buddy'],
      ['Me', 'My Journey'],
      ['Home', 'Safe to Spend'],
    ]) {
      await tester.tap(find.text(pair[0]).last);
      await tester.pumpAndSettle();
      expect(find.textContaining(pair[1]), findsWidgets, reason: pair[0]);
    }
  });
}
