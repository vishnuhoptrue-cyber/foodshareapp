import 'package:flutter/material.dart';

import 'food_store.dart';
import 'home_page.dart' show FoodItem;
import 'welcome_page.dart' show AppColors;

class FoodListingPage extends StatefulWidget {
  const FoodListingPage({super.key});

  @override
  State<FoodListingPage> createState() => _FoodListingPageState();
}

class _FoodListingPageState extends State<FoodListingPage> {
  final _formKey = GlobalKey<FormState>();
  final _foodController = TextEditingController();
  final _restaurantController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _border = Color(0xFFDDE5E0);

  @override
  void initState() {
    super.initState();
    adminFoodNotifier.addListener(_onFoodChanged);
    loadAdminFood();
  }

  void _onFoodChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    adminFoodNotifier.removeListener(_onFoodChanged);
    _foodController.dispose();
    _restaurantController.dispose();
    _priceController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _addFood() {
    if (!_formKey.currentState!.validate()) return;

    final item = createAdminFood(
      foodName: _foodController.text.trim(),
      restaurantName: _restaurantController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      location: _locationController.text.trim(),
    );
    addAdminFood(item);

    _foodController.clear();
    _restaurantController.clear();
    _priceController.clear();
    _locationController.clear();
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${item.title} added')));
  }

  String? _validatePrice(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Please enter the price';
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(value)) {
      return 'Enter a valid price, for example 4.50';
    }
    return null;
  }

  InputDecoration _decoration(String hint) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9AA6A0), fontSize: 15),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      enabledBorder: border(_border),
      focusedBorder: border(AppColors.green),
      errorBorder: border(Colors.redAccent),
      focusedErrorBorder: border(Colors.redAccent),
    );
  }

  Widget _field({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _textDark,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            textInputAction: TextInputAction.next,
            decoration: _decoration(hint),
            validator: validator ??
                (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter the ${label.toLowerCase()}'
                    : null,
          ),
        ],
      ),
    );
  }

  Widget _foodCard(FoodItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _border),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
          title: Text(
            item.title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          subtitle: Text(
            '${item.vendor}\n${item.address}\n${item.priceLabel}',
            style: const TextStyle(color: _textGrey),
          ),
          trailing: IconButton(
            tooltip: 'Remove',
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => removeAdminFood(item),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final foodItems = adminFoodNotifier.value;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: _textDark,
        elevation: 0,
        title: const Text(
          'Food listings',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _field(
                  label: 'Food name',
                  hint: 'Chicken biryani',
                  controller: _foodController,
                ),
                _field(
                  label: 'Restaurant name',
                  hint: 'Spice Kitchen',
                  controller: _restaurantController,
                ),
                _field(
                  label: 'Price (€)',
                  hint: '4.50, or 0 for free food',
                  controller: _priceController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: _validatePrice,
                ),
                _field(
                  label: 'Location',
                  hint: 'Dublin 2',
                  controller: _locationController,
                ),
                FilledButton(
                  onPressed: _addFood,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  child: const Text('Add food'),
                ),
                const SizedBox(height: 32),
                Text(
                  'Added food (${foodItems.length})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 12),
                if (foodItems.isEmpty)
                  const Text(
                    'No food added yet.',
                    style: TextStyle(color: _textGrey),
                  ),
                for (final item in foodItems) _foodCard(item),
              ],
            ),
          ),
        ),
      ),
    );
  }
}