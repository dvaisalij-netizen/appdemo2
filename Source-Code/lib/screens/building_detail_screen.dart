import 'package:flutter/material.dart';

import '../models/evacuation_models.dart';
import '../state/app_state.dart';

/// Displays a single building's profile, floors, and actions.
class BuildingDetailScreen extends StatelessWidget {
  const BuildingDetailScreen({super.key, required this.buildingId});

  final String buildingId;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final idx = state.buildings.indexWhere((b) => b.id == buildingId);
    if (idx == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Building Not Found')),
        body: const Center(child: Text('This building was deleted.')),
      );
    }

    final building = state.buildings[idx];
    return Scaffold(
      key: const Key('building_detail_screen'),
      appBar: AppBar(
        title: Text(building.name),
        actions: [
          IconButton(
            tooltip: 'Edit building',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _showEditDialog(context, state, building),
          ),
          IconButton(
            tooltip: 'Delete building',
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              state.deleteBuilding(building.id);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    building.category,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    building.address,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${building.floors.length} floors · ${building.totalMarkers} safety markers',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Floors',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              FilledButton.icon(
                onPressed: () => _showAddFloorDialog(context, state, building),
                icon: const Icon(Icons.add),
                label: const Text('Add Floor'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final floor in building.floors)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(child: Text('${floor.levelNumber}')),
                title: Text(floor.name),
                subtitle: Text('${floor.markers.length} safety markers'),
                trailing: TextButton(
                  onPressed: () {
                    state.selectBuildingForMap(building.id, floorId: floor.id);
                    state.setTabIndex(2);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Open Map'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showEditDialog(
    BuildContext context,
    AppState state,
    Building building,
  ) async {
    final nameCtrl = TextEditingController(text: building.name);
    final categoryCtrl = TextEditingController(text: building.category);
    final addressCtrl = TextEditingController(text: building.address);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Building'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Building Name'),
              ),
              TextField(
                controller: categoryCtrl,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(labelText: 'Address'),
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
                if (nameCtrl.text.trim().isEmpty) return;
                state.updateBuilding(
                  id: building.id,
                  name: nameCtrl.text,
                  category: categoryCtrl.text,
                  address: addressCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddFloorDialog(
    BuildContext context,
    AppState state,
    Building building,
  ) async {
    final nameCtrl = TextEditingController();
    final levelCtrl = TextEditingController(
      text: '${building.floors.length}',
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Add Floor'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Floor Name (e.g. Second Floor)',
                ),
              ),
              TextField(
                controller: levelCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Level Number'),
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
                if (nameCtrl.text.trim().isEmpty) return;
                state.addFloor(
                  buildingId: building.id,
                  name: nameCtrl.text,
                  levelNumber: int.tryParse(levelCtrl.text) ?? 0,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }
}
