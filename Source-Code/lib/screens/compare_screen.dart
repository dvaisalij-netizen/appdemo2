import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../services/pdf_report_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';
import 'city_form_screen.dart';
import 'history_screen.dart';

class CompareScreen extends StatefulWidget {
  const CompareScreen({super.key, this.onGoToCities});

  final VoidCallback? onGoToCities;

  @override
  State<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends State<CompareScreen> {
  final Set<String> _selectedIds = {};
  String _offerId = 'base';
  bool _initialized = false;
  bool _exporting = false;

  void _syncSelection(List<CityProfile> cities) {
    if (!_initialized) {
      _initialized = true;
      for (final city in cities.take(2)) {
        _selectedIds.add(city.id);
      }
    }
    _selectedIds.removeWhere((id) => !cities.any((c) => c.id == id));
    if (cities.length >= 2) {
      for (final city in cities) {
        if (_selectedIds.length >= 2) break;
        _selectedIds.add(city.id);
      }
    } else {
      _selectedIds.clear();
    }
  }

  void _openCityAdd() {
    if (widget.onGoToCities != null) {
      widget.onGoToCities!.call();
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CityFormScreen()),
      );
    }
  }

  Future<void> _exportPdf(
    AppController controller,
    List<CityProfile> selectedCities,
  ) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final reportData = UserData(
        salary: controller.data.salary,
        offers: List.of(controller.data.offers),
        cities: selectedCities,
        history: List.of(controller.data.history),
        avatarIndex: controller.data.avatarIndex,
      );
      final result = await PdfReportService.generateAndShare(
        userName: controller.userName,
        userEmail: controller.userEmail,
        data: reportData,
      );
      if (!mounted) return;
      showAppSnack(
        context,
        result.path != null
            ? context.tr('reportSaved', {'path': result.path!})
            : context.tr('reportExported'),
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnack(context, friendlyError(e), isError: true);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final cities = controller.data.cities;
    final salary = controller.data.salary;
    final theme = Theme.of(context);
    _syncSelection(cities);
    if (_offerId != 'base' &&
        !controller.data.offers.any((o) => o.id == _offerId)) {
      _offerId = 'base';
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('compareTitle'),
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr('compareSubtitle'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: context.tr('historyTitle'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              ),
              icon: const Icon(Icons.history_rounded),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (cities.length < 2)
          AppCard(
            child: EmptyState(
              icon: Icons.compare_arrows_rounded,
              title: context.tr('selectAtLeastTwo'),
              description: context.tr('noCitiesDesc'),
              actionLabel: context.tr('addCity'),
              onAction: _openCityAdd,
            ),
          )
        else
          ..._buildComparisonBody(context, controller, cities, salary, theme),
      ],
    );
  }

  List<Widget> _buildComparisonBody(
    BuildContext context,
    AppController controller,
    List<CityProfile> cities,
    SalaryProfile salary,
    ThemeData theme,
  ) {
    final selectedCities =
        cities.where((c) => _selectedIds.contains(c.id)).toList();
    final offers = controller.data.offers;

    double takeHome;
    String salaryLabel;
    if (_offerId != 'base') {
      final offer = offers.firstWhere((o) => o.id == _offerId);
      takeHome = offer.monthlyTakeHome(salary);
      salaryLabel = '${offer.company} · ${offer.role}';
    } else {
      takeHome = salary.monthlyTakeHome;
      salaryLabel = context.tr('currentSalary');
    }

    if (selectedCities.length < 2) {
      return [
        AppCard(
          child: EmptyState(
            icon: Icons.touch_app_rounded,
            title: context.tr('selectAtLeastTwo'),
            description: context.tr('compareSubtitle'),
          ),
        ),
      ];
    }

    final comparison = controller.calculateComparison(
      cities: selectedCities,
      monthlyTakeHome: takeHome,
      salarySourceLabel: salaryLabel,
    );
    final best = comparison.bestCity!;
    final isPositive = best.savingsMonthly >= 0;
    final explanation = isPositive
        ? context.tr('comparisonExplanation', {
            'salary': inr(takeHome),
            'city': best.cityName,
            'savings': inr(best.savingsMonthly),
            'percent': percent(best.savingsPercent),
          })
        : context.tr('comparisonExplanationNegative', {
            'salary': inr(takeHome),
            'city': best.cityName,
            'savings': inr(best.savingsMonthly.abs()),
          });

    return [
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('selectCities'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final city in cities)
                  FilterChip(
                    label: Text(city.name),
                    selected: _selectedIds.contains(city.id),
                    onSelected: (selected) {
                      if (!selected &&
                          _selectedIds.contains(city.id) &&
                          _selectedIds.length <= 2) {
                        showAppSnack(
                          context,
                          context.tr('selectAtLeastTwo'),
                          isError: true,
                        );
                        return;
                      }
                      setState(() {
                        if (selected) {
                          _selectedIds.add(city.id);
                        } else {
                          _selectedIds.remove(city.id);
                        }
                      });
                    },
                    selectedColor:
                        AppColors.primary.withValues(alpha: 0.16),
                    checkmarkColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _selectedIds.contains(city.id)
                          ? AppColors.primary
                          : theme.textTheme.bodyMedium?.color,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            InputDecorator(
              decoration: InputDecoration(
                labelText: context.tr('salarySource'),
                prefixIcon: const Icon(Icons.payments_outlined, size: 20),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _offerId,
                  isExpanded: true,
                  isDense: true,
                  items: [
                    DropdownMenuItem(
                      value: 'base',
                      child: Text(
                        '${context.tr('currentSalary')} · ${inr(salary.monthlyTakeHome)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final offer in offers)
                      DropdownMenuItem(
                        value: offer.id,
                        child: Text(
                          '${offer.company} · ${offer.role} · ${inr(offer.monthlyTakeHome(salary))}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _offerId = value);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      AppCard(
        color: isPositive
            ? AppColors.success.withValues(alpha: 0.1)
            : AppColors.danger.withValues(alpha: 0.08),
        border: Border.all(
          color: (isPositive ? AppColors.success : AppColors.danger)
              .withValues(alpha: 0.3),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: (isPositive ? AppColors.success : AppColors.danger)
                    .withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isPositive
                    ? Icons.verified_rounded
                    : Icons.warning_amber_rounded,
                color: isPositive ? AppColors.success : AppColors.danger,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('bestCity'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isPositive ? AppColors.success : AppColors.danger,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    explanation,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              onPressed: () {
                controller.addHistory(comparison);
                showAppSnack(context, context.tr('comparisonSaved'));
              },
              icon: const Icon(Icons.bookmark_add_outlined, size: 19),
              label: Text(
                context.tr('saveComparison'),
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _exporting
                  ? null
                  : () => _exportPdf(controller, selectedCities),
              icon: _exporting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined, size: 19),
              label: Text(
                _exporting ? context.tr('preparingReport') : context.tr('exportPdf'),
                style: const TextStyle(fontSize: 12.5),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      for (var i = 0; i < comparison.cities.length; i++) ...[
        _CityResultCard(
          snapshot: comparison.cities[i],
          rank: i + 1,
          isBest: i == 0,
          takeHome: takeHome,
        ),
        const SizedBox(height: 12),
      ],
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: context.tr('comparisonCharts'),
              icon: Icons.bar_chart_rounded,
            ),
            CategoryComparisonBarChart(cities: selectedCities),
            const Divider(height: 30),
            CitySummaryBarChart(snapshots: comparison.cities),
            const Divider(height: 30),
            SectionHeader(
              title: context.tr('categoryBreakdownTitle'),
              subtitle: best.cityName,
              icon: Icons.pie_chart_rounded,
            ),
            CategoryPieChart(expenses: best.expenses),
          ],
        ),
      ),
    ];
  }
}

class _CityResultCard extends StatelessWidget {
  const _CityResultCard({
    required this.snapshot,
    required this.rank,
    required this.isBest,
    required this.takeHome,
  });

  final CityComparisonSnapshot snapshot;
  final int rank;
  final bool isBest;
  final double takeHome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (isBest) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.savingsGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: _content(context, theme, onGradient: true),
      );
    }
    return AppCard(child: _content(context, theme, onGradient: false));
  }

  Widget _content(
    BuildContext context,
    ThemeData theme, {
    required bool onGradient,
  }) {
    final labelColor = onGradient
        ? Colors.white.withValues(alpha: 0.78)
        : theme.textTheme.bodySmall?.color;
    final valueColor = onGradient ? Colors.white : theme.colorScheme.onSurface;
    final savingsPositive = snapshot.savingsMonthly >= 0;

    Widget stat(String label, String value, {Color? color}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: labelColor),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: color ?? valueColor,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: onGradient
                    ? Colors.white.withValues(alpha: 0.2)
                    : AppColors.primary.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Text(
                '#$rank',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12.5,
                  color: onGradient ? Colors.white : AppColors.primary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                snapshot.cityName,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: onGradient ? Colors.white : null,
                ),
              ),
            ),
            if (isBest)
              BadgePill(
                label: context.tr('bestSavings'),
                color: Colors.white,
                icon: Icons.emoji_events_rounded,
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: stat(
                context.tr('monthlyExpensesLabel'),
                inr(snapshot.totalExpenses),
              ),
            ),
            Expanded(
              child: stat(
                context.tr('estimatedSavingsLabel'),
                signedInr(snapshot.savingsMonthly),
                color: onGradient
                    ? Colors.white
                    : (savingsPositive ? AppColors.success : AppColors.danger),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: stat(
                context.tr('savingsPercentLabel'),
                percent(snapshot.savingsPercent),
              ),
            ),
            Expanded(
              child: stat(
                context.tr('annualSavingsLabel'),
                signedInr(snapshot.savingsAnnual),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
