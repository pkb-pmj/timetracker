import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:uuid/v7.dart';

sealed class TemporalRecord {
  UuidV7 id = UuidV7();

  DateTime get firstTimestamp;
  DateTime? get lastTimestamp;

  int compareToFirstTimestamp(TemporalRecord other) =>
      firstTimestamp.compareTo(other.firstTimestamp);
}

enum TemporalRecordType { event, activity, keyValue }

class Event(final DateTime timestamp, final String name)
    extends TemporalRecord {
  @override
  DateTime get firstTimestamp => timestamp;
  @override
  DateTime? get lastTimestamp => timestamp;
}

class Activity(final DateTime start, var DateTime? end, final String name)
    extends TemporalRecord {
  @override
  DateTime get firstTimestamp => start;
  @override
  DateTime? get lastTimestamp => end;
}

class KeyValue(final DateTime timestamp, final String key, final String value)
    extends TemporalRecord {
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
    _records.add(Event(timestamp ?? .now(), name));
    _sortAndNotify();
  }

  void createActivity(String name, [DateTime? start, DateTime? end]) {
    _records.add(Activity(start ?? .now(), end, name));
    _sortAndNotify();
  }

  void createKeyValue(String key, String value, [DateTime? timestamp]) {
    _records.add(KeyValue(timestamp ?? .now(), key, value));
    _sortAndNotify();
  }

  void finishActivity(UuidV7 id, [DateTime? timestamp]) {
    final record = _records.firstWhere((r) => r.id == id);
    if (record case Activity a) {
      a.end = timestamp ?? .now();
    } else {
      throw ('not an Activity', record);
    }
    _sortAndNotify();
  }

  void deleteRecord(UuidV7 id) {
    _records.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
