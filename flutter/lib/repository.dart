import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:uuid/v7.dart';

sealed class TemporalRecord({String? id}) {
  static final uuid = UuidV7();

  final id = uuid.generate();

  DateTime get firstTimestamp;
  DateTime? get lastTimestamp;

  int compareToFirstTimestamp(TemporalRecord other) =>
      firstTimestamp.compareTo(other.firstTimestamp);
}

enum TemporalRecordType { event, activity, keyValue }

class Event({
  required final DateTime timestamp,
  required final String name,
  super.id,
}) extends TemporalRecord {
  @override
  DateTime get firstTimestamp => timestamp;
  @override
  DateTime? get lastTimestamp => timestamp;
}

class Activity({
  required final DateTime start,
  var DateTime? end,
  required final String name,
  super.id,
}) extends TemporalRecord {
  @override
  DateTime get firstTimestamp => start;
  @override
  DateTime? get lastTimestamp => end;
}

class KeyValue({
  required final DateTime timestamp,
  required final String key,
  required final String value,
  super.id,
}) extends TemporalRecord {
  @override
  DateTime get firstTimestamp => timestamp;
  @override
  DateTime? get lastTimestamp => timestamp;
}

class Repository extends ChangeNotifier {
  final List<TemporalRecord> _records = [];

  UnmodifiableListView<TemporalRecord> get records =>
      UnmodifiableListView(_records);

  void _sortAndNotify() {
    _records.sort((a, b) => a.compareToFirstTimestamp(b));
    notifyListeners();
  }

  void createEvent(String name, [DateTime? timestamp]) {
    _records.add(Event(timestamp: timestamp ?? .now(), name: name));
    _sortAndNotify();
  }

  void createActivity(String name, [DateTime? start, DateTime? end]) {
    _records.add(Activity(start: start ?? .now(), end: end, name: name));
    _sortAndNotify();
  }

  void createKeyValue(String key, String value, [DateTime? timestamp]) {
    _records.add(
      KeyValue(timestamp: timestamp ?? .now(), key: key, value: value),
    );
    _sortAndNotify();
  }

  void finishActivity(String id, [DateTime? timestamp]) {
    final record = _records.firstWhere((r) => r.id == id);
    if (record case Activity a) {
      a.end = timestamp ?? .now();
    } else {
      throw ('not an Activity', record);
    }
    _sortAndNotify();
  }

  void deleteRecord(String id) {
    _records.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
