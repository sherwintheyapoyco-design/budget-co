import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/pitaka.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

/// First run on one screen (design 01): language, coach style, then "Try muna".
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const _WalletArt(),
                const SizedBox(height: 22),
                const Wordmark(size: 34),
                const SizedBox(height: 6),
                Text(l.tagline, style: t.titleMedium!.copyWith(color: BC.green, fontWeight: FontWeight.w600, fontSize: 16)),
                const SizedBox(height: 8),
                Text(l.onboardingIntro, style: t.bodyMedium),
                const SizedBox(height: 24),
                Text(l.languageTitle, style: t.titleMedium!.copyWith(fontSize: 15)),
                const SizedBox(height: 10),
                _Segmented(
                  labels: [for (final lang in AppLanguage.values) lang.label],
                  selected: AppLanguage.values.indexOf(s.language),
                  onTap: (i) => c.setLanguage(AppLanguage.values[i]),
                ),
                const SizedBox(height: 6),
                Text(l.languageHint, style: t.bodySmall),
                const SizedBox(height: 22),
                Text(l.coachTitle, style: t.titleMedium!.copyWith(fontSize: 15)),
                const SizedBox(height: 10),
                Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(color: BC.card, border: Border.all(color: BC.line), borderRadius: BorderRadius.circular(BC.radius)),
                  child: Column(children: [
                    for (final style in CoachStyle.values) ...[
                      if (style != CoachStyle.values.first) const Divider(height: 1, color: BC.track),
                      _CoachOption(
                        title: coachStyleName(l, style),
                        subtitle: coachStyleDesc(l, style),
                        selected: s.coach == style,
                        onTap: () => c.setCoach(style),
                      ),
                    ],
                  ]),
                ),
                const SizedBox(height: 18),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.lock_outline_rounded, size: 18, color: BC.ink2)),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l.privacyPromise, style: t.bodySmall!.copyWith(color: BC.ink2, fontSize: 13))),
                ]),
                const SizedBox(height: 22),
                FilledButton(onPressed: c.finishOnboarding, child: Text(l.tryMuna)),
                const SizedBox(height: 10),
                Center(child: Text(l.tryMunaNote, style: t.bodySmall, textAlign: TextAlign.center)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Three account cards tucked behind the stitched pocket, with the payday coin row.
class _WalletArt extends StatelessWidget {
  const _WalletArt();

  @override
  Widget build(BuildContext context) {
    Widget card(Color c, {bool border = false}) => Container(
          height: 70,
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(14), border: border ? Border.all(color: BC.line) : null),
        );
    Widget dot({bool filled = false}) => Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(right: 8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? BC.mint : null,
            border: filled ? null : Border.all(color: const Color(0xFF5D7DB4), width: 1.5),
          ),
        );
    return ExcludeSemantics(
      child: SizedBox(
        height: 150,
        child: Stack(children: [
          Positioned(left: 28, right: 28, top: 0, child: card(BC.gold)),
          Positioned(left: 14, right: 14, top: 22, child: card(BC.green)),
          Positioned(left: 0, right: 0, top: 44, child: card(BC.card, border: true)),
          Positioned(
            left: 0,
            right: 0,
            top: 66,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(color: BC.navy, borderRadius: BorderRadius.circular(18)),
              child: DashedBox(
                color: BC.stitch,
                radius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: double.infinity,
                  child: Row(children: [
                    dot(filled: true),
                    dot(),
                    dot(),
                    Container(width: 16, height: 16, decoration: const BoxDecoration(color: BC.gold, shape: BoxShape.circle)),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.labels, required this.selected, required this.onTap});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: BC.track, borderRadius: BorderRadius.circular(99)),
        child: Row(children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == selected,
                button: true,
                child: InkWell(
                  onTap: () => onTap(i),
                  borderRadius: BorderRadius.circular(99),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: i == selected ? BC.navy : Colors.transparent, borderRadius: BorderRadius.circular(99)),
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        fontFamily: appFont,
                        fontSize: 14,
                        fontWeight: i == selected ? FontWeight.w700 : FontWeight.w500,
                        color: i == selected ? Colors.white : BC.ink2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      );
}

class _CoachOption extends StatelessWidget {
  const _CoachOption({required this.title, required this.subtitle, required this.selected, required this.onTap});

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Material(
      color: selected ? BC.greenSoft : BC.card,
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          selected: selected,
          button: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: t.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: t.bodySmall!.copyWith(fontSize: 13)),
                ]),
              ),
              const SizedBox(width: 12),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: BC.card,
                  border: Border.all(color: selected ? BC.green : const Color(0xFFA9B6AE), width: selected ? 6 : 1.5),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
