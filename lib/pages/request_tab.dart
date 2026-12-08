import 'package:flutter/material.dart';
import 'package:foodforshareapp/pages/request_detaiils.dart';

import 'home_page.dart' show FoodItem;
import 'welcome_page.dart' show AppColors;

/// A request the user has sent. Replace with your backend model.
class FoodRequest {
  final FoodItem item;
  RequestStatus status;
  final DateTime createdAt;

  FoodRequest({
    required this.item,
    this.status = RequestStatus.pending,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

/// In-memory store so the Requests tab updates after a request is sent.
/// Swap this for your state management / backend stream later.
final ValueNotifier<List<FoodRequest>> requestsNotifier =
ValueNotifier<List<FoodRequest>>([]);

void addRequest(FoodItem item) {
  requestsNotifier.value = [FoodRequest(item: item), ...requestsNotifier.value];
}

void updateRequestStatus(FoodRequest request, RequestStatus status) {
  request.status = status;
  requestsNotifier.value = [...requestsNotifier.value];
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
                      '${item.vendor} · ${item.distanceKm} km away',
                      style: const TextStyle(fontSize: 12.5, color: _textGrey),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _StatusPill(status: request.status),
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

class _StatusPill extends StatelessWidget {
  final RequestStatus status;

  const _StatusPill({required this.status});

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