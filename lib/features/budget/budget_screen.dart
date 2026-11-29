import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabBudget), actions: const [CoachButton()]),
      body: TabBody(children: [
        EmptyState(icon: Icons.donut_large_outlined, title: l.budgetEmptyTitle, body: l.budgetEmptyBody, tag: l.comingLater),
      ]),
    );
  }
}
