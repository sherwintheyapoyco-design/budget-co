import 'money.dart';

/// One line of a ledger entry: money going into (+) or out of (−) one account.
class Posting {
  const Posting(this.accountId, this.amount);

  final String accountId;
  final Money amount;

  @override
  String toString() => 'Posting($accountId, $amount)';
}

/// Why an entry cannot be saved.
enum EntryProblem {
  /// An entry needs at least two lines: money leaves one place and arrives at another.
  tooFewPostings,

  /// The lines must add up to exactly ₱0.00.
  unbalanced,

  /// A line of ₱0.00 means nothing moved.
  zeroPosting,

  /// The same account appears twice; combine those lines into one.
  repeatedAccount,
}

/// A balanced money movement. Every expense, income, transfer, card payment
/// and repayment is one entry whose postings add up to zero, so money is
/// never counted twice or lost.
class Entry {
  Entry._(this.id, this.date, this.postings, this.memo);

  /// Builds an entry, or throws [UnbalancedEntryError] if the postings are not balanced.
  factory Entry({
    required String id,
    required DateTime date,
    required List<Posting> postings,
    String memo = '',
  }) {
    final problem = check(postings);
    if (problem != null) throw UnbalancedEntryError(problem, postings);
    return Entry._(id, date, List.unmodifiable(postings), memo);
  }

  final String id;
  final DateTime date;
  final List<Posting> postings;
  final String memo;

  /// Null when the postings can be saved, otherwise the first problem found.
  static EntryProblem? check(List<Posting> postings) {
    if (postings.length < 2) return EntryProblem.tooFewPostings;
    if (postings.any((p) => p.amount.isZero)) return EntryProblem.zeroPosting;
    final seen = <String>{};
    for (final p in postings) {
      if (!seen.add(p.accountId)) return EntryProblem.repeatedAccount;
    }
    if (!Money.sum(postings.map((p) => p.amount)).isZero) return EntryProblem.unbalanced;
    return null;
  }

  /// How this entry changes one account (₱0.00 if it does not touch it).
  Money effectOn(String accountId) => Money.sum(
      postings.where((p) => p.accountId == accountId).map((p) => p.amount));
}

class UnbalancedEntryError extends ArgumentError {
  UnbalancedEntryError(this.problem, List<Posting> postings)
      : super('Entry not saved (${problem.name}): $postings');

  final EntryProblem problem;
}
