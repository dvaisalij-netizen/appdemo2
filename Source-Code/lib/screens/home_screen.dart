import 'package:material_ui/material_ui.dart';

import '../models/place.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/emergency_actions.dart';
import '../widgets/place_card.dart';
import '../widgets/safe_mate_logo.dart';
import 'emergency_screen.dart';
import 'place_details_screen.dart';
import 'place_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigateTab});

  final ValueChanged<int> onNavigateTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch(AppController controller) {
    controller.updateSearch(_searchController.text.trim());
    FocusScope.of(context).unfocus();
    widget.onNavigateTab(1);
  }

  void _openCategory(AppController controller, PlaceCategory category) {
    _searchController.clear();
    controller.updateSearch('');
    controller.setCategoryFilter(category);
    widget.onNavigateTab(1);
  }

  Future<void> _openAddPlace() async {
    await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const PlaceFormScreen()));
  }

  Future<void> _openDetails(SafePlace place) async {
    if (place.id == null) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => PlaceDetailsScreen(placeId: place.id!)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final theme = Theme.of(context);
    final recentPlaces = controller.places.take(3).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
        children: [
          Row(
            children: [
              const Expanded(child: SafeMateBrand(logoSize: 46)),
              IconButton.filledTonal(
                tooltip: 'Emergency information',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const EmergencyScreen()),
                  );
                },
                icon: const Icon(Icons.health_and_safety_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Find a safe place,\nright when you need it.',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Search your saved places by area or add a new safety spot manually.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          TextField(
            key: const Key('home-search-field'),
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _submitSearch(controller),
            decoration: InputDecoration(
              hintText: 'Search area, place or category',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                tooltip: 'Search',
                onPressed: () => _submitSearch(controller),
                icon: const Icon(Icons.arrow_forward_rounded),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _EmergencyCard(
            onInfo: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const EmergencyScreen()),
              );
            },
            onCall: () => confirmAndCall(
              context: context,
              controller: controller,
              number: '112',
              label: 'all-in-one emergency services',
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Nearby categories',
            subtitle: 'Browse the kinds of safe places you have added',
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 600;
              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: wide ? 1.35 : 0.72,
                children: [
                  for (final category in PlaceCategory.values)
                    _CategoryTile(
                      category: category,
                      count: controller.places
                          .where((place) => place.category == category)
                          .length,
                      onTap: () => _openCategory(controller, category),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Your places',
            subtitle: controller.places.isEmpty
                ? 'Nothing stored yet'
                : '${controller.places.length} saved on this device',
            trailing: TextButton.icon(
              onPressed: _openAddPlace,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add place'),
            ),
          ),
          const SizedBox(height: 10),
          if (recentPlaces.isEmpty)
            Card(
              child: EmptyState(
                icon: Icons.add_location_alt_rounded,
                title: 'No places yet',
                message: 'Add a police booth, help desk or well-lit public place you trust. Everything starts empty and is stored only on this device.',
                actionLabel: 'Add first place',
                onAction: _openAddPlace,
              ),
            )
          else
            for (final place in recentPlaces)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: PlaceCard(
                  place: place,
                  distanceKm: controller.distanceKmFor(place),
                  onTap: () => _openDetails(place),
                  trailing: const Icon(Icons.chevron_right_rounded),
                ),
              ),
        ],
      ),
    );
  }
}

class _EmergencyCard extends StatelessWidget {
  const _EmergencyCard({required this.onInfo, required this.onCall});

  final VoidCallback onInfo;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.pinkGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.pink.withValues(alpha: 0.25),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.emergency_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency access',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Call 112 with a confirmation first, or open safety guidance.',
                      style: TextStyle(
                        color: Color(0xFFFFE4F1),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const Key('home-call-112'),
                  onPressed: onCall,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.navy,
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const FlexibleButtonContent(
                    icon: Icons.call_rounded,
                    label: 'Call 112',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onInfo,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const FlexibleButtonContent(
                    icon: Icons.menu_book_rounded,
                    label: 'Info',
                    iconSize: 17,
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

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.count,
    required this.onTap,
  });

  final PlaceCategory category;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: dark
                      ? category.color.withValues(alpha: 0.32)
                      : category.softColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  category.icon,
                  color: dark ? Colors.white : category.color,
                  size: 25,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                category.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(fontSize: 12.5),
              ),
              const SizedBox(height: 5),
              Text(
                count == 1 ? '1 place' : '$count places',
                style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
