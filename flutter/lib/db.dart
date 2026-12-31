import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:timetracker/repository.dart';

part 'db.g.dart';

/// *Single-Table Inheritance* table for 3 subtypes - Event/Activity/KeyValue
class Records extends Table {
  TextColumn get id => text().unique()();

  /// record type - Event, Activity or KeyValue
  IntColumn get type => intEnum<TemporalRecordType>()();

  /// timestamp in Event/KeyValue, start timestamp in Activity
  DateTimeColumn get timestamp => dateTime()();

  /// name in Event/Activity, key in KeyValue
  TextColumn get name => text()();

  /// end timestamp in Activity, null in other types
  DateTimeColumn get end => dateTime().nullable()();

  /// value in KeyValue, null in other types
  TextColumn get value => text().nullable()();

  @override
  Set<Column<Object>>? get primaryKey => {timestamp, id};
}

@DriftDatabase(tables: [Records])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'my_database');
  }

  TemporalRecord mapRecord(Record record) {
    switch (record.type) {
      case .event:
        return Event(
          id: record.id,
          name: record.name,
          timestamp: record.timestamp,
        );
      case .activity:
        return Activity(
          id: record.id,
          name: record.name,
          start: record.timestamp,
          end: record.end,
        );
      case .keyValue:
        return KeyValue(
          id: record.id,
          key: record.name,
          value: record.value!,
          timestamp: record.timestamp,
        );
    }
  }

  Stream<List<TemporalRecord>> getAllRecords() {
    final query = select(records)
      ..orderBy([(r) => .asc(r.timestamp), (r) => .asc(r.id)]);

    return query.watch().map((rows) => rows.map(mapRecord).toList());
  }
}
