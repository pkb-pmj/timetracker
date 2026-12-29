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
      padding: .all(4),
      child: Row(
        spacing: 4,
        children: [
          DropdownButton(
            value: type,
            items: [
              DropdownMenuItem(
                value: TemporalRecordType.event,
                child: Text("Event"),
              ),
              DropdownMenuItem(
                value: TemporalRecordType.activity,
                child: Text("Activity"),
              ),
              DropdownMenuItem(
                value: TemporalRecordType.keyValue,
                child: Text("Key-Value"),
              ),
            ],
            onChanged: (value) => setState(() {
              if (value != null) type = value;
            }),
          ),
          Expanded(
            child: TextField(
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
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => createEvent(context, controller.text),
            style: ButtonStyle(
              shape: .all(
                RoundedRectangleBorder(borderRadius: .all(.circular(4))),
              ),
            ),
            child: Text("Create $type"),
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
