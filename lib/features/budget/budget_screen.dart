import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// Sobres (budget envelopes) come with the sweldo set-up; for now, what a sobre is.
class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: TabBody(children: [
        EmptyState(
          icon: Icons.mail_outline_rounded,
          title: l.budgetEmptyTitle,
          body: l.budgetEmptyBody,
          tag: l.comingLater,
          art: const Row(children: [
            Expanded(child: SobreArt()),
            SizedBox(width: 10),
            Expanded(child: SobreArt()),
          ]),
        ),
      ]),
    );
  }
}

/// An empty envelope: kraft paper with the flap drawn as a triangle.
class SobreArt extends StatelessWidget {
  const SobreArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 84,
          color: BC.sobre,
          child: Align(
            alignment: Alignment.topCenter,
            child: ClipPath(
              clipper: _FlapClipper(),
              child: Container(height: 30, color: BC.sobreFlap),
            ),
          ),
        ),
      );
}

class _FlapClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width / 2, size.height)
    ..close();

  @override
  bool shouldReclip(_FlapClipper oldClipper) => false;
}
