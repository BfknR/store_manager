import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../data/events.dart';
import '../models/store_event.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import '../widgets/number_stepper.dart';
import '../widgets/product_picker.dart';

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
  late String? categoryId = original?.categoryId;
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
  late final playersController = TextEditingController(
    text: original?.players?.toString(),
  );

  /// Products the tournament uses (only saved for tournaments).
  late List<ReserveLine> reserve = [...?original?.reserve];

  bool get isTournament => type == "Tournament";
  int get players => int.tryParse(playersController.text) ?? 0;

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
    playersController.dispose();
    super.dispose();
  }

  Map<String, Object?> currentValues() => {
    "title": titleController.text.trim(),
    "type": type,
    "categoryId": categoryId,
    "date": DateTime(date.year, date.month, date.day),
    "allDay": allDay,
    "start": allDay ? null : startTime,
    "end": allDay ? null : endTime,
    "repeatsWeekly": repeatsWeekly,
    "notes": notesController.text.trim(),
    "players": isTournament ? playersController.text.trim() : null,
    "reserve": isTournament
        ? reserve.map((l) => "${l.productId}:${l.unitsPerPlayer}").join(",")
        : null,
  };

  bool get isDirty => !mapEquals(currentValues(), initialValues);

  int minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  bool get endBeforeStart => !allDay && minutes(endTime) <= minutes(startTime);

  DateTime at(TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  /// True while waiting for Firestore, so actions can't run twice.
  bool busy = false;

  /// Runs [write] (a Firestore save or delete). On failure it shows a
  /// SnackBar with Retry and returns false, leaving the screen open.
  Future<bool> runWrite(
    Future<void> Function() write,
    String errorText,
    VoidCallback retry,
  ) async {
    busy = true;
    setState(() {});
    try {
      await write();
      return true;
    } catch (e) {
      debugPrint("Event not written: $e");
      if (!mounted) return false;
      busy = false;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorText),
          action: SnackBarAction(label: "RETRY", onPressed: retry),
        ),
      );
      return false;
    }
  }

  // ---------- Actions ----------

  Future<void> save() async {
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
      categoryId: categoryId,
      start: allDay ? DateTime(date.year, date.month, date.day) : at(startTime),
      end: allDay ? null : at(endTime),
      allDay: allDay,
      repeatsWeekly: repeatsWeekly,
      notes: notes.isEmpty ? null : notes,
      players: isTournament && players > 0 ? players : null,
      reserve: isTournament ? reserve : [],
    );
    final saved = await runWrite(
      () => Events.saveEvent(event),
      "Couldn't save the event",
      save,
    );
    if (!saved || !mounted) return;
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
    final deleted = await runWrite(
      () => Events.deleteEvent(original!.id),
      "Couldn't delete the event",
      confirmDelete,
    );
    if (!deleted || !mounted) return;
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
                    if (isTournament) ...[
                      sectionTitle("Tournament"),
                      ...buildTournamentFields(),
                    ],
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
                    onPressed: isDirty && !busy ? save : null,
                    child: busy
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text("SAVE"),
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
        initialValue: categoryId,
        decoration: InputDecoration(labelText: "Category"),
        items: [
          DropdownMenuItem(value: null, child: Text("None")),
          for (final category in Catalog.categories)
            DropdownMenuItem(value: category.id, child: Text(category.name)),
        ],
        onChanged: (value) {
          categoryId = value;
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

  Future<void> addReserveProduct() async {
    final product = await ProductPicker.show(
      context,
      excludeIds: {for (final line in reserve) line.productId},
    );
    if (product == null) return;
    reserve = [
      ...reserve,
      ReserveLine(productId: product.id, unitsPerPlayer: 1),
    ];
    setState(() {});
  }

  /// Players and the products kept for this tournament.
  List<Widget> buildTournamentFields() {
    final colors = Theme.of(context).colorScheme;
    return [
      TextFormField(
        controller: playersController,
        decoration: InputDecoration(
          labelText: "Players",
          hintText: "Expected players",
        ),
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (value) => reserve.isNotEmpty && players == 0
            ? "Needed to calculate the products"
            : null,
        onChanged: (_) => setState(() {}),
      ),
      AppStyles.smallSeparator,
      Text(
        "Products to keep aside for each tournament day.",
        style: TextStyle(color: colors.onSurfaceVariant),
      ),
      for (var i = 0; i < reserve.length; i++) reserveRow(i),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: Icon(Icons.add),
          label: Text("Add product"),
          onPressed: addReserveProduct,
        ),
      ),
    ];
  }

  Widget reserveRow(int index) {
    final line = reserve[index];
    final product = productById(line.productId);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product?.name ?? "Deleted product"),
                Text(
                  "per player · ${players * line.unitsPerPlayer} needed per day",
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          NumberStepper(
            value: line.unitsPerPlayer,
            min: 1,
            onChanged: (value) {
              reserve = [...reserve];
              reserve[index] = ReserveLine(
                productId: line.productId,
                unitsPerPlayer: value,
              );
              setState(() {});
            },
          ),
          IconButton(
            tooltip: "Remove",
            icon: Icon(Icons.close),
            onPressed: () {
              reserve = [...reserve]..removeAt(index);
              setState(() {});
            },
          ),
        ],
      ),
    );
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
