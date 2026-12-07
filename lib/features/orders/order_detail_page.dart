import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_back_button.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import 'order_models.dart';
import 'order_widgets.dart';
import 'orders_api.dart';

class OrderDetailPage extends ConsumerWidget {
  const OrderDetailPage({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(orderProvider(orderId));

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallback: '/orders'),
        title: Text('Commande n° $orderId'),
      ),
      body: async.when(
        data: (order) => _buildOrder(context, order),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(orderProvider(orderId)),
        ),
      ),
    );
  }

  Widget _buildOrder(BuildContext context, Order order) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            OrderBadges(order: order),
            const SizedBox(height: 12),
            Text(
              'Passée le ${formatDateTime(order.createdAt)}',
              style: const TextStyle(color: AppColors.muted),
            ),
            if (order.paymentStatus == 'paid' || order.paymentStatus == 'refunded')
              Text(
                'Paiement : ${operatorLabel(order.paymentMethod)}'
                '${(order.paymentReference ?? '').isNotEmpty ? ' · ${order.paymentReference}' : ''}',
                style: const TextStyle(color: AppColors.muted),
              ),
            if ((order.deliveryAddress ?? '').isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Livraison : ${order.deliveryAddress}',
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  for (final i in order.items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  i.productName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '${i.variantName} · ${i.quantity} × ${formatPrice(i.unitPrice)}',
                                  style: const TextStyle(
                                      color: AppColors.muted, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          Text(formatPrice(i.total)),
                        ],
                      ),
                    ),
                  const Divider(),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Total',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Text(
                        formatPrice(order.total),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (order.canPay) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => context.push('/pay/${order.id}'),
                child: Text('Payer ${formatPrice(order.total)}'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}