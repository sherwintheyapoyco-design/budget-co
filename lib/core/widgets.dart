import 'package:flutter/material.dart';
import 'package:ledger_core/ledger_core.dart';

import 'theme.dart';

/// A white panel with soft corners: the base of every card in the app.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.color = BC.card});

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

/// What a tab shows before it has anything in it: what will appear here, plainly.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.body, this.tag});

  final IconData icon;
  final String title;
  final String body;
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Panel(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: BC.pandanSoft, borderRadius: BorderRadius.circular(BC.radiusSmall)),
                child: Icon(icon, color: BC.pandanDeep),
              ),
              const Spacer(),
              if (tag != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: BC.manggaSoft, borderRadius: BorderRadius.circular(99)),
                  child: Text(tag!, style: t.bodySmall!.copyWith(color: BC.manggaInk, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(title, style: t.titleMedium),
          const SizedBox(height: 6),
          Text(body, style: t.bodyMedium),
        ],
      ),
    );
  }
}

/// A screen's scrolling body with the app's side margins.
class TabBody extends StatelessWidget {
  const TabBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: children,
      );
}
