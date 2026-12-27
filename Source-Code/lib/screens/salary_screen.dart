import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class SalaryScreen extends StatefulWidget {
  const SalaryScreen({super.key});

  @override
  State<SalaryScreen> createState() => _SalaryScreenState();
}

class _SalaryScreenState extends State<SalaryScreen> {
  final _grossController = TextEditingController();
  final _taxController = TextEditingController();
  final _pfController = TextEditingController();
  final _otherController = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final salary = AppControllerScope.of(context).data.salary;
      _grossController.text = _formatNumber(salary.monthlyGross);
      _taxController.text = _formatNumber(salary.taxPercent);
      _pfController.text = _formatNumber(salary.pfPercent);
      _otherController.text = _formatNumber(salary.otherMonthlyDeductions);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _grossController.dispose();
    _taxController.dispose();
    _pfController.dispose();
    _otherController.dispose();
    super.dispose();
  }

  String _formatNumber(double value) {
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toString();
  }

  void _onSalaryChanged() {
    final controller = AppControllerScope.of(context);
    final current = controller.data.salary;
    final gross = parseAmount(_grossController.text);
    final tax = parseAmount(_taxController.text);
    final pf = parseAmount(_pfController.text);
    final other = parseAmount(_otherController.text);
    controller.updateSalary(
      current.copyWith(
        monthlyGross: gross != null && gross >= 0 ? gross : current.monthlyGross,
        taxPercent:
            tax != null && tax >= 0 && tax <= 100 ? tax : current.taxPercent,
        pfPercent: pf != null && pf >= 0 && pf <= 100 ? pf : current.pfPercent,
        otherMonthlyDeductions: other != null && other >= 0
            ? other
            : current.otherMonthlyDeductions,
      ),
    );
  }

  Future<void> _openOfferSheet({JobOffer? offer}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _OfferFormSheet(offer: offer),
    );
    if (saved == true && mounted) {
      showAppSnack(context, context.tr('offerSaved'));
    }
  }

  Future<void> _deleteOffer(JobOffer offer) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.tr('delete'),
      message: '${offer.company} · ${offer.role}',
      destructive: true,
    );
    if (confirmed && mounted) {
      AppControllerScope.of(context).deleteOffer(offer.id);
      showAppSnack(context, context.tr('offerDeleted'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final salary = controller.data.salary;
    final offers = controller.data.offers;
    final bestCity = controller.data.cheapestCity;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('salaryTitle')),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                Text(
                  context.tr('salarySubtitle'),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: context.tr('monthlyGross'),
                        icon: Icons.payments_rounded,
                      ),
                      AppTextField(
                        controller: _grossController,
                        label: context.tr('monthlyGross'),
                        icon: Icons.currency_rupee_rounded,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _onSalaryChanged(),
                        suffixIcon: const Padding(
                          padding: EdgeInsets.only(right: 12),
                          child: Icon(Icons.edit_outlined, size: 18),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: (MediaQuery.sizeOf(context).width > 560)
                                ? 245
                                : double.infinity,
                            child: AppTextField(
                              controller: _taxController,
                              label: context.tr('taxPercent'),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              onChanged: (_) => _onSalaryChanged(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: (MediaQuery.sizeOf(context).width > 560)
                                ? 245
                                : double.infinity,
                            child: AppTextField(
                              controller: _pfController,
                              label: context.tr('pfPercent'),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              onChanged: (_) => _onSalaryChanged(),
                            ),
                          ),
                          SizedBox(
                            width: (MediaQuery.sizeOf(context).width > 560)
                                ? 245
                                : double.infinity,
                            child: AppTextField(
                              controller: _otherController,
                              label: context.tr('otherDeductions'),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.]'),
                                ),
                              ],
                              onChanged: (_) => _onSalaryChanged(),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeader(
                        title: context.tr('financialSummary'),
                        icon: Icons.calculate_rounded,
                      ),
                      _BreakdownRow(
                        label: context.tr('monthlyGross'),
                        value: inr(salary.monthlyGross),
                      ),
                      _BreakdownRow(
                        label:
                            '${context.tr('tax')} (${percent(salary.taxPercent, decimals: 1)})',
                        value: '-${inr(salary.monthlyTax)}',
                        color: AppColors.danger,
                      ),
                      _BreakdownRow(
                        label:
                            '${context.tr('pf')} (${percent(salary.pfPercent, decimals: 1)})',
                        value: '-${inr(salary.monthlyPf)}',
                        color: AppColors.danger,
                      ),
                      _BreakdownRow(
                        label: context.tr('otherDeductions'),
                        value: '-${inr(salary.otherMonthlyDeductions)}',
                        color: AppColors.danger,
                      ),
                      const Divider(height: 22),
                      _BreakdownRow(
                        label: context.tr('takeHomeMonthly'),
                        value: inr(salary.monthlyTakeHome),
                        bold: true,
                        color: AppColors.primary,
                      ),
                      _BreakdownRow(
                        label: context.tr('annualGross'),
                        value: inr(salary.annualGross),
                      ),
                      _BreakdownRow(
                        label: context.tr('annualTakeHome'),
                        value: inr(salary.annualTakeHome),
                        bold: true,
                        color: AppColors.success,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SectionHeader(
                  title: context.tr('jobOffers'),
                  icon: Icons.work_history_rounded,
                  actionLabel: context.tr('addOffer'),
                  onAction: () => _openOfferSheet(),
                ),
                if (offers.isEmpty)
                  AppCard(
                    child: EmptyState(
                      icon: Icons.business_center_outlined,
                      title: context.tr('noOffers'),
                      description: context.tr('noOffersDesc'),
                      actionLabel: context.tr('addOffer'),
                      onAction: () => _openOfferSheet(),
                    ),
                  )
                else ...[
                  Text(
                    context.tr('offersCompare'),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 218,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: offers.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final offer = offers[index];
                        final takeHome = offer.monthlyTakeHome(salary);
                        final annual = offer.annualTakeHome(salary);
                        final savingCaption = bestCity == null
                            ? null
                            : inr(takeHome - bestCity.totalExpenses);
                        return SizedBox(
                          width: 236,
                          child: AppCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.business_center_rounded,
                                        size: 17,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const Spacer(),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(99),
                                      onTap: () => _openOfferSheet(offer: offer),
                                      child: const Padding(
                                        padding: EdgeInsets.all(5),
                                        child: Icon(
                                          Icons.edit_outlined,
                                          size: 17,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(99),
                                      onTap: () => _deleteOffer(offer),
                                      child: const Padding(
                                        padding: EdgeInsets.all(5),
                                        child: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 17,
                                          color: AppColors.danger,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  offer.company,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  offer.role,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  inr(offer.monthlySalary),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  context.tr('monthlyGross'),
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(fontSize: 10.5),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      context.tr('takeHomeEstimate'),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    Text(
                                      inr(takeHome),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      context.tr('annual'),
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    Text(
                                      inr(annual),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                if (savingCaption != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    '${context.tr('estimatedSavingsLabel')}: $savingCaption',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: (takeHome -
                                                  bestCity!.totalExpenses) >=
                                              0
                                          ? AppColors.success
                                          : AppColors.danger,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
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

class _OfferFormSheet extends StatefulWidget {
  const _OfferFormSheet({this.offer});

  final JobOffer? offer;

  @override
  State<_OfferFormSheet> createState() => _OfferFormSheetState();
}

class _OfferFormSheetState extends State<_OfferFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _company;
  late final TextEditingController _role;
  late final TextEditingController _salary;

  @override
  void initState() {
    super.initState();
    _company = TextEditingController(text: widget.offer?.company ?? '');
    _role = TextEditingController(text: widget.offer?.role ?? '');
    _salary = TextEditingController(
      text: widget.offer == null
          ? ''
          : widget.offer!.monthlySalary.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _company.dispose();
    _role.dispose();
    _salary.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final controller = AppControllerScope.of(context);
    final salary = parseAmount(_salary.text) ?? 0;
    final existing = widget.offer;
    final offer = existing != null
        ? existing.copyWith(
            company: _company.text.trim(),
            role: _role.text.trim(),
            monthlySalary: salary,
          )
        : JobOffer(
            id: 'offer_${DateTime.now().microsecondsSinceEpoch}',
            company: _company.text.trim(),
            role: _role.text.trim(),
            monthlySalary: salary,
            createdAt: DateTime.now(),
          );
    controller.upsertOffer(offer);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottomInset),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.dividerColor,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  context.tr(
                    widget.offer == null ? 'addOffer' : 'editOffer',
                  ),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _company,
                  label: context.tr('company'),
                  icon: Icons.business_rounded,
                  textInputAction: TextInputAction.next,
                  validator: (v) => requiredValidator(context, v),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _role,
                  label: context.tr('role'),
                  icon: Icons.badge_outlined,
                  textInputAction: TextInputAction.next,
                  validator: (v) => requiredValidator(context, v),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _salary,
                  label: context.tr('monthlySalary'),
                  icon: Icons.currency_rupee_rounded,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    final amount = parseAmount(value);
                    if (amount == null || amount <= 0) {
                      return context.tr('invalidNumber');
                    }
                    return null;
                  },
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
    );
  }
}
