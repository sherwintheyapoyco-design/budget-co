import 'package:flutter/material.dart';

import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

/// Abono Buddy comes in version 1.1, on the same ledger.
class AbonoScreen extends StatelessWidget {
  const AbonoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabAbono), actions: const [CoachButton()]),
      body: TabBody(children: [
        EmptyState(icon: Icons.groups_outlined, title: l.abonoTitle, body: l.abonoBody, tag: 'v1.1'),
      ]),
    );
  }
}
