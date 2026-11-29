import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabTransactions), actions: const [CoachButton()]),
      body: TabBody(children: [
        EmptyState(icon: Icons.receipt_long_outlined, title: l.txEmptyTitle, body: l.txEmptyBody, tag: l.comingLater),
      ]),
    );
  }
}
