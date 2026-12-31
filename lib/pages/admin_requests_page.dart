import 'package:flutter/material.dart';

import 'request_detaiils.dart' show RequestStatus;
import 'request_tab.dart';
import 'welcome_page.dart' show AppColors;

/// Lets the admin accept, reject and complete the requests sent by users.
class AdminRequestsPage extends StatefulWidget {
  const AdminRequestsPage({super.key});

  @override
  State<AdminRequestsPage> createState() => _AdminRequestsPageState();
}

class _AdminRequestsPageState extends State<AdminRequestsPage> {
  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  void _setStatus(FoodRequest request, RequestStatus status) {
    updateRequestStatus(request, status);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('${request.item.title}: ${status.name}')),
      );
  }

  Future<void> _reject(FoodRequest request) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject this request?'),
        content: Text(
          '${request.name} will see that the request for '
          '${request.item.title} was rejected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _setStatus(request, RequestStatus.rejected);
  }

  String _sentAt(DateTime time) {
    final l10n = MaterialLocalizations.of(context);
    return '${l10n.formatMediumDate(time)}, '
        '${l10n.formatTimeOfDay(TimeOfDay.fromDateTime(time))}';
  }

  Widget _detail(IconData icon, String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            Icon(icon, size: 17, color: _textGrey),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(fontSize: 13.5, color: _textGrey),
              ),
            ),
          ],
        ),
      );

  Widget _actions(FoodRequest request) {
    final green = FilledButton.styleFrom(
      backgroundColor: AppColors.green,
      foregroundColor: Colors.white,
    );
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        if (request.status == RequestStatus.pending) ...[
          FilledButton(
            onPressed: () => _setStatus(request, RequestStatus.accepted),
            style: green,
            child: const Text('Accept'),
          ),
          OutlinedButton(
            onPressed: () => _reject(request),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB3261E),
            ),
            child: const Text('Reject'),
          ),
        ],
        if (request.status == RequestStatus.accepted)
          FilledButton(
            onPressed: () => _setStatus(request, RequestStatus.collected),
            style: green,
            child: const Text('Mark as collected'),
          ),
      ],
    );
  }

  Widget _requestCard(FoodRequest request) {
    final item = request.item;
    final open = request.status == RequestStatus.pending ||
        request.status == RequestStatus.accepted;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE5E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              RequestStatusPill(status: request.status),
            ],
          ),
          _detail(Icons.storefront_outlined,
              '${item.vendor} · ${item.priceLabel}'),
          _detail(Icons.person_outline, request.name),
          _detail(Icons.phone_outlined, request.phone),
          _detail(Icons.access_time, 'Sent ${_sentAt(request.createdAt)}'),
          if (open) ...[
            const SizedBox(height: 14),
            _actions(request),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        foregroundColor: _textDark,
        elevation: 0,
        title: const Text(
          'Food requests',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<FoodRequest>>(
          valueListenable: requestsNotifier,
          builder: (context, requests, _) {
            final waiting = requests
                .where((r) => r.status == RequestStatus.pending)
                .length;
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  requests.isEmpty
                      ? 'No requests yet.'
                      : '$waiting waiting for your answer',
                  style: const TextStyle(fontSize: 15, color: _textGrey),
                ),
                const SizedBox(height: 16),
                for (final request in requests) _requestCard(request),
              ],
            );
          },
        ),
      ),
    );
  }
}