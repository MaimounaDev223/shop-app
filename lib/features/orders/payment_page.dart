import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_back_button.dart';
import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import 'order_models.dart';
import 'orders_api.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  String _operator = 'orange';
  bool _loading = false;
  String? _error;
  Order? _paidOrder;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final phone = _phone.text.replaceAll(RegExp(r'\s'), '');
      final result = await ref
          .read(ordersApiProvider)
          .pay(widget.orderId, _operator, phone);
      if (!mounted) return;
      if (result.success) {
        ref.invalidate(ordersProvider);
        ref.invalidate(orderProvider(widget.orderId));
        setState(() => _paidOrder = result.order);
      } else {
        setState(() => _error = result.message);
      }
    } catch (e) {
      if (!mounted) return;
      // 409 : la commande est déjà payée (ou annulée). On recharge son état.
      if (e is DioException && e.response?.statusCode == 409) {
        ref.invalidate(orderProvider(widget.orderId));
      }
      setState(() => _error = apiErrorMessage(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(orderProvider(widget.orderId));

    if (_paidOrder != null) {
      return _SuccessView(order: _paidOrder!);
    }

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallback: '/orders'),
        title: const Text('Paiement'),
      ),
      body: async.when(
        data: (order) {
          if (order.paymentStatus == 'paid') {
            return _AlreadyDone(
              message: 'Cette commande est déjà payée.',
              orderId: order.id,
            );
          }
          if (order.status == 'cancelled') {
            return _AlreadyDone(
              message: 'Cette commande a été annulée.',
              orderId: order.id,
            );
          }
          return _buildForm(order);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorView(
          error: e,
          onRetry: () => ref.invalidate(orderProvider(widget.orderId)),
        ),
      ),
    );
  }

  Widget _buildForm(Order order) {
    final label =
        _operator == 'orange' ? 'Numéro Orange Money' : 'Numéro Moov Money';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Commande n° ${order.id}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    for (final i in order.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${i.quantity} × ${i.productName} (${i.variantName})',
                                style: const TextStyle(
                                    color: AppColors.muted, fontSize: 13),
                              ),
                            ),
                            Text(formatPrice(i.total),
                                style: const TextStyle(fontSize: 13)),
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
              const SizedBox(height: 20),
              Text('Payer avec', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _OperatorCard(
                label: 'Orange Money Mali',
                tint: const Color(0xFFFFEDD5),
                selected: _operator == 'orange',
                onTap: () => setState(() => _operator = 'orange'),
              ),
              const SizedBox(height: 10),
              _OperatorCard(
                label: 'Moov Money Mali',
                tint: const Color(0xFFDBEAFE),
                selected: _operator == 'moov',
                onTap: () => setState(() => _operator = 'moov'),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: label,
                  hintText: '70 00 00 01',
                  // À retirer avant une vraie mise en service.
                  helperText: 'Test : un numéro qui se termine par 0 est refusé.',
                ),
                validator: (v) {
                  final value = (v ?? '').replaceAll(RegExp(r'\s'), '');
                  return RegExp(r'^(\+223)?[0-9]{8}$').hasMatch(value)
                      ? null
                      : 'Saisissez un numéro de 8 chiffres.';
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _loading ? null : _pay,
                child: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text('Payer ${formatPrice(order.total)}'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go('/orders/${order.id}'),
                child: const Text('Payer plus tard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OperatorCard extends StatelessWidget {
  const _OperatorCard({
    required this.label,
    required this.tint,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color tint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                // À remplacer par le logo officiel de l'opérateur.
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.phone_android, color: AppColors.muted),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const Text(
                        'Paiement mobile',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_circle, color: AppColors.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AlreadyDone extends StatelessWidget {
  const _AlreadyDone({required this.message, required this.orderId});

  final String message;
  final int orderId;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(220, 54)),
            onPressed: () => context.go('/orders/$orderId'),
            child: const Text('Voir ma commande'),
          ),
        ],
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 40,
                    backgroundColor: Color(0xFF16A34A),
                    child: Icon(Icons.check, color: Colors.white, size: 44),
                  ),
                  const SizedBox(height: 20),
                  Text('Paiement réussi !',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    'Commande n° ${order.id} · ${formatPrice(order.total)}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Payée via ${operatorLabel(order.paymentMethod)}',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  if ((order.paymentReference ?? '').isNotEmpty)
                    Text(
                      'Référence : ${order.paymentReference}',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: () => context.go('/orders/${order.id}'),
                    child: const Text('Voir ma commande'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Continuer mes achats'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}