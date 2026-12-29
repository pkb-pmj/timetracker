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
  final keyController = TextEditingController();
  final valueController = TextEditingController();
  final keyFocusNode = FocusNode();
  final valueFocusNode = FocusNode();

  TemporalRecordType type = .event;

  void createRecord(BuildContext context) async {
    final key = keyController.text;
    final value = valueController.text;
    final repository = Provider.of<Repository>(context, listen: false);

    switch (type) {
      case .event:
        repository.createEvent(
          key == '' ? "Test Event ${repository.records.length + 1}" : key,
        );
      case .activity:
        repository.createActivity(
          key == '' ? "Test Activity ${repository.records.length + 1}" : key,
        );
      case .keyValue:
        repository.createKeyValue(
          key == '' ? "Test Key ${repository.records.length + 1}" : key,
          value,
        );
    }

    keyController.clear();
    valueController.clear();
    keyFocusNode.requestFocus();
  }

  String get placeholder1 {
    switch (type) {
      case .event:
        return "Event name";
      case .activity:
        return "Activity name";
      case .keyValue:
        return "Key";
    }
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
            onSelectionChanged: (value) {
              setState(() => type = value.first);
              valueController.clear();
              keyFocusNode.requestFocus();
            },
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: keyController,
                  focusNode: keyFocusNode,
                  onSubmitted: type == .keyValue
                      ? (_) => valueFocusNode.requestFocus()
                      : (_) => createRecord(context),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: placeholder1,
                    suffixIcon: type == .keyValue
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: () => createRecord(context),
                          ),
                  ),
                ),
              ),
              if (type == .keyValue)
                Text(" = ", style: TextStyle(fontSize: 20)),
              if (type == .keyValue)
                Expanded(
                  child: TextField(
                    controller: valueController,
                    focusNode: valueFocusNode,
                    textInputAction: .next,
                    onSubmitted: (_) => createRecord(context),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: "Value",
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: () => createRecord(context),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    keyController.dispose();
    valueController.dispose();
    keyFocusNode.dispose();
    valueFocusNode.dispose();
    super.dispose();
  }
}
