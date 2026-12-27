import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class FinancialInsight {
  const FinancialInsight({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;
}

String _categoryTipKey(ExpenseCategory category) {
  switch (category) {
    case ExpenseCategory.accommodation:
      return 'tipAccommodation';
    case ExpenseCategory.food:
      return 'tipFood';
    case ExpenseCategory.transportation:
      return 'tipTransportation';
    case ExpenseCategory.electricity:
      return 'tipElectricity';
    case ExpenseCategory.internet:
      return 'tipInternet';
    case ExpenseCategory.entertainment:
      return 'tipEntertainment';
  }
}

String categoryTip(BuildContext context, ExpenseCategory category) =>
    context.tr(_categoryTipKey(category));

List<FinancialInsight> buildFinancialInsights(
  BuildContext context, {
  required UserData data,
  CityProfile? city,
}) {
  final insights = <FinancialInsight>[];
  final target = city ?? data.cheapestCity;
  final salary = data.salary;

  if (target == null) {
    insights.add(
      FinancialInsight(
        icon: Icons.lightbulb_outline_rounded,
        color: AppColors.primary,
        title: context.tr('insightNoDataTitle'),
        description: context.tr('insightNoDataDesc'),
      ),
    );
    if (data.offers.isNotEmpty) {
      insights.add(
        FinancialInsight(
          icon: Icons.compare_arrows_rounded,
          color: AppColors.cyan,
          title: context.tr('insightOffersTitle'),
          description: context.tr('insightOffersDesc', {
            'count': '${data.offers.length}',
          }),
        ),
      );
    }
    return insights;
  }

  final total = target.totalExpenses;
  if (total > 0) {
    final top = ExpenseCategory.values.reduce(
      (a, b) => target.expenseFor(a) >= target.expenseFor(b) ? a : b,
    );
    final share = target.expenseFor(top) / total * 100;
    insights.add(
      FinancialInsight(
        icon: top.icon,
        color: top.color,
        title: context.tr('insightTopExpenseTitle', {
          'category': categoryLabel(context, top),
        }),
        description: context.tr('insightTopExpenseDesc', {
          'category': categoryLabel(context, top),
          'percent': percent(share),
          'city': target.name,
          'tip': categoryTip(context, top),
        }),
      ),
    );
  }

  final savings = salary.monthlyTakeHome - total;
  final rate = salary.monthlyTakeHome > 0
      ? savings / salary.monthlyTakeHome * 100
      : 0.0;
  if (savings < 0) {
    insights.add(
      FinancialInsight(
        icon: Icons.warning_amber_rounded,
        color: AppColors.danger,
        title: context.tr('insightNegativeTitle', {'city': target.name}),
        description: context.tr('insightNegativeDesc', {
          'amount': inr(savings.abs()),
          'city': target.name,
        }),
      ),
    );
  } else if (rate < 20) {
    insights.add(
      FinancialInsight(
        icon: Icons.savings_outlined,
        color: AppColors.warning,
        title: context.tr('insightLowSavingsTitle'),
        description: context.tr('insightLowSavingsDesc', {
          'percent': percent(rate),
          'city': target.name,
        }),
      ),
    );
  } else {
    insights.add(
      FinancialInsight(
        icon: Icons.verified_rounded,
        color: AppColors.success,
        title: context.tr('insightGoodSavingsTitle'),
        description: context.tr('insightGoodSavingsDesc', {
          'amount': inr(savings),
          'percent': percent(rate),
          'city': target.name,
        }),
      ),
    );
  }

  if (data.offers.isNotEmpty) {
    insights.add(
      FinancialInsight(
        icon: Icons.compare_arrows_rounded,
        color: AppColors.cyan,
        title: context.tr('insightOffersTitle'),
        description: context.tr('insightOffersDesc', {
          'count': '${data.offers.length}',
        }),
      ),
    );
  }
  return insights;
}

class InsightCard extends StatelessWidget {
  const InsightCard({super.key, required this.insight});

  final FinancialInsight insight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: insight.color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(insight.icon, color: insight.color, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(
                  insight.description,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
