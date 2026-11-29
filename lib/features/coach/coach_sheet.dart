import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../l10n/gen/app_localizations.dart';

String coachStyleName(AppLocalizations l, CoachStyle s) => switch (s) {
      CoachStyle.barkada => l.coachBarkada,
      CoachStyle.friendly => l.coachFriendly,
      CoachStyle.serious => l.coachSerious,
    };

String coachStyleDesc(AppLocalizations l, CoachStyle s) => switch (s) {
      CoachStyle.barkada => l.coachBarkadaDesc,
      CoachStyle.friendly => l.coachFriendlyDesc,
      CoachStyle.serious => l.coachSeriousDesc,
    };

/// The Money Coach: a compass (diskarte), never a sparkle.
class CoachButton extends StatelessWidget {
  const CoachButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return IconButton(
      tooltip: l.moneyCoach,
      onPressed: () => showCoachSheet(context),
      style: IconButton.styleFrom(
        backgroundColor: BC.card,
        side: const BorderSide(color: BC.line),
        fixedSize: const Size(40, 40),
      ),
      icon: const Icon(Icons.explore_outlined, color: BC.navy, size: 20),
    );
  }
}

/// Before there are numbers, the coach says so plainly, in the chosen style.
/// Its tips will come from rules in code, each showing the numbers it used.
Future<void> showCoachSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: BC.card,
      builder: (context) => const _CoachSheet(),
    );

class _CoachSheet extends ConsumerWidget {
  const _CoachSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final style = ref.watch(settingsProvider.select((s) => s.coach));
    final message = switch (style) {
      CoachStyle.barkada => l.coachEmptyBarkada,
      CoachStyle.friendly => l.coachEmptyFriendly,
      CoachStyle.serious => l.coachEmptySerious,
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(color: BC.green, shape: BoxShape.circle),
                child: const Icon(Icons.explore_outlined, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l.moneyCoach, style: t.titleMedium),
                  Text(l.coachStyleLabel(coachStyleName(l, style)), style: t.bodySmall),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: BC.greenSoft,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(BC.radius),
                  bottomLeft: Radius.circular(BC.radius),
                  bottomRight: Radius.circular(BC.radius),
                ),
              ),
              child: Text(message, style: t.bodyLarge),
            ),
            const SizedBox(height: 12),
            Text(l.coachNumbersNote, style: t.bodySmall),
          ],
        ),
      ),
    );
  }
}
