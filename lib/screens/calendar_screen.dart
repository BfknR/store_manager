import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../data/events.dart';
import '../data/sample_data_loader.dart';
import '../styles/app_styles.dart';
import '../widgets/calendar_day_cell.dart';
import '../widgets/day_view_sheet.dart';
import '../utils/date_format.dart';
import 'event_editing_screen.dart';
import 'product_editing_screen.dart';

/// A01 - CalendarScreen: month view of events and product releases.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const List<String> weekdayLetters = [
    "M",
    "T",
    "W",
    "T",
    "F",
    "S",
    "S",
  ];

  /// Any day inside the month being shown.
  DateTime focusedDay = DateTime.now();

  /// Given by table_calendar, used by the ‹ › buttons.
  PageController? pageController;

  void changeMonth(int direction) {
    final duration = Duration(milliseconds: 300);
    if (direction < 0) {
      pageController?.previousPage(duration: duration, curve: Curves.easeOut);
    } else {
      pageController?.nextPage(duration: duration, curve: Curves.easeOut);
    }
  }

  Future<void> openDay(DateTime day) async {
    await DayViewSheet.show(context, day);
    // Events may have been deleted or products edited.
    if (mounted) setState(() {});
  }

  /// New events start today, or on the 1st if another month is shown.
  DateTime get defaultNewEventDate {
    final now = DateTime.now();
    final sameMonth =
        focusedDay.year == now.year && focusedDay.month == now.month;
    return sameMonth ? now : DateTime(focusedDay.year, focusedDay.month, 1);
  }

  // TEMPORARY (see sample_data_loader.dart).
  Future<void> loadSample() async {
    try {
      await loadSampleEvents();
    } catch (e) {
      debugPrint("Sample events not loaded: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't load the sample events")),
        );
      }
    }
    if (mounted) setState(() {});
  }

  /// The + menu: add an event (A07) or a product (A04). While there are
  /// no stored events it also offers the temporary sample events.
  Future<void> openAddMenu() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.event),
              title: Text("Add event"),
              subtitle: Text("Tournament, release or other"),
              onTap: () => Navigator.pop(context, "event"),
            ),
            ListTile(
              leading: Icon(Icons.inventory_2),
              title: Text("Add product"),
              onTap: () => Navigator.pop(context, "product"),
            ),
            if (Events.stored.isEmpty)
              ListTile(
                leading: Icon(Icons.download),
                title: Text("Load sample events"),
                subtitle: Text("Temporary, to try the app"),
                onTap: () => Navigator.pop(context, "sample"),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == "sample") {
      await loadSample();
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => choice == "event"
            ? EventEditingScreen(initialDate: defaultNewEventDate)
            : ProductEditingScreen(),
      ),
    );
    // A new event, or a product with a release date, may appear.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).colorScheme.outlineVariant;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(),
            Expanded(
              child: TableCalendar(
                firstDay: DateTime(2020, 1, 1),
                lastDay: DateTime(2035, 12, 31),
                focusedDay: focusedDay,
                headerVisible: false,
                startingDayOfWeek: StartingDayOfWeek.monday,
                availableGestures: AvailableGestures.horizontalSwipe,
                shouldFillViewport: true,
                daysOfWeekHeight: 24,
                calendarStyle: CalendarStyle(
                  outsideDaysVisible: false,
                  cellMargin: EdgeInsets.zero,
                  tableBorder: TableBorder(
                    top: BorderSide(color: dividerColor),
                    horizontalInside: BorderSide(color: dividerColor),
                  ),
                ),
                onCalendarCreated: (controller) => pageController = controller,
                onPageChanged: (day) {
                  focusedDay = day;
                  setState(() {});
                },
                onDaySelected: (selectedDay, focused) => openDay(selectedDay),
                calendarBuilders: CalendarBuilders(
                  dowBuilder: (context, day) => Center(
                    child: Text(
                      weekdayLetters[day.weekday - 1],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  defaultBuilder: (context, day, focused) =>
                      CalendarDayCell(day: day, events: eventsForDay(day)),
                  todayBuilder: (context, day, focused) => CalendarDayCell(
                    day: day,
                    events: eventsForDay(day),
                    isToday: true,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // Both tabs stay alive in the IndexedStack, so their buttons
        // can't share the default hero tag.
        heroTag: null,
        tooltip: "Add",
        onPressed: openAddMenu,
        child: Icon(Icons.add),
      ),
    );
  }

  /// Year in small text above the month name, with ‹ › to change month.
  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${focusedDay.year}",
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  monthNames[focusedDay.month - 1].toUpperCase(),
                  style: AppStyles.screenTitle,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: "Previous month",
            icon: Icon(Icons.chevron_left),
            onPressed: () => changeMonth(-1),
          ),
          IconButton(
            tooltip: "Next month",
            icon: Icon(Icons.chevron_right),
            onPressed: () => changeMonth(1),
          ),
        ],
      ),
    );
  }
}
