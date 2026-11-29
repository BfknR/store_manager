import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/events.dart';
import '../models/store_event.dart';
import '../screens/event_editing_screen.dart';
import '../screens/product_details_screen.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';

/// Event pop-up opened from the day view.
///
/// Normal events have Edit and Delete. Release events come from a product,
/// so they have "View product" instead.
class EventDetailsDialog extends StatelessWidget {
  const EventDetailsDialog({super.key, required this.event});

  final StoreEvent event;

  static const String viewProduct = "viewProduct";
  static const String edit = "edit";

  /// Shows the pop-up and, if asked, the product screen.
  /// Completes when everything is closed, so the caller can refresh.
  static Future<void> show(BuildContext context, StoreEvent event) async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => EventDetailsDialog(event: event),
    );
    if (!context.mounted) return;
    if (action == viewProduct) {
      final product = Catalog.products.where((p) => p.id == event.productId);
      if (product.isEmpty) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ProductDetailsScreen(product: product.first),
        ),
      );
    } else if (action == edit) {
      // Edit the stored event, not this day's copy, so a weekly event
      // keeps its original start date.
      final stored = storedEventById(event.id);
      if (stored == null) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EventEditingScreen(event: stored),
        ),
      );
    }
  }

  bool get isRelease => event.productId != null;

  String get timeText {
    if (event.allDay) return "All day";
    if (event.end == null) return formatTime(event.start);
    return "${formatTime(event.start)} - ${formatTime(event.end!)}";
  }

  Future<void> confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete event"),
        content: Text(
          event.repeatsWeekly
              ? "Delete ${event.title}? This removes every week it repeats."
              : "Delete ${event.title}? This can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("CANCEL"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("DELETE"),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await Events.deleteEvent(event.id);
    } catch (e) {
      debugPrint("Event not deleted: $e");
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Couldn't delete the event. Try again.")),
      );
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Event deleted")));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = AppStyles.eventColor(event.type);
    final category = event.categoryId == null
        ? null
        : categoryById(event.categoryId!);

    return AlertDialog(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (category != null)
            Text(
              category.name,
              style: TextStyle(
                fontSize: 14,
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          Text(event.title),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
          AppStyles.mediumSeparator,
          infoRow(
            Icons.event,
            "${weekdayNames[event.start.weekday - 1]}, "
            "${formatLongDate(event.start)}",
          ),
          infoRow(Icons.schedule, timeText),
          if (event.repeatsWeekly) infoRow(Icons.repeat, "Repeats weekly"),
          if (event.players != null)
            infoRow(Icons.groups, "${event.players} players"),
          // Packs needed per tournament day (players × units per player).
          for (final line in event.reserve)
            infoRow(
              Icons.inventory_2_outlined,
              event.players == null
                  ? "${line.unitsPerPlayer} × "
                        "${productById(line.productId)?.name ?? "Deleted product"}"
                        " per player"
                  : "${event.players! * line.unitsPerPlayer} × "
                        "${productById(line.productId)?.name ?? "Deleted product"}"
                        " (${line.unitsPerPlayer} per player)",
            ),
          if (event.notes != null) infoRow(Icons.notes, event.notes!),
          if (isRelease)
            infoRow(
              Icons.info_outline,
              "Edit the product to change this date.",
            ),
        ],
      ),
      actions: isRelease
          ? [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("CLOSE"),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, viewProduct),
                child: Text("VIEW PRODUCT"),
              ),
            ]
          : [
              TextButton(
                style: TextButton.styleFrom(foregroundColor: colors.error),
                onPressed: () => confirmDelete(context),
                child: Text("DELETE"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("CLOSE"),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, edit),
                child: Text("EDIT"),
              ),
            ],
    );
  }

  Widget infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          AppStyles.smallSeparator,
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
