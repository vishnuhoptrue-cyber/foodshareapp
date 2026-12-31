import 'package:flutter/material.dart';

import 'admin_requests_page.dart';
import 'food_listing_page.dart';
import 'login_page.dart';
import 'welcome_page.dart' show AppColors;

class AdminHomePage extends StatelessWidget {
  const AdminHomePage({super.key});

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _border = Color(0xFFDDE5E0);

  void _logout(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  // Replace this with Navigator.push(...) when each admin page is ready.
  void _comingSoon(BuildContext context, String title) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$title page is not added yet')));
  }

  Widget _menuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _border),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(
            backgroundColor: const Color(0xFFE3F3E9),
            child: Icon(icon, color: AppColors.green),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _textDark,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(fontSize: 13, color: _textGrey),
          ),
          trailing: const Icon(Icons.chevron_right, color: _textGrey),
          onTap: onTap ?? () => _comingSoon(context, title),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Admin home',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Log out',
                    icon: const Icon(Icons.logout, color: _textDark),
                    onPressed: () => _logout(context),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Manage the FoodShare community.',
                style: TextStyle(fontSize: 15, color: _textGrey),
              ),
              const SizedBox(height: 24),
          
              _menuCard(
                context,
                icon: Icons.fastfood_outlined,
                title: 'Food listings',
                subtitle: 'Add and remove food posts',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FoodListingPage()),
                ),
              ),
              _menuCard(
                context,
                icon: Icons.assignment_outlined,
                title: 'Food requests',
                subtitle: 'Accept or reject requests from users',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminRequestsPage()),
                ),
              ),
              _menuCard(
                context,
                icon: Icons.flag_outlined,
                title: 'Reports',
                subtitle: 'Review problems reported by users',
              ),
            ],
          ),
        ),
      ),
    );
  }
}