import 'package:flutter/material.dart';

import 'home_page.dart' show FoodItem, AppBottomBar, homeTabNotifier;
import 'welcome_page.dart' show AppColors;

enum RequestStatus { pending, accepted, collected, rejected }

class RequestDetailsPage extends StatefulWidget {
  final FoodItem item;
  final RequestStatus status;
  final String donorName;
  final String donorPhone;
  final ValueChanged<RequestStatus>? onStatusChanged;
  final VoidCallback? onCancel;

  const RequestDetailsPage({
    super.key,
    required this.item,
    this.status = RequestStatus.accepted,
    this.donorName = 'Basil Thomas',
    this.donorPhone = '+353 89 438 8970',
    this.onStatusChanged,
    this.onCancel,
  });

  @override
  State<RequestDetailsPage> createState() => _RequestDetailsPageState();
}

class _RequestDetailsPageState extends State<RequestDetailsPage> {
  late RequestStatus _status;

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _cardTint = Color(0xFFE3F3E9);
  static const _darkGreen = Color(0xFF1F6F45);

  @override
  void initState() {
    super.initState();
    _status = widget.status;
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w800, color: _textDark)),
        content: Text(message, style: const TextStyle(color: _textGrey)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Not now',
                style: TextStyle(color: _textGrey)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor:
              destructive ? Colors.redAccent : AppColors.green,
            ),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _markCollected() async {
    final ok = await _confirm(
      title: 'Mark as collected?',
      message: 'Confirm that you have picked up this food.',
      confirmLabel: 'Yes, collected',
    );
    if (!ok || !mounted) return;
    // TODO: update the request status in your backend.
    setState(() => _status = RequestStatus.collected);
    widget.onStatusChanged?.call(_status);
  }

  Future<void> _cancelRequest() async {
    final ok = await _confirm(
      title: 'Cancel request?',
      message: 'The provider will be notified that you no longer need this.',
      confirmLabel: 'Cancel request',
      destructive: true,
    );
    if (!ok || !mounted) return;
    // TODO: cancel the request in your backend.
    widget.onCancel?.call();
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final rejected = _status == RequestStatus.rejected;
    final closed = _status == RequestStatus.collected || rejected;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Back link
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => Navigator.of(context).maybePop(),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_left, size: 18, color: _textDark),
                      Text(
                        'Back to activity',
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
              const SizedBox(height: 18),

              const Text(
                'Request Details',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: _textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Keep track of your collection progress.',
                style: TextStyle(fontSize: 13.5, color: _textGrey),
              ),
              const SizedBox(height: 16),

              // Card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFF6FAF8A)),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tinted top section
                    Container(
                      width: double.infinity,
                      color: _cardTint,
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      crossAxisAlignment:
                                      WrapCrossAlignment.center,
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        _StatusChip(status: _status),
                                        Text(
                                          item.title,
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                            color: _textDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${item.vendor} · ${item.distanceLabel}',
                                      style: const TextStyle(
                                          fontSize: 12.5, color: _textGrey),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: 44,
                                  height: 44,
                                  child: item.imageAsset == null
                                      ? const _ThumbPlaceholder()
                                      : Image.asset(
                                    item.imageAsset!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                    const _ThumbPlaceholder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          if (rejected)
                            const Text(
                              'Sorry, this request was not accepted.',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFB3261E),
                              ),
                            )
                          else
                            _Timeline(status: _status),
                        ],
                      ),
                    ),

                    // White details section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _InfoRow(
                            label: 'Collection time',
                            value: 'Today by ${item.collectBy}',
                          ),
                          const SizedBox(height: 16),
                          _InfoRow(
                            label: 'Address',
                            value: item.address ?? item.vendor,
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Donor contact',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: _textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${widget.donorName} · ${widget.donorPhone}',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    color: _textDark,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.call_outlined,
                                    color: _darkGreen, size: 22),
                                onPressed: () {
                                  // TODO: launch the dialer with url_launcher:
                                  // launchUrl(Uri.parse('tel:${widget.donorPhone}'));
                                },
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.chat_bubble_outline,
                                    color: _darkGreen, size: 21),
                                onPressed: () {
                                  // TODO: open in-app chat or SMS:
                                  // launchUrl(Uri.parse('sms:${widget.donorPhone}'));
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Actions
              if (!closed)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed:
                    _status == RequestStatus.accepted ? _markCollected : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: _darkGreen,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _darkGreen.withOpacity(0.35),
                      disabledForegroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      textStyle: const TextStyle(
                          fontSize: 15.5, fontWeight: FontWeight.w700),
                    ),
                    child: const Text('Mark as collected'),
                  ),
                ),
              if (!closed) ...[
                const SizedBox(height: 14),
                Center(
                  child: GestureDetector(
                    onTap: _cancelRequest,
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Text(
                        'Cancel request',
                        style: TextStyle(fontSize: 14, color: _textGrey),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        index: 2,
        onChanged: (i) {
          homeTabNotifier.value = i;
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------

class _StatusChip extends StatelessWidget {
  final RequestStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      RequestStatus.pending => 'PENDING',
      RequestStatus.accepted => 'ACCEPTED',
      RequestStatus.collected => 'COLLECTED',
      RequestStatus.rejected => 'REJECTED',
    };
    final rejected = status == RequestStatus.rejected;
    final showCheck = status != RequestStatus.pending && !rejected;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: rejected ? const Color(0xFFB3261E) : const Color(0xFF1F6F45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
          if (showCheck) ...[
            const SizedBox(width: 3),
            const Icon(Icons.check, size: 11, color: Colors.white),
          ],
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final RequestStatus status;

  const _Timeline({required this.status});

  static const _green = Color(0xFF1F6F45);
  static const _grey = Color(0xFFB7C2BC);

  static const _steps = ['Pending', 'Accepted', 'Collected'];

  @override
  Widget build(BuildContext context) {
    final current = status.index;

    return Column(
      children: [
        for (var i = 0; i < _steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 24,
                  child: Column(
                    children: [
                      _Dot(
                        state: i < current
                            ? _DotState.done
                            : i == current
                            ? _DotState.current
                            : _DotState.upcoming,
                      ),
                      if (i < _steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: i < current ? _green : _grey,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                        bottom: i < _steps.length - 1 ? 18 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _steps[i],
                          style: TextStyle(
                            fontSize: i == current ? 16 : 15,
                            fontWeight: i == current
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: i > current
                                ? const Color(0xFF8E9A94)
                                : const Color(0xFF1B2B22),
                          ),
                        ),
                        if (i < current)
                          const Text(
                            'completed',
                            style: TextStyle(
                                fontSize: 11, color: Color(0xFF6B7A72)),
                          )
                        else if (i == current &&
                            status != RequestStatus.collected)
                          const Text(
                            'TODAY',
                            style: TextStyle(
                                fontSize: 11, color: Color(0xFF6B7A72)),
                          )
                        else if (i == current)
                            const Text(
                              'completed',
                              style: TextStyle(
                                  fontSize: 11, color: Color(0xFF6B7A72)),
                            ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

enum _DotState { done, current, upcoming }

class _Dot extends StatelessWidget {
  final _DotState state;

  const _Dot({required this.state});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF1F6F45);

    switch (state) {
      case _DotState.done:
        return Container(
          width: 14,
          height: 14,
          margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          decoration: const BoxDecoration(color: green, shape: BoxShape.circle),
        );
      case _DotState.current:
        return Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: green, width: 2),
          ),
          child: Center(
            child: Container(
              width: 10,
              height: 10,
              decoration:
              const BoxDecoration(color: green, shape: BoxShape.circle),
            ),
          ),
        );
      case _DotState.upcoming:
        return Container(
          width: 14,
          height: 14,
          margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFB7C2BC), width: 1.5),
          ),
        );
    }
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF1B2B22),
          ),
        ),
        const SizedBox(width: 16),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 13.5, color: Color(0xFF1B2B22)),
          ),
        ),
      ],
    );
  }
}

class _ThumbPlaceholder extends StatelessWidget {
  const _ThumbPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFCDE8D7),
      child: const Icon(Icons.restaurant, color: AppColors.green, size: 20),
    );
  }
}