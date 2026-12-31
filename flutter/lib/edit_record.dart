import 'package:flutter/material.dart';
import 'package:timetracker/repository.dart';
import 'package:timetracker/timeline.dart';

class const EditEventWidget({required final Event event, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AlertDialog(
    content: Column(
      spacing: 8,
      children: [
        Text("Edit Event", style: TextStyle(fontSize: 20)),
        Text(event.id),
        TimestampWidget(event.timestamp),
        Text(event.name),
      ],
    ),
    actions: [
      TextButton(
        child: Text("Cancel"),
        onPressed: () => Navigator.pop(context),
      ),
      FilledButton(
        child: Text("Save"),
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );
}
