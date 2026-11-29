import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'local_db.g.dart';

/// Small facts about this phone's copy of BudgetCo, such as its device id.
class LocalMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Every change made on the phone waits here until it is sent to the account.
/// Money records start using it in stage 2 (sync with the outbox).
class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get targetTable => text()();
  TextColumn get targetId => text()();

  /// 'upsert' or 'delete'.
  TextColumn get op => text()();

  /// The row as JSON.
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

/// The database on the phone (SQLite; in the browser it runs as WebAssembly).
/// Every later table (accounts, entries, postings…) is added here with a new
/// schemaVersion and a migration step.
@DriftDatabase(tables: [LocalMeta, Outbox])
class LocalDb extends _$LocalDb {
  LocalDb(super.executor);

  factory LocalDb.onPhone() => LocalDb(driftDatabase(
        name: 'budgetco',
        web: DriftWebOptions(
          sqlite3Wasm: Uri.parse('sqlite3.wasm'),
          driftWorker: Uri.parse('drift_worker.js'),
        ),
      ));

  @override
  int get schemaVersion => 1;

  static const _kDevice = 'device_id';

  /// This phone's id, made on first use and kept until Start over.
  Future<String> deviceId() async {
    final row = await (select(localMeta)..where((m) => m.key.equals(_kDevice))).getSingleOrNull();
    if (row != null) return row.value;
    final id = newId();
    await into(localMeta).insert(LocalMetaCompanion.insert(key: _kDevice, value: id));
    return id;
  }

  Future<int> pendingChanges() async {
    final count = outbox.id.count();
    final row = await (selectOnly(outbox)..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  /// "Start over": everything on the phone goes.
  Future<void> wipe() => transaction(() async {
        await delete(outbox).go();
        await delete(localMeta).go();
      });
}

/// A random id (128 bits, hex), made on the phone so rows can be created offline.
String newId() {
  final r = Random.secure();
  return List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}

final localDbProvider = Provider<LocalDb>((ref) {
  final db = LocalDb.onPhone();
  ref.onDispose(db.close);
  return db;
});

/// Opens the on-phone database and reads this phone's id: proof that storage works here.
final deviceStorageProvider = FutureProvider<String>((ref) => ref.watch(localDbProvider).deviceId());
