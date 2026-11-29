import 'package:flutter/material.dart';

import '../../core/pitaka.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Home before any money is added (design 07): empty card slots behind the pocket,
/// and Safe to Spend says plainly that there is no number yet. Nothing is made up.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: TabBody(children: [
        Text(l.emptyHomeTitle, style: t.titleLarge),
        const SizedBox(height: 6),
        Text(l.emptyHomeBody, style: t.bodyMedium),
        const SizedBox(height: 18),
        _EmptyWallet(l: l),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: BC.sobre, borderRadius: BorderRadius.circular(12)),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.construction_rounded, size: 18, color: BC.goldInk),
            const SizedBox(width: 10),
            Expanded(child: Text(l.previewBanner, style: t.bodySmall!.copyWith(color: BC.goldInk, fontWeight: FontWeight.w600))),
          ]),
        ),
        const SizedBox(height: 18),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.howTitle, style: t.titleMedium),
            const SizedBox(height: 12),
            _Step(n: '1', title: l.howStep1Title, body: l.howStep1),
            const SizedBox(height: 12),
            _Step(n: '2', title: l.howStep2Title, body: l.howStep2),
            const SizedBox(height: 12),
            _Step(n: '3', title: l.howStep3Title, body: l.howStep3, gold: true),
          ]),
        ),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.lock_outline_rounded, size: 16, color: BC.mute)),
          const SizedBox(width: 8),
          Expanded(child: Text(l.privacyPromise, style: t.bodySmall)),
        ]),
      ]),
    );
  }
}

class _EmptyWallet extends StatelessWidget {
  const _EmptyWallet({required this.l});

  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget slot(String name, String hint) => DashedBox(
          color: const Color(0xFFB9C7BE),
          fill: BC.card,
          radius: 16,
          padding: const EdgeInsets.fromLTRB(16, 11, 16, 0),
          child: SizedBox(
            height: 99,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodyMedium!.copyWith(fontWeight: FontWeight.w600, color: BC.ink2))),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: Text(hint, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.right, style: t.bodySmall),
              ),
            ]),
          ),
        );
    // The pocket sets the height (it grows with longer text); the card slots peek out above it.
    return Stack(children: [
        Positioned(left: 14, right: 14, top: 0, child: slot(l.slotBank, l.slotBankHint)),
        Positioned(left: 7, right: 7, top: 38, child: slot(l.slotEwallet, l.slotEwalletHint)),
        Positioned(left: 0, right: 0, top: 76, child: slot(l.slotCash, l.slotCashHint)),
        Padding(
          padding: const EdgeInsets.only(top: 114),
          child: Pocket(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.safeToSpendUntilSweldo, style: t.bodyMedium!.copyWith(color: BC.onNavy, fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Text('₱ —', style: t.headlineMedium!.copyWith(color: BC.onNavyDim, fontSize: 40, fontWeight: FontWeight.w800, height: 1)),
              const SizedBox(height: 10),
              Text(l.noNumberYet, style: t.bodySmall!.copyWith(color: const Color(0xFFD3E0F2), fontSize: 13)),
            ]),
          ),
        ),
      ]);
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.title, required this.body, this.gold = false});

  final String n;
  final String title;
  final String body;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: gold ? BC.gold : BC.navy, shape: BoxShape.circle),
        child: Text(n, style: TextStyle(fontFamily: appFont, fontSize: 13, fontWeight: FontWeight.w700, color: gold ? const Color(0xFF3D2C05) : Colors.white)),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Text.rich(
          TextSpan(children: [
            TextSpan(text: '$title ', style: const TextStyle(fontWeight: FontWeight.w700, color: BC.ink)),
            TextSpan(text: body),
          ]),
          style: t.bodyMedium!.copyWith(color: BC.ink),
        ),
      ),
    ]);
  }
}
