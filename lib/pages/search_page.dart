import 'package:flutter/material.dart';
import 'package:foodforshareapp/pages/fooddatails_page.dart';

import 'home_page.dart' show FoodItem, AppBottomBar, homeTabNotifier;
import 'welcome_page.dart' show AppColors;

class SearchResultsPage extends StatefulWidget {
  final String initialQuery;

  const SearchResultsPage({super.key, this.initialQuery = ''});

  @override
  State<SearchResultsPage> createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _darkGreen = Color(0xFF0F6B3A);
  static const _border = Color(0xFFDDE5E0);

  // Demo data - replace with your API / Firestore results.
  static const _allItems = [
    FoodItem(
      title: 'Sourdough & pastries',
      vendor: 'Joy Bakery',
      distanceKm: 0.5,
      collectBy: '5:00 PM',
      category: 'Bakery',
      imageAsset: 'assets/images/sourdough.jpg',
    ),
    FoodItem(
      title: 'Gluten-free muffins',
      vendor: 'Corner Café',
      distanceKm: 1.1,
      collectBy: '6:00 PM',
      category: 'Bakery',
    ),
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

  late final TextEditingController _controller;

  // Filter state
  bool _nearestFirst = true;
  bool _bakeryOnly = true;
  bool _availableNow = false;
  bool _within2km = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialQuery);
    // When opened with a query (e.g. "Bakery"), start with that category on.
    _bakeryOnly = widget.initialQuery.toLowerCase() == 'bakery';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _query => _controller.text.trim();

  List<FoodItem> get _results {
    final q = _query.toLowerCase();
    var list = _allItems.where((item) {
      final matches = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.vendor.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q);
      if (!matches) return false;
      if (_bakeryOnly && item.category != 'Bakery') return false;
      if (_within2km && item.distanceKm > 2) return false;
      // TODO: _availableNow - filter by your real availability data.
      return true;
    }).toList();

    if (_nearestFirst) {
      list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final countText = _query.isEmpty
        ? '${results.length} results'
        : "${results.length} ${results.length == 1 ? 'result' : 'results'} "
        "for '$_query'";

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            const Text(
              'Search results',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 18),

            // Search field with floating label + clear button
            TextField(
              controller: _controller,
              autofocus: widget.initialQuery.isEmpty,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 18, color: _textDark),
              decoration: InputDecoration(
                labelText: 'Search meals, bakeries, groceries...',
                labelStyle:
                const TextStyle(fontSize: 14.5, color: _textGrey),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 18),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close, color: _textGrey),
                  onPressed: () => setState(_controller.clear),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: _border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: _darkGreen, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 26),

            const Text(
              'Filters',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 14),

            // Filter chips
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _FilterChip(
                  label: 'Nearest first',
                  selected: _nearestFirst,
                  showCheck: true,
                  onTap: () => setState(() => _nearestFirst = !_nearestFirst),
                ),
                _FilterChip(
                  label: 'Bakery',
                  selected: _bakeryOnly,
                  onTap: () => setState(() => _bakeryOnly = !_bakeryOnly),
                ),
                _FilterChip(
                  label: 'Available now',
                  selected: _availableNow,
                  onTap: () => setState(() => _availableNow = !_availableNow),
                ),
                _FilterChip(
                  label: 'Within 2km',
                  selected: _within2km,
                  onTap: () => setState(() => _within2km = !_within2km),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Text(
              countText,
              style: const TextStyle(fontSize: 17, color: _textDark),
            ),
            const SizedBox(height: 18),

            if (results.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'No food found. Try different filters.',
                    style: TextStyle(color: _textGrey),
                  ),
                ),
              )
            else
              for (final item in results) ...[
                SearchResultCard(
                  item: item,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => FoodDetailsPage(item: item),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
          ],
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        index: 0,
        onChanged: (i) {
          homeTabNotifier.value = i;
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool showCheck;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.showCheck = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.green : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.green : const Color(0xFFBFD6C7),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : const Color(0xFF0F6B3A),
              ),
            ),
            if (selected && showCheck) ...[
              const SizedBox(width: 6),
              const Icon(Icons.check, size: 15, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }
}

class SearchResultCard extends StatelessWidget {
  final FoodItem item;
  final VoidCallback? onTap;

  const SearchResultCard({super.key, required this.item, this.onTap});

  static const _textDark = Color(0xFF1B2B22);
  static const _darkGreen = Color(0xFF2E6B47);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFDDE5E0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (item.imageAsset != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    height: 175,
                    width: double.infinity,
                    child: Image.asset(
                      item.imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFE3F3E9),
                        child: const Center(
                          child: Icon(Icons.restaurant,
                              color: AppColors.green, size: 40),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${item.vendor} · ${item.distanceKm} km away',
                style: const TextStyle(fontSize: 15.5, color: _textDark),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Collect by ${item.collectBy}',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                      color: _darkGreen,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEDEFEE),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      item.category,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: _textDark,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}