import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../services/pdf_report_service.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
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

  Future<void> _clearAll(AppController controller) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.tr('historyCleared'),
      message: context.tr('deleteConfirm'),
      destructive: true,
    );
    if (confirmed && mounted) {
      controller.clearHistory();
      showAppSnack(context, context.tr('historyCleared'));
    }
  }

  Future<void> _deleteOne(AppController controller, ComparisonRecord record) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.tr('deleteHistoryItem'),
      message: '${record.cities.map((c) => c.cityName).join(' vs ')} · ${formatDate(record.createdAt)}',
    );
    if (confirmed && mounted) {
      controller.deleteHistory(record.id);
      showAppSnack(context, context.tr('historyDeleted'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final history = controller.data.history;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('historyTitle')),
        actions: [
          if (history.isNotEmpty)
            IconButton(
              tooltip: context.tr('clearAllData'),
              onPressed: () => _clearAll(controller),
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: history.isEmpty
                ? EmptyState(
                    icon: Icons.history_rounded,
                    title: context.tr('noHistory'),
                    description: context.tr('noHistoryDesc'),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.tr('historySubtitle'),
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: _exporting
                                ? null
                                : () => _export(controller),
                            icon: _exporting
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.picture_as_pdf_outlined,
                                    size: 18,
                                  ),
                            label: Text(context.tr('exportPdf')),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (final record in history) ...[
                        _HistoryCard(
                          record: record,
                          onDelete: () => _deleteOne(controller, record),
                          onExport: _exporting
                              ? null
                              : () => _export(controller),
                        ),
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

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.record,
    required this.onDelete,
    this.onExport,
  });

  final ComparisonRecord record;
  final VoidCallback onDelete;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final best = record.bestCity;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.salarySourceLabel,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatDate(record.createdAt)} · ${context.tr('monthlyTakeHome')}: ${inr(record.monthlyTakeHome)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (best != null)
                BadgePill(
                  label: best.cityName,
                  color: AppColors.success,
                  icon: Icons.emoji_events_rounded,
                ),
            ],
          ),
          const SizedBox(height: 12),
          for (final snapshot in record.cities)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            snapshot.cityName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            '${context.tr('monthlyExpensesLabel')}: ${inr(snapshot.totalExpenses)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          signedInr(snapshot.savingsMonthly),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: snapshot.savingsMonthly >= 0
                                ? AppColors.success
                                : AppColors.danger,
                          ),
                        ),
                        Text(
                          '${context.tr('estimatedSavingsLabel')} · ${percent(snapshot.savingsPercent)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (onExport != null)
                TextButton.icon(
                  onPressed: onExport,
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                  label: Text(context.tr('exportPdf')),
                ),
              TextButton.icon(
                onPressed: onDelete,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 17),
                label: Text(context.tr('delete')),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
