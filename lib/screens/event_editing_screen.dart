import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/store_event.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';

/// A07 - EventEditingScreen: create an event (no [event]) or edit one.
/// Same pattern as A04: pinned Save, discard confirmation, delete menu.
class EventEditingScreen extends StatefulWidget {
  const EventEditingScreen({super.key, this.event, this.initialDate});

  /// The stored event. For weekly events, the original (first date).
  final StoreEvent? event;

  /// Pre-selected date when creating an event.
  final DateTime? initialDate;

  @override
  State<EventEditingScreen> createState() => _EventEditingScreenState();
}

class _EventEditingScreenState extends State<EventEditingScreen> {
  final formKey = GlobalKey<FormState>();

  late final StoreEvent? original = widget.event;
  bool get isNew => original == null;

  late String? type = original?.type;
  late String? gameId = original?.gameId;
  late DateTime date = original?.start ?? widget.initialDate ?? DateTime.now();
  late bool allDay = original?.allDay ?? false;
  late TimeOfDay startTime = original == null
      ? TimeOfDay(hour: 18, minute: 0)
      : TimeOfDay.fromDateTime(original!.start);
  late TimeOfDay endTime = original?.end == null
      ? TimeOfDay(hour: 21, minute: 0)
      : TimeOfDay.fromDateTime(original!.end!);
  late bool repeatsWeekly = original?.repeatsWeekly ?? false;

  late final titleController = TextEditingController(text: original?.title);
  late final notesController = TextEditingController(text: original?.notes);

  /// Form values when the screen opened, to know if anything changed.
  late final Map<String, Object?> initialValues;

  @override
  void initState() {
    super.initState();
    initialValues = currentValues();
  }

