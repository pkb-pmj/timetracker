import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:timetracker/repository.dart';

class const RecordEditor({
  required final String headerText,
  required final TemporalRecord record,
  required final List<Widget> children,
  required final VoidCallback onSave,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AlertDialog(
    content: Column(
      spacing: 16,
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

class const DateEditor({
  required final DateTime? date,
  required final Function(DateTime) onSelected,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () async {
        final date = this.date ?? .now();
        final newDate = await showDatePicker(
          context: context,
          firstDate: .new(date.year - 50),
          lastDate: .new(date.year + 50),
          initialDate: date,
        );
        if (newDate != null) onSelected(newDate);
      },
      label: Text(
        date != null ? DateFormat('yyyy-MM-dd').format(date!) : '????-??-??',
      ),
      icon: Icon(Icons.calendar_month),
      style: ButtonStyle(visualDensity: .comfortable),
    );
  }
}

class const TimeEditor({
  required final TimeOfDay? time,
  required final Function(TimeOfDay) onSelected,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: () async {
      final newTime = await showTimePicker(
        context: context,
        initialTime: time ?? .now(),
      );
      if (newTime != null) onSelected(newTime);
    },
    label: Text(
      time != null
          ? "${time!.hour.toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')}"
          : "??:??",
    ),
    icon: Icon(Icons.schedule),
    style: ButtonStyle(visualDensity: .comfortable),
  );
}

class const EventEditor({required final Event event, super.key})
    extends StatefulWidget {
  @override
  State<EventEditor> createState() => _EventEditorState();
}

class _EventEditorState extends State<EventEditor> {
  late TextEditingController nameController = TextEditingController(
    text: widget.event.name,
  );
  late DateTime date = widget.event.timestamp;
  late TimeOfDay time = .fromDateTime(widget.event.timestamp);

  @override
  Widget build(BuildContext context) => RecordEditor(
    headerText: "Edit event",
    record: widget.event,
    onSave: () {
      context.read<Repository>().updateEvent(
        widget.event.id,
        name: nameController.text,
        timestamp: date.copyWith(hour: time.hour, minute: time.minute),
      );
      Navigator.pop(context);
    },
    children: [
      Row(
        spacing: 8,
        children: [
          Expanded(child: Text("Timestamp:", style: TextStyle(fontSize: 16))),
          DateEditor(
            date: date,
            onSelected: (newDate) => setState(() => date = newDate),
          ),
          TimeEditor(
            time: time,
            onSelected: (newTime) => setState(() => time = newTime),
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

class const ActivityEditor({required final Activity activity, super.key})
    extends StatefulWidget {
  @override
  State<ActivityEditor> createState() => _ActivityEditorState();
}

class _ActivityEditorState extends State<ActivityEditor> {
  late TextEditingController nameController = TextEditingController(
    text: widget.activity.name,
  );
  late DateTime startDate = widget.activity.start;
  late TimeOfDay startTime = .fromDateTime(widget.activity.start);
  late DateTime? endDate = widget.activity.end;
  late TimeOfDay? endTime = widget.activity.end != null
      ? .fromDateTime(widget.activity.end!)
      : null;
  late bool finished = widget.activity.end != null;

  @override
  Widget build(BuildContext context) => RecordEditor(
    headerText: "Edit activity",
    record: widget.activity,
    onSave: () {
      context.read<Repository>().updateActivity(
        widget.activity.id,
        name: nameController.text,
        start: startDate.copyWith(
          hour: startTime.hour,
          minute: startTime.minute,
        ),
        end: Value(
          finished
              ? endDate!.copyWith(hour: endTime!.hour, minute: endTime!.minute)
              : null,
        ),
      );
      Navigator.pop(context);
    },
    children: [
      Row(
        spacing: 8,
        children: [
          Expanded(child: Text("Start:", style: TextStyle(fontSize: 16))),
          DateEditor(
            date: startDate,
            onSelected: (newDate) => setState(() => startDate = newDate),
          ),
          TimeEditor(
            time: startTime,
            onSelected: (newTime) => setState(() => startTime = newTime),
          ),
        ],
      ),
      CheckboxListTile(
        title: Text("Finished", style: TextStyle(fontSize: 16)),
        onChanged: (value) => setState(() {
          if (value == null) return;
          finished = value;
          if (finished && endDate == null) endDate = .now();
          if (finished && endTime == null) endTime = .now();
        }),
        value: finished,
      ),
      if (finished)
        Row(
          spacing: 8,
          children: [
            Expanded(child: Text("End:", style: TextStyle(fontSize: 16))),
            DateEditor(
              date: endDate,
              onSelected: (newDate) => setState(() => endDate = newDate),
            ),
            TimeEditor(
              time: endTime,
              onSelected: (newTime) => setState(() => endTime = newTime),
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
