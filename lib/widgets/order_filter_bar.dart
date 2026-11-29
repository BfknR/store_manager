import 'package:flutter/material.dart';

import '../data/purchases.dart';
import '../utils/date_format.dart';
import '../utils/order_filter.dart';
import '../utils/stock_calculations.dart';

/// Search box and filter chips above the A08 order list (design doc A08,
/// "Filter"). The screen keeps the [filter] and the [searchController];
/// every change comes back through [onChanged].
class OrderFilterBar extends StatelessWidget {
  const OrderFilterBar({
    super.key,
    required this.filter,
    required this.searchController,
    required this.onChanged,
  });

  final OrderFilter filter;
  final TextEditingController searchController;
  final ValueChanged<OrderFilter> onChanged;

  static const statuses = [statusPending, statusPartial, statusComplete];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: searchController,
            autocorrect: false,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            decoration: InputDecoration(
              hintText: "Search products, titles or notes",
              prefixIcon: Icon(Icons.search),
              suffixIcon: filter.query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: "Clear search",
                      icon: Icon(Icons.close),
                      onPressed: () {
                        searchController.clear();
                        onChanged(filter.copyWith(query: ""));
                      },
                    ),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (text) => onChanged(filter.copyWith(query: text)),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Row(
            children: [
              filterChip(
                context,
                label: distributorLabel(),
                active: filter.distributorIds.isNotEmpty,
                onTap: () => pickDistributors(context),
                onClear: () => onChanged(filter.copyWith(distributorIds: {})),
              ),
              filterChip(
                context,
                label: dateLabel(),
                active: filter.datePreset != DatePreset.allTime,
                onTap: () => pickDate(context),
                onClear: () =>
                    onChanged(filter.copyWith(datePreset: DatePreset.allTime)),
              ),
              filterChip(
                context,
                label: filter.statuses.isEmpty
                    ? "Status"
                    : [
                        for (final s in statuses)
                          if (filter.statuses.contains(s)) s,
                      ].join(", "),
                active: filter.statuses.isNotEmpty,
                onTap: () => pickStatuses(context),
                onClear: () => onChanged(filter.copyWith(statuses: {})),
              ),
              filterChip(
                context,
                label: "Hide complete",
                active: filter.hideComplete,
                showArrow: false,
                onTap: () => onChanged(
                  filter.copyWith(hideComplete: !filter.hideComplete),
                ),
                onClear: () => onChanged(filter.copyWith(hideComplete: false)),
              ),
              if (filter.isActive)
                TextButton(
                  onPressed: () {
                    searchController.clear();
                    onChanged(OrderFilter());
                  },
                  child: Text("Clear"),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Outlined when off; navy with a ✕ when on.
  Widget filterChip(
    BuildContext context, {
    required String label,
    required bool active,
    required VoidCallback onTap,
    required VoidCallback onClear,
    bool showArrow = true,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InputChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label),
            if (!active && showArrow) Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
        selected: active,
        showCheckmark: false,
        backgroundColor: Colors.transparent,
        selectedColor: colors.primary,
        labelStyle: TextStyle(
          color: active ? colors.onPrimary : colors.primary,
        ),
        deleteIconColor: colors.onPrimary,
        onPressed: () {
          // Otherwise the search box takes the focus back (and the
          // keyboard) when the sheet closes.
          FocusScope.of(context).unfocus();
          onTap();
        },
        onDeleted: active ? onClear : null,
      ),
    );
  }

  String distributorLabel() {
    final ids = filter.distributorIds;
    if (ids.isEmpty) return "Distributor";
    if (ids.length == 1) return distributorById(ids.first)?.name ?? "1 distributor";
    return "${ids.length} distributors";
  }

  String dateLabel() {
    final range = filter.customRange;
    return switch (filter.datePreset) {
      DatePreset.allTime => "Date",
      DatePreset.custom when range != null =>
        "${formatShortDate(range.start)} – ${formatShortDate(range.end)}",
      final preset => preset.label,
    };
  }

  // ---------- Sheets ----------

  Future<void> pickDistributors(BuildContext context) async {
    final options = [...Purchases.distributors]
      ..sort((a, b) => a.name.compareTo(b.name));
    final chosen = await showChecklist(
      context,
      title: "Distributors",
      options: {for (final d in options) d.id: d.name},
      selected: filter.distributorIds,
    );
    if (chosen != null) onChanged(filter.copyWith(distributorIds: chosen));
  }

  Future<void> pickStatuses(BuildContext context) async {
    final chosen = await showChecklist(
      context,
      title: "Status",
      options: {for (final s in statuses) s: s},
      selected: filter.statuses,
    );
    if (chosen != null) onChanged(filter.copyWith(statuses: chosen));
  }

  /// Ticks for several choices, with a Done button. Null if dismissed.
  Future<Set<String>?> showChecklist(
    BuildContext context, {
    required String title,
    required Map<String, String> options,
    required Set<String> selected,
  }) {
    var picked = {...selected};
    return showModalBottomSheet<Set<String>>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final entry in options.entries)
                      CheckboxListTile(
                        title: Text(entry.value),
                        value: picked.contains(entry.key),
                        onChanged: (value) {
                          picked = value == true
                              ? {...picked, entry.key}
                              : ({...picked}..remove(entry.key));
                          setSheetState(() {});
                        },
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () {
                        picked = {};
                        setSheetState(() {});
                      },
                      child: Text("NONE"),
                    ),
                    Spacer(),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, picked),
                      child: Text("DONE"),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> pickDate(BuildContext context) async {
    final preset = await showModalBottomSheet<DatePreset>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: RadioGroup<DatePreset>(
          groupValue: filter.datePreset,
          onChanged: (value) => Navigator.pop(context, value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final preset in DatePreset.values)
                RadioListTile<DatePreset>(
                  value: preset,
                  title: Text(preset.label),
                ),
            ],
          ),
        ),
      ),
    );
    if (preset == null || !context.mounted) return;
    if (preset != DatePreset.custom) {
      onChanged(filter.copyWith(datePreset: preset));
      return;
    }
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: filter.customRange,
    );
    if (range == null) return;
    onChanged(
      filter.copyWith(datePreset: DatePreset.custom, customRange: range),
    );
  }
}
