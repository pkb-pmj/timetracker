import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timetracker/db.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => Repository(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TimeTracker',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const MyHomePage(title: 'TimeTracker'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class const TimestampWidget(final DateTime? timestamp, {super.key})
    extends StatelessWidget {
  String displayTimestamp(DateTime timestamp) {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: .baseline,
    textBaseline: .alphabetic,
    children: timestamp != null
        ? [
            Text(displayTimestamp(timestamp!)),
            Text(
              ":${timestamp!.second.toString().padLeft(2, '0')}",
              style: TextStyle(
                fontSize: 10,
                color: const .fromARGB(255, 64, 64, 64),
              ),
            ),
          ]
        : [],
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
            TimestampWidget(activity.end),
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
        Text(value.key),
        Text(":"),
        Text(value.value),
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

class _MyHomePageState extends State<MyHomePage> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Column(
        mainAxisAlignment: .spaceBetween,
        children: [
          Expanded(
            child: Consumer<Repository>(
              builder: (context, repository, child) =>
                  TimelineWidget(repository),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter event name',
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final repository = Provider.of<Repository>(context, listen: false);
          repository.createEvent(
            controller.text == ''
                ? "Test Event ${repository.records.length + 1}"
                : controller.text,
          );
        },
        tooltip: 'New Event',
        child: const Icon(Icons.add),
      ),
    );
  }
}
