import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/account.dart';
import '../../core/local_db.dart';

import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

/// The version shown in Me. The build number is set by GitHub when it builds the app.
const appVersion = '0.1.0';
const appBuild = String.fromEnvironment('BUILD', defaultValue: 'dev');

class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);
    return Scaffold(
      body: TabBody(children: [
        EmptyState(icon: Icons.workspace_premium_outlined, title: l.journeyTitle, body: l.journeyBody, tag: l.comingLater),
        const SizedBox(height: 20),
        _Heading(l.accountTitle),
        const _AccountPanel(),
        const SizedBox(height: 20),
        _Heading(l.settingsTitle),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: [
            _Choice<AppLanguage>(
              label: l.settingsLanguage,
              value: s.language,
              options: AppLanguage.values,
              name: (v) => v.label,
              onChanged: c.setLanguage,
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            _Choice<CoachStyle>(
              label: l.settingsCoach,
              value: s.coach,
              options: CoachStyle.values,
              name: (v) => coachStyleName(l, v),
              onChanged: c.setCoach,
            ),
          ]),
        ),
        const SizedBox(height: 20),
        _Heading(l.aboutBuild),
        Panel(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.versionLabel(appBuild == 'dev' ? appVersion : '$appVersion ($appBuild)'), style: t.titleMedium!.copyWith(fontFeatures: tabular)),
            const SizedBox(height: 6),
            Text(l.dataOnPhone, style: t.bodyMedium),
            const SizedBox(height: 4),
            Text(
              ref.watch(deviceStorageProvider).when(
                    data: (_) => l.storageReady,
                    loading: () => l.storageChecking,
                    error: (_, __) => l.storageFailed,
                  ),
              key: const Key('storage'),
              style: t.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(l.privacyPromise, style: t.bodyMedium),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(side: const BorderSide(color: BC.line)),
              onPressed: () => _confirmStartOver(context, ref),
              icon: const Icon(Icons.restart_alt_rounded, color: BC.redInk),
              label: Text(l.resetTitle, style: const TextStyle(color: BC.redInk)),
            ),
          ]),
        ),
        const SizedBox(height: 20),
        Center(child: Text(l.tagline, style: t.bodySmall!.copyWith(fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Future<void> _confirmStartOver(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.resetTitle),
        content: Text(l.resetBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: BC.redInk),
            child: Text(l.resetConfirm),
          ),
        ],
      ),
    );
    if (yes == true) await ref.read(settingsProvider.notifier).startOver();
  }
}

/// Signed out: Try muna, with a way to save to an account. Signed in: who, and sign out.
class _AccountPanel extends ConsumerWidget {
  const _AccountPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final account = ref.watch(accountProvider).valueOrNull;
    if (account == null) {
      return Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.notSignedIn, style: t.bodyMedium),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => context.push('/sign-in'),
            icon: const Icon(Icons.mail_outline_rounded),
            label: Text(l.signInTitle),
          ),
        ]),
      );
    }
    return Panel(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.verified_user_outlined, color: BC.green, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(l.signedInAs(account.email), style: t.titleMedium)),
        ]),
        const SizedBox(height: 8),
        Text(l.accountSaved, style: t.bodyMedium),
        const SizedBox(height: 14),
        OutlinedButton(
          style: OutlinedButton.styleFrom(foregroundColor: BC.navy, side: const BorderSide(color: BC.line)),
          onPressed: () async {
            try {
              await ref.read(accountServiceProvider).signOut();
            } on SignInError {
              // Offline: the session is still cleared on this phone.
            }
          },
          child: Text(l.signOut),
        ),
        const SizedBox(height: 6),
        Text(l.signOutNote, style: t.bodySmall),
      ]),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}

/// One setting with its choices shown as chips, so the current one is always visible.
class _Choice<T> extends StatelessWidget {
  const _Choice({required this.label, required this.value, required this.options, required this.name, required this.onChanged});

  final String label;
  final T value;
  final List<T> options;
  final String Function(T) name;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: t.bodyMedium!.copyWith(fontWeight: FontWeight.w600, color: BC.ink)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final o in options)
            ChoiceChip(
              label: Text(name(o)),
              selected: o == value,
              onSelected: (_) => onChanged(o),
              selectedColor: BC.navy,
              showCheckmark: false,
              labelStyle: TextStyle(
                fontWeight: o == value ? FontWeight.w700 : FontWeight.w500,
                color: o == value ? Colors.white : BC.ink2,
              ),
              backgroundColor: BC.card,
              side: BorderSide(color: o == value ? BC.navy : BC.line),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
            ),
        ]),
      ]),
    );
  }
}
