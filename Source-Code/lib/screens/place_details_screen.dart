import 'package:material_ui/material_ui.dart';

import '../models/place.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/place_actions.dart';
import 'place_form_screen.dart';

class PlaceDetailsScreen extends StatelessWidget {
  const PlaceDetailsScreen({super.key, required this.placeId});

  final int placeId;

  Future<void> _toggleSaved(
    BuildContext context,
    AppController controller,
    SafePlace place,
  ) async {
    final wasSaved = place.isSaved;
    final ok = await controller.toggleSaved(place);
    if (!context.mounted) return;
    final message = ok
        ? (wasSaved
              ? 'Removed "${place.name}" from saved places.'
              : 'Saved "${place.name}" for quick access.')
        : (controller.actionError ?? 'Could not update saved places.');
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _edit(BuildContext context, SafePlace place) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PlaceFormScreen(place: place)),
    );
  }

  Future<void> _delete(
    BuildContext context,
    AppController controller,
    SafePlace place,
  ) async {
    final deleted = await confirmDeletePlace(context, controller, place);
    if (deleted && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _editNote(
    BuildContext context,
    AppController controller,
    SafePlace place,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _NoteEditorDialog(initialText: place.notes),
    );
    if (result == null || !context.mounted) return;

    final ok = await controller.updateNotes(place.id!, result);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Note saved on this device.'
              : (controller.actionError ?? 'Could not save your note.'),
        ),
      ),
    );
  }

  Future<void> _openMap(
    BuildContext context,
    AppController controller,
    SafePlace place,
  ) async {
    final ok = await controller.openMapFor(place);
    if (!context.mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No map app could be opened for these coordinates.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);
    final place = controller.placeById(placeId);
    if (place == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Place details')),
        body: const Center(child: Text('This place is no longer available.')),
      );
    }

    final categoryColor = place.category.color;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Place details'),
        actions: [
          IconButton(
            key: const Key('details-toggle-saved'),
            tooltip: place.isSaved ? 'Remove bookmark' : 'Save place',
            onPressed: () => _toggleSaved(context, controller, place),
            icon: Icon(
              place.isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: place.isSaved ? AppColors.pink : null,
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Place details options',
            onSelected: (value) {
              if (value == 'edit') {
                _edit(context, place);
              } else if (value == 'delete') {
                _delete(context, controller, place);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Edit place'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.danger,
                  ),
                  title: Text('Delete place'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  categoryColor,
                  Color.lerp(categoryColor, AppColors.purple, 0.55) ??
                      AppColors.purple,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: categoryColor.withValues(alpha: 0.24),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        place.category.icon,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        place.category.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  place.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  place.area,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.location_on_outlined,
                    label: 'Address',
                    value: place.address,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.map_outlined,
                    label: 'Area / locality',
                    value: place.area,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.schedule_rounded,
                    label: 'Opening hours',
                    value: place.openingHours,
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.gps_fixed_rounded,
                    label: 'Coordinates',
                    value: place.hasCoordinates
                        ? '${place.latitude!.toStringAsFixed(5)}, ${place.longitude!.toStringAsFixed(5)}'
                        : 'Not added',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (place.hasCoordinates)
            PrimaryGradientButton(
              key: const Key('details-open-map'),
              label: 'Navigate with map',
              icon: Icons.navigation_rounded,
              onPressed: () => _openMap(context, controller, place),
              gradient: const LinearGradient(
                colors: [AppColors.navy, AppColors.purple],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.map_outlined,
                      color: theme.textTheme.bodySmall?.color,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Add coordinates by editing this place to enable map navigation and distance sorting.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Personal note',
            subtitle: 'Stored only on this device',
            trailing: TextButton.icon(
              key: const Key('details-edit-note'),
              onPressed: () => _editNote(context, controller, place),
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: const Text('Edit'),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: place.notes.trim().isEmpty
                  ? Row(
                      children: [
                        Icon(
                          Icons.sticky_note_2_outlined,
                          color: theme.textTheme.bodySmall?.color,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'No note yet. Add a reminder about access, lighting or timing.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    )
                  : SizedBox(
                      width: double.infinity,
                      child: SelectableText(
                        place.notes,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  key: const Key('details-edit-place'),
                  onPressed: () => _edit(context, place),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const FlexibleButtonContent(
                    icon: Icons.edit_outlined,
                    label: 'Edit',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  key: const Key('details-delete-place'),
                  onPressed: () => _delete(context, controller, place),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const FlexibleButtonContent(
                    icon: Icons.delete_outline_rounded,
                    label: 'Delete',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoteEditorDialog extends StatefulWidget {
  const _NoteEditorDialog({required this.initialText});

  final String initialText;

  @override
  State<_NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<_NoteEditorDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Personal note'),
      content: TextField(
        key: const Key('note-field'),
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        maxLength: 500,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Add something you want to remember about this place',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('note-save-button'),
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save note'),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.purple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 20, color: AppColors.purple),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
              ),
              const SizedBox(height: 2),
              Text(value, style: theme.textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
