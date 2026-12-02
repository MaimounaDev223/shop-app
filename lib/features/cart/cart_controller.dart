import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../catalog/catalog_models.dart';

class CartLine {
  const CartLine({
    required this.product,
    required this.variant,
    required this.quantity,
  });

  final Product product;
  final Variant variant;
  final int quantity;

  int get total => variant.price * quantity;

  CartLine copyWith({int? quantity}) => CartLine(
        product: product,
        variant: variant,
        quantity: quantity ?? this.quantity,
      );
}

class CartController extends Notifier<List<CartLine>> {
  static const maxPerLine = 20;

  @override
  List<CartLine> build() => const [];

  int _limit(Variant v) => v.stock < maxPerLine ? v.stock : maxPerLine;

  int _cap(int quantity, Variant v) {
    final max = _limit(v);
    if (quantity > max) return max;
    return quantity < 1 ? 1 : quantity;
  }

  void add(Product product, Variant variant, int quantity) {
    if (_limit(variant) < 1) return;
    final i = state.indexWhere((l) => l.variant.id == variant.id);
    if (i == -1) {
      state = [
        ...state,
        CartLine(
          product: product,
          variant: variant,
          quantity: _cap(quantity, variant),
        ),
      ];
    } else {
      final line = state[i];
      final updated = line.copyWith(
        quantity: _cap(line.quantity + quantity, variant),
      );
      state = [...state]..[i] = updated;
    }
  }

  void setQuantity(int variantId, int quantity) {
    if (quantity < 1) return remove(variantId);
    state = [
      for (final l in state)
        if (l.variant.id == variantId)
          l.copyWith(quantity: _cap(quantity, l.variant))
        else
          l,
    ];
  }

  void remove(int variantId) {
    state = state.where((l) => l.variant.id != variantId).toList();
  }

  void clear() => state = const [];
}

final cartProvider =
    NotifierProvider<CartController, List<CartLine>>(CartController.new);

final cartTotalProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).fold(0, (sum, l) => sum + l.total),
);

final cartCountProvider = Provider<int>(
  (ref) => ref.watch(cartProvider).fold(0, (sum, l) => sum + l.quantity),
);