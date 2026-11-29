import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/account.dart';
import '../../core/pitaka.dart';
import '../../core/settings.dart';
import '../../core/theme.dart';
import '../../l10n/gen/app_localizations.dart';

/// Email sign-in with a one-time code: no password, and it works inside the
/// Home Screen app on iPhone (a link would open Safari instead).
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  String? _sentTo;
  bool _busy = false;
  SignInProblem? _problem;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() step) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await step();
    } on SignInError catch (e) {
      if (mounted) setState(() => _problem = e.problem);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() => _run(() async {
        final email = _email.text.trim();
        if (!looksLikeEmail(email)) throw const SignInError(SignInProblem.badEmail);
        await ref.read(accountServiceProvider).sendCode(email);
        _code.clear();
        if (mounted) setState(() => _sentTo = email);
      });

  Future<void> _verify() => _run(() async {
        final code = _code.text.trim();
        if (code.length < 6) throw const SignInError(SignInProblem.badCode);
        await ref.read(accountServiceProvider).verifyCode(_sentTo!, code);
        final settings = ref.read(settingsProvider.notifier);
        final wasInUse = ref.read(settingsProvider).onboarded;
        try {
          await settings.adoptAccount();
        } on SignInError {
          // Signed in; the profile catches up with the next change.
        }
        if (!mounted) return;
        context.go(wasInUse ? '/me' : '/home');
      });

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(ref.read(settingsProvider).onboarded ? '/me' : '/welcome');
    }
  }

  String _problemText(AppLocalizations l, SignInProblem p) => switch (p) {
        SignInProblem.badEmail => l.errEmail,
        SignInProblem.badCode => l.errCode,
        SignInProblem.tooMany => l.errTooMany,
        SignInProblem.offline => l.errOffline,
        SignInProblem.unknown => l.errUnknown,
      };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final sent = _sentTo != null;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TextButton.icon(
                  onPressed: _busy ? null : _back,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: Text(l.back),
                  style: TextButton.styleFrom(foregroundColor: BC.navy),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const LogoMark(size: 56),
                    const SizedBox(height: 16),
                    Text(l.signInTitle, style: t.headlineSmall!.copyWith(color: BC.navy, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(l.signInBody, style: t.bodyMedium),
                    const SizedBox(height: 24),
                    if (!sent) ...[
                      TextField(
                        key: const Key('email'),
                        controller: _email,
                        enabled: !_busy,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        autocorrect: false,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendCode(),
                        decoration: InputDecoration(labelText: l.emailLabel),
                      ),
                      const SizedBox(height: 16),
                      _BusyButton(busy: _busy, label: l.sendCode, onPressed: _sendCode),
                    ] else ...[
                      Text(l.codeSentTo(_sentTo!), style: t.bodyMedium!.copyWith(color: BC.ink)),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('code'),
                        controller: _code,
                        enabled: !_busy,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _verify(),
                        style: t.titleLarge!.copyWith(letterSpacing: 4, fontFeatures: tabular),
                        decoration: InputDecoration(labelText: l.codeLabel),
                      ),
                      const SizedBox(height: 16),
                      _BusyButton(busy: _busy, label: l.signInButton, onPressed: _verify),
                      const SizedBox(height: 8),
                      Wrap(spacing: 4, children: [
                        TextButton(onPressed: _busy ? null : _sendCodeAgain, child: Text(l.sendNewCode)),
                        TextButton(
                          onPressed: _busy ? null : () => setState(() {
                            _sentTo = null;
                            _problem = null;
                          }),
                          child: Text(l.useOtherEmail),
                        ),
                      ]),
                    ],
                    if (_problem != null) ...[
                      const SizedBox(height: 12),
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.error_outline_rounded, size: 18, color: BC.redInk)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _problemText(l, _problem!),
                            key: const Key('problem'),
                            style: t.bodyMedium!.copyWith(color: BC.redInk),
                          ),
                        ),
                      ]),
                    ],
                    const SizedBox(height: 28),
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Padding(padding: EdgeInsets.only(top: 1), child: Icon(Icons.lock_outline_rounded, size: 18, color: BC.ink2)),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l.privacyPromise, style: t.bodySmall!.copyWith(color: BC.ink2, fontSize: 13))),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _sendCodeAgain() => _run(() async {
        await ref.read(accountServiceProvider).sendCode(_sentTo!);
        _code.clear();
      });
}

class _BusyButton extends StatelessWidget {
  const _BusyButton({required this.busy, required this.label, required this.onPressed});

  final bool busy;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: busy ? null : onPressed,
          child: busy
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
              : Text(label),
        ),
      );
}
