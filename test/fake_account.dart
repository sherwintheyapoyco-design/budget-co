import 'dart:async';

import 'package:budget_co/core/account.dart';

/// Stands in for Supabase in tests: no network, and every call is recorded.
class FakeAccountService implements AccountService {
  static const goodCode = '123456';

  final _changes = StreamController<Account?>.broadcast();
  final codesSentTo = <String>[];

  Account? _current;

  /// The online profile; version 1 means the account was never changed.
  RemoteProfile profile = const RemoteProfile(language: 'en', coachStyle: 'friendly', version: 1);

  /// Makes the next call fail with this problem, once.
  SignInProblem? nextProblem;

  void signedIn(String email) => _current = Account(userId: 'user-1', email: email);

  void _maybeFail() {
    final p = nextProblem;
    if (p != null) {
      nextProblem = null;
      throw SignInError(p);
    }
  }

  @override
  Account? get current => _current;

  @override
  Stream<Account?> watch() async* {
    yield _current;
    yield* _changes.stream;
  }

  @override
  Future<void> sendCode(String email) async {
    _maybeFail();
    if (!looksLikeEmail(email)) throw const SignInError(SignInProblem.badEmail);
    codesSentTo.add(email);
  }

  @override
  Future<Account> verifyCode(String email, String code) async {
    _maybeFail();
    if (code != goodCode) throw const SignInError(SignInProblem.badCode);
    signedIn(email);
    _changes.add(_current);
    return _current!;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _changes.add(null);
  }

  @override
  Future<RemoteProfile?> loadProfile() async => _current == null ? null : profile;

  @override
  Future<void> saveProfile({required String language, required String coachStyle}) async {
    if (_current == null) return;
    profile = RemoteProfile(language: language, coachStyle: coachStyle, version: profile.version + 1);
  }

  Future<void> dispose() => _changes.close();
}
