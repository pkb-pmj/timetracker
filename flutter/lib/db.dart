import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:uuid/v7.dart';

sealed class TemporalRecord {
  UuidV7 id = UuidV7();

  DateTime getFirstTimestamp();
  DateTime? getLastTimestamp();
}

class Event(final DateTime timestamp, final String name)
    extends TemporalRecord {
  @override
  DateTime getFirstTimestamp() => timestamp;
  @override
  DateTime? getLastTimestamp() => timestamp;
}

class Activity(final DateTime start, final DateTime? end, final String name)
    extends TemporalRecord {
  @override
  DateTime getFirstTimestamp() => start;
  @override
  DateTime? getLastTimestamp() => end;
}

class Repository extends ChangeNotifier {
  final List<TemporalRecord> _records = [];

  UnmodifiableListView<TemporalRecord> get records =>
      UnmodifiableListView(_records);

  void createEvent(String name, [DateTime? timestamp]) {
    _records.add(Event(timestamp ?? .now(), name));
    _records.sort(
      (a, b) => a.getFirstTimestamp().compareTo(b.getFirstTimestamp()),
    );
    notifyListeners();
  }

  void createActivity(String name, [DateTime? start, DateTime? end]) {
    _records.add(Activity(start ?? .now(), end, name));
    _records.sort(
      (a, b) => a.getFirstTimestamp().compareTo(b.getFirstTimestamp()),
    );
    notifyListeners();
  }
}
