import 'package:ledger_core/ledger_core.dart';
import 'package:test/test.dart';

void main() {
  final day = DateTime(2026, 12, 1);

  test('an expense: ₱250 food paid from GCash balances to zero', () {
    final e = Entry(id: 'e1', date: day, postings: [
      Posting('gcash', Money.pesos(-250)),
      Posting('expense:food', Money.pesos(250)),
    ]);
    expect(e.effectOn('gcash'), Money.pesos(-250));
    expect(e.effectOn('expense:food'), Money.pesos(250));
    expect(e.effectOn('bpi'), Money.zero);
  });

  test('a transfer between your own accounts is neither spending nor income', () {
    final e = Entry(id: 't1', date: day, postings: [
      Posting('bpi', Money.pesos(-1000)),
      Posting('gcash', Money.pesos(1000)),
    ]);
    expect(Money.sum(e.postings.map((p) => p.amount)), Money.zero);
  });

  test('a split purchase across three lines', () {
    expect(
      Entry.check([
        Posting('card', Money(-150075)),
        Posting('expense:groceries', Money(100050)),
        Posting('expense:household', Money(50025)),
      ]),
      isNull,
    );
  });

  test('unbalanced entries are refused', () {
    expect(Entry.check([Posting('cash', Money(-100)), Posting('expense:food', Money(99))]), EntryProblem.unbalanced);
    expect(
      () => Entry(id: 'x', date: day, postings: [Posting('cash', Money(-100)), Posting('expense:food', Money(99))]),
      throwsA(isA<UnbalancedEntryError>().having((e) => e.problem, 'problem', EntryProblem.unbalanced)),
    );
  });

  test('one line, a ₱0.00 line or the same account twice are refused', () {
    expect(Entry.check([Posting('cash', Money(100))]), EntryProblem.tooFewPostings);
    expect(Entry.check([Posting('cash', Money.zero), Posting('food', Money.zero)]), EntryProblem.zeroPosting);
    expect(
      Entry.check([Posting('cash', Money(-100)), Posting('cash', Money(50)), Posting('food', Money(50))]),
      EntryProblem.repeatedAccount,
    );
  });
}
