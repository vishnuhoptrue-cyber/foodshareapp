import 'package:flutter/material.dart';
import 'package:foodforshareapp/pages/edit_page.dart';

import 'home_page.dart' show homeTabNotifier;
import 'login_page.dart';
import 'welcome_page.dart' show AppColors;

class ProfileTab extends StatelessWidget {
  final String? avatarAsset;

  /// Kept so existing code such as `ProfileTab(name: ...)` still compiles.
  /// The name and email now come from [profileNotifier].
  final String? name;
  final String? email;

  const ProfileTab({super.key, this.avatarAsset, this.name, this.email});

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _darkGreen = Color(0xFF0F6B3A);
  static const _chipBg = Color(0xFFE3F3E9);

  Future<void> _signOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Sign out?',
          style: TextStyle(fontWeight: FontWeight.w800, color: _textDark),
        ),
        content: const Text(
          'You will need to sign in again to request or share food.',
          style: TextStyle(color: _textGrey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: _textGrey)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.green),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    // TODO: clear your session / call your auth sign-out here.
    homeTabNotifier.value = 0;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = <_MenuItem>[
      _MenuItem('Personal information', () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EditProfilePage(avatarAsset: avatarAsset),
          ),
        );
      }),
      _MenuItem('My food listings', () {
        // TODO: open the user's own listings screen
      }),
      _MenuItem('Saved food', () => homeTabNotifier.value = 1),
      _MenuItem('Notifications', () {
        // TODO: open notification settings
      }),
      _MenuItem('Help and support', () {
        // TODO: open help and support
      }),
      _MenuItem('Privacy and terms', () {
        // TODO: open privacy policy and terms
      }),
    ];

    return ValueListenableBuilder<UserProfile>(
      valueListenable: profileNotifier,
      builder: (context, profile, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
          children: [
            const Text(
              'Your profile',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Manage your FoodShare account.',
              style: TextStyle(fontSize: 13.5, color: _textGrey),
            ),
            const SizedBox(height: 22),

            // Avatar, name, email, chip
            Center(
              child: Column(
                children: [
                  _ProfileAvatar(asset: avatarAsset, name: profile.name),
                  const SizedBox(height: 14),
                  Text(
                    profile.name,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: _textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    profile.email,
                    style: const TextStyle(fontSize: 12.5, color: _textGrey),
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
                        color: _darkGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Menu card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFDDE5E0)),
              ),
              clipBehavior: Clip.antiAlias,
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  for (final item in items)
                    InkWell(
                      onTap: item.onTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.label,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  color: _textDark,
                                ),
                              ),
                            ),
                            const Icon(Icons.chevron_right,
                                size: 20, color: _textDark),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Sign out
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton(
                onPressed: () => _signOut(context),
                style: FilledButton.styleFrom(
                  backgroundColor: _chipBg,
                  foregroundColor: _darkGreen,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 22, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
                child: const Text('Sign out'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MenuItem {
  final String label;
  final VoidCallback onTap;

  const _MenuItem(this.label, this.onTap);
}

class _ProfileAvatar extends StatelessWidget {
  final String? asset;
  final String name;

  const _ProfileAvatar({this.asset, required this.name});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      color: AppColors.green,
      alignment: Alignment.center,
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 32,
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