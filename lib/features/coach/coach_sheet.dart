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

/// The Money Coach button in every tab's top bar.
class CoachButton extends StatelessWidget {
  const CoachButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton(
        tooltip: l.moneyCoach,
        onPressed: () => showCoachSheet(context),
        style: IconButton.styleFrom(backgroundColor: BC.manggaSoft),
        icon: const Icon(Icons.auto_awesome_outlined, color: BC.manggaInk, size: 20),
      ),
    );
  }
}

/// Before there are any numbers, the coach says so plainly, in the chosen style.
/// Its tips will come from rules in code (Coach and goals phase), never from guesses.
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
                decoration: const BoxDecoration(color: BC.mangga, shape: BoxShape.circle),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 20),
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
              decoration: const BoxDecoration(
                color: BC.manggaSoft,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(BC.radius),
                  bottomLeft: Radius.circular(BC.radius),
                  bottomRight: Radius.circular(BC.radius),
                  topLeft: Radius.circular(4),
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
