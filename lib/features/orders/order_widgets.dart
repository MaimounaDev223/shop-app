import 'package:flutter/material.dart';

import 'order_models.dart';

(Color, Color) _colors(String key) => switch (key) {
      'pending' => (const Color(0xFFFEF3C7), const Color(0xFF92400E)),
      'confirmed' || 'ready' => (const Color(0xFFDBEAFE), const Color(0xFF1E3A8A)),
      'delivered' || 'paid' => (const Color(0xFFDCFCE7), const Color(0xFF166534)),
      'cancelled' || 'failed' => (const Color(0xFFFEE2E2), const Color(0xFF991B1B)),
      _ => (const Color(0xFFE5E7EB), const Color(0xFF374151)),
    };

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.colorKey});

  final String label;
  final String colorKey;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colors(colorKey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class OrderBadges extends StatelessWidget {
  const OrderBadges({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        _Pill(
          label: orderStatusLabels[order.status] ?? order.status,
          colorKey: order.status,
        ),
        _Pill(
          label: paymentStatusLabels[order.paymentStatus] ?? order.paymentStatus,
          colorKey: order.paymentStatus,
        ),
      ],
    );
  }
}