import 'package:drift/drift.dart';
import 'package:timetracker/db.dart';
import 'package:uuid/v7.dart';

sealed class TemporalRecord {
  static final uuid = UuidV7();

  final String id;

  new({String? id}) : id = id ?? uuid.generate();
}

enum TemporalRecordType { event, activity, keyValue }

class Event({
  required final DateTime timestamp,
  required final String name,
  super.id,
}) extends TemporalRecord;

class Activity({
  required final DateTime start,
  final DateTime? end,
  required final String name,
  super.id,
}) extends TemporalRecord;

class KeyValue({
  required final DateTime timestamp,
  required final String key,
  required final String value,
  super.id,
}) extends TemporalRecord;

class Repository(final AppDatabase db) {
  final Stream<List<TemporalRecord>> records = db.getAllRecords();

  Future<int> getNumberOfRecords() {
    return db.getNumberOfRecords();
  }

  void createEvent(String name, [DateTime? timestamp]) async {
    await db.createEvent(Event(timestamp: timestamp ?? .now(), name: name));
  }

  void createActivity(String name, [DateTime? start, DateTime? end]) async {
    await db.createActivity(
      Activity(start: start ?? .now(), end: end, name: name),
    );
  }

  void createKeyValue(String key, String value, [DateTime? timestamp]) async {
    await db.createKeyValue(
      KeyValue(timestamp: timestamp ?? .now(), key: key, value: value),
    );
  }

  void finishActivity(String id, [DateTime? timestamp]) async {
    await db.finishActivity(id, timestamp);
  }

  void deleteRecord(String id) async {
    await db.deleteRecord(id);
  }

  void updateEvent(String id, {DateTime? timestamp, String? name}) async {
    await db.updateRecord(
      id,
      RecordsCompanion(
        timestamp: timestamp != null ? Value(timestamp) : .absent(),
        name: name != null ? Value(name) : .absent(),
      ),
    );
  }

  void updateActivity(
    String id, {
    DateTime? start,
    Value<DateTime?> end = const Value.absent(),
    String? name,
  }) async {
    await db.updateRecord(
      id,
      RecordsCompanion(
        timestamp: start != null ? Value(start) : .absent(),
        end: end,
        name: name != null ? Value(name) : .absent(),
      ),
    );
  }
}
