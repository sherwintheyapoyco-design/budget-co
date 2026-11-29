import 'package:flutter/material.dart';
import 'package:ledger_core/ledger_core.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

/// Home: Safe to Spend first, then where the money is.
/// No money has been added yet in this build, so every amount is truly ₱0.00
/// and Safe to Spend explains what it needs instead of showing a made-up number.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.appName), actions: const [CoachButton()]),
      body: TabBody(children: [
        _SafeToSpendCard(l: l),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _Bucket(label: l.available, amount: Money.zero, dot: BC.pandan)),
          const SizedBox(width: 8),
          Expanded(child: _Bucket(label: l.reserved, amount: Money.zero, dot: BC.ube)),
          const SizedBox(width: 8),
          Expanded(child: _Bucket(label: l.savings, amount: Money.zero, dot: BC.mangga)),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: BC.manggaSoft, borderRadius: BorderRadius.circular(BC.radiusSmall)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.construction_rounded, size: 18, color: BC.manggaInk),
            const SizedBox(width: 10),
            Expanded(child: Text(l.previewBanner, style: t.bodySmall!.copyWith(color: BC.manggaInk, fontWeight: FontWeight.w600))),
          ]),
        ),
      ]),
    );
  }
}

class _SafeToSpendCard extends StatelessWidget {
  const _SafeToSpendCard({required this.l});

  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      decoration: BoxDecoration(
        color: BC.pandanDeep,
        borderRadius: BorderRadius.circular(BC.radius + 4),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text.rich(
          TextSpan(children: [
            TextSpan(text: l.safeToSpend, style: const TextStyle(fontWeight: FontWeight.w800)),
            TextSpan(text: ' ${l.untilPayday}', style: const TextStyle(color: Color(0xFFB9D6C9))),
          ]),
          style: t.titleMedium!.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 14),
        Text(
          '₱ —',
          style: t.headlineMedium!.copyWith(color: const Color(0xFF8FB8A6), fontSize: 38, fontFeatures: tabular),
        ),
        const SizedBox(height: 10),
        Text(l.safeToSpendEmpty, style: t.bodyMedium!.copyWith(color: const Color(0xFFDCEBE4))),
      ]),
    );
  }
}

class _Bucket extends StatelessWidget {
  const _Bucket({required this.label, required this.amount, required this.dot});

  final String label;
  final Money amount;
  final Color dot;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Panel(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: t.bodySmall!.copyWith(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
        ]),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: MoneyText(amount, style: t.titleMedium),
        ),
      ]),
    );
  }
}
