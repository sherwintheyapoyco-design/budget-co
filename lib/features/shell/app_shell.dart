import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/pitaka.dart';
import '../../core/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

/// The app frame: logo and Money Coach at the top, then the five tabs as a pill bar.
/// Nothing is pinned to the bottom of the screen.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = [l.tabHome, l.tabTransactions, l.tabBudget, l.tabAbono, l.tabMe];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: SizedBox(
              height: 44,
              child: Row(children: [
                const LogoMark(size: 34),
                const SizedBox(width: 10),
                const Wordmark(),
                const Spacer(),
                const CoachButton(),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: _TopTabs(
              labels: labels,
              current: shell.currentIndex,
              onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
            ),
          ),
          Expanded(child: shell),
        ]),
      ),
    );
  }
}

class _TopTabs extends StatelessWidget {
  const _TopTabs({required this.labels, required this.current, required this.onTap});

  final List<String> labels;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        // At least as wide as the screen (tabs spread out); if longer words need more room,
        // the whole bar scales down a little instead of cutting a tab off.
        final row = Container(
          constraints: BoxConstraints(minWidth: c.maxWidth),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: BC.track, borderRadius: BorderRadius.circular(99)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < labels.length; i++)
                Semantics(
                  button: true,
                  selected: i == current,
                  child: InkWell(
                    onTap: () => onTap(i),
                    borderRadius: BorderRadius.circular(99),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: EdgeInsets.symmetric(horizontal: i == current ? 12 : 8, vertical: 9),
                      decoration: BoxDecoration(
                        color: i == current ? BC.navy : Colors.transparent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontFamily: appFont,
                          fontSize: 13,
                          fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                          color: i == current ? Colors.white : BC.ink2,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
        return FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.center, child: row);
      });
}
