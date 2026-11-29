import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The person signed in on this phone, if any.
@immutable
class Account {
  const Account({required this.userId, required this.email});

  final String userId;
  final String email;
}

/// The settings kept in the person's online profile.
@immutable
class RemoteProfile {
  const RemoteProfile({required this.language, required this.coachStyle, required this.version});

  final String language;
  final String coachStyle;

  /// 1 = never changed since the account was made.
  final int version;
}

/// Why signing in did not work, in words the screen can show.
enum SignInProblem { badEmail, badCode, tooMany, offline, unknown }

class SignInError implements Exception {
  const SignInError(this.problem);

  final SignInProblem problem;

  @override
  String toString() => 'SignInError($problem)';
}

/// Email sign-in with a one-time code, and the online profile.
/// The app uses Supabase; tests use a fake.
abstract class AccountService {
  Account? get current;

  /// The signed-in account now, then every change.
  Stream<Account?> watch();

  /// Emails a one-time code. Makes the account if it is new.
  Future<void> sendCode(String email);

  /// Signs in with the code from the email.
  Future<Account> verifyCode(String email, String code);

  Future<void> signOut();

  Future<RemoteProfile?> loadProfile();

  Future<void> saveProfile({required String language, required String coachStyle});
}

final accountServiceProvider = Provider<AccountService>(
  (ref) => throw UnimplementedError('accountServiceProvider is set in main()'),
);

final accountProvider = StreamProvider<Account?>((ref) => ref.watch(accountServiceProvider).watch());

/// A plain check before anything is sent.
bool looksLikeEmail(String s) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s.trim());

class SupabaseAccountService implements AccountService {
  SupabaseAccountService(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  static Account? _toAccount(User? u) => u == null ? null : Account(userId: u.id, email: u.email ?? '');

  @override
  Account? get current => _toAccount(_auth.currentUser);

  @override
  Stream<Account?> watch() async* {
    yield current;
    yield* _auth.onAuthStateChange.map((s) => _toAccount(s.session?.user));
  }

  @override
  Future<void> sendCode(String email) async {
    if (!looksLikeEmail(email)) throw const SignInError(SignInProblem.badEmail);
    await _guard(() => _auth.signInWithOtp(email: email.trim(), shouldCreateUser: true));
  }

  @override
  Future<Account> verifyCode(String email, String code) async {
    final res = await _guard(() => _auth.verifyOTP(email: email.trim(), token: code.trim(), type: OtpType.email));
    final account = _toAccount(res.user);
    if (account == null) throw const SignInError(SignInProblem.badCode);
    return account;
  }

  @override
  Future<void> signOut() => _guard(() => _auth.signOut(scope: SignOutScope.local));

  @override
  Future<RemoteProfile?> loadProfile() async {
    final id = _auth.currentUser?.id;
    if (id == null) return null;
    final row = await _guard(
      () => _client.from('profiles').select('language, coach_style, version').eq('id', id).maybeSingle(),
    );
    if (row == null) return null;
    return RemoteProfile(
      language: row['language'] as String,
      coachStyle: row['coach_style'] as String,
      version: row['version'] as int,
    );
  }

  @override
  Future<void> saveProfile({required String language, required String coachStyle}) async {
    final id = _auth.currentUser?.id;
    if (id == null) return;
    await _guard(() => _client.from('profiles').update({'language': language, 'coach_style': coachStyle}).eq('id', id));
  }

  /// Turns library errors into the few cases the screen explains.
  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on AuthRetryableFetchException {
      throw const SignInError(SignInProblem.offline);
    } on AuthException catch (e) {
      final code = e.code ?? '';
      if (e.statusCode == '429' || code.contains('rate_limit')) throw const SignInError(SignInProblem.tooMany);
      if (code == 'otp_expired' || code == 'otp_disabled' || e.statusCode == '403' || e.statusCode == '401') {
        throw const SignInError(SignInProblem.badCode);
      }
      if (code == 'email_address_invalid' || code == 'validation_failed') throw const SignInError(SignInProblem.badEmail);
      debugPrint('Sign-in error: ${e.statusCode} $code ${e.message}');
      throw const SignInError(SignInProblem.unknown);
    } on PostgrestException catch (e) {
      debugPrint('Profile error: ${e.code} ${e.message}');
      throw const SignInError(SignInProblem.unknown);
    } on SignInError {
      rethrow;
    } catch (e) {
      // Browsers report a lost connection as a plain client error.
      debugPrint('Network error: $e');
      throw const SignInError(SignInProblem.offline);
    }
  }
}
