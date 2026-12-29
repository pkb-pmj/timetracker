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
          CreateRecordWidget(),
        ],
      ),
    );
  }
}

class CreateRecordWidget extends StatefulWidget {
  const CreateRecordWidget({super.key});

  @override
  State<CreateRecordWidget> createState() => _CreateRecordWidgetState();
}

class _CreateRecordWidgetState extends State<CreateRecordWidget> {
  final controller = TextEditingController();
  final focusNode = FocusNode();

  TemporalRecordType type = .event;

  void createEvent(BuildContext context, String name) async {
    final repository = Provider.of<Repository>(context, listen: false);
    repository.createEvent(
      name == '' ? "Test Event ${repository.records.length + 1}" : name,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: .all(12),
      child: Column(
        spacing: 8,
        crossAxisAlignment: .stretch,
        children: [
          SegmentedButton(
            selected: .from([type]),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: TemporalRecordType.event,
                label: Text("Event"),
              ),
              ButtonSegment(
                value: TemporalRecordType.activity,
                label: Text("Activity"),
              ),
              ButtonSegment(
                value: TemporalRecordType.keyValue,
                label: Text("Key-Value"),
              ),
            ],
            onSelectionChanged: (value) => setState(() => type = value.first),
          ),
          TextField(
            controller: controller,
            focusNode: focusNode,
            onSubmitted: (value) {
              createEvent(context, value);
              controller.clear();
              focusNode.requestFocus();
            },
            decoration: InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'Enter $type name',
              suffixIcon: IconButton(
                icon: const Icon(Icons.send),
                onPressed: () {
                  createEvent(context, controller.text);
                  controller.clear();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
