import 'package:flutter/material.dart';

import 'home_page.dart' show FoodItem;
import 'request_food.dart';
import 'welcome_page.dart' show AppColors;

class FoodDetailsPage extends StatelessWidget {
  final FoodItem item;

  const FoodDetailsPage({super.key, required this.item});

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _darkGreen = Color(0xFF0F6B3A);
  static const _chipBg = Color(0xFFE3F3E9);

  void _requestFood(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RequestFoodPage(item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final collectionWindow =
        item.collectionWindow ?? 'Today, by ${item.collectBy}';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back link
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.of(context).maybePop(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_left,
                          size: 18, color: AppColors.green),
                      Text(
                        'Back to explore',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Image
              ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Container(
                  height: 180,
                  width: double.infinity,
                  color: _chipBg,
                  child: item.imageAsset == null
                      ? const Center(
                    child: Icon(Icons.restaurant,
                        color: AppColors.green, size: 48),
                  )
                      : Image.asset(
                    item.imageAsset!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.restaurant,
                          color: AppColors.green, size: 48),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Availability chip
              if (item.availableNow)
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: _chipBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'AVAILABLE NOW',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _darkGreen,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              const SizedBox(height: 16),

              // Title
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Posted by ${item.vendor}  •  ${item.distanceKm} km away',
                style: const TextStyle(fontSize: 13.5, color: _textGrey),
              ),
              const SizedBox(height: 16),

              // Price
              Text(
                item.priceLabel,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: _darkGreen,
                ),
              ),
              const SizedBox(height: 14),

              // Description
              if (item.description.isNotEmpty)
                Text(
                  item.description,
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.4,
                    color: _textGrey,
                  ),
                ),
              const SizedBox(height: 22),

              // Collection details
              const Text(
                'Collection details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                [
                  collectionWindow,
                  if (item.address != null) item.address!,
                  if (item.note != null) item.note!,
                ].join('\n'),
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: _textGrey,
                ),
              ),
              const SizedBox(height: 22),

              // Request button
              FilledButton(
                onPressed: () => _requestFood(context),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 30, vertical: 17),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                child: const Text('Request this food'),
              ),
              const SizedBox(height: 16),

              const Text(
                'Please only request if you can collect within the stated time.',
                style: TextStyle(fontSize: 11.5, color: _textGrey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}