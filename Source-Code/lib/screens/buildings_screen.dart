import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'building_detail_screen.dart';

/// Building management screen with add, view, edit, and delete support.
class BuildingsScreen extends StatelessWidget {
  const BuildingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final buildings = state.buildings;

    return Scaffold(
      key: const Key('buildings_screen'),
      body: buildings.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.apartment_outlined, size: 48),
                  const SizedBox(height: 8),
                  const Text('No buildings added yet'),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _showAddBuildingDialog(context, state),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Building'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: buildings.length,
              itemBuilder: (context, index) {
                final building = buildings[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.apartment)),
                    title: Text(building.name),
                    subtitle: Text(
                      '${building.category} · ${building.floors.length} floors · '
                      '${building.verifiedExits} exits',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              BuildingDetailScreen(buildingId: building.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_building_fab'),
        heroTag: 'add_building_fab',
        onPressed: () => _showAddBuildingDialog(context, state),
        icon: const Icon(Icons.add),
        label: const Text('Add Building'),
      ),
    );
  }

  Future<void> _showAddBuildingDialog(
    BuildContext context,
    AppState state,
  ) async {
    final nameCtrl = TextEditingController();
    final categoryCtrl = TextEditingController(text: 'Office');
    final addressCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('New Building'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('building_name_field'),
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
              key: const Key('save_building_button'),
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                state.addBuilding(
                  name: nameCtrl.text,
                  category: categoryCtrl.text.isEmpty
                      ? 'General'
                      : categoryCtrl.text,
                  address: addressCtrl.text.isEmpty
                      ? 'Address pending'
                      : addressCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }
}
