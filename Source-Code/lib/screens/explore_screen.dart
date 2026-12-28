import 'package:material_ui/material_ui.dart';

import '../models/place.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/location_actions.dart';
import '../widgets/place_actions.dart';
import '../widgets/place_card.dart';
import 'place_details_screen.dart';
import 'place_form_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _sortByDistance = true;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _openForm({SafePlace? place}) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PlaceFormScreen(place: place)),
    );
  }

  Future<void> _openDetails(SafePlace place) async {
    if (place.id == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => PlaceDetailsScreen(placeId: place.id!)),
    );
  }

  Future<void> _deletePlace(AppController controller, SafePlace place) async {
    await confirmDeletePlace(context, controller, place);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);
    if (!_searchFocus.hasFocus &&
        _searchController.text != controller.searchQuery) {
      _searchController.value = TextEditingValue(
        text: controller.searchQuery,
        selection: TextSelection.collapsed(
          offset: controller.searchQuery.length,
        ),
      );
    }
    final places = controller.filteredPlaces(
      queryOverride: controller.searchQuery,
      category: controller.categoryFilter,
      sortByDistance: _sortByDistance && controller.currentLocation != null,
    );
    final hasFilters =
        controller.searchQuery.isNotEmpty || controller.categoryFilter != null;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('explore-add-place'),
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add place'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 108),
        children: [
          Text('Explore places', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'All places here are entered manually by you.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            key: const Key('explore-search-field'),
            controller: _searchController,
            focusNode: _searchFocus,
            onChanged: controller.updateSearch,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search by area, name or address',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        controller.updateSearch('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: controller.categoryFilter == null,
                  onSelected: (_) => controller.setCategoryFilter(null),
                ),
                const SizedBox(width: 8),
                for (final category in PlaceCategory.values) ...[
                  ChoiceChip(
                    avatar: Icon(category.icon, size: 16),
                    label: Text(category.label),
                    selected: controller.categoryFilter == category,
                    onSelected: (selected) => controller.setCategoryFilter(
                      selected ? category : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          _LocationCard(
            controller: controller,
            sortByDistance: _sortByDistance,
            onToggleSort: (value) => setState(() => _sortByDistance = value),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  places.length == 1
                      ? '1 place found'
                      : '${places.length} places found',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (hasFilters)
                TextButton(
                  onPressed: () {
                    _searchController.clear();
                    controller.clearFilters();
                  },
                  child: const Text('Clear filters'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (controller.places.isEmpty)
            EmptyState(
              icon: Icons.travel_explore_rounded,
              title: 'No places yet',
              message: 'Your storage is empty. Add a police booth, help desk or well-lit public place manually to start building your safety list.',
              actionLabel: 'Add first place',
              onAction: () => _openForm(),
            )
          else if (places.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No matching places',
              message:
                  'Try a different area name, place name or category filter.',
              actionLabel: 'Clear filters',
              onAction: () {
                _searchController.clear();
                controller.clearFilters();
              },
            )
          else
            for (final place in places)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PlaceCard(
                  place: place,
                  distanceKm: controller.distanceKmFor(place),
                  onTap: () => _openDetails(place),
                  trailing: PopupMenuButton<String>(
                    tooltip: 'Place options',
                    icon: const Icon(Icons.more_vert_rounded),
                    onSelected: (value) async {
                      if (value == 'edit') {
                        await _openForm(place: place);
                      } else if (value == 'delete') {
                        await _deletePlace(controller, place);
                      }
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Edit'),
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
                          title: Text('Delete'),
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

class _LocationCard extends StatelessWidget {
  const _LocationCard({
    required this.controller,
    required this.sortByDistance,
    required this.onToggleSort,
  });

  final AppController controller;
  final bool sortByDistance;
  final ValueChanged<bool> onToggleSort;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final available = controller.currentLocation != null;
    final requesting = controller.locationStatus == LocationStatus.requesting;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.purple.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.my_location_rounded,
                color: AppColors.purple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    available ? 'Location enabled' : 'Optional location',
                    style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    available
                        ? 'Distances are calculated on this device.'
                        : 'Allow GPS to sort your places by nearest.',
                    style: theme.textTheme.bodySmall,
                  ),
                  if (available) ...[
                    const SizedBox(height: 8),
                    FilterChip(
                      label: const Text('Nearest first'),
                      selected: sortByDistance,
                      onSelected: onToggleSort,
                    ),
                  ],
                ],
              ),
            ),
            if (requesting)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            else if (available)
              IconButton(
                tooltip: 'Clear location',
                onPressed: controller.clearLocation,
                icon: const Icon(Icons.location_off_outlined),
              )
            else
              TextButton(
                key: const Key('explore-use-location'),
                onPressed: () =>
                    requestLocationWithExplanation(context, controller),
                child: const Text('Use location'),
              ),
          ],
        ),
      ),
    );
  }
}
