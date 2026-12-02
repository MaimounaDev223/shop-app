import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import 'catalog_models.dart';

typedef ProductQuery = ({String? category, String? search});

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final res = await ref.read(dioProvider).get('/categories');
  return (res.data as List)
      .map((e) => Category.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
});

/// Première page (20 produits) du catalogue, avec filtre et recherche facultatifs.
final productsProvider = FutureProvider.family<List<Product>, ProductQuery>((
  ref,
  query,
) async {
  final res = await ref
      .read(dioProvider)
      .get(
        '/products',
        queryParameters: {
          if (query.category != null && query.category!.isNotEmpty)
            'category': query.category,
          if (query.search != null && query.search!.isNotEmpty)
            'search': query.search,
        },
      );
  final data = (res.data as Map)['data'] as List;
  return data
      .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
});

final productProvider = FutureProvider.family<Product, int>((ref, id) async {
  final res = await ref.read(dioProvider).get('/products/$id');
  return Product.fromJson(Map<String, dynamic>.from(res.data as Map));
});

final latestProductsProvider = FutureProvider<List<Product>>((ref) async {
  final res = await ref
      .read(dioProvider)
      .get('/products', queryParameters: {'sort': 'latest'});
  final data = (res.data as Map)['data'] as List;
  return data
      .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
});
