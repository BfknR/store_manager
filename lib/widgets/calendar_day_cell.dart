import 'package:flutter/material.dart';

import '../models/store_event.dart';
import '../styles/app_styles.dart';

/// One day in the month grid: the day number at the top, then up to
/// [maxBars] coloured event bars and "+N" when there are more.
class CalendarDayCell extends StatelessWidget {
  const CalendarDayCell({
    super.key,
    required this.day,
    required this.events,
    this.isToday = false,
  });

  final DateTime day;
  final List<StoreEvent> events;
  final bool isToday;

  static const int maxBars = 2;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hidden = events.length - maxBars;
    return Container(
      // Fill the whole cell so every day number lines up the same way.
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.fromLTRB(2, 4, 2, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: isToday
                ? BoxDecoration(color: colors.primary, shape: BoxShape.circle)
                : null,
            child: Text(
              "${day.day}",
              style: TextStyle(
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                color: isToday ? colors.onPrimary : null,
              ),
            ),
          ),
          for (final event in events.take(maxBars)) eventBar(event),
          if (hidden > 0)
            Padding(
              padding: const EdgeInsets.only(left: 2),
              child: Text(
                "+$hidden",
                style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }

  Widget eventBar(StoreEvent event) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
      decoration: BoxDecoration(
        color: AppStyles.eventColor(event.type),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        event.title,
        maxLines: 1,
        overflow: TextOverflow.clip,
        softWrap: false,
        style: TextStyle(fontSize: 9, color: Colors.white),
      ),
    );
  }
}
