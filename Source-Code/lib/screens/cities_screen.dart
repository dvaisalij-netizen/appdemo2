import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../models/sample_cities.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import 'city_form_screen.dart';

class CitiesScreen extends StatelessWidget {
  const CitiesScreen({super.key});

  Future<void> _openCityForm(BuildContext context, {CityProfile? city}) async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => CityFormScreen(city: city)),
    );
    if (!context.mounted) return;
    if (result == 'saved') {
      showAppSnack(context, context.tr('citySaved'));
    }
  }

  Future<void> _deleteCity(BuildContext context, CityProfile city) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.tr('deleteCityTitle'),
      message: context.tr('deleteCityMessage', {'city': city.name}),
    );
    if (confirmed && context.mounted) {
      AppControllerScope.of(context).deleteCity(city.id);
      showAppSnack(context, context.tr('cityDeleted'));
    }
  }

  Future<void> _openSamples(BuildContext context) async {
    final added = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SampleCitiesSheet(
        existingNames: AppControllerScope.of(context)
            .data
            .cities
            .map((c) => c.name.trim().toLowerCase())
            .toSet(),
      ),
    );
    if (added != null && added > 0 && context.mounted) {
      showAppSnack(context, '${context.tr('templateAdded')} ($added)');
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final cities = controller.data.cities;
    final theme = Theme.of(context);
    final hasSamples = cities.any((c) => c.isSample);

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
                    context.tr('citiesTitle'),
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.tr('citiesSubtitle'),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: context.tr('addSampleCities'),
              onPressed: () => _openSamples(context),
              icon: const Icon(Icons.auto_awesome_rounded),
            ),
            const SizedBox(width: 6),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 46),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              onPressed: () => _openCityForm(context),
              icon: const Icon(Icons.add_rounded, size: 19),
              label: Text(
                context.tr('addCity'),
                style: const TextStyle(fontSize: 12.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (hasSamples) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.warning.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.warning,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('sampleBanner'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (cities.isEmpty)
          AppCard(
            child: Column(
              children: [
                EmptyState(
                  icon: Icons.location_city_outlined,
                  title: context.tr('noCities'),
                  description: context.tr('noCitiesDesc'),
                  actionLabel: context.tr('addCity'),
                  onAction: () => _openCityForm(context),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 46),
                    ),
                    onPressed: () => _openSamples(context),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: Text(context.tr('addSampleCities')),
                  ),
                ),
              ],
            ),
          )
        else
          ...cities.map(
            (city) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CityCard(
                city: city,
                onEdit: () => _openCityForm(context, city: city),
                onDelete: () => _deleteCity(context, city),
              ),
            ),
          ),
      ],
    );
  }
}

class _CityCard extends StatelessWidget {
  const _CityCard({
    required this.city,
    required this.onEdit,
    required this.onDelete,
  });

  final CityProfile city;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.location_city_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            city.name,
                            style: theme.textTheme.titleMedium,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (city.isSample) ...[
                          const SizedBox(width: 8),
                          BadgePill(
                            label: context.tr('sampleEstimate'),
                            color: AppColors.warning,
                            icon: Icons.edit_location_alt_outlined,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${context.tr('monthlyExpensesLabel')}: ${inr(city.totalExpenses)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.more_vert_rounded),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit_outlined, size: 18),
                        const SizedBox(width: 8),
                        Text(ctx.tr('edit')),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: AppColors.danger,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          ctx.tr('delete'),
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in kExpenseCategories)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    color: category.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(category.icon, size: 13, color: category.color),
                      const SizedBox(width: 4),
                      Text(
                        '${categoryLabel(context, category)}: ${inr(city.expenseFor(category))}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SampleCitiesSheet extends StatefulWidget {
  const _SampleCitiesSheet({required this.existingNames});

  final Set<String> existingNames;

  @override
  State<_SampleCitiesSheet> createState() => _SampleCitiesSheetState();
}

class _SampleCitiesSheetState extends State<_SampleCitiesSheet> {
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    for (final template in kSampleCityTemplates) {
      if (!widget.existingNames.contains(template.name.toLowerCase())) {
        _selected.add(template.name);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;
    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('sampleCitiesTitle'),
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(
              context.tr('sampleCitiesDesc'),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 10),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: kSampleCityTemplates.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final template = kSampleCityTemplates[index];
                  final exists =
                      widget.existingNames.contains(template.name.toLowerCase());
                  final selected = _selected.contains(template.name);
                  return AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    borderRadius: 16,
                    child: CheckboxListTile(
                      value: exists ? true : selected,
                      onChanged: exists
                          ? null
                          : (value) {
                              setState(() {
                                if (value == true) {
                                  _selected.add(template.name);
                                } else {
                                  _selected.remove(template.name);
                                }
                              });
                            },
                      controlAffinity: ListTileControlAffinity.trailing,
                      contentPadding: EdgeInsets.zero,
                      title: Row(
                        children: [
                          Text(
                            template.name,
                            style: theme.textTheme.titleMedium,
                          ),
                          if (exists) ...[
                            const SizedBox(width: 8),
                            BadgePill(
                              label: context.tr('alreadyAdded'),
                              color: AppColors.success,
                            ),
                          ],
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${context.tr('sampleEstimate')} · ${inr(template.total)} / ${context.tr('month').toLowerCase()}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            PrimaryGradientButton(
              label:
                  '${context.tr('addSelected')} (${_selected.length})',
              icon: Icons.add_rounded,
              onPressed: _selected.isEmpty
                  ? null
                  : () {
                      final selectedTemplates = kSampleCityTemplates
                          .where((t) => _selected.contains(t.name))
                          .toList();
                      final added = AppControllerScope.of(context)
                          .addTemplateCities(selectedTemplates);
                      Navigator.of(context).pop(added);
                    },
            ),
          ],
        ),
      ),
    );
  }
}
