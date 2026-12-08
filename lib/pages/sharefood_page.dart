import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'home_page.dart' show FoodItem;
import 'welcome_page.dart' show AppColors;

/// "Share surplus food" form. Returns the new [FoodItem] when the user
/// publishes, so the caller can add it to its list:
///
///   final item = await Navigator.of(context).push<FoodItem>(
///     MaterialPageRoute(builder: (_) => const ShareFoodPage()),
///   );
class ShareFoodPage extends StatefulWidget {
  const ShareFoodPage({super.key});

  @override
  State<ShareFoodPage> createState() => _ShareFoodPageState();
}

class _ShareFoodPageState extends State<ShareFoodPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController();
  final _locationController = TextEditingController();
  final _deadlineController = TextEditingController();

  static const _categories = ['Meals', 'Bakery', 'Produce'];
  String? _category;
  bool _categoryError = false;

  DateTime? _deadline;
  bool _publishing = false;

  // TODO: store the picked photo here (e.g. an XFile from image_picker).
  bool _hasPhoto = false;

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _border = Color(0xFFDDE5E0);
  static const _darkGreen = Color(0xFF0F6B3A);
  static const _chipBg = Color(0xFFE3F3E9);

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    _deadlineController.dispose();
    super.dispose();
  }

  // ---- Actions -------------------------------------------------------------

  void _addPhoto() {
    // TODO: pick an image. With the image_picker package:
    //   final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    //   if (file != null) setState(() => _photo = file);
    setState(() => _hasPhoto = !_hasPhoto);
  }

  void _pickOnMap() {
    // TODO: open a map picker (google_maps_flutter / flutter_map) and fill
    // _locationController with the chosen address.
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 30)),
      builder: _pickerTheme,
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline ?? now),
      builder: _pickerTheme,
    );
    if (time == null || !mounted) return;

    final picked =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    setState(() {
      _deadline = picked;
      _deadlineController.text = _formatDeadline(picked, time);
    });
  }

  Widget _pickerTheme(BuildContext context, Widget? child) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppColors.green,
              onPrimary: Colors.white,
            ),
      ),
      child: child!,
    );
  }

  String _formatDeadline(DateTime dt, TimeOfDay time) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final now = DateTime.now();
    final isToday =
        dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final timeText = MaterialLocalizations.of(context).formatTimeOfDay(time);
    return isToday
        ? 'Today, $timeText'
        : '${dt.day} ${months[dt.month - 1]}, $timeText';
  }

  Future<void> _publish() async {
    final formOk = _formKey.currentState!.validate();
    setState(() => _categoryError = _category == null);
    if (!formOk || _category == null) return;

    FocusScope.of(context).unfocus();
    setState(() => _publishing = true);

    // TODO: upload the photo + save the listing to your backend here.
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;
    setState(() => _publishing = false);

    final time = TimeOfDay.fromDateTime(_deadline!);
    final item = FoodItem(
      title: _nameController.text.trim(),
      vendor: 'You',
      distanceKm: 0,
      collectBy: MaterialLocalizations.of(context).formatTimeOfDay(time),
      category: _category!,
      description: _descriptionController.text.trim(),
      address: _locationController.text.trim(),
      collectionWindow: _deadlineController.text,
    );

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
          'Listing published',
          style: TextStyle(fontWeight: FontWeight.w800, color: _textDark),
        ),
        content: const Text(
          'Thanks for sharing! People nearby can now request your food.',
          textAlign: TextAlign.center,
          style: TextStyle(color: _textGrey, height: 1.4),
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
    Navigator.of(context).pop(item);
  }

  // ---- UI helpers ----------------------------------------------------------

  InputDecoration _decoration(String hint, {Widget? suffix}) {
    OutlineInputBorder border(Color c, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: c, width: width),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF8A9690), fontSize: 13.5),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: border(_border),
      focusedBorder: border(_darkGreen, 1.5),
      errorBorder: border(Colors.redAccent),
      focusedErrorBorder: border(Colors.redAccent, 1.5),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: _textDark,
          ),
        ),
      );

  String? _required(String? v, String message) =>
      (v == null || v.trim().isEmpty) ? message : null;

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Close
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.chevron_left, size: 20, color: _textDark),
                        Text(
                          'Close',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: _textDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                const Text(
                  'Share surplus food',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Help someone nearby enjoy good food.',
                  style: TextStyle(fontSize: 13.5, color: _textGrey),
                ),

                // Photo
                _label('Food photo'),
                _PhotoPicker(hasPhoto: _hasPhoto, onTap: _addPhoto),

                // Name
                _label('Food name'),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration:
                      _decoration('e.g. Fresh vegetable box or Enter name'),
                  validator: (v) => _required(v, 'Please enter a food name'),
                ),

                // Description
                _label('Description'),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration:
                      _decoration('Describe the food and quantity...'),
                  validator: (v) => _required(v, 'Please add a description'),
                ),

                // Category
                _label('Category'),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    for (final c in _categories)
                      GestureDetector(
                        onTap: () => setState(() {
                          _category = c;
                          _categoryError = false;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color:
                                _category == c ? AppColors.green : _chipBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            c,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color:
                                  _category == c ? Colors.white : _darkGreen,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (_categoryError)
                  const Padding(
                    padding: EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      'Please choose a category',
                      style: TextStyle(fontSize: 12, color: Colors.redAccent),
                    ),
                  ),

                // Quantity
                _label('Quantity'),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration('Number of portions / packs'),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    if (value.isEmpty) return 'Please enter a quantity';
                    final n = int.tryParse(value);
                    if (n == null || n < 1) return 'Enter a valid number';
                    return null;
                  },
                ),

                // Location
                _label('Collection location / address'),
                TextFormField(
                  controller: _locationController,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration(
                    'Enter address or pick on map',
                    suffix: IconButton(
                      icon: const Icon(Icons.map_outlined,
                          size: 22, color: _textDark),
                      onPressed: _pickOnMap,
                    ),
                  ),
                  validator: (v) =>
                      _required(v, 'Please enter a collection address'),
                ),

                // Deadline
                _label('Best before / collection deadline'),
                TextFormField(
                  controller: _deadlineController,
                  readOnly: true,
                  onTap: _pickDeadline,
                  decoration: _decoration(
                    'Select date and time / e.g. Today by 6:00 PM',
                    suffix: IconButton(
                      icon: const Icon(Icons.calendar_month_outlined,
                          size: 22, color: _textDark),
                      onPressed: _pickDeadline,
                    ),
                  ),
                  validator: (v) =>
                      _required(v, 'Please select a deadline'),
                ),
                const SizedBox(height: 24),

                // Publish
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _publishing ? null : _publish,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          AppColors.green.withOpacity(0.6),
                      disabledForegroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.w700),
                    ),
                    child: _publishing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Publish food listing'),
                  ),
                ),
                const SizedBox(height: 14),

                const Center(
                  child: Text(
                    'Only list food that is safe to share and store.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: _textGrey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _PhotoPicker extends StatelessWidget {
  final bool hasPhoto;
  final VoidCallback onTap;

  const _PhotoPicker({required this.hasPhoto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedRRectPainter(
          color: const Color(0xFF8FC2A3),
          radius: 16,
        ),
        child: Container(
          width: double.infinity,
          height: 96,
          decoration: BoxDecoration(
            color: const Color(0xFFDCEFE3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    hasPhoto
                        ? Icons.check_circle_outline
                        : Icons.add_a_photo_outlined,
                    size: 20,
                    color: const Color(0xFF0F6B3A),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    hasPhoto ? 'Photo added' : 'Add photo',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0F6B3A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                hasPhoto
                    ? 'Tap to change the photo'
                    : 'or Upload a picture of the food',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1B2B22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Draws a dashed rounded-rectangle border.
class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedRRectPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(radius),
      ));

    const dash = 6.0;
    const gap = 4.0;
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dash),
          paint,
        );
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter old) =>
      old.color != color || old.radius != radius;
}