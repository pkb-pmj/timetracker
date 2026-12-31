import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timetracker/repository.dart';
import 'package:timetracker/timeline.dart';

class const EditEventWidget({required final Event event, super.key})
    extends StatefulWidget {
  @override
  State<EditEventWidget> createState() => _EditEventWidgetState();
}

class _EditEventWidgetState extends State<EditEventWidget> {
  late TextEditingController nameController = TextEditingController(
    text: widget.event.name,
  );

  @override
  Widget build(BuildContext context) => AlertDialog(
    content: Column(
      spacing: 8,
      children: [
        Text("Edit Event", style: TextStyle(fontSize: 20)),
        Text(widget.event.id),
        TimestampWidget(widget.event.timestamp),
        TextField(
          controller: nameController,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            labelText: "Name",
          ),
        ),
      ],
    ),
    actions: [
      TextButton(
        child: Text("Cancel"),
        onPressed: () => Navigator.pop(context),
      ),
      FilledButton(
        child: Text("Save"),
        onPressed: () {
          context.read<Repository>().updateEvent(
            widget.event.id,
            name: nameController.text,
          );
          Navigator.pop(context);
        },
      ),
    ],
  );
}
