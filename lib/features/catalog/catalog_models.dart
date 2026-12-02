class Variant {
  const Variant({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
  });

  final int id;
  final String name;
  final int price;
  final int stock;

  factory Variant.fromJson(Map<String, dynamic> j) => Variant(
    id: j['id'] as int,
    name: j['name'] as String,
    price: (j['price'] as num).toInt(),
    stock: (j['stock_quantity'] as num).toInt(),
  );
}

class Product {
  const Product({
    required this.id,
    required this.name,
    this.description,
    this.imagePath,
    required this.variants,
  });

  final int id;
  final String name;
  final String? description;
  final String? imagePath;
  final List<Variant> variants;

  int get minPrice => variants.isEmpty
      ? 0
      : variants.map((v) => v.price).reduce((a, b) => a < b ? a : b);

  bool get inStock => variants.any((v) => v.stock > 0);

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'] as int,
    name: j['name'] as String,
    description: j['description'] as String?,
    imagePath: ((j['image_url'] as String?)?.isNotEmpty ?? false)
        ? j['image_url'] as String
        : j['image_path'] as String?,
    variants: ((j['variants'] as List?) ?? [])
        .map((v) => Variant.fromJson(Map<String, dynamic>.from(v as Map)))
        .toList(),
  );
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.children,
  });

  final int id;
  final String name;
  final String slug;
  final List<Category> children;

  factory Category.fromJson(Map<String, dynamic> j) => Category(
    id: j['id'] as int,
    name: j['name'] as String,
    slug: j['slug'] as String,
    children: ((j['children'] as List?) ?? [])
        .map((c) => Category.fromJson(Map<String, dynamic>.from(c as Map)))
        .toList(),
  );
}
