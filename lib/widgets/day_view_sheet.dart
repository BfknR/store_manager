import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/store_event.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';

/// Day view: a bottom sheet over the month with every event of one day.
/// Swipe it down or tap outside to go back to the month.
class DayViewSheet extends StatelessWidget {
  const DayViewSheet({super.key, required this.day});

  final DateTime day;

  static Future<void> show(BuildContext context, DateTime day) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: DayViewSheet(day: day),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final events = eventsForDay(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                weekdayNames[day.weekday - 1],
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                formatLongDate(day),
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        Expanded(
          child: events.isEmpty
              ? Center(child: Text("No events this day"))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: events.length,
                  separatorBuilder: (context, index) =>
                      AppStyles.smallSeparator,
                  itemBuilder: (context, index) =>
                      EventCard(event: events[index]),
                ),
        ),
      ],
    );
  }
}

/// One event in the day view: colour strip by type, game, title, time, type.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event});

  final StoreEvent event;

  String get timeText {
    if (event.allDay) return "All day";
    if (event.end == null) return formatTime(event.start);
    return "${formatTime(event.start)} - ${formatTime(event.end!)}";
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = AppStyles.eventColor(event.type);
    final game = event.gameId == null ? null : gameById(event.gameId!);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Step 11b (event pop-up) is not built yet.
        onTap: () => ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Event details coming soon"))),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (game != null)
                        Text(
                          game.name,
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      Text(event.title, style: AppStyles.cardTitle),
                      AppStyles.tinySeparator,
                      Row(
                        children: [
                          Icon(
                            Icons.schedule,
                            size: 16,
                            color: colors.onSurfaceVariant,
                          ),
                          AppStyles.tinySeparator,
                          Text(timeText),
                          Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              event.type.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
