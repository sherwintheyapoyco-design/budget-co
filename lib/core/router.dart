import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/abono/abono_screen.dart';
import '../features/account/sign_in_screen.dart';
import '../features/budget/budget_screen.dart';
import '../features/home/home_screen.dart';
import '../features/me/me_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/transactions/transactions_screen.dart';
import 'settings.dart';

/// Five tabs (Home, Transactions, Budget, Abono, Me). Until the person
/// finishes the first screens, every address leads to /welcome (or /sign-in).
final routerProvider = Provider<GoRouter>((ref) {
  final onboarded = ValueNotifier<bool>(ref.read(settingsProvider).onboarded);
  ref.listen<bool>(settingsProvider.select((s) => s.onboarded), (_, next) => onboarded.value = next);
  ref.onDispose(onboarded.dispose);

  final router = GoRouter(
    initialLocation: '/home',
    refreshListenable: onboarded,
    redirect: (context, state) {
      final atWelcome = state.matchedLocation == '/welcome';
      if (state.matchedLocation == '/sign-in') return null; // open before and after setup
      if (!onboarded.value) return atWelcome ? null : '/welcome';
      if (atWelcome) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/welcome', builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: '/sign-in', builder: (context, state) => const SignInScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (c, s) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/transactions', builder: (c, s) => const TransactionsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/budget', builder: (c, s) => const BudgetScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/abono', builder: (c, s) => const AbonoScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/me', builder: (c, s) => const MeScreen())]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
