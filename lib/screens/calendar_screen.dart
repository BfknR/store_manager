import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../data/sample_data.dart';
import '../widgets/calendar_day_cell.dart';

/// A01 - CalendarScreen: month view of events and product releases.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  static const List<String> monthNames = [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
  ];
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

  // Step 12 (add menu) is not built yet.
  void showComingSoon(String what) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("$what coming soon")));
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
                // Step 11 (day view) is not built yet.
                onDaySelected: (selectedDay, focused) =>
                    showComingSoon("Day view"),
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
        tooltip: "Add",
        onPressed: () => showComingSoon("Adding events and products"),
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
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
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
