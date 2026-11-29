import 'package:flutter/material.dart';

import '../models/delivery.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'ean.dart';
import 'product_search.dart';
import 'stock_calculations.dart';

// The A08 order filter (design doc A08, "Filter"). Pure, so it can be
// tested and works the same with Firebase later.

/// Date choices for the filter, by order date.
enum DatePreset {
  allTime("All time"),
  thisMonth("This month"),
  last3Months("Last 3 months"),
  thisYear("This year"),
  custom("Custom range");

  const DatePreset(this.label);
  final String label;
}

/// What the user chose. Empty sets mean "all".
class OrderFilter {
  final String query;
  final Set<String> distributorIds;
  final DatePreset datePreset;

  /// Only used with [DatePreset.custom]; both days included.
  final DateTimeRange? customRange;
  final Set<String> statuses;
  final bool hideComplete;

  const OrderFilter({
    this.query = "",
    this.distributorIds = const {},
    this.datePreset = DatePreset.allTime,
    this.customRange,
    this.statuses = const {},
    this.hideComplete = false,
  });

  bool get isActive =>
      query.trim().isNotEmpty ||
      distributorIds.isNotEmpty ||
      datePreset != DatePreset.allTime ||
      statuses.isNotEmpty ||
      hideComplete;

  OrderFilter copyWith({
    String? query,
    Set<String>? distributorIds,
    DatePreset? datePreset,
    DateTimeRange? customRange,
    Set<String>? statuses,
    bool? hideComplete,
  }) => OrderFilter(
    query: query ?? this.query,
    distributorIds: distributorIds ?? this.distributorIds,
    datePreset: datePreset ?? this.datePreset,
    customRange: customRange ?? this.customRange,
    statuses: statuses ?? this.statuses,
    hideComplete: hideComplete ?? this.hideComplete,
  );
}

/// True when [date] falls in [preset] as seen from [today].
bool inDatePreset(
  DateTime date,
  DatePreset preset,
  DateTimeRange? customRange,
  DateTime today,
) {
  final day = DateTime(date.year, date.month, date.day);
  switch (preset) {
    case DatePreset.allTime:
      return true;
    case DatePreset.thisMonth:
      return day.year == today.year && day.month == today.month;
    case DatePreset.last3Months:
      final from = DateTime(today.year, today.month - 3, today.day);
      return !day.isBefore(from);
    case DatePreset.thisYear:
      return day.year == today.year;
    case DatePreset.custom:
      if (customRange == null) return true;
      final start = DateUtils.dateOnly(customRange.start);
      final end = DateUtils.dateOnly(customRange.end);
      return !day.isBefore(start) && !day.isAfter(end);
  }
}

/// True when [order] matches the search: every word is in the title, the
/// notes or a product name, or a product's EAN starts with the digits.
bool matchesQuery(
  Order order,
  String query,
  Product? Function(String id) productById,
) {
  if (query.trim().isEmpty) return true;
  final products = [
    for (final line in order.lines) ?productById(line.productId),
  ];
  if (products.any((p) => eanStartsWith(p.ean, query))) return true;
  final haystack = foldText(
    [order.title ?? "", order.notes ?? "", for (final p in products) p.name]
        .join(" "),
  );
  final words = queryWords(query);
  return words.isNotEmpty && words.every(haystack.contains);
}

/// The orders that pass every part of [filter].
List<Order> filterOrders(
  List<Order> orders,
  List<Delivery> deliveries,
  OrderFilter filter,
  Product? Function(String id) productById,
  DateTime today,
) {
  return [
    for (final order in orders)
      if (passes(order, deliveries, filter, productById, today)) order,
  ];
}

bool passes(
  Order order,
  List<Delivery> deliveries,
  OrderFilter filter,
  Product? Function(String id) productById,
  DateTime today,
) {
  if (filter.distributorIds.isNotEmpty &&
      !filter.distributorIds.contains(order.distributorId)) {
    return false;
  }
  if (!inDatePreset(
    order.orderDate,
    filter.datePreset,
    filter.customRange,
    today,
  )) {
    return false;
  }
  final status = orderStatus(order, deliveries);
  if (filter.statuses.isNotEmpty && !filter.statuses.contains(status)) {
    return false;
  }
  if (filter.hideComplete && status == statusComplete) return false;
  return matchesQuery(order, filter.query, productById);
}
