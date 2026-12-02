import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets.dart';
import 'catalog_models.dart';
import 'catalog_providers.dart';
import 'product_card.dart';

String? _categoryName(List<Category>? cats, String? slug) {
  if (cats == null || slug == null) return null;
  for (final c in cats) {
    if (c.slug == slug) return c.name;
    for (final ch in c.children) {
      if (ch.slug == slug) return ch.name;
    }
  }
  return null;
}

class ShopPage extends ConsumerWidget {
  const ShopPage({super.key, this.category, this.search});

  final String? category;
  final String? search;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = (category: category, search: search);
    final products = ref.watch(productsProvider(query));
    final cats = ref.watch(categoriesProvider).value;

    final title = (search != null && search!.isNotEmpty)
        ? 'Résultats pour « $search »'
        : (_categoryName(cats, category) ?? 'Produits');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 16, 20, 0),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Retour',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go(category != null ? '/categories' : '/'),
              ),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: products.when(
            data: (list) => list.isEmpty
                ? const Center(child: Text('Aucun produit trouvé.'))
                : ProductGrid(products: list),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ErrorView(
              error: e,
              onRetry: () => ref.invalidate(productsProvider(query)),
            ),
          ),
        ),
      ],
    );
  }
}