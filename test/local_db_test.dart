import 'package:budget_co/core/local_db.dart';
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late LocalDb db;

  setUp(() => db = LocalDb(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('the phone gets one id, kept between reads', () async {
    final first = await db.deviceId();
    expect(first, matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(await db.deviceId(), first);
  });

  test('changes wait in the outbox, and Start over clears everything', () async {
    final before = await db.deviceId();
    await db.into(db.outbox).insert(OutboxCompanion.insert(
          targetTable: 'profiles',
          targetId: 'abc',
          op: 'upsert',
          payload: '{"language":"fil"}',
        ));
    expect(await db.pendingChanges(), 1);

    await db.wipe();
    expect(await db.pendingChanges(), 0);
    expect(await db.deviceId(), isNot(before), reason: 'a fresh start is a new phone id');
  });

  test('ids made on the phone do not repeat', () {
    final ids = {for (var i = 0; i < 1000; i++) newId()};
    expect(ids.length, 1000);
  });

  test('the database starts at version 1', () {
    expect(db.schemaVersion, 1);
    expect(db.allTables.map((t) => t.actualTableName).toSet(), {'local_meta', 'outbox'});
  });

  test('Value is used for optional columns', () {
    // Guards the generated companion shape the app relies on.
    const c = OutboxCompanion(op: Value('delete'));
    expect(c.op.value, 'delete');
  });
}
