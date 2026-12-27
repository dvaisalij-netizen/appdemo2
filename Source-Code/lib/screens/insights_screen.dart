import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/insight_engine.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key, this.initialCityId});

  final String? initialCityId;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  String? _selectedCityId;

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final cities = controller.data.cities;
    if (_selectedCityId != null &&
        !cities.any((c) => c.id == _selectedCityId)) {
      _selectedCityId = null;
    }
    final selectedCity = cities.where((c) => c.id == _selectedCityId).firstOrNull ??
        controller.data.cheapestCity;
    final insights = buildFinancialInsights(
      context,
      data: controller.data,
      city: selectedCity,
    );
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('insights'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Text(
                  context.tr('smartInsights'),
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('reportsSubtitle'),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                if (cities.isNotEmpty) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (cities.length > 1) ...[
                          InputDecorator(
                            decoration: InputDecoration(
                              labelText: context.tr('citiesTitle'),
                              prefixIcon: const Icon(
                                Icons.location_city_rounded,
                                size: 20,
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedCity?.id ?? cities.first.id,
                                isExpanded: true,
                                isDense: true,
                                items: [
                                  for (final city in cities)
                                    DropdownMenuItem(
                                      value: city.id,
                                      child: Text(
                                        city.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => _selectedCityId = value);
                                  }
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (selectedCity != null) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      selectedCity.name,
                                      style: theme.textTheme.titleLarge,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${context.tr('monthlyExpensesLabel')}: ${inr(selectedCity.totalExpenses)}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              if (selectedCity.isSample)
                                BadgePill(
                                  label: context.tr('sampleEstimate'),
                                  color: AppColors.warning,
                                  icon: Icons.info_outline_rounded,
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          CategoryPieChart(
                            expenses: selectedCity.normalizedExpenses,
                            height: 200,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                for (final insight in insights) ...[
                  InsightCard(insight: insight),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
