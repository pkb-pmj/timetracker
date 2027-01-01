import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timetracker/repository.dart';

class const EditRecordWidget({
  required final String headerText,
  required final TemporalRecord record,
  required final List<Widget> children,
  required final VoidCallback onSave,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AlertDialog(
    content: Column(
      spacing: 8,
      children: [
        Text(headerText, style: TextStyle(fontSize: 20)),
        Text(record.id),
        ...children,
      ],
    ),
    actions: [
      TextButton(
        child: Text("Cancel"),
        onPressed: () => Navigator.pop(context),
      ),
      FilledButton(onPressed: onSave, child: Text("Save")),
    ],
  );
}

class const EditEventWidget({required final Event event, super.key})
    extends StatefulWidget {
  @override
  State<EditEventWidget> createState() => _EditEventWidgetState();
}

class _EditEventWidgetState extends State<EditEventWidget> {
  late TextEditingController nameController = TextEditingController(
    text: widget.event.name,
  );
  late DateTime date = widget.event.timestamp;
  late TimeOfDay time = .fromDateTime(widget.event.timestamp);

  @override
  Widget build(BuildContext context) => EditRecordWidget(
    headerText: "Edit event",
    record: widget.event,
    onSave: () {
      context.read<Repository>().updateEvent(
        widget.event.id,
        name: nameController.text,
        timestamp: date.copyWith(
          hour: time.hour,
          minute: time.minute,
          second: widget.event.timestamp.second,
        ),
      );
      Navigator.pop(context);
    },
    children: [
      Row(
        children: [
          TextButton(
            onPressed: () async {
              final newDate = await showDatePicker(
                context: context,
                firstDate: .new(widget.event.timestamp.year - 50),
                lastDate: .new(widget.event.timestamp.year + 50),
                initialDate: widget.event.timestamp,
              );
              if (newDate != null) setState(() => date = newDate);
            },
            child: Text(date.toString()),
          ),
          TextButton(
            onPressed: () async {
              final newTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(widget.event.timestamp),
              );
              if (newTime != null) setState(() => time = newTime);
            },
            child: Text(time.toString()),
          ),
        ],
      ),
      TextField(
        controller: nameController,
        decoration: InputDecoration(
          border: OutlineInputBorder(),
          labelText: "Name",
        ),
      ),
    ],
  );
}
