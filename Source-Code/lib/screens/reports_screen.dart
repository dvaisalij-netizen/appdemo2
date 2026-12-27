import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../services/pdf_report_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/insight_engine.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _exporting = false;

  Future<void> _export(AppController controller) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final result = await PdfReportService.generateAndShare(
        userName: controller.userName,
        userEmail: controller.userEmail,
        data: controller.data,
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
    final data = controller.data;
    final salary = data.salary;
    final cheapest = data.cheapestCity;
    final takeHome = salary.monthlyTakeHome;
    final theme = Theme.of(context);
    final savings =
        cheapest == null ? null : takeHome - cheapest.totalExpenses;
    final savingsRate = savings != null && takeHome > 0
        ? savings / takeHome * 100
        : null;
    final snapshots = data.cities.isEmpty
        ? <CityComparisonSnapshot>[]
        : controller
            .calculateComparison(
              cities: data.cities,
              monthlyTakeHome: takeHome,
              salarySourceLabel: context.tr('currentSalary'),
            )
            .cities;
    final insights = buildFinancialInsights(
      context,
      data: data,
      city: cheapest,
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('reportsTitle'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Text(
                  context.tr('reportsSubtitle'),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: context.tr('financialSummary'),
                        icon: Icons.account_balance_wallet_rounded,
                      ),
                      _SummaryRow(
                        label: context.tr('monthlyTakeHome'),
                        value: inr(takeHome),
                      ),
                      _SummaryRow(
                        label: context.tr('annualTakeHome'),
                        value: inr(salary.annualTakeHome),
                      ),
                      _SummaryRow(
                        label: context.tr('monthlyGross'),
                        value: inr(salary.monthlyGross),
                      ),
                      _SummaryRow(
                        label: context.tr('totalDeductions'),
                        value: '-${inr(salary.monthlyDeductions)}',
                        color: AppColors.danger,
                      ),
                      if (cheapest != null && savings != null) ...[
                        const Divider(height: 22),
                        _SummaryRow(
                          label: context.tr('bestCity'),
                          value: cheapest.name,
                          color: AppColors.primary,
                        ),
                        _SummaryRow(
                          label: context.tr('monthlyExpensesLabel'),
                          value: inr(cheapest.totalExpenses),
                        ),
                        _SummaryRow(
                          label: context.tr('estimatedSavingsLabel'),
                          value: signedInr(savings),
                          color: savings >= 0
                              ? AppColors.success
                              : AppColors.danger,
                          bold: true,
                        ),
                        _SummaryRow(
                          label: context.tr('annualSavingsLabel'),
                          value: signedInr(savings * 12),
                          color: savings >= 0
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                        if (savingsRate != null)
                          _SummaryRow(
                            label: context.tr('savingsRate'),
                            value: percent(savingsRate),
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                PrimaryGradientButton(
                  label: context.tr('downloadReport'),
                  onPressed: () => _export(controller),
                  icon: Icons.picture_as_pdf_rounded,
                  loading: _exporting,
                ),
                if (data.cities.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: context.tr('comparisonCharts'),
                          subtitle: context.tr('currentSalary'),
                          icon: Icons.bar_chart_rounded,
                        ),
                        CitySummaryBarChart(snapshots: snapshots),
                        if (cheapest != null) ...[
                          const Divider(height: 30),
                          SectionHeader(
                            title: context.tr('categoryBreakdownTitle'),
                            subtitle: cheapest.name,
                            icon: Icons.pie_chart_rounded,
                          ),
                          CategoryPieChart(
                            expenses: cheapest.normalizedExpenses,
                            height: 200,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (data.offers.isNotEmpty) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: context.tr('jobOffers'),
                          icon: Icons.work_history_rounded,
                        ),
                        for (final offer in data.offers)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        offer.company,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                      Text(
                                        offer.role,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      inr(offer.monthlyTakeHome(salary)),
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.success,
                                      ),
                                    ),
                                    Text(
                                      context.tr('takeHomeEstimate'),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(fontSize: 10.5),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                SectionHeader(
                  title: context.tr('smartInsights'),
                  icon: Icons.auto_awesome_rounded,
                ),
                for (final insight in insights) ...[
                  InsightCard(insight: insight),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 4),
                Text(
                  context.tr('sampleDataNote'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.color,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
