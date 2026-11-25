import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/sale.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import '../utils/number_format.dart';
import '../utils/stats_period.dart';
import '../widgets/stats_charts.dart';

/// A05 - StatsScreen: sales of the current week, month or year.
/// Fixed charts for now; the dashboard will be customizable later.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  static const List<String> weekdayLetters = [
    "M",
    "T",
    "W",
    "T",
    "F",
    "S",
    "S",
  ];

  String selectedPeriod = "Month";

  /// Revenue of each chart point of a period starting at [from].
  List<double> revenuePerPoint(
    StatsPeriod period,
    List<Sale> sales,
    DateTime from,
    int pointCount,
  ) {
    final values = List<double>.filled(pointCount, 0);
    for (final sale in sales) {
      final point = period.pointOf(sale.date, from);
      if (point >= 0 && point < pointCount) values[point] += sale.revenue;
    }
    return values;
  }

  String bottomLabel(StatsPeriod period, int index) {
    switch (period.kind) {
      case "Week":
        return weekdayLetters[index];
      case "Year":
        return monthNames[index].substring(0, 1);
      default:
        // 1, 8, 15, 22, 29
        return index % 7 == 0 ? "${index + 1}" : "";
    }
  }

  @override
  Widget build(BuildContext context) {
    final period = StatsPeriod(selectedPeriod, DateTime.now());
    final sales = salesBetween(period.start, period.end);
    final previousSales = salesBetween(period.previousStart, period.start);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            buildHeader(period),
            AppStyles.mediumSeparator,
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: [
                  for (final p in statsPeriods)
                    ButtonSegment(value: p, label: Text(p)),
                ],
                selected: {selectedPeriod},
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  selectedPeriod = selection.first;
                  setState(() {});
                },
              ),
            ),
            AppStyles.mediumSeparator,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: buildSalesCard(sales)),
                  AppStyles.smallSeparator,
                  Expanded(child: buildBestDayCard(period, sales)),
                ],
              ),
            ),
            AppStyles.smallSeparator,
            buildRevenueCard(period, sales, previousSales),
            AppStyles.smallSeparator,
            buildTopProductsCard(sales),
            AppStyles.smallSeparator,
            buildCategoriesCard(sales),
          ],
        ),
      ),
    );
  }

  /// Period in small text above "STATS", like the calendar header.
  Widget buildHeader(StatsPeriod period) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          period.label,
          style: TextStyle(
            fontSize: 16,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          "STATS",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }

  Widget buildSalesCard(List<Sale> sales) {
    final units = sales.fold(0, (sum, sale) => sum + sale.units);
    final revenue = sales.fold(0.0, (sum, sale) => sum + sale.revenue);
    final profit = sales.fold(0.0, (sum, sale) => sum + sale.profit);
    return StatsCard(
      title: "Sales",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("$units units", style: AppStyles.cardTitle),
          AppStyles.tinySeparator,
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatMoney(revenue),
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Text(
            "Profit ${formatMoney(profit)}",
            style: TextStyle(color: Colors.green.shade700),
          ),
        ],
      ),
    );
  }

  Widget buildBestDayCard(StatsPeriod period, List<Sale> sales) {
    // Revenue per date.
    final byDay = <DateTime, double>{};
    for (final sale in sales) {
      final day = DateTime(sale.date.year, sale.date.month, sale.date.day);
      byDay[day] = (byDay[day] ?? 0) + sale.revenue;
    }
    if (byDay.isEmpty) {
      return StatsCard(title: "Best day", child: Text("No sales yet"));
    }
    final best = byDay.entries.reduce((a, b) => b.value > a.value ? b : a);
    final isToday = best.key == period.today;
    return StatsCard(
      title: "Best day",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isToday ? "Today" : weekdayNames[best.key.weekday - 1],
            style: AppStyles.cardTitle,
          ),
          AppStyles.tinySeparator,
          // The year is already in the header, so just "Nov 14".
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              "${StatsPeriod.shortMonth(best.key)} ${best.key.day}",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          Text(formatMoney(best.value)),
        ],
      ),
    );
  }

  Widget buildRevenueCard(
    StatsPeriod period,
    List<Sale> sales,
    List<Sale> previousSales,
  ) {
    return StatsCard(
      title: "Revenue",
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: RevenueLineChart(
              current: revenuePerPoint(
                period,
                sales,
                period.start,
                period.pointCount,
              ),
              previous: revenuePerPoint(
                period,
                previousSales,
                period.previousStart,
                period.previousPointCount,
              ),
              lastPoint: period.todayPoint,
              bottomLabel: (index) => bottomLabel(period, index),
            ),
          ),
          AppStyles.smallSeparator,
          Wrap(
            spacing: 16,
            children: [
              LegendItem(
                color: Theme.of(context).colorScheme.primary,
                text: period.currentName,
              ),
              LegendItem(
                color: RevenueLineChart.previousColor,
                text: period.previousName,
                dashed: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildTopProductsCard(List<Sale> sales) {
    final unitsByProduct = <String, int>{};
    for (final sale in sales) {
      unitsByProduct[sale.productId] =
          (unitsByProduct[sale.productId] ?? 0) + sale.units;
    }
    final top = unitsByProduct.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final shown = top.take(5).toList();
    return StatsCard(
      title: "Top products (units)",
      child: shown.isEmpty
          ? Text("No sales yet")
          : Column(
              children: [
                for (final entry in shown)
                  TopProductRow(
                    name: productById(entry.key)?.name ?? "Deleted product",
                    units: entry.value,
                    maxUnits: shown.first.value,
                  ),
              ],
            ),
    );
  }

  Widget buildCategoriesCard(List<Sale> sales) {
    final revenueByCategory = <String, double>{};
    for (final sale in sales) {
      final categoryId = productById(sale.productId)?.categoryId;
      final name = categoryId == null
          ? "Other"
          : categoryById(categoryId)?.name ?? "Other";
      revenueByCategory[name] = (revenueByCategory[name] ?? 0) + sale.revenue;
    }
    final sorted = Map.fromEntries(
      revenueByCategory.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value)),
    );
    return StatsCard(
      title: "Revenue by category",
      child: sorted.isEmpty
          ? Text("No sales yet")
          : RevenuePieChart(revenueByName: sorted),
    );
  }
}
