import 'package:flutter/material.dart';

import '../models/evacuation_models.dart';
import '../state/app_state.dart';

/// Evacuation plans screen supporting fire, earthquake, and gas leak plans.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  EmergencyType? _filter;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final plans = _filter == null
        ? state.plans
        : state.plans.where((p) => p.emergencyType == _filter).toList();

    return Scaffold(
      key: const Key('plans_screen'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final type in EmergencyType.values)
                FilterChip(
                  label: Text(type.label),
                  selected: _filter == type,
                  onSelected: (_) => setState(() => _filter = type),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (plans.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No evacuation plans for this filter.')),
              ),
            )
          else
            for (final plan in plans)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chip(label: Text(plan.emergencyType.label)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              plan.buildingName,
                              style: Theme.of(context).textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete plan',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => state.deletePlan(plan.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Primary Route: ${plan.primaryRoute}'),
                      const SizedBox(height: 4),
                      Text('Alternative Route: ${plan.alternativeRoute}'),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            plan.isApproved ? 'Approved' : 'Pending Review',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: plan.isApproved
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                          TextButton(
                            onPressed: () => state.togglePlanApproval(plan.id),
                            child: Text(
                              plan.isApproved ? 'Revoke Approval' : 'Approve',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('create_plan_fab'),
        heroTag: 'create_plan_fab',
        onPressed: state.buildings.isEmpty
            ? null
            : () => _showCreatePlanDialog(context, state),
        icon: const Icon(Icons.add),
        label: const Text('New Plan'),
      ),
    );
  }

  Future<void> _showCreatePlanDialog(
    BuildContext context,
    AppState state,
  ) async {
    final primaryCtrl = TextEditingController();
    final altCtrl = TextEditingController();
    var selectedType = EmergencyType.fire;
    var selectedBuildingId = state.buildings.first.id;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Create Evacuation Plan'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: selectedBuildingId,
                    decoration: const InputDecoration(labelText: 'Building'),
                    items: state.buildings
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.id,
                            child: Text(b.name),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedBuildingId = value);
                      }
                    },
                  ),
                  DropdownButtonFormField<EmergencyType>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Emergency'),
                    items: EmergencyType.values
                        .map(
                          (t) => DropdownMenuItem(
                            value: t,
                            child: Text(t.label),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selectedType = value);
                      }
                    },
                  ),
                  TextField(
                    controller: primaryCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Primary Route',
                    ),
                  ),
                  TextField(
                    controller: altCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alternative Route',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (primaryCtrl.text.trim().isEmpty) return;
                    state.addPlan(
                      buildingId: selectedBuildingId,
                      emergencyType: selectedType,
                      primaryRoute: primaryCtrl.text,
                      alternativeRoute: altCtrl.text.isEmpty
                          ? 'Use nearest verified staircase'
                          : altCtrl.text,
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Save Plan'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
