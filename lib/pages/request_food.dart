import 'package:flutter/material.dart';
import 'package:foodforshareapp/pages/request_tab.dart';

import 'home_page.dart' show FoodItem, homeTabNotifier;
import 'welcome_page.dart' show AppColors;

class RequestFoodPage extends StatefulWidget {
  final FoodItem item;
  final String initialName;
  final String initialPhone;

  const RequestFoodPage({
    super.key,
    required this.item,
    this.initialName = 'Basil Thomas',
    this.initialPhone = '+353 89 438 8970',
  });

  @override
  State<RequestFoodPage> createState() => _RequestFoodPageState();
}

class _RequestFoodPageState extends State<RequestFoodPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  bool _sending = false;

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _border = Color(0xFFDDE5E0);
  static const _darkGreen = Color(0xFF0F6B3A);
  static const _chipBg = Color(0xFFE3F3E9);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _phoneController = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _sending = true);

    // TODO: send the request to your backend, e.g.
    // await api.requestFood(
    //   itemId: widget.item.id,
    //   name: _nameController.text.trim(),
    //   phone: _phoneController.text.trim(),
    // );
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() => _sending = false);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        icon: const CircleAvatar(
          radius: 28,
          backgroundColor: _chipBg,
          child: Icon(Icons.check_rounded, color: AppColors.green, size: 32),
        ),
        title: const Text(
          'Request sent',
          style: TextStyle(fontWeight: FontWeight.w800, color: _textDark),
        ),
        content: Text(
          '${widget.item.vendor} will confirm your request before '
              'collection. You can track it in the Requests tab.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: _textGrey, height: 1.4),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              shape: const StadiumBorder(),
              padding:
              const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
            ),
            child: const Text('Done'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    // Save the request, then go to the Requests tab on the home screen.
    addRequest(
      widget.item,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
    );
    homeTabNotifier.value = 2;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  InputDecoration _decoration(String hint) {
    OutlineInputBorder border(Color c, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: c, width: width),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9AA6A0), fontSize: 14.5),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      enabledBorder: border(_border),
      focusedBorder: border(_darkGreen, 1.5),
      errorBorder: border(Colors.redAccent),
      focusedErrorBorder: border(Colors.redAccent, 1.5),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w700,
        color: _textDark,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Request this food',
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Confirm your collection details.',
                  style: TextStyle(fontSize: 14, color: _textGrey),
                ),
                const SizedBox(height: 16),

                // Image
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    height: 118,
                    width: double.infinity,
                    color: _chipBg,
                    child: item.imageAsset == null
                        ? const Center(
                      child: Icon(Icons.restaurant,
                          color: AppColors.green, size: 40),
                    )
                        : Image.asset(
                      item.imageAsset!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.restaurant,
                            color: AppColors.green, size: 40),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Summary
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${item.vendor}  •  ${item.priceLabel}  •  '
                      'Today by ${item.collectBy}',
                  style: const TextStyle(fontSize: 13, color: _textGrey),
                ),
                const SizedBox(height: 22),

                const Text(
                  'Your collection details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 18),

                // Name
                _label('Name'),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  style: const TextStyle(fontSize: 14.5, color: _textDark),
                  decoration: _decoration('Your full name'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter your name'
                      : null,
                ),
                const SizedBox(height: 20),

                // Contact number
                _label('Contact number'),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  onFieldSubmitted: (_) => _sendRequest(),
                  style: const TextStyle(fontSize: 14.5, color: _textDark),
                  decoration: _decoration('+353 89 438 8970'),
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'[^\d]'), '');
                    if (digits.isEmpty) {
                      return 'Please enter your contact number';
                    }
                    if (digits.length < 7) return 'Enter a valid phone number';
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                // Notice
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0D2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Please collect on time and follow the provider’s '
                        'storage instructions.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: Color(0xFF8A5A00),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Send button
                FilledButton(
                  onPressed: _sending ? null : _sendRequest,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.green.withOpacity(0.6),
                    disabledForegroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 17),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                        fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  child: _sending
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                      : const Text('Send food request'),
                ),
                const SizedBox(height: 16),

                const Text(
                  'The provider must confirm your request before collection.',
                  style: TextStyle(fontSize: 11.5, color: _textGrey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}