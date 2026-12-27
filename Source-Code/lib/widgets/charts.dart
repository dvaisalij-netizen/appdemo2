import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common_widgets.dart';

class CategoryPieChart extends StatelessWidget {
  const CategoryPieChart({
    super.key,
    required this.expenses,
    this.height = 210,
    this.showLegend = true,
  });

  final Map<String, double> expenses;
  final double height;
  final bool showLegend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = expenses.values.fold(0.0, (sum, v) => sum + v);
    if (total <= 0) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            context.tr('noCitiesDesc'),
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final sections = <PieChartSectionData>[];
    for (final category in kExpenseCategories) {
      final value = expenses[category.key] ?? 0;
      if (value <= 0) continue;
      final pct = value / total * 100;
      sections.add(
        PieChartSectionData(
          value: value,
          color: categoryColor(category),
          radius: 22,
          title: pct >= 8 ? '${pct.toStringAsFixed(0)}%' : '',
          titleStyle: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    final chart = SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 2,
              centerSpaceRadius: height * 0.27,
              startDegreeOffset: -90,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr('totalMonthlyExpenses'),
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
              ),
              const SizedBox(height: 2),
              Text(
                inr(total),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (!showLegend) return chart;

    return Column(
      children: [
        chart,
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final category in kExpenseCategories)
              if ((expenses[category.key] ?? 0) > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: categoryColor(category),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${categoryLabel(context, category)} '
                      '${inr(expenses[category.key] ?? 0)}',
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                    ),
                  ],
                ),
          ],
        ),
      ],
    );
  }
}

class CategoryComparisonBarChart extends StatelessWidget {
  const CategoryComparisonBarChart({
    super.key,
    required this.cities,
    this.height = 270,
  });

  final List<CityProfile> cities;
  final double height;

  static const List<Color> _cityColors = [
    Color(0xFF4F46E5),
    Color(0xFFEC4899),
    Color(0xFF0EA5E9),
    Color(0xFF10B981),
    Color(0xFFF59E0B),
    Color(0xFF7C3AED),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (cities.isEmpty) return const SizedBox.shrink();
    var maxValue = 0.0;
    for (final city in cities) {
      for (final category in kExpenseCategories) {
        maxValue = math.max(maxValue, city.expenseFor(category));
      }
    }
    final yMax = maxValue <= 0 ? 1000.0 : (maxValue * 1.2);
    final isTamil = (AppControllerScope.maybeOf(context)?.languageCode ?? 'en') == 'ta';
    final shortLabels = isTamil
        ? const ['வீடு', 'உணவு', 'பயணம்', 'மின்சா.', 'நெட்', 'கேளி']
        : const ['Rent', 'Food', 'Travel', 'Power', 'Net', 'Fun'];
    final rodWidth = cities.length <= 2 ? 12.0 : (cities.length == 3 ? 8.0 : 6.0);

    return Column(
      children: [
        SizedBox(
          height: height,
          child: BarChart(
            BarChartData(
              maxY: yMax,
              minY: 0,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: yMax / 4,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: theme.dividerColor.withValues(alpha: 0.5),
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 46,
                    interval: yMax / 4,
                    getTitlesWidget: (value, meta) => Text(
                      compactInr(value),
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 9.5),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= shortLabels.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          shortLabels[index],
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 9.5,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => const Color(0xFF111827),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final city = cities[rodIndex];
                    final category = kExpenseCategories[group.x];
                    return BarTooltipItem(
                      '${city.name}\n${categoryLabel(context, category)}\n${inr(rod.toY)}',
                      const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < kExpenseCategories.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: [
                      for (var c = 0; c < cities.length; c++)
                        BarChartRodData(
                          toY: cities[c].expenseFor(kExpenseCategories[i]),
                          color: _cityColors[c % _cityColors.length],
                          width: rodWidth,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          alignment: WrapAlignment.center,
          children: [
            for (var c = 0; c < cities.length; c++)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _cityColors[c % _cityColors.length],
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    cities[c].name,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class CitySummaryBarChart extends StatelessWidget {
  const CitySummaryBarChart({
    super.key,
    required this.snapshots,
    this.height = 250,
  });

  final List<CityComparisonSnapshot> snapshots;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (snapshots.isEmpty) return const SizedBox.shrink();
    var maxValue = 0.0;
    for (final s in snapshots) {
      maxValue = math.max(maxValue, s.totalExpenses);
      maxValue = math.max(maxValue, math.max(0, s.savingsMonthly));
    }
    final yMax = maxValue <= 0 ? 1000.0 : maxValue * 1.2;
    return Column(
      children: [
        SizedBox(
          height: height,
          child: BarChart(
            BarChartData(
              maxY: yMax,
              minY: 0,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: yMax / 4,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: theme.dividerColor.withValues(alpha: 0.5),
                  strokeWidth: 1,
                ),
              ),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 46,
                    interval: yMax / 4,
                    getTitlesWidget: (value, meta) => Text(
                      compactInr(value),
                      style: theme.textTheme.bodySmall?.copyWith(fontSize: 9.5),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= snapshots.length) {
                        return const SizedBox.shrink();
                      }
                      final name = snapshots[index].cityName;
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          name.length > 8 ? '${name.substring(0, 8)}…' : name,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => const Color(0xFF111827),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final s = snapshots[group.x];
                    final label = rodIndex == 0
                        ? context.tr('monthlyExpensesLabel')
                        : context.tr('estimatedSavingsLabel');
                    return BarTooltipItem(
                      '${s.cityName}\n$label\n${inr(rod.toY)}',
                      const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < snapshots.length; i++)
                  BarChartGroupData(
                    x: i,
                    barsSpace: 5,
                    barRods: [
                      BarChartRodData(
                        toY: snapshots[i].totalExpenses,
                        color: const Color(0xFFF59E0B),
                        width: 13,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                      BarChartRodData(
                        toY: math.max(0, snapshots[i].savingsMonthly),
                        color: AppColors.success,
                        width: 13,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 16,
          alignment: WrapAlignment.center,
          children: [
            _legend(context, const Color(0xFFF59E0B), context.tr('monthlyExpensesLabel')),
            _legend(context, AppColors.success, context.tr('estimatedSavingsLabel')),
          ],
        ),
      ],
    );
  }

  Widget _legend(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
