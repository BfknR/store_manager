import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/sample_data.dart';
import '../models/store_event.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import 'event_details_dialog.dart';

/// Day view: a bottom sheet over the month with every event of one day.
/// Swipe it down or tap outside to go back to the month.
class DayViewSheet extends StatefulWidget {
  const DayViewSheet({super.key, required this.day});

  final DateTime day;

  /// Completes when the sheet is closed, so the month can refresh.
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
  State<DayViewSheet> createState() => _DayViewSheetState();
}

class _DayViewSheetState extends State<DayViewSheet> {
  Future<void> openEvent(StoreEvent event) async {
    await EventDetailsDialog.show(context, event);
    // The event may have been deleted, or its product edited.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final day = widget.day;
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
                  itemBuilder: (context, index) => EventCard(
                    event: events[index],
                    onTap: () => openEvent(events[index]),
                  ),
                ),
        ),
      ],
    );
  }
}

/// One event in the day view: colour strip by type, category, title, time, type.
class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.onTap});

  final StoreEvent event;
  final VoidCallback onTap;

  String get timeText {
    if (event.allDay) return "All day";
    if (event.end == null) return formatTime(event.start);
    return "${formatTime(event.start)} - ${formatTime(event.end!)}";
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = AppStyles.eventColor(event.type);
    final category = event.categoryId == null
        ? null
        : categoryById(event.categoryId!);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                      if (category != null)
                        Text(
                          category.name,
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
                          Expanded(
                            child: Text(
                              timeText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          AppStyles.smallSeparator,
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
