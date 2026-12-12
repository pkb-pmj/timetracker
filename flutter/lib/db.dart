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

class Repository {
  final records = <TemporalRecord>[];

  void createEvent(String name, DateTime? timestamp) {
    records.add(Event(timestamp ?? .now(), name));
    records.sort(
      (a, b) => a.getFirstTimestamp().compareTo(b.getFirstTimestamp()),
    );
  }

  void createActivity(String name, DateTime? start, DateTime? end) {
    records.add(Activity(start ?? .now(), end, name));
    records.sort(
      (a, b) => a.getFirstTimestamp().compareTo(b.getFirstTimestamp()),
    );
  }

  List<TemporalRecord> getAll() => records;
}
