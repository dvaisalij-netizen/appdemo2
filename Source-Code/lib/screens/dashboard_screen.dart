import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/insight_engine.dart';
import '../widgets/charts.dart';
import '../widgets/common_widgets.dart';
import 'city_form_screen.dart';
import 'history_screen.dart';
import 'insights_screen.dart';
import 'reports_screen.dart';
import 'salary_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  Future<void> _openAddCity(BuildContext context) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CityFormScreen()),
    );
    if (result == 'saved' && context.mounted) {
      showAppSnack(context, context.tr('citySaved'));
    }
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final data = controller.data;
    final theme = Theme.of(context);
    final salary = data.salary;
    final takeHome = salary.monthlyTakeHome;
    final cheapest = data.cheapestCity;
    final savings =
        cheapest == null ? null : takeHome - cheapest.totalExpenses;
    final savingsRate =
        savings != null && takeHome > 0 ? savings / takeHome * 100 : null;
    final insights = buildFinancialInsights(
      context,
      data: data,
      city: cheapest,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Row(
          children: [
            AppAvatar(index: data.avatarIndex, size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('helloUser', {'name': controller.userName}),
                    style: theme.textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr('dashboardSubtitle'),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: context.tr('profileTitle'),
              onPressed: () => onSelectTab(3),
              icon: const Icon(Icons.person_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GradientHeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.tr('monthlyTakeHome'),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.auto_graph_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  inr(takeHome),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${context.tr('annualTakeHome')}: ${inr(salary.annualTakeHome)}',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 14),
              if (cheapest != null && savings != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('monthlyExpenses'),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  inr(cheapest.totalExpenses),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  context.tr('estimatedSavings'),
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  signedInr(savings),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: Colors.white70,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              context.tr('basedOnCity', {'city': cheapest.name}),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_city_rounded,
                        color: Colors.white70,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          context.tr('addCityToSeeSavings'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final spacing = 10.0;
            final columns = isWide ? 4 : 2;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: width,
                  child: StatCard(
                    icon: Icons.savings_rounded,
                    label: context.tr('annualSavings'),
                    value: savings == null
                        ? '—'
                        : signedInr(savings * 12),
                    color: AppColors.success,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: StatCard(
                    icon: Icons.percent_rounded,
                    label: context.tr('savingsRate'),
                    value: savingsRate == null ? '—' : percent(savingsRate),
                    color: AppColors.purple,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: StatCard(
                    icon: Icons.location_city_rounded,
                    label: context.tr('citiesTracked'),
                    value: '${data.cities.length}',
                    color: AppColors.blue,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: StatCard(
                    icon: Icons.work_rounded,
                    label: context.tr('jobOffers'),
                    value: '${data.offers.length}',
                    color: AppColors.cyan,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        SectionHeader(
          title: context.tr('quickActions'),
          icon: Icons.grid_view_rounded,
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 700;
            final spacing = 10.0;
            final columns = isWide ? 6 : 3;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            final tiles = [
              QuickActionTile(
                icon: Icons.payments_rounded,
                label: context.tr('salaryOffers'),
                color: AppColors.primary,
                onTap: () => _push(context, const SalaryScreen()),
              ),
              QuickActionTile(
                icon: Icons.add_location_alt_rounded,
                label: context.tr('addCity'),
                color: AppColors.purple,
                onTap: () => _openAddCity(context),
              ),
              QuickActionTile(
                icon: Icons.compare_arrows_rounded,
                label: context.tr('compareCities'),
                color: AppColors.cyan,
                onTap: () => onSelectTab(2),
              ),
              QuickActionTile(
                icon: Icons.picture_as_pdf_rounded,
                label: context.tr('reportsPdf'),
                color: AppColors.blue,
                onTap: () => _push(context, const ReportsScreen()),
              ),
              QuickActionTile(
                icon: Icons.history_rounded,
                label: context.tr('history'),
                color: AppColors.success,
                onTap: () => _push(context, const HistoryScreen()),
              ),
              QuickActionTile(
                icon: Icons.auto_awesome_rounded,
                label: context.tr('insights'),
                color: AppColors.warning,
                onTap: () => _push(context, const InsightsScreen()),
              ),
            ];
            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final tile in tiles)
                  SizedBox(width: width, child: tile),
              ],
            );
          },
        ),
        if (cheapest != null && savings != null) ...[
          const SizedBox(height: 20),
          SectionHeader(
            title: context.tr('bestCity'),
            actionLabel: context.tr('compareCities'),
            onAction: () => onSelectTab(2),
          ),
          AppCard(
            onTap: () => onSelectTab(2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        cheapest.name,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    if (cheapest.isSample)
                      BadgePill(
                        label: context.tr('estimateBadge'),
                        color: AppColors.warning,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InlineStat(
                        label: context.tr('monthlyExpensesLabel'),
                        value: inr(cheapest.totalExpenses),
                      ),
                    ),
                    Expanded(
                      child: InlineStat(
                        label: context.tr('estimatedSavingsLabel'),
                        value: signedInr(savings),
                        valueColor: savings >= 0
                            ? AppColors.success
                            : AppColors.danger,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    value: takeHome > 0
                        ? (cheapest.totalExpenses / takeHome).clamp(0.0, 1.0)
                        : 0,
                    backgroundColor: theme.colorScheme.primary
                        .withValues(alpha: 0.12),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        SectionHeader(
          title: context.tr('offersPreview'),
          actionLabel: data.offers.isEmpty ? null : context.tr('viewAll'),
          onAction: data.offers.isEmpty
              ? null
              : () => _push(context, const SalaryScreen()),
        ),
        if (data.offers.isEmpty)
          AppCard(
            onTap: () => _push(context, const SalaryScreen()),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.business_center_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('noOffers'),
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        context.tr('noOffersDesc'),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          )
        else
          AppCard(
            child: Column(
              children: [
                for (var i = 0;
                    i < data.offers.length && i < 2;
                    i++) ...[
                  if (i > 0) const Divider(height: 18),
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: const Icon(
                          Icons.business_center_rounded,
                          color: AppColors.primary,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              data.offers[i].company,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              data.offers[i].role,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            inr(data.offers[i].monthlyTakeHome(salary)),
                            style: theme.textTheme.bodyMedium?.copyWith(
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
                ],
              ],
            ),
          ),
        if (cheapest != null) ...[
          const SizedBox(height: 20),
          SectionHeader(
            title: context.tr('categoryBreakdownTitle'),
            subtitle: cheapest.name,
            icon: Icons.pie_chart_rounded,
          ),
          AppCard(
            child: CategoryPieChart(
              expenses: cheapest.normalizedExpenses,
              height: 190,
            ),
          ),
        ],
        const SizedBox(height: 20),
        SectionHeader(
          title: context.tr('smartInsights'),
          actionLabel: context.tr('viewAll'),
          onAction: () => _push(context, const InsightsScreen()),
        ),
        for (final insight in insights.take(2)) ...[
          InsightCard(insight: insight),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
