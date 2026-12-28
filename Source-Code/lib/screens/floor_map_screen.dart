import 'package:flutter/material.dart';

import '../models/evacuation_models.dart';
import '../state/app_state.dart';

/// Interactive floor map displaying emergency exits, staircases, and equipment.
class FloorMapScreen extends StatelessWidget {
  const FloorMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final building = state.selectedBuilding;
    final floor = state.selectedFloor;

    if (building == null || floor == null) {
      return const Center(
        key: Key('floor_map_screen'),
        child: Text('Add a building and floor to view the interactive map.'),
      );
    }

    return Scaffold(
      key: const Key('floor_map_screen'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: building.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Building',
                    border: OutlineInputBorder(),
                  ),
                  items: state.buildings
                      .map(
                        (b) => DropdownMenuItem(
                          value: b.id,
                          child: Text(b.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    if (id != null) state.selectBuildingForMap(id);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: floor.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Floor',
                    border: OutlineInputBorder(),
                  ),
                  items: building.floors
                      .map(
                        (f) => DropdownMenuItem(
                          value: f.id,
                          child: Text(f.name, overflow: TextOverflow.ellipsis),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    if (id != null) state.selectFloorForMap(id);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AspectRatio(
            aspectRatio: 4 / 3,
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      CustomPaint(
                        size: Size(constraints.maxWidth, constraints.maxHeight),
                        painter: _FloorGridPainter(
                          lineColor: Theme.of(context).dividerColor,
                        ),
                      ),
                      for (final marker in floor.markers)
                        Positioned(
                          left: (marker.xPercent * constraints.maxWidth) - 18,
                          top: (marker.yPercent * constraints.maxHeight) - 18,
                          child: Tooltip(
                            message: '${marker.type.label}: ${marker.label}',
                            child: InkWell(
                              onTap: () => _showMarkerDetails(
                                context,
                                state,
                                building.id,
                                floor.id,
                                marker,
                              ),
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: marker.type.color,
                                foregroundColor: Colors.white,
                                child: Icon(marker.type.icon, size: 18),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Floor Markers (${floor.markers.length})',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          for (final marker in floor.markers)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: marker.type.color,
                  foregroundColor: Colors.white,
                  child: Icon(marker.type.icon, size: 18),
                ),
                title: Text(marker.label),
                subtitle: Text(marker.type.label),
                trailing: IconButton(
                  tooltip: 'Remove marker',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => state.removeMarker(
                    buildingId: building.id,
                    floorId: floor.id,
                    markerId: marker.id,
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add_marker_fab'),
        heroTag: 'add_marker_fab',
        onPressed: () =>
            _showAddMarkerDialog(context, state, building.id, floor.id),
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Add Marker'),
      ),
    );
  }

  Future<void> _showMarkerDetails(
    BuildContext context,
    AppState state,
    String buildingId,
    String floorId,
    SafetyMarker marker,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(marker.label),
          content: Text(
            'Category: ${marker.type.label}\n'
            'Verified: ${marker.isVerified ? "Yes" : "No"}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                state.removeMarker(
                  buildingId: buildingId,
                  floorId: floorId,
                  markerId: marker.id,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Delete'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddMarkerDialog(
    BuildContext context,
    AppState state,
    String buildingId,
    String floorId,
  ) async {
    final labelCtrl = TextEditingController();
    var selectedType = SafetyMarkerType.emergencyExit;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add Safety Marker'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<SafetyMarkerType>(
                    initialValue: selectedType,
                    decoration: const InputDecoration(labelText: 'Marker Type'),
                    items: SafetyMarkerType.values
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
                    controller: labelCtrl,
                    decoration: const InputDecoration(labelText: 'Marker Label'),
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
                    if (labelCtrl.text.trim().isEmpty) return;
                    state.addMarker(
                      buildingId: buildingId,
                      floorId: floorId,
                      type: selectedType,
                      label: labelCtrl.text,
                      xPercent: 0.5,
                      yPercent: 0.5,
                    );
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _FloorGridPainter extends CustomPainter {
  const _FloorGridPainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = lineColor.withValues(alpha: 0.35)
      ..strokeWidth = 1;

    for (var i = 1; i < 6; i++) {
      final x = (size.width / 6) * i;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      final y = (size.height / 6) * i;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final roomPaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(
      Rect.fromLTWH(16, 16, size.width - 32, size.height - 32),
      roomPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _FloorGridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}
