import 'package:flutter/material.dart';
import 'package:flutter/material.dart';

import 'fooddatails_page.dart';
import 'home_page.dart' show FoodItem, homeTabNotifier;
import 'welcome_page.dart' show AppColors;

/// A listing the user has bookmarked. Replace with your backend model.
class SavedFood {
  final FoodItem item;

  /// false = the listing has been reserved (no longer available).
  final bool available;

  /// true = reserved by / for this user (shows the green RESERVED chip).
  final bool requested;

  const SavedFood({
    required this.item,
    this.available = true,
    this.requested = false,
  });
}

/// In-memory store so other screens can save / unsave listings.
/// Swap this for your state management / backend later.
final ValueNotifier<List<SavedFood>> savedNotifier =
ValueNotifier<List<SavedFood>>(const [
  SavedFood(
    item: FoodItem(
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
    available: true,
    requested: true,
  ),
  SavedFood(
    item: FoodItem(
      title: 'Bakery surprise bag',
      vendor: 'Golden Bakery',
      distanceKm: 1.2,
      collectBy: '7:30 PM',
      category: 'Bakery',
    ),
    available: false,
    requested: true,
  ),
]);

void saveFood(SavedFood food) {
  savedNotifier.value = [food, ...savedNotifier.value];
}

void unsaveFood(SavedFood food) {
  savedNotifier.value =
      savedNotifier.value.where((f) => f != food).toList();
}

bool _sameListing(FoodItem a, FoodItem b) =>
    a.title == b.title && a.vendor == b.vendor;

/// Is this listing in the saved list?
bool isSaved(FoodItem item) =>
    savedNotifier.value.any((f) => _sameListing(f.item, item));

/// Saves the listing if it isn't saved yet, otherwise removes it.
/// Returns true if the listing is saved afterwards.
bool toggleSaved(FoodItem item) {
  if (isSaved(item)) {
    savedNotifier.value = savedNotifier.value
        .where((f) => !_sameListing(f.item, item))
        .toList();
    return false;
  }
  saveFood(SavedFood(item: item));
  return true;
}

// ---------------------------------------------------------------------------

class SavedTab extends StatefulWidget {
  const SavedTab({super.key});

  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> {
  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _darkGreen = Color(0xFF0F6B3A);

  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _remove(SavedFood food) {
    final list = savedNotifier.value;
    final index = list.indexOf(food);
    unsaveFood(food);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFF1B2B22),
          content: Text('Removed ${food.item.title}'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: const Color(0xFF8FE0B0),
            onPressed: () {
              final current = [...savedNotifier.value];
              current.insert(index.clamp(0, current.length), food);
              savedNotifier.value = current;
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<SavedFood>>(
      valueListenable: savedNotifier,
      builder: (context, saved, _) {
        final q = _query.toLowerCase();
        final results = saved.where((f) {
          if (q.isEmpty) return true;
          return f.item.title.toLowerCase().contains(q) ||
              f.item.vendor.toLowerCase().contains(q) ||
              f.item.category.toLowerCase().contains(q);
        }).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          children: [
            // Back arrow -> Explore tab
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => homeTabNotifier.value = 0,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.arrow_back, color: _textDark, size: 22),
                ),
              ),
            ),
            const SizedBox(height: 14),

            const Text(
              'Saved food',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Keep track of listings you want to bookmark.',
              style: TextStyle(fontSize: 13.5, color: _textGrey),
            ),
            const SizedBox(height: 18),

            // Search
            TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v.trim()),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search saved listings...',
                hintStyle:
                const TextStyle(color: Color(0xFF8A9690), fontSize: 14.5),
                prefixIcon:
                const Icon(Icons.search, size: 22, color: _textGrey),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFFDDE5E0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: _darkGreen, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 18),

            if (results.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 70),
                child: Column(
                  children: [
                    const Icon(Icons.bookmark_border,
                        size: 48, color: Color(0xFFB7C2BC)),
                    const SizedBox(height: 12),
                    Text(
                      saved.isEmpty ? 'No saved food yet' : 'No matches found',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      saved.isEmpty
                          ? 'Tap the bookmark on a listing to save it.'
                          : 'Try a different search.',
                      style: const TextStyle(color: _textGrey),
                    ),
                  ],
                ),
              )
            else
              for (final food in results) ...[
                _SavedCard(
                  food: food,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => FoodDetailsPage(item: food.item),
                    ),
                  ),
                  onUnsave: () => _remove(food),
                ),
                const SizedBox(height: 14),
              ],
          ],
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------

class _SavedCard extends StatelessWidget {
  final SavedFood food;
  final VoidCallback onTap;
  final VoidCallback onUnsave;

  const _SavedCard({
    required this.food,
    required this.onTap,
    required this.onUnsave,
  });

  static const _textDark = Color(0xFF1B2B22);
  static const _darkGreen = Color(0xFF0F6B3A);

  Widget _statusChip() => food.available
      ? const _Pill(
    label: 'AVAILABLE',
    bg: Color(0xFFE3F3E9),
    fg: _darkGreen,
  )
      : const _Pill(
    label: 'RESERVED',
    bg: Color(0xFFEDEFEE),
    fg: Color(0xFF4A5750),
  );

  Widget get _reservedChip => const _Pill(
    label: 'RESERVED',
    bg: Color(0xFFE3F3E9),
    fg: _darkGreen,
  );

  @override
  Widget build(BuildContext context) {
    final item = food.item;
    final hasImage = item.imageAsset != null;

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
            border: Border.all(
              color: food.available
                  ? const Color(0xFF6FAF8A)
                  : const Color(0xFFDDE5E0),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasImage)
              // Image with status chips overlaid
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    height: 92,
                    width: double.infinity,
                    color: const Color(0xFFDCEFE3),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          item.imageAsset!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Center(
                            child: Icon(Icons.restaurant,
                                color: AppColors.green, size: 34),
                          ),
                        ),
                        Positioned(top: 8, left: 8, child: _statusChip()),
                        if (food.requested)
                          Positioned(
                              top: 8, right: 8, child: _reservedChip),
                      ],
                    ),
                  ),
                )
              else
              // No image: chips sit in a row above the title
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 2, 2, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _statusChip(),
                      if (food.requested) _reservedChip,
                    ],
                  ),
                ),
              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _textDark,
                            ),
                          ),
                        ),
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onUnsave,
                          child: const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Icon(Icons.bookmark,
                                color: AppColors.green, size: 26),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${item.vendor} · ${item.distanceKm} km away',
                      style: const TextStyle(fontSize: 13.5, color: _textDark),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (food.available) ...[
                          const Icon(Icons.access_time,
                              size: 16, color: _darkGreen),
                          const SizedBox(width: 5),
                        ],
                        Text(
                          'Collect by ${item.collectBy}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: _darkGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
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

class _Pill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _Pill({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}