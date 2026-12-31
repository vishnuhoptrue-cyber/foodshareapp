import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:foodforshareapp/pages/request_detaiils.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_page.dart' show FoodItem;
import 'welcome_page.dart' show AppColors;

/// A request the user has sent. Replace with your backend model.
class FoodRequest {
  final FoodItem item;
  RequestStatus status;
  final DateTime createdAt;

  /// Who asked for the food, so the admin can contact them.
  final String name;
  final String phone;

  FoodRequest({
    required this.item,
    this.status = RequestStatus.pending,
    DateTime? createdAt,
    this.name = '',
    this.phone = '',
  }) : createdAt = createdAt ?? DateTime.now();
}

/// Requests used by the Requests tab and the admin page, saved in this browser.
/// Swap this for your state management / backend stream later.
final ValueNotifier<List<FoodRequest>> requestsNotifier =
ValueNotifier<List<FoodRequest>>([]);

const _storageKey = 'food_requests';
Future<void>? _loading;

/// Loads the saved requests once. Safe to call from any page.
Future<void> loadRequests() => _loading ??= _load();

Future<void> addRequest(
  FoodItem item, {
  String name = '',
  String phone = '',
}) async {
  await loadRequests();
  requestsNotifier.value = [
    FoodRequest(item: item, name: name, phone: phone),
    ...requestsNotifier.value,
  ];
  await _save();
}

Future<void> updateRequestStatus(
    FoodRequest request, RequestStatus status) async {
  request.status = status;
  requestsNotifier.value = [...requestsNotifier.value];
  await _save();
}

Future<void> removeRequest(FoodRequest request) async {
  requestsNotifier.value =
      requestsNotifier.value.where((r) => r != request).toList();
  await _save();
}

Future<void> _load() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_storageKey);
  if (saved == null) return;
  requestsNotifier.value = [
    for (final r in jsonDecode(saved) as List)
      FoodRequest(
        item: FoodItem(
          title: r['title'] as String,
          vendor: r['vendor'] as String,
          distanceKm: (r['distanceKm'] as num).toDouble(),
          collectBy: r['collectBy'] as String,
          category: r['category'] as String,
          priceLabel: r['priceLabel'] as String,
          imageAsset: r['imageAsset'] as String?,
          address: r['address'] as String?,
        ),
        status: RequestStatus.values.byName(r['status'] as String),
        createdAt: DateTime.parse(r['createdAt'] as String),
        name: r['name'] as String,
        phone: r['phone'] as String,
      ),
  ];
}

Future<void> _save() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(
    _storageKey,
    jsonEncode([
      for (final r in requestsNotifier.value)
        {
          'title': r.item.title,
          'vendor': r.item.vendor,
          'distanceKm': r.item.distanceKm,
          'collectBy': r.item.collectBy,
          'category': r.item.category,
          'priceLabel': r.item.priceLabel,
          'imageAsset': r.item.imageAsset,
          'address': r.item.address,
          'status': r.status.name,
          'createdAt': r.createdAt.toIso8601String(),
          'name': r.name,
          'phone': r.phone,
        },
    ]),
  );
}

// ---------------------------------------------------------------------------

class RequestsTab extends StatelessWidget {
  const RequestsTab({super.key});

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<FoodRequest>>(
      valueListenable: requestsNotifier,
      builder: (context, requests, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            const Text(
              'Requests',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: _textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Track the food you have requested.',
              style: TextStyle(fontSize: 14, color: _textGrey),
            ),
            const SizedBox(height: 20),
            if (requests.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 80),
                child: Column(
                  children: [
                    Icon(Icons.assignment_outlined,
                        size: 48, color: Color(0xFFB7C2BC)),
                    SizedBox(height: 12),
                    Text(
                      'No requests yet',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _textDark,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Food you request will show up here.',
                      style: TextStyle(color: _textGrey),
                    ),
                  ],
                ),
              )
            else
              for (final request in requests) ...[
                _RequestCard(
                  request: request,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => RequestDetailsPage(
                        item: request.item,
                        status: request.status,
                        onStatusChanged: (s) =>
                            updateRequestStatus(request, s),
                        onCancel: () => removeRequest(request),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
          ],
        );
      },
    );
  }
}

class _RequestCard extends StatelessWidget {
  final FoodRequest request;
  final VoidCallback onTap;

  const _RequestCard({required this.request, required this.onTap});

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);

  @override
  Widget build(BuildContext context) {
    final item = request.item;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFDDE5E0)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: item.imageAsset == null
                      ? const _Thumb()
                      : Image.asset(
                    item.imageAsset!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const _Thumb(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: _textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.vendor} · ${item.distanceLabel}',
                      style: const TextStyle(fontSize: 12.5, color: _textGrey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        RequestStatusPill(status: request.status),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Collect by ${item.collectBy}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: _textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _textGrey),
            ],
          ),
        ),
      ),
    );
  }
}

class RequestStatusPill extends StatelessWidget {
  final RequestStatus status;

  const RequestStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      RequestStatus.pending => (
      'PENDING',
      const Color(0xFFFFF0D2),
      const Color(0xFF8A5A00),
      ),
      RequestStatus.accepted => (
      'ACCEPTED',
      const Color(0xFF1F6F45),
      Colors.white,
      ),
      RequestStatus.collected => (
      'COLLECTED',
      const Color(0xFFEDEFEE),
      const Color(0xFF1B2B22),
      ),
      RequestStatus.rejected => (
      'REJECTED',
      const Color(0xFFFDE7E7),
      const Color(0xFFB3261E),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE3F3E9),
      child: const Icon(Icons.restaurant, color: AppColors.green, size: 26),
    );
  }
}