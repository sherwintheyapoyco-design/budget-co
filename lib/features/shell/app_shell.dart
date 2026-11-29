import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/pitaka.dart';
import '../../core/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

/// The app frame: logo and Money Coach at the top, then the five tabs as a pill bar.
/// Nothing is pinned to the bottom of the screen.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with SingleTickerProviderStateMixin {
  // A short fade-and-settle each time the tab changes, so the switch is felt.
  late final _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 260), value: 1);
  late final _fade = CurvedAnimation(parent: _enter, curve: Curves.easeOut);
  late final _slide = Tween(begin: const Offset(0, 0.012), end: Offset.zero)
      .animate(CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic));

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    if (old.shell.currentIndex != widget.shell.currentIndex) {
      final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (!reduce) _enter.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final shell = widget.shell;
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TopTabs(
              labels: labels,
              current: shell.currentIndex,
              onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
            ),
          ),
          Expanded(
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(position: _slide, child: shell),
            ),
          ),
        ]),
      ),
    );
  }
}

/// The five tabs: a white bar with a hairline edge, and a navy pill that slides
/// to the tab you pick. Each tab is as wide as its word; spare room is shared out,
/// and if the words need more room than the screen has, the bar scales down a little.
class TopTabs extends StatelessWidget {
  const TopTabs({super.key, required this.labels, required this.current, required this.onTap});

  final List<String> labels;
  final int current;
  final ValueChanged<int> onTap;

  static const _pad = 4.0;
  static const _hPad = 13.0;
  static const _height = 46.0;

  TextStyle _style(bool on) => TextStyle(
        fontFamily: appFont,
        fontSize: 13.5,
        height: 1.2,
        letterSpacing: -0.1,
        fontWeight: on ? FontWeight.w700 : FontWeight.w500,
        color: on ? Colors.white : BC.ink2,
      );

  double _measure(String text, TextScaler scaler) {
    final p = TextPainter(text: TextSpan(text: text, style: _style(true)), textDirection: TextDirection.ltr, textScaler: scaler)..layout();
    final w = p.width;
    p.dispose();
    return w;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final scaler = MediaQuery.textScalerOf(context);
        final natural = [
          for (final t in labels) _measure(t, scaler) + _hPad * 2,
        ];
        final sum = natural.fold<double>(0, (a, b) => a + b);
        final room = c.maxWidth - _pad * 2 - 2;
        final extra = room > sum ? (room - sum) / labels.length : 0.0;
        final widths = [for (final w in natural) w + extra];
        final lefts = <double>[];
        var x = 0.0;
        for (final w in widths) {
          lefts.add(x);
          x += w;
        }
        final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        final slide = Duration(milliseconds: reduce ? 0 : 320);

        final bar = Container(
          width: x + _pad * 2 + 2, // + the 1px edge on each side
          height: _height,
          padding: const EdgeInsets.all(_pad),
          decoration: BoxDecoration(
            color: BC.card,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: BC.line),
            boxShadow: const [BoxShadow(color: Color(0x140B2D6B), blurRadius: 14, offset: Offset(0, 4))],
          ),
          child: Stack(children: [
            AnimatedPositioned(
              duration: slide,
              curve: Curves.easeOutCubic,
              left: lefts[current],
              width: widths[current],
              top: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: BC.navy,
                  borderRadius: BorderRadius.circular(99),
                  boxShadow: const [BoxShadow(color: Color(0x400B2D6B), blurRadius: 10, offset: Offset(0, 3))],
                ),
              ),
            ),
            Row(children: [
              for (var i = 0; i < labels.length; i++)
                SizedBox(
                  width: widths[i],
                  child: Semantics(
                    button: true,
                    selected: i == current,
                    child: InkWell(
                      onTap: () => onTap(i),
                      borderRadius: BorderRadius.circular(99),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: slide,
                          curve: Curves.easeOut,
                          style: _style(i == current),
                          child: Text(labels[i], maxLines: 1, softWrap: false),
                        ),
                      ),
                    ),
                  ),
                ),
            ]),
          ]),
        );
        return Center(child: FittedBox(fit: BoxFit.scaleDown, child: bar));
      });
}
