import 'package:flutter/material.dart';

import 'food_store.dart';
import 'fooddatails_page.dart';
import 'profile_tab.dart';
import 'request_tab.dart';
import 'saved_tab.dart';
import 'search_page.dart';
import 'welcome_page.dart' show AppColors;

/// Lets any screen switch the home tab:  homeTabNotifier.value = 2;
/// 0 = Explore, 1 = Saved, 2 = Requests, 3 = Profile
final ValueNotifier<int> homeTabNotifier = ValueNotifier<int>(0);

/// Simple model for a listing. Replace with your API / Firestore model.
class FoodItem {
  final String title;
  final String vendor;
  final double distanceKm;
  final String collectBy;
  final String category;
  final String? imageAsset;

  // Details-page fields
  final String description;
  final String priceLabel;
  final String? collectionWindow;
  final String? address;
  final String? note;
  final bool availableNow;

  const FoodItem({
    required this.title,
    required this.vendor,
    required this.distanceKm,
    required this.collectBy,
    required this.category,
    this.imageAsset,
    this.description = '',
    this.priceLabel = 'Free',
    this.collectionWindow,
    this.address,
    this.note,
    this.availableNow = true,
  });

  /// Food added by the admin has no distance, so show its location instead.
  String get distanceLabel => distanceKm == 0 && address != null
      ? address!
      : '$distanceKm km away';
}

class HomePage extends StatefulWidget {
  final String userName;
  final String? avatarAsset;

