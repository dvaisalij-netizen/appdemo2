import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class CityFormScreen extends StatefulWidget {
  const CityFormScreen({super.key, this.city});

  final CityProfile? city;

  @override
  State<CityFormScreen> createState() => _CityFormScreenState();
}

class _CityFormScreenState extends State<CityFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final Map<ExpenseCategory, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.city?.name ?? '');
    for (final category in kExpenseCategories) {
      final value = widget.city?.expenseFor(category);
      _controllers[category] = TextEditingController(
        text: value == null || value == 0
            ? ''
            : (value == value.roundToDouble()
                ? value.toStringAsFixed(0)
                : value.toString()),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double _currentTotal() {
    return kExpenseCategories.fold(0.0, (sum, category) {
      return sum + (parseAmount(_controllers[category]!.text) ?? 0);
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final expenses = <String, double>{
      for (final category in kExpenseCategories)
        category.key: parseAmount(_controllers[category]!.text) ?? 0,
    };
    final controller = AppControllerScope.of(context);
    final existing = widget.city;
    final city = existing != null
        ? existing.copyWith(
            name: _nameController.text.trim(),
            expenses: expenses,
          )
        : CityProfile(
            id: 'city_${DateTime.now().microsecondsSinceEpoch}',
            name: _nameController.text.trim(),
            expenses: expenses,
            createdAt: DateTime.now(),
          );
    controller.upsertCity(city);
    Navigator.of(context).pop('saved');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.city != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.tr(isEditing ? 'editCity' : 'addCityTitle'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  if (widget.city?.isSample == true) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            color: AppColors.warning,
                            size: 19,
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
                    const SizedBox(height: 14),
                  ],
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          controller: _nameController,
                          label: context.tr('cityName'),
                          hint: context.tr('cityNameHint'),
                          icon: Icons.location_city_rounded,
                          textInputAction: TextInputAction.next,
                          validator: (v) => requiredValidator(context, v),
                        ),
                        const SizedBox(height: 16),
                        SectionHeader(
                          title: context.tr('expenses'),
                          icon: Icons.receipt_long_rounded,
                        ),
                        for (final category in kExpenseCategories) ...[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TextFormField(
                              controller: _controllers[category],
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                labelText: categoryLabel(context, category),
                                prefixIcon: Icon(
                                  category.icon,
                                  color: category.color,
                                  size: 20,
                                ),
                                prefixText: '₹ ',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null;
                                }
                                final amount = parseAmount(value);
                                if (amount == null || amount < 0) {
                                  return context.tr('invalidNumber');
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.savingsGradient,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calculate_rounded,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.tr('totalMonthlyExpenses'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          inr(_currentTotal()),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  PrimaryGradientButton(
                    label: context.tr('save'),
                    onPressed: _save,
                    icon: Icons.check_rounded,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
