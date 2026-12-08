import 'package:flutter/material.dart';

import 'home_page.dart' show AppBottomBar, homeTabNotifier;
import 'welcome_page.dart' show AppColors;

/// The signed-in user's editable details.
class UserProfile {
  final String name;
  final String email;
  final String phone;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
  });

  UserProfile copyWith({String? name, String? email, String? phone}) =>
      UserProfile(
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
      );
}

/// Shared profile state. The Profile tab listens to it, so saving here
/// updates the profile screen straight away.
/// Replace with your auth / backend user later.
final ValueNotifier<UserProfile> profileNotifier = ValueNotifier<UserProfile>(
  const UserProfile(
    name: 'Basil Thomas',
    email: 'basilthomas963@gmail.com',
    phone: '+353 89 438 8970',
  ),
);

// ---------------------------------------------------------------------------

class EditProfilePage extends StatefulWidget {
  final String? avatarAsset;

  const EditProfilePage({super.key, this.avatarAsset});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  bool _saving = false;

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _border = Color(0xFFDDE5E0);
  static const _green = Color(0xFF22774F);
  static const _chipBg = Color(0xFFE3F3E9);

  @override
  void initState() {
    super.initState();
    final p = profileNotifier.value;
    _nameController = TextEditingController(text: p.name);
    _emailController = TextEditingController(text: p.email);
    _phoneController = TextEditingController(text: p.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _changePhoto() {
    // TODO: pick a new photo. With the image_picker package:
    //   final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    //   then upload it and store the new URL / path.
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    // TODO: send the updated details to your backend / auth provider.
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;
    profileNotifier.value = profileNotifier.value.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
    );
    setState(() => _saving = false);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Color(0xFF1B2B22),
          content: Text('Profile updated'),
        ),
      );
    Navigator.of(context).pop();
  }

  InputDecoration _decoration(String hint) {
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      enabledBorder: border(_border),
      focusedBorder: border(_green, 1.5),
      errorBorder: border(Colors.redAccent),
      focusedErrorBorder: border(Colors.redAccent, 1.5),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: _textDark,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final name = _nameController.text;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back arrow
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.arrow_back_ios_new,
                        size: 18, color: _textDark),
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  'Edit profile',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Update your personal details here.',
                  style: TextStyle(fontSize: 13, color: _textGrey),
                ),
                const SizedBox(height: 16),

                // Avatar, change photo, chip
                Center(
                  child: Column(
                    children: [
                      _EditAvatar(asset: widget.avatarAsset, name: name),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _changePhoto,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.photo_camera_outlined,
                                size: 18, color: _green),
                            SizedBox(width: 6),
                            Text(
                              'Change photo',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: _green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: _chipBg,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Text(
                          'Community member',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Fields card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F7F3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFCFE3D6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Full name'),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        onChanged: (_) => setState(() {}),
                        style:
                        const TextStyle(fontSize: 13.5, color: _textDark),
                        decoration: _decoration('Your full name'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your name'
                            : null,
                      ),
                      const SizedBox(height: 14),

                      _label('Email address'),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        style:
                        const TextStyle(fontSize: 13.5, color: _textDark),
                        decoration: _decoration('you@example.com'),
                        validator: (v) {
                          final value = v?.trim() ?? '';
                          if (value.isEmpty) return 'Please enter your email';
                          if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),

                      _label('Phone number'),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        onFieldSubmitted: (_) => _save(),
                        style:
                        const TextStyle(fontSize: 13.5, color: _textDark),
                        decoration: _decoration('+353 89 438 8970'),
                        validator: (v) {
                          final digits =
                          (v ?? '').replaceAll(RegExp(r'[^\d]'), '');
                          if (digits.isEmpty) {
                            return 'Please enter your phone number';
                          }
                          if (digits.length < 7) {
                            return 'Enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Save
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: _green,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _green.withOpacity(0.6),
                      disabledForegroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
                    child: _saving
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                        : const Text('Save changes'),
                  ),
                ),
                const SizedBox(height: 12),

                // Cancel
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed:
                    _saving ? null : () => Navigator.of(context).maybePop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFE5EBE7),
                      foregroundColor: const Color(0xFF1F5F3F),
                      disabledBackgroundColor: const Color(0xFFE5EBE7),
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                          fontSize: 14.5, fontWeight: FontWeight.w700),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        index: 3,
        onChanged: (i) {
          homeTabNotifier.value = i;
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }
}

class _EditAvatar extends StatelessWidget {
  final String? asset;
  final String name;

  const _EditAvatar({this.asset, required this.name});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: AppColors.green,
      alignment: Alignment.center,
      child: Text(
        name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 34,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return ClipOval(
      child: SizedBox(
        width: 76,
        height: 76,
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