  const HomePage({super.key, this.userName = 'Basil', this.avatarAsset});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabIndex = homeTabNotifier.value;
    homeTabNotifier.addListener(_onTabChanged);
    loadRequests();
  }

  void _onTabChanged() {
    if (mounted) setState(() => _tabIndex = homeTabNotifier.value);
  }

  @override
  void dispose() {
    homeTabNotifier.removeListener(_onTabChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: IndexedStack(
          index: _tabIndex,
          children: [
            ExploreTab(
              userName: widget.userName,
              avatarAsset: widget.avatarAsset,
            ),
            const SavedTab(),
            const RequestsTab(),
            ProfileTab(
              name: widget.userName,
              avatarAsset: widget.avatarAsset,
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        index: _tabIndex,
        onChanged: (i) => homeTabNotifier.value = i,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Explore tab
// ---------------------------------------------------------------------------

class ExploreTab extends StatefulWidget {
  final String userName;
  final String? avatarAsset;

  const ExploreTab({super.key, required this.userName, this.avatarAsset});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _darkGreen = Color(0xFF0F6B3A);
  static const _chipBg = Color(0xFFE3F3E9);

  static const _categories = ['All', 'Meals', 'Bakery', 'Produce'];

  // Demo data - replace with real data.
  static const _items = [
    FoodItem(
      title: 'Fresh vegetable box',
      vendor: 'Green Market',
      distanceKm: 0.8,
      collectBy: '6:00 PM',
      category: 'Vegetables',
      imageAsset: 'assets/images/vegetable_box.jpg',
      description:
      'A selection of fresh seasonal vegetables. Packed today and ready '
          'for collection.',
      collectionWindow: 'Today, 4:00 PM – 6:00 PM',
      address: 'Green Market, Main Street',
      note: 'Bring a reusable bag if possible.',
    ),
  ];

  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';

  @override
  void initState() {
    super.initState();
    adminFoodNotifier.addListener(_onAdminFoodChanged);
    loadAdminFood();
  }

  void _onAdminFoodChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    adminFoodNotifier.removeListener(_onAdminFoodChanged);
    _searchController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  List<FoodItem> get _filtered {
    return [...adminFoodNotifier.value, ..._items].where((item) {
      final matchesQuery = _query.isEmpty ||
          item.title.toLowerCase().contains(_query) ||
          item.vendor.toLowerCase().contains(_query) ||
          item.category.toLowerCase().contains(_query);
      // TODO: map chip categories (Meals / Bakery / Produce) to your data.
      return matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _filtered;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        // Header: greeting + title + avatar
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_greeting, ${widget.userName}',
                    style: const TextStyle(fontSize: 14.5, color: _textGrey),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Find good food nearby',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _Avatar(asset: widget.avatarAsset, initial: widget.userName),
          ],
        ),
        const SizedBox(height: 22),

        // Search
        TextField(
          controller: _searchController,
          readOnly: true,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SearchResultsPage()),
          ),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search meals, bakeries, groceries...',
            hintStyle:
            const TextStyle(color: Color(0xFF8A9690), fontSize: 14.5),
            prefixIcon: const Icon(Icons.search, size: 18, color: _textGrey),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: Color(0xFFDDE5E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: _darkGreen, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 18),

        // Category chips
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final label = _categories[i];
              final selected = label == _selectedCategory;
              return GestureDetector(
                onTap: () => setState(() => _selectedCategory = label),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.green : _chipBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : _darkGreen,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),

        // Section header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Available near you',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            GestureDetector(
              onTap: () {
                // TODO: open the full listing screen
              },
              child: const Row(
                children: [
                  Text(
                    'See all',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _darkGreen,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward, size: 15, color: _darkGreen),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Listings
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(
                'No food found. Try a different search.',
                style: TextStyle(color: _textGrey),
              ),
            ),
          )
        else
          for (final item in items) ...[
            FoodCard(
              item: item,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FoodDetailsPage(item: item),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
          ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets
// ---------------------------------------------------------------------------

class FoodCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback? onTap;

  const FoodCard({super.key, required this.item, this.onTap});

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _darkGreen = Color(0xFF0F6B3A);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFDDE5E0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      height: 100,
                      width: double.infinity,
                      child: item.imageAsset == null
                          ? const _ImagePlaceholder()
                          : Image.asset(
                        item.imageAsset!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                        const _ImagePlaceholder(),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: _SaveButton(item: item),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${item.vendor}  •  ${item.distanceLabel}',
                      style:
                      const TextStyle(fontSize: 13.5, color: _textGrey),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Collect by ${item.collectBy}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                          ),
                        ),
                        Text(
                          item.category.isEmpty
                              ? item.priceLabel
                              : item.category,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _darkGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round bookmark button that saves / unsaves a listing.
class _SaveButton extends StatelessWidget {
  final FoodItem item;

  const _SaveButton({required this.item});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<SavedFood>>(
      valueListenable: savedNotifier,
      builder: (context, _, __) {
        final saved = isSaved(item);
        return Material(
          color: Colors.white.withOpacity(0.92),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              final nowSaved = toggleSaved(item);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: const Color(0xFF1B2B22),
                    duration: const Duration(seconds: 2),
                    content: Text(
                      nowSaved
                          ? 'Saved ${item.title}'
                          : 'Removed ${item.title} from saved',
                    ),
                  ),
                );
            },
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Icon(
                saved ? Icons.bookmark : Icons.bookmark_border,
                size: 22,
                color: saved ? AppColors.green : const Color(0xFF1B2B22),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE3F3E9),
      child: const Center(
        child: Icon(Icons.restaurant, color: AppColors.green, size: 36),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? asset;
  final String initial;

  const _Avatar({this.asset, required this.initial});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: AppColors.green,
      alignment: Alignment.center,
      child: Text(
        initial.isEmpty ? '?' : initial[0].toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return ClipOval(
      child: SizedBox(
        width: 48,
        height: 48,
        child: asset == null
            ? fallback
            : Image.asset(
          asset!,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
        ),
      ),
    );
  }
}

class AppBottomBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onChanged;

  const AppBottomBar({super.key, required this.index, required this.onChanged});

  static const _items = [
    (Icons.explore_outlined, Icons.explore, 'Explore'),
    (Icons.bookmark_border, Icons.bookmark, 'Saved'),
    (Icons.assignment_turned_in_outlined, Icons.assignment_turned_in,
    'Requests'),
    (Icons.person_outline, Icons.person, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: Color(0xFFE3EAE5))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onChanged(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            i == index ? _items[i].$2 : _items[i].$1,
                            size: 24,
                            color: i == index
                                ? AppColors.green
                                : const Color(0xFF6B7A72),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _items[i].$3,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: i == index
                                  ? AppColors.green
                                  : const Color(0xFF6B7A72),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}