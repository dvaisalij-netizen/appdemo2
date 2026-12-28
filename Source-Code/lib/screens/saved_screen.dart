import 'package:material_ui/material_ui.dart';

import '../models/place.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/place_actions.dart';
import '../widgets/place_card.dart';
import 'place_details_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openDetails(SafePlace place) async {
    if (place.id == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => PlaceDetailsScreen(placeId: place.id!)),
    );
  }

  Future<void> _removeSaved(AppController controller, SafePlace place) async {
    final ok = await controller.toggleSaved(place);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Removed "${place.name}" from saved places.'
              : (controller.actionError ?? 'Could not update saved places.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);
    final savedPlaces = controller.filteredPlaces(
      savedOnly: true,
      queryOverride: _searchController.text,
      useActiveCategory: false,
      category: null,
    );
    final totalSaved = controller.savedCount;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Saved Places', style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text(
                      totalSaved == 1
                          ? '1 bookmarked place'
                          : '$totalSaved bookmarked places',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.bookmarks_rounded, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('saved-search-field'),
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search saved places',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          if (totalSaved == 0)
            const EmptyState(
              icon: Icons.bookmark_add_outlined,
              title: 'No saved places yet',
              message: 'Open a place from Explore and tap the bookmark icon to keep it here for quick access.',
            )
          else if (savedPlaces.isEmpty)
            const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No saved places match',
              message: 'Try another place name, area or address.',
            )
          else
            for (final place in savedPlaces)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PlaceCard(
                  place: place,
                  distanceKm: controller.distanceKmFor(place),
                  onTap: () => _openDetails(place),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Saved place options',
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (value) async {
                      if (value == 'remove') {
                        await _removeSaved(controller, place);
                      } else if (value == 'delete') {
                        await confirmDeletePlace(context, controller, place);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'remove',
                        child: ListTile(
                          leading: Icon(Icons.bookmark_remove_outlined),
                          title: Text('Remove from saved'),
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
                ),
              ),
        ],
      ),
    );
  }
}
