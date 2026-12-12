import 'package:flutter/material.dart';
import 'package:uuid/v7.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TimmeTracker',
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

class Event({required final DateTime timestamp, required final String name}) {
  final id = UuidV7();

  String displayTimestamp() {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  Widget timestampWidget() {
    return Row(
      crossAxisAlignment: .baseline,
      textBaseline: .alphabetic,
      children: [
        Text(displayTimestamp()),
        Text(
          ":${timestamp.second.toString().padLeft(2, '0')}",
          style: TextStyle(
            fontSize: 10,
            color: const .fromARGB(255, 64, 64, 64),
          ),
        ),
      ],
    );
  }
}

class _MyHomePageState extends State<MyHomePage> {
  final events = <Event>[
    Event(timestamp: DateTime.now(), name: "Event 1"),
    Event(timestamp: DateTime.now(), name: "Event 2"),
  ];

  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void addEvent(Event event) {
    setState(() {
      events.add(event);
    });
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
            child: ListView.builder(
              itemBuilder: (context, index) {
                final event = events[index];
                return Padding(
                  key: ValueKey(event.id),
                  padding: .all(5),
                  child: Row(
                    spacing: 10,
                    children: [event.timestampWidget(), Text(event.name)],
                  ),
                );
              },
              itemCount: events.length,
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
        onPressed: () => addEvent(
          Event(
            timestamp: DateTime.now(),
            name: controller.text == ''
                ? "Test Event ${events.length + 1}"
                : controller.text,
          ),
        ),
        tooltip: 'New Event',
        child: const Icon(Icons.add),
      ),
    );
  }
}
