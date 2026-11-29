import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

/// First run: language, coach style, then "Try muna".
/// Sweldo, accounts and bills come as the next onboarding steps once money can be added.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  static const _steps = 3;
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);

    final Widget body = switch (_step) {
      0 => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const _Mark(),
          const SizedBox(height: 28),
          Text(l.welcomeTitle, style: t.headlineMedium),
          const SizedBox(height: 10),
          Text(l.welcomeBody, style: t.bodyLarge!.copyWith(color: BC.ink2)),
          const SizedBox(height: 28),
          Text(l.languageTitle, style: t.titleMedium),
          const SizedBox(height: 10),
          for (final lang in AppLanguage.values)
            _Option(
              title: lang.label,
              selected: s.language == lang,
              onTap: () => c.setLanguage(lang),
            ),
          const SizedBox(height: 4),
          Text(l.languageHint, style: t.bodySmall),
        ]),
      1 => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.coachTitle, style: t.headlineMedium),
          const SizedBox(height: 10),
          Text(l.coachHint, style: t.bodyLarge!.copyWith(color: BC.ink2)),
          const SizedBox(height: 24),
          for (final style in CoachStyle.values)
            _Option(
              title: coachStyleName(l, style),
              subtitle: coachStyleDesc(l, style),
              selected: s.coach == style,
              onTap: () => c.setCoach(style),
            ),
        ]),
      _ => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.startTitle, style: t.headlineMedium),
          const SizedBox(height: 10),
          Text(l.startBody, style: t.bodyLarge!.copyWith(color: BC.ink2)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: BC.pandanSoft, borderRadius: BorderRadius.circular(BC.radius)),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.lock_outline_rounded, color: BC.pandanDeep, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(l.privacyPromise, style: t.bodyMedium!.copyWith(color: BC.pandanDeep, fontWeight: FontWeight.w600))),
            ]),
          ),
          const SizedBox(height: 14),
          Text(l.tryMunaNote, style: t.bodySmall),
        ]),
    };

    final last = _step == _steps - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Row(children: [
              for (var i = 0; i < _steps; i++)
                Expanded(
                  child: Container(
                    height: 4,
                    margin: EdgeInsets.only(right: i < _steps - 1 ? 6 : 0),
                    decoration: BoxDecoration(
                      color: i <= _step ? BC.pandan : BC.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(l.stepOf(_step + 1, _steps), style: t.bodySmall),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: body)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Row(children: [
                if (_step > 0) ...[
                  SizedBox(
                    width: 110,
                    child: OutlinedButton(onPressed: () => setState(() => _step--), child: Text(l.back)),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      if (last) {
                        c.finishOnboarding();
                      } else {
                        setState(() => _step++);
                      }
                    },
                    child: Text(last ? l.tryMuna : l.next),
                  ),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// The app mark: "b." in pandan with a mangga dot, the same as the Home Screen icon.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) => Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(color: BC.pandan, borderRadius: BorderRadius.circular(18)),
        alignment: Alignment.center,
        child: const Text.rich(
          TextSpan(children: [
            TextSpan(text: 'b', style: TextStyle(color: Colors.white)),
            TextSpan(text: '.', style: TextStyle(color: BC.mangga)),
          ]),
          style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: 34, fontWeight: FontWeight.w800, height: 1),
        ),
      );
}

class _Option extends StatelessWidget {
  const _Option({required this.title, this.subtitle, required this.selected, required this.onTap});

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? BC.pandanSoft : BC.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BC.radiusSmall + 2),
          side: BorderSide(color: selected ? BC.pandan : BC.line, width: selected ? 1.5 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(BC.radiusSmall + 2),
          child: Semantics(
            selected: selected,
            button: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(title, style: t.titleMedium!.copyWith(color: selected ? BC.pandanDeep : BC.ink)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(subtitle!, style: t.bodyMedium),
                    ],
                  ]),
                ),
                const SizedBox(width: 12),
                Icon(
                  selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                  color: selected ? BC.pandan : BC.mute,
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
