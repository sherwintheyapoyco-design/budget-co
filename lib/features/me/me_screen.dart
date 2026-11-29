import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/account.dart';
import '../../core/local_db.dart';
import '../../core/pitaka.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../coach/coach_sheet.dart';

/// The version shown in Me. The build number is set by GitHub when it builds the app.
const appVersion = '0.1.0';
const appBuild = String.fromEnvironment('BUILD', defaultValue: 'dev');

/// Me: your account as a navy pitaka card, then settings and this build, as
/// grouped rows (design 06).
class MeScreen extends ConsumerWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);
    final storage = ref.watch(deviceStorageProvider);
    return Scaffold(
      body: TabBody(children: [
        const _AccountCard(),
        const SizedBox(height: 16),
        EmptyState(icon: Icons.workspace_premium_outlined, title: l.journeyTitle, body: l.journeyBody, tag: l.comingLater),
        const SizedBox(height: 26),
        _SectionLabel(l.settingsTitle),
        _Group(children: [
          _SettingRow(
            icon: Icons.translate_rounded,
            label: l.settingsLanguage,
            child: PillSegmented(
              labels: [for (final lang in AppLanguage.values) lang.label],
              selected: AppLanguage.values.indexOf(s.language),
              onTap: (i) => c.setLanguage(AppLanguage.values[i]),
            ),
          ),
          _SettingRow(
            icon: Icons.explore_outlined,
            label: l.settingsCoach,
            child: PillSegmented(
              labels: [for (final style in CoachStyle.values) coachStyleName(l, style)],
              selected: CoachStyle.values.indexOf(s.coach),
              onTap: (i) => c.setCoach(CoachStyle.values[i]),
            ),
          ),
        ]),
        const SizedBox(height: 26),
        _SectionLabel(l.aboutBuild),
        _Group(children: [
          _InfoRow(
            icon: Icons.tag_rounded,
            title: l.versionLabel(appBuild == 'dev' ? appVersion : '$appVersion ($appBuild)'),
            tabularTitle: true,
          ),
          _InfoRow(
            icon: Icons.smartphone_rounded,
            title: storage.when(
              data: (_) => l.storageReady,
              loading: () => l.storageChecking,
              error: (_, __) => l.storageFailed,
            ),
            titleKey: const Key('storage'),
            subtitle: l.dataOnPhone,
            status: storage.when(data: (_) => BC.green, loading: () => BC.gold, error: (_, __) => BC.red),
          ),
          _InfoRow(icon: Icons.lock_outline_rounded, title: l.privacyPromise, quiet: true),
          _ActionRow(
            icon: Icons.restart_alt_rounded,
            label: l.resetTitle,
            color: BC.redInk,
            onTap: () => _confirmStartOver(context, ref),
          ),
        ]),
        const SizedBox(height: 30),
        Column(children: [
          const LogoMark(size: 30),
          const SizedBox(height: 8),
          Text(l.tagline, style: t.bodySmall!.copyWith(fontWeight: FontWeight.w600, color: BC.mute)),
        ]),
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

/// The account as a navy pitaka with a stitched edge: who you are, and what is kept where.
class _AccountCard extends ConsumerWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final account = ref.watch(accountProvider).valueOrNull;
    final signedIn = account != null;
    final initial = signedIn && account.email.isNotEmpty ? account.email[0].toUpperCase() : null;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: BC.navy,
        borderRadius: BorderRadius.circular(BC.radiusPocket),
        boxShadow: const [BoxShadow(color: Color(0x330B2D6B), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: DashedBox(
        color: BC.stitch,
        radius: 16,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: signedIn ? BC.green : const Color(0x1FFFFFFF),
                border: Border.all(color: signedIn ? BC.mint : const Color(0x33FFFFFF), width: 1.5),
              ),
              child: initial != null
                  ? Text(initial, style: const TextStyle(fontFamily: wordmarkFont, fontSize: 21, fontWeight: FontWeight.w700, color: Colors.white))
                  : const Icon(Icons.smartphone_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.accountTitle, style: t.bodySmall!.copyWith(color: BC.onNavyDim, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  signedIn ? l.signedInAs(account.email) : l.tryMuna,
                  style: const TextStyle(fontFamily: appFont, fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white, height: 1.25),
                ),
              ]),
            ),
            if (signedIn) const Icon(Icons.verified_rounded, color: BC.mint, size: 22),
          ]),
          const SizedBox(height: 14),
          Text(signedIn ? l.accountSaved : l.notSignedIn, style: t.bodyMedium!.copyWith(color: BC.onNavy, height: 1.45)),
          const SizedBox(height: 16),
          if (!signedIn)
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => context.push('/sign-in'),
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: BC.navy),
                icon: const Icon(Icons.mail_outline_rounded),
                label: Text(l.signInTitle),
              ),
            )
          else
            Row(children: [
              OutlinedButton(
                onPressed: () async {
                  try {
                    await ref.read(accountServiceProvider).signOut();
                  } on SignInError {
                    // Offline: the session is still cleared on this phone.
                  }
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  side: const BorderSide(color: Color(0x66FFFFFF)),
                ),
                child: Text(l.signOut),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(l.signOutNote, style: t.bodySmall!.copyWith(color: BC.onNavyDim))),
            ]),
        ]),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall!.copyWith(color: BC.mute, fontWeight: FontWeight.w700, letterSpacing: 0.1),
        ),
      );
}

/// Rows that belong together, on one white card with hairline dividers.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: BC.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: BC.line),
          boxShadow: const [BoxShadow(color: Color(0x0A0B2D6B), blurRadius: 12, offset: Offset(0, 3))],
        ),
        child: Column(children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, indent: 64, color: BC.line2),
            children[i],
          ],
        ]),
      );
}

class _IconTile extends StatelessWidget {
  const _IconTile(this.icon, {this.color = BC.navy, this.background = BC.navySoft});

  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(11)),
        child: Icon(icon, color: color, size: 19),
      );
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.icon, required this.label, required this.child});

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            _IconTile(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600, color: BC.ink)),
            ),
          ]),
          const SizedBox(height: 12),
          child,
        ]),
      );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.status,
    this.titleKey,
    this.quiet = false,
    this.tabularTitle = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// A small dot in the status colour (green ready, gold checking, red problem).
  final Color? status;
  final Key? titleKey;
  final bool quiet;
  final bool tabularTitle;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final titleStyle = quiet
        ? t.bodySmall!.copyWith(color: BC.ink2, fontSize: 13, height: 1.45)
        : t.bodyLarge!.copyWith(fontWeight: FontWeight.w600, color: BC.ink, fontFeatures: tabularTitle ? tabular : null);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(crossAxisAlignment: quiet ? CrossAxisAlignment.start : CrossAxisAlignment.center, children: [
        _IconTile(icon),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, key: titleKey, style: titleStyle),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(subtitle!, style: t.bodySmall!.copyWith(color: BC.mute)),
            ],
          ]),
        ),
        if (status != null) ...[
          const SizedBox(width: 10),
          Container(width: 9, height: 9, decoration: BoxDecoration(color: status, shape: BoxShape.circle)),
        ],
      ]),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(children: [
            _IconTile(icon, color: color, background: const Color(0xFFFBECEA)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontWeight: FontWeight.w600, color: color)),
            ),
            Icon(Icons.chevron_right_rounded, color: color.withValues(alpha: 0.6)),
          ]),
        ),
      );
}
