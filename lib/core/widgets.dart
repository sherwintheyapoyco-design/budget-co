import 'package:flutter/material.dart';
import 'package:ledger_core/ledger_core.dart';

import 'theme.dart';

/// A white panel with a hairline border.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = BC.card});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(BC.radius),
          border: color == BC.card ? Border.all(color: BC.line) : null,
        ),
        child: child,
      );
}

/// A peso amount in tabular figures, formatted by ledger_core.
class MoneyText extends StatelessWidget {
  const MoneyText(this.money, {super.key, this.style});

  final Money money;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
        money.format(),
        style: (style ?? Theme.of(context).textTheme.titleMedium)!.copyWith(fontFeatures: tabular),
      );
}

/// What a tab shows before it has anything in it: plainly, what will appear here.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.body, this.tag, this.art});

  final IconData icon;
  final String title;
  final String body;
  final String? tag;

  /// Optional small picture above the text (a sobre, a group pocket…).
  final Widget? art;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (art != null) ...[art!, const SizedBox(height: 16)],
          Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: BC.navySoft, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: BC.navy, size: 20),
            ),
            const Spacer(),
            if (tag != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: BC.sobre, borderRadius: BorderRadius.circular(99)),
                child: Text(tag!, style: t.bodySmall!.copyWith(color: BC.goldInk, fontWeight: FontWeight.w700)),
              ),
          ]),
          const SizedBox(height: 14),
          Text(title, style: t.titleMedium),
          const SizedBox(height: 6),
          Text(body, style: t.bodyMedium),
        ],
      ),
    );
  }
}

/// A tab's scrolling body with the app's side margins. Tabs are short, so
/// everything is built at once (also lets tests find any part of a tab).
class TabBody extends StatelessWidget {
  const TabBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      );
}

/// A choice of a few options on one line (language, coach style). The navy pill
/// slides to the picked option, so the change is visible.
class PillSegmented extends StatelessWidget {
  const PillSegmented({super.key, required this.labels, required this.selected, required this.onTap, this.height = 44});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final n = labels.length;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final d = Duration(milliseconds: reduce ? 0 : 260);
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: BC.track, borderRadius: BorderRadius.circular(99)),
      child: Stack(children: [
        AnimatedAlign(
          duration: d,
          curve: Curves.easeOutCubic,
          alignment: Alignment(n == 1 ? 0 : -1 + 2 * selected / (n - 1), 0),
          child: FractionallySizedBox(
            widthFactor: 1 / n,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: BC.navy,
                borderRadius: BorderRadius.circular(99),
                boxShadow: const [BoxShadow(color: Color(0x330B2D6B), blurRadius: 8, offset: Offset(0, 2))],
              ),
            ),
          ),
        ),
        Row(children: [
          for (var i = 0; i < n; i++)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                child: InkWell(
                  onTap: () => onTap(i),
                  borderRadius: BorderRadius.circular(99),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: d,
                      style: TextStyle(
                        fontFamily: appFont,
                        fontSize: 14,
                        fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
                        color: i == selected ? Colors.white : BC.ink2,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: FittedBox(fit: BoxFit.scaleDown, child: Text(labels[i], maxLines: 1)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ]),
    );
  }
}

