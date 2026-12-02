import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import '../auth/auth_controller.dart';
import '../catalog/catalog_models.dart';
import '../catalog/catalog_providers.dart';
import '../catalog/product_card.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _controller = PageController(viewportFraction: 0.92);
  int _page = 0;

  // Textes à adapter librement : ce sont des exemples.
  static const _banners = [
    (
      subtitle: 'Maquillage',
      title: 'Trouvez votre teinte',
      colors: [Color(0xFFDB2777), Color(0xFF9D174D)],
      target: '/shop?category=maquillage',
    ),
    (
      subtitle: 'Cheveux',
      title: 'Des soins pour vos cheveux',
      colors: [Color(0xFFA21CAF), Color(0xFF701A75)],
      target: '/shop?category=cheveux',
    ),
    (
      subtitle: 'Nouveautés',
      title: 'Les derniers produits arrivés',
      colors: [Color(0xFFBE185D), Color(0xFF831843)],
      target: '/shop',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).value;
    final categories = ref.watch(categoriesProvider);
    final latest = ref.watch(latestProductsProvider);
    final all = ref.watch(productsProvider((category: null, search: null)));

    final name = (user?['name'] as String?) ?? '';
    final firstName = name.split(' ').first;
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      firstName.isEmpty ? 'Bonjour' : 'Bonjour, $firstName',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    Text(
                      'Éclat',
                      style: textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => context.go('/profile'),
                customBorder: const CircleBorder(),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: TextField(
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'Rechercher un produit',
              prefixIcon: Icon(Icons.search),
            ),
            onSubmitted: (v) {
              final q = v.trim();
              if (q.isNotEmpty) {
                context.go('/shop?search=${Uri.encodeQueryComponent(q)}');
              }
            },
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              final b = _banners[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _Banner(
                  subtitle: b.subtitle,
                  title: b.title,
                  colors: b.colors,
                  onTap: () => context.go(b.target),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < _banners.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 18 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page ? AppColors.primary : AppColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        const _SectionTitle(title: 'Catégories'),
        const SizedBox(height: 12),
        categories.when(
          data: (list) {
            final items = [for (final c in list) ...[c, ...c.children]];
            return SizedBox(
              height: 98,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(width: 16),
                itemBuilder: (_, i) => _CategoryBubble(category: items[i]),
              ),
            );
          },
          loading: () => const _Loading(),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () => ref.invalidate(categoriesProvider),
          ),
        ),
        const SizedBox(height: 24),
        _SectionTitle(
          title: 'Nouveautés',
          onSeeAll: () => context.go('/shop'),
        ),
        const SizedBox(height: 12),
        latest.when(
          data: (list) => list.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text('Aucun produit pour le moment.'),
                )
              : SizedBox(
                  height: 240,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: list.length > 8 ? 8 : list.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (_, i) => SizedBox(
                      width: 160,
                      child: ProductCard(product: list[i]),
                    ),
                  ),
                ),
          loading: () => const _Loading(),
          error: (e, _) => ErrorView(
            error: e,
            onRetry: () => ref.invalidate(latestProductsProvider),
          ),
        ),
        const SizedBox(height: 24),
        const _SectionTitle(title: 'Nos produits'),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: all.when(
            data: (list) => Column(
              children: [
                ProductGrid(products: list.take(6).toList(), shrinkWrap: true),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () => context.go('/shop'),
                  child: const Text('Voir tous les produits'),
                ),
              ],
            ),
            loading: () => const _Loading(),
            error: (e, _) => ErrorView(
              error: e,
              onRetry: () => ref.invalidate(productsProvider),
            ),
          ),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.onSeeAll});

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          if (onSeeAll != null)
            TextButton(onPressed: onSeeAll, child: const Text('Voir tout')),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.subtitle,
    required this.title,
    required this.colors,
    required this.onTap,
  });

  final String subtitle;
  final String title;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Découvrir',
                    style: TextStyle(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBubble extends StatelessWidget {
  const _CategoryBubble({required this.category});

  final Category category;

  @override
  Widget build(BuildContext context) {
    final initial = category.name.characters.first.toUpperCase();

    return InkWell(
      onTap: () => context.go('/shop?category=${category.slug}'),
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFFBCFE8), Color(0xFFFDE7D3)],
                ),
              ),
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              category.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}