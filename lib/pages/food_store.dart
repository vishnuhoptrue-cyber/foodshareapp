import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_page.dart' show FoodItem;

/// Food added by the admin. The admin page and the user home page both use it.
/// It is saved in this browser only. Swap it for your database later.
final ValueNotifier<List<FoodItem>> adminFoodNotifier =
    ValueNotifier<List<FoodItem>>(const []);

const _storageKey = 'admin_food';
Future<void>? _loading;

/// Loads the saved food once. Safe to call from any page.
Future<void> loadAdminFood() => _loading ??= _load();

Future<void> _load() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_storageKey);
  if (saved == null) return;
  adminFoodNotifier.value = [
    for (final food in jsonDecode(saved) as List)
      createAdminFood(
        foodName: food['foodName'] as String,
        restaurantName: food['restaurantName'] as String,
        priceLabel: food['priceLabel'] as String,
        location: food['location'] as String,
      ),
  ];
}

FoodItem createAdminFood({
  required String foodName,
  required String restaurantName,
  required String location,
  double price = 0,
  String? priceLabel,
}) {
  return FoodItem(
    title: foodName,
    vendor: restaurantName,
    address: location,
    priceLabel: priceLabel ??
        (price == 0 ? 'Free' : '€${price.toStringAsFixed(2)}'),
    // The admin form does not ask for these.
    distanceKm: 0,
    collectBy: 'closing time',
    category: '',
  );
}

Future<void> addAdminFood(FoodItem item) async {
  await loadAdminFood();
  adminFoodNotifier.value = [item, ...adminFoodNotifier.value];
  await _save();
}

Future<void> removeAdminFood(FoodItem item) async {
  await loadAdminFood();
  adminFoodNotifier.value =
      adminFoodNotifier.value.where((f) => f != item).toList();
  await _save();
}

Future<void> _save() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    _storageKey,
    jsonEncode([
      for (final item in adminFoodNotifier.value)
        {
          'foodName': item.title,
          'restaurantName': item.vendor,
          'priceLabel': item.priceLabel,
          'location': item.address,
        },
    ]),
  );
}