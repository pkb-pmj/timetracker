import 'package:flutter/material.dart';
import 'package:timetracker/db.dart';

class const TimestampWidget(final DateTime timestamp, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(text: timestamp.hour.toString().padLeft(2, '0')),
        TextSpan(text: ':'),
        TextSpan(text: timestamp.minute.toString().padLeft(2, '0')),
        TextSpan(
          text: ':',
          style: TextStyle(
            fontSize: 10,
            color: const .fromARGB(255, 64, 64, 64),
          ),
        ),
        TextSpan(
          text: timestamp.second.toString().padLeft(2, '0'),
          style: TextStyle(
            fontSize: 10,
            color: const .fromARGB(255, 64, 64, 64),
          ),
        ),
      ],
    ),
  );
}

class const EventWidget(final Event event, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    key: ValueKey(event.id),
    padding: .all(5),
    child: Row(
      spacing: 10,
      crossAxisAlignment: .baseline,
      textBaseline: .alphabetic,
      children: [TimestampWidget(event.timestamp), Text(event.name)],
    ),
  );
}

class const ActivityWidget(final Activity activity, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    key: ValueKey(activity.id),
    padding: .all(5),
    child: Row(
      spacing: 10,
      children: [
        Column(
          children: [
            TimestampWidget(activity.start),
            activity.end != null ? TimestampWidget(activity.end!) : Text('...'),
          ],
        ),
        Text(activity.name),
      ],
    ),
  );
}

class const KeyValueWidget(final KeyValue value, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    key: ValueKey(value.id),
    padding: .all(5),
    child: Row(
      spacing: 10,
      crossAxisAlignment: .baseline,
      textBaseline: .alphabetic,
      children: [
        TimestampWidget(value.timestamp),
        Text("${value.key} = ${value.value}"),
      ],
    ),
  );
}

class const TimelineWidget(final Repository repository, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ListView.builder(
    itemBuilder: (context, index) {
      final record = repository.records[index];
      switch (record) {
        case Event event:
          return EventWidget(event);
        case Activity activity:
          return ActivityWidget(activity);
        case KeyValue value:
          return KeyValueWidget(value);
      }
    },
    itemCount: repository.records.length,
  );
}
