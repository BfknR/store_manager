import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../styles/app_styles.dart';
import '../utils/number_format.dart';

/// White card with a title, used for every block of the Stats screen.
class StatsCard extends StatelessWidget {
  const StatsCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            AppStyles.smallSeparator,
            child,
          ],
        ),
      ),
    );
  }
}

/// Revenue per point for this period (solid, stops at today) and the
/// previous period (grey dashed) on the same axis.
class RevenueLineChart extends StatelessWidget {
  const RevenueLineChart({
    super.key,
    required this.current,
    required this.previous,
    required this.lastPoint,
    required this.bottomLabel,
  });

  final List<double> current;
  final List<double> previous;

  /// Index of today's point: the solid line stops there.
  final int lastPoint;

  /// Text under point [index], or "" for none.
  final String Function(int index) bottomLabel;

  static final Color previousColor = Colors.grey.shade400;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final pointCount = current.length;
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (pointCount - 1).toDouble(),
        minY: 0,
        gridData: FlGridData(drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  // Skip the top value when it isn't a round grid step.
                  value == meta.max && value % meta.appliedInterval != 0
                      ? ""
                      : compactNumber(value),
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 24,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  bottomLabel(value.toInt()),
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (spot) => colors.inverseSurface,
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  formatMoney(spot.y),
                  TextStyle(
                    color: spot.barIndex == 0
                        ? previousColor
                        : colors.onInverseSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
        ),
        lineBarsData: [
          // Previous period first, so this period is drawn on top.
          LineChartBarData(
            spots: [
              for (var i = 0; i < previous.length && i < pointCount; i++)
                FlSpot(i.toDouble(), previous[i]),
            ],
            isCurved: true,
            preventCurveOverShooting: true,
            color: previousColor,
            barWidth: 2,
            dashArray: [6, 4],
            dotData: FlDotData(show: false),
          ),
          LineChartBarData(
            spots: [
              for (var i = 0; i <= lastPoint; i++)
                FlSpot(i.toDouble(), current[i]),
            ],
            isCurved: true,
            preventCurveOverShooting: true,
            color: colors.primary,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: colors.primary.withValues(alpha: 0.1),
            ),
          ),
        ],
      ),
    );
  }

  /// "850", "1.2k"
  static String compactNumber(double value) => value >= 1000
      ? "${(value / 1000).toStringAsFixed(1)}k"
      : "${value.round()}";
}

/// Small coloured line with a name, for chart legends.
class LegendItem extends StatelessWidget {
  const LegendItem({
    super.key,
    required this.color,
    required this.text,
    this.dashed = false,
  });

  final Color color;
  final String text;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (var i = 0; i < (dashed ? 2 : 1); i++)
              Container(
                width: dashed ? 6 : 16,
                height: 3,
                margin: EdgeInsets.only(right: dashed ? 4 : 0),
                color: color,
              ),
          ],
        ),
        AppStyles.smallSeparator,
        Text(text, style: TextStyle(fontSize: 12)),
      ],
    );
  }
}

/// One row of the top products list: name, a bar and the units.
class TopProductRow extends StatelessWidget {
  const TopProductRow({
    super.key,
    required this.name,
    required this.units,
    required this.maxUnits,
  });

  final String name;
  final int units;
  final int maxUnits;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              AppStyles.smallSeparator,
              Text("$units", style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          AppStyles.tinySeparator,
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: maxUnits == 0 ? 0 : units / maxUnits,
              minHeight: 8,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

/// Pie chart of revenue by category, with a legend beside it.
class RevenuePieChart extends StatelessWidget {
  const RevenuePieChart({super.key, required this.revenueByName});

  /// ProductCategory name → revenue, sorted from biggest to smallest.
  final Map<String, double> revenueByName;

  @override
  Widget build(BuildContext context) {
    final total = revenueByName.values.fold(0.0, (a, b) => a + b);
    final entries = revenueByName.entries.toList();
    Color colorAt(int i) =>
        AppStyles.chartColors[i % AppStyles.chartColors.length];
    return Row(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: PieChart(
            PieChartData(
              centerSpaceRadius: 28,
              sectionsSpace: 2,
              sections: [
                for (var i = 0; i < entries.length; i++)
                  PieChartSectionData(
                    value: entries[i].value,
                    color: colorAt(i),
                    radius: 40,
                    title: entries[i].value / total >= 0.08
                        ? "${(entries[i].value / total * 100).round()}%"
                        : "",
                    titleStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
        AppStyles.mediumSeparator,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < entries.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: colorAt(i)),
                      AppStyles.smallSeparator,
                      Expanded(
                        child: Text(
                          entries[i].key,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        formatMoney(entries[i].value),
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