  @override
  void dispose() {
    titleController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Map<String, Object?> currentValues() => {
    "title": titleController.text.trim(),
    "type": type,
    "gameId": gameId,
    "date": DateTime(date.year, date.month, date.day),
    "allDay": allDay,
    "start": allDay ? null : startTime,
    "end": allDay ? null : endTime,
    "repeatsWeekly": repeatsWeekly,
    "notes": notesController.text.trim(),
  };

  bool get isDirty => !mapEquals(currentValues(), initialValues);

  int minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  bool get endBeforeStart => !allDay && minutes(endTime) <= minutes(startTime);

  DateTime at(TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  // ---------- Actions ----------

  void save() {
    final formValid = formKey.currentState!.validate();
    if (!formValid || endBeforeStart) {
      setState(() {}); // shows the end-time error
      return;
    }
    final notes = notesController.text.trim();
    final event = StoreEvent(
      id: original?.id ?? "e${DateTime.now().millisecondsSinceEpoch}",
      title: titleController.text.trim(),
      type: type!,
      gameId: gameId,
      start: allDay ? DateTime(date.year, date.month, date.day) : at(startTime),
      end: allDay ? null : at(endTime),
      allDay: allDay,
      repeatsWeekly: repeatsWeekly,
      notes: notes.isEmpty ? null : notes,
    );
    saveEvent(event);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Event saved")));
    Navigator.pop(context, event);
  }

  Future<void> confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete event"),
        content: Text(
          original!.repeatsWeekly
              ? "Delete ${original!.title}? This removes every week it repeats."
              : "Delete ${original!.title}? This can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("CANCEL"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("DELETE"),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    deleteEvent(original!.id);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Event deleted")));
    Navigator.pop(context);
  }

  Future<void> confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Discard changes?"),
        content: Text("Your changes to this event will be lost."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("KEEP EDITING"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("DISCARD"),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
    );
    if (picked != null) {
      date = picked;
      setState(() {});
    }
  }

  Future<void> pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? startTime : endTime,
      builder: (context, child) => MediaQuery(
        // 24-hour clock, like the rest of the app.
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null) return;
    if (isStart) {
      // Keep the same length when moving the start.
      final length = minutes(endTime) - minutes(startTime);
      startTime = picked;
      final newEnd = minutes(picked) + (length > 0 ? length : 60);
      if (newEnd < 24 * 60) {
        endTime = TimeOfDay(hour: newEnd ~/ 60, minute: newEnd % 60);
      }
    } else {
      endTime = picked;
    }
    setState(() {});
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isDirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: "Close",
            icon: Icon(Icons.close),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: Text(isNew ? "New event" : "Edit event"),
          actions: [
            if (!isNew)
              PopupMenuButton<String>(
                onSelected: (value) => confirmDelete(),
                itemBuilder: (context) => [
                  PopupMenuItem(value: "delete", child: Text("Delete event")),
                ],
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Form(
                key: formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    sectionTitle("Event", first: true),
                    ...buildEventFields(),
                    sectionTitle("When"),
                    ...buildWhenFields(),
                    sectionTitle("Notes"),
                    TextFormField(
                      controller: notesController,
                      decoration: InputDecoration(
                        hintText: "e.g. 8 players max, 1 booster each",
                        border: OutlineInputBorder(),
                      ),
                      minLines: 3,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isDirty ? save : null,
                    child: Text("SAVE"),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String text, {bool first = false}) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 24, bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    ),
  );

  List<Widget> buildEventFields() {
    return [
      TextFormField(
        controller: titleController,
        decoration: InputDecoration(labelText: "Title *"),
        textCapitalization: TextCapitalization.sentences,
        validator: (value) =>
            value == null || value.trim().isEmpty ? "Required" : null,
        onChanged: (_) => setState(() {}),
      ),
      AppStyles.mediumSeparator,
      DropdownButtonFormField<String>(
        initialValue: type,
        decoration: InputDecoration(labelText: "Type *"),
        items: [
          for (final t in eventTypes)
            DropdownMenuItem(
              value: t,
              child: Row(
                children: [
                  Icon(Icons.circle, size: 12, color: AppStyles.eventColor(t)),
                  AppStyles.smallSeparator,
                  Text(t),
                ],
              ),
            ),
        ],
        validator: (value) => value == null ? "Required" : null,
        onChanged: (value) {
          type = value;
          setState(() {});
        },
      ),
      AppStyles.mediumSeparator,
      DropdownButtonFormField<String?>(
        initialValue: gameId,
        decoration: InputDecoration(labelText: "Game"),
        items: [
          DropdownMenuItem(value: null, child: Text("None")),
          for (final game in sampleGames)
            DropdownMenuItem(value: game.id, child: Text(game.name)),
        ],
        onChanged: (value) {
          gameId = value;
          setState(() {});
        },
      ),
    ];
  }

  List<Widget> buildWhenFields() {
    return [
      pickerField(
        label: "Date *",
        icon: Icons.calendar_today,
        text: "${weekdayNames[date.weekday - 1]}, ${formatLongDate(date)}",
        onTap: pickDate,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text("All day"),
        value: allDay,
        onChanged: (value) {
          allDay = value;
          setState(() {});
        },
      ),
      if (!allDay)
        Row(
          children: [
            Expanded(
              child: pickerField(
                label: "Start",
                icon: Icons.schedule,
                text: formatTime(at(startTime)),
                onTap: () => pickTime(isStart: true),
              ),
            ),
            AppStyles.mediumSeparator,
            Expanded(
              child: pickerField(
                label: "End",
                icon: Icons.schedule,
                text: formatTime(at(endTime)),
                onTap: () => pickTime(isStart: false),
                errorText: endBeforeStart ? "Must be after start" : null,
              ),
            ),
          ],
        ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text("Repeats weekly"),
        subtitle: repeatsWeekly
            ? Text("Every ${weekdayNames[date.weekday - 1]} from this date")
            : null,
        value: repeatsWeekly,
        onChanged: (value) {
          repeatsWeekly = value;
          setState(() {});
        },
      ),
    ];
  }

  Widget pickerField({
    required String label,
    required IconData icon,
    required String text,
    required VoidCallback onTap,
    String? errorText,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          errorText: errorText,
        ),
        child: Text(text),
      ),
    );
  }
}
