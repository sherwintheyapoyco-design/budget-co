import 'package:budget_co/app.dart';
import 'package:budget_co/core/account.dart';
import 'package:budget_co/core/local_db.dart';
import 'package:budget_co/core/settings.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_account.dart';

late FakeAccountService accounts;

Future<SharedPreferences> _startApp(WidgetTester tester, [Map<String, Object> saved = const {}, FakeAccountService? fake]) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  accounts = fake ?? FakeAccountService();
  await tester.binding.setSurfaceSize(const Size(390, 844)); // an iPhone screen
  addTearDown(() => tester.binding.setSurfaceSize(null));
  addTearDown(accounts.dispose);
  final db = LocalDb(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      accountServiceProvider.overrideWithValue(accounts),
      localDbProvider.overrideWithValue(db),
    ],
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

  testWidgets('Try muna, then save to an account from Me: the phone keeps its choices and saves them online', (tester) async {
    final prefs = await _startApp(tester, {'settings.onboarded': true, 'settings.language': 'fil', 'settings.coach': 'serious'});
    await _tap(tester, find.text('Ako'));
    expect(find.textContaining('Naka-Try muna ka'), findsOneWidget);

    await _tap(tester, find.text('I-save sa isang account'));
    await tester.enterText(find.byKey(const Key('email')), 'not-an-email');
    await _tap(tester, find.text('Ipadala ang code'));
    expect(find.text('Pakitingnan ang email address.'), findsOneWidget);
    expect(accounts.codesSentTo, isEmpty, reason: 'nothing is sent for a bad address');

    await tester.enterText(find.byKey(const Key('email')), 'sherwin@example.com');
    await _tap(tester, find.text('Ipadala ang code'));
    expect(accounts.codesSentTo, ['sherwin@example.com']);
    expect(find.textContaining('sherwin@example.com'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('code')), '000000');
    await _tap(tester, find.text('Mag-sign in'));
    expect(find.textContaining('Hindi gumana ang code'), findsOneWidget);
    expect(accounts.current, isNull);

    await tester.enterText(find.byKey(const Key('code')), FakeAccountService.goodCode);
    await _tap(tester, find.text('Mag-sign in'));
    expect(accounts.current?.email, 'sherwin@example.com');
    expect(find.text('Naka-sign in bilang sherwin@example.com'), findsOneWidget, reason: 'back on Me, signed in');
    expect(accounts.profile.language, 'fil');
    expect(accounts.profile.coachStyle, 'serious');

    // A later change on the phone follows to the account.
    await _tap(tester, find.text('Taglish'));
    expect(accounts.profile.language, 'taglish');

    await _tap(tester, find.text('Sign out'));
    expect(accounts.current, isNull);
    expect(find.textContaining('Naka-Try muna ka'), findsOneWidget);
    expect(prefs.getString('settings.language'), 'taglish', reason: 'signing out keeps the phone as it was');
  });

  testWidgets("a second phone signs in from the welcome screen and takes the account's choices", (tester) async {
    final fake = FakeAccountService()
      ..profile = const RemoteProfile(language: 'fil', coachStyle: 'barkada', version: 4);
    final prefs = await _startApp(tester, const {}, fake);
    expect(find.text('Language'), findsOneWidget);

    await _tap(tester, find.text('I already have an account'));
    await tester.enterText(find.byKey(const Key('email')), 'sherwin@example.com');
    await _tap(tester, find.text('Send code'));
    await tester.enterText(find.byKey(const Key('code')), FakeAccountService.goodCode);
    await _tap(tester, find.text('Sign in'));

    expect(find.text('Kumusta! Wala pang laman ang pitaka mo.'), findsOneWidget, reason: 'straight to Home, in Filipino');
    expect(prefs.getBool('settings.onboarded'), isTrue);
    expect(prefs.getString('settings.coach'), 'barkada');
  });

  testWidgets('a brand-new account keeps what was picked on the welcome screen', (tester) async {
    await _startApp(tester);
    await _tap(tester, find.text('Taglish'));
    await _tap(tester, find.text('May account na ako'));
    await tester.enterText(find.byKey(const Key('email')), 'new@example.com');
    await _tap(tester, find.text('I-send ang code'));
    await tester.enterText(find.byKey(const Key('code')), FakeAccountService.goodCode);
    await _tap(tester, find.text('Sign in'));
    expect(accounts.profile.language, 'taglish');
    expect(find.text('Kumusta! Wala pang laman ang pitaka mo, ha.'), findsOneWidget);
  });

  testWidgets('sign-in problems are explained in words: offline and too many tries', (tester) async {
    await _startApp(tester, {'settings.onboarded': true});
    await _tap(tester, find.text('Me'));
    await _tap(tester, find.text('Save to an account'));
    accounts.nextProblem = SignInProblem.offline;
    await tester.enterText(find.byKey(const Key('email')), 'sherwin@example.com');
    await _tap(tester, find.text('Send code'));
    expect(find.text("Couldn't reach BudgetCo. Check your internet and try again."), findsOneWidget);

    await _tap(tester, find.text('Send code'));
    accounts.nextProblem = SignInProblem.tooMany;
    await _tap(tester, find.text('Send a new code'));
    expect(find.text('Too many tries for now. Wait a few minutes, then send a new code.'), findsOneWidget);

    await _tap(tester, find.text('Back'));
    expect(find.text('My Journey'), findsOneWidget);
  });

  testWidgets('start over also signs out', (tester) async {
    final fake = FakeAccountService()..signedIn('sherwin@example.com');
    await _startApp(tester, {'settings.onboarded': true}, fake);
    await _tap(tester, find.text('Me'));
    expect(find.text('Signed in as sherwin@example.com'), findsOneWidget);
    await _tap(tester, find.text('Start over'));
    await _tap(tester, find.text('Delete and start over'));
    expect(accounts.current, isNull);
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets('Me shows that on-phone storage opened', (tester) async {
    await _startApp(tester, {'settings.onboarded': true});
    await _tap(tester, find.text('Me'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
    expect(find.text('On-phone storage: ready'), findsOneWidget);
  });
}
