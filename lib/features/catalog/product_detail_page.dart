import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import '../cart/cart_controller.dart';
import 'catalog_models.dart';
import 'catalog_providers.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  const ProductDetailPage({super.key, required this.productId});

  final int productId;

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  int? _variantId;
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(productProvider(widget.productId));

    return async.when(
      data: _buildProduct,
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: e,
          onRetry: () => ref.invalidate(productProvider(widget.productId)),
        ),
      ),
    );
  }

  Widget _buildProduct(Product p) {
    final variants = p.variants;
    final selected = variants.where((v) => v.id == _variantId).firstOrNull ??
        variants.where((v) => v.stock > 0).firstOrNull ??
        variants.firstOrNull;
    final maxQty =
        selected == null ? 0 : (selected.stock < 20 ? selected.stock : 20);
    final qty = _qty > maxQty ? maxQty : _qty;
    final canAdd = selected != null && maxQty > 0;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              SizedBox(
                height: 280,
                child: ProductImage(path: p.imagePath, radius: 24),
              ),
              const SizedBox(height: 20),
              Text(p.name, style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              if (selected != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formatPrice(selected.price),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      selected.stock > 0
                          ? 'En stock : ${selected.stock}'
                          : 'Épuisé',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                  ],
                ),
              if (variants.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Variante',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final v in variants)
                      ChoiceChip(
                        label: Text(v.name),
                        selected: selected?.id == v.id,
                        onSelected: v.stock > 0
                            ? (_) => setState(() {
                                  _variantId = v.id;
                                  _qty = 1;
                                })
                            : null,
                      ),
                  ],
                ),
              ],
              if ((p.description ?? '').isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  p.description!,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.muted,
                    height: 1.5,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Quantité',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Moins',
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: qty > 1 ? () => setState(() => _qty = qty - 1) : null,
                  ),
                  SizedBox(
                    width: 32,
                    child: Text('$qty', textAlign: TextAlign.center),
                  ),
                  IconButton(
                    tooltip: 'Plus',
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed:
                        qty < maxQty ? () => setState(() => _qty = qty + 1) : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: FilledButton(
                                onPressed: canAdd
                    ? () {
                        ref.read(cartProvider.notifier).add(p, selected, qty);
                        // On garde le routeur et le messager avant de quitter l'écran.
                        final router = GoRouter.of(context);
                        final messenger = ScaffoldMessenger.of(context);
                        messenger
                          ..clearSnackBars()
                          ..showSnackBar(
                            SnackBar(
                              content: Text('${p.name} ajouté au panier'),
                              persist: false,
                              duration: const Duration(seconds: 3),
                              action: SnackBarAction(
                                label: 'Voir',
                                onPressed: () => router.go('/cart'),
                              ),
                            ),
                          );
                      }
                    : null,
                child: Text(canAdd ? 'Ajouter au panier' : 'Indisponible'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}