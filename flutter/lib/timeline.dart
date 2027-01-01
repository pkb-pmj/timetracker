import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timetracker/record_editor.dart';
import 'package:timetracker/repository.dart';

class const TimestampWidget(final DateTime timestamp, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          style: TextStyle(fontSize: 16),
          children: [
            TextSpan(text: timestamp.hour.toString().padLeft(2, '0')),
            TextSpan(text: ':'),
            TextSpan(text: timestamp.minute.toString().padLeft(2, '0')),
          ],
        ),
        TextSpan(
          style: TextStyle(
            fontSize: 12,
            color: const .fromARGB(255, 96, 96, 96),
          ),
          children: [
            TextSpan(text: ':'),
            TextSpan(text: timestamp.second.toString().padLeft(2, '0')),
          ],
        ),
      ],
    ),
  );
}

List<Widget> getEditButtons(TemporalRecord record, BuildContext context) => [
  IconButton(
    icon: Icon(Icons.edit_outlined),
    onPressed: () {
      switch (record) {
        case Event event:
          showDialog(
            context: context,
            builder: (context) => EventEditor(event: event),
          );
        case Activity activity:
          showDialog(
            context: context,
            builder: (context) => ActivityEditor(activity: activity),
          );
        default:
      }
    },
    visualDensity: .compact,
  ),
  IconButton(
    icon: Icon(Icons.delete_outline_outlined),
    onPressed: () {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          content: Text("Delete?"),
          actions: [
            TextButton(
              child: Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: Text("Delete"),
              onPressed: () {
                Provider.of<Repository>(
                  context,
                  listen: false,
                ).deleteRecord(record.id);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      );
    },
    visualDensity: .compact,
  ),
];

class const RecordWidget(
  final TemporalRecord record, {
  final List<Widget> textChildren = const [],
  final List<Widget> buttonChildren = const [],
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    key: super.key,
    crossAxisAlignment: .center,
    children: [
      Expanded(
        child: Padding(
          padding: .only(left: 8),
          child: Row(
            spacing: 8,
            crossAxisAlignment: .baseline,
            textBaseline: .alphabetic,
            children: textChildren,
          ),
        ),
      ),
      Row(children: [...buttonChildren, ...getEditButtons(record, context)]),
    ],
  );
}

class const EventWidget(final Event event, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => RecordWidget(
    event,
    textChildren: [
      TimestampWidget(event.timestamp),
      Expanded(child: Text(event.name, style: TextStyle(fontSize: 16))),
    ],
    key: ValueKey(event.id),
  );
}

class const ActivityWidget(final Activity activity, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => RecordWidget(
    activity,
    textChildren: [
      Column(
        children: [
          TimestampWidget(activity.start),
          activity.end != null
              ? TimestampWidget(activity.end!)
              : Text('...', style: TextStyle(fontSize: 16)),
        ],
      ),
      Expanded(child: Text(activity.name, style: TextStyle(fontSize: 16))),
    ],
    buttonChildren: [
      if (activity.end == null)
        TextButton.icon(
          label: Text('Finish'),
          icon: Icon(Icons.timer_outlined),
          onPressed: () => Provider.of<Repository>(
            context,
            listen: false,
          ).finishActivity(activity.id),
          style: ButtonStyle(visualDensity: .compact),
        ),
    ],
    key: ValueKey(activity.id),
  );
}

class const KeyValueWidget(final KeyValue value, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => RecordWidget(
    value,
    textChildren: [
      TimestampWidget(value.timestamp),
      Expanded(
        child: Text(
          "${value.key} = ${value.value}",
          style: TextStyle(fontSize: 16),
        ),
      ),
    ],
    key: ValueKey(value.id),
  );
}

class const TimelineWidget({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: context.read<Repository>().records,
    builder: (context, snapshot) {
      final records = snapshot.data;

      if (records == null) {
        return const Center(child: CircularProgressIndicator());
      }

      return ListView.builder(
        padding: .symmetric(vertical: 8, horizontal: 0),
        itemBuilder: (context, index) {
          final record = records[index];
          switch (record) {
            case Event event:
              return EventWidget(event, key: ValueKey(event.id));
            case Activity activity:
              return ActivityWidget(activity, key: ValueKey(activity.id));
            case KeyValue value:
              return KeyValueWidget(value, key: ValueKey(value.id));
          }
        },
        itemCount: records.length,
      );
    },
  );
}
