import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timetracker/db.dart';
import 'package:timetracker/timeline.dart';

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

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(title),
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer<Repository>(
              builder: (context, repository, child) =>
                  TimelineWidget(repository),
            ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: () => createEvent(context),
                child: Text("New Event"),
              ),
              TextButton(onPressed: () {}, child: Text("New Activity")),
              TextButton(onPressed: () {}, child: Text("New Key-Value")),
            ],
          ),
        ],
      ),
    );
  }

  void createEvent(BuildContext context) async {
    final repository = Provider.of<Repository>(context, listen: false);
    final name = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => CreateEventModal(),
    );
    if (name != null) {
      repository.createEvent(
        name == '' ? "Test Event ${repository.records.length + 1}" : name,
      );
    }
  }
}

class CreateEventModal extends StatefulWidget {
  const CreateEventModal({super.key});

  @override
  State<CreateEventModal> createState() => _CreateEventModalState();
}

class _CreateEventModalState extends State<CreateEventModal> {
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: controller,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Enter event name',
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context, controller.text);
          },
          child: Text("Create Event"),
        ),
      ],
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
