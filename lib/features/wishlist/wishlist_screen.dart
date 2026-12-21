import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/fly_to_cart.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Audit P0-4: watch only the wishlist, not the whole shop state.
    final wishlist = ref.watch(shopProvider.select((s) => s.wishlist));
    final productsAsync = ref.watch(productsProvider);

    // Audit P0-20: loading/error are not "empty", and error has retry.
    return productsAsync.when(
      loading: () => const LoadingState(message: 'Loading your wishlist…'),
      error: (_, _) => LoadErrorState(
        message: 'Your wishlist could not be loaded. Please try again.',
        onRetry: () => ref.invalidate(productsProvider),
      ),
      data: (products) {
        final saved = products.where((p) => wishlist.contains(p.id)).toList();
        if (saved.isEmpty) {
          // Bluorng empty state: message + Shop now pill, then
          // recommendations + collections below.
          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.page,
              AppSpacing.page,
              144,
            ),
            children: [
              const _WishlistHeader(),
              const SizedBox(height: AppSpacing.xl),
              const Icon(
                Icons.favorite_border,
                size: 44,
                color: AppColors.charcoal,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Your wishlist is empty',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Tap the heart on any product to save it here for later.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.warmGrey),
              ),
              const SizedBox(height: AppSpacing.lg),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: () => context.go('/home'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, AppSpacing.buttonHeight),
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                  ),
                  child: const Text('Shop now'),
                ),
              ),
              _EmptyRecommendations(products: products),
            ],
          );
        }
        // Audit P1-30/P0-14: builder list with keys + nav clearance.
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.page,
            AppSpacing.page,
            144,
          ),
          itemCount: saved.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _WishlistHeader(),
                  const SizedBox(height: 4),
                  Text(
                    '${saved.length} saved ${saved.length == 1 ? 'piece' : 'pieces'}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              );
            }
            final product = saved[index - 1];
            return _WishlistTile(key: ValueKey(product.id), product: product);
          },
        );
      },
    );
  }
}

/// Wishlist title + top cart icon with badge (fly target), so
/// Add to Bag here flies to a visible cart like every other page.
class _WishlistHeader extends ConsumerWidget {
  const _WishlistHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (count, pulse) = ref.watch(
      shopProvider.select((s) => (s.cartCount, s.cartPulse)),
    );
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              'Wishlist',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),
        ),
        CartIconButton(
          count: count,
          pulse: pulse,
          flyTarget: true,
          onTap: () => context.go('/cart'),
        ),
      ],
    );
  }
}

bool _sheetOpen = false;

class _WishlistTile extends ConsumerWidget {
  const _WishlistTile({super.key, required this.product});
  final Product product;

  Future<void> _addToBag(BuildContext context, WidgetRef ref) async {
    if (_sheetOpen) return; // double-tap: one sheet only
    _sheetOpen = true;
    try {
      await _addToBagInner(context, ref);
    } finally {
      _sheetOpen = false;
    }
  }

  Future<void> _addToBagInner(BuildContext context, WidgetRef ref) async {
    if (!product.isActive || !product.inStock) return;
    // Audit P0-15: never silently pick a size. One size = no sheet.
    String? size = product.sizes.length <= 1
        ? product.sizes.firstOrNull ?? 'Free Size'
        : null;
    if (size == null) {
      size = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.lg,
              AppSpacing.page,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose a size',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.name} · ${product.colours.first.name}',
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final s in product.sizes)
                      Semantics(
                        button: true,
                        label: 'Size $s',
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(sheetContext, s),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(56, 48),
                          ),
                          child: Text(s),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      if (size == null || !context.mounted) return;
    }
    ref.read(shopProvider.notifier).addToCart(product, size: size);
    flyToCartFrom(context, product.imageAsset);
    Future<void>.delayed(const Duration(milliseconds: 2900), () {
      if (!context.mounted) return;
      showShopToast(
        context,
        'Added to bag · Size $size',
        actionLabel: 'View bag',
        onAction: () => context.go('/cart'),
      );
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Pressable(
            semanticLabel: 'View ${product.name}',
            onTap: () => context.push('/product/${product.id}'),
            child: SizedBox(
              width: 88,
              height: 110,
              child: ShopImage(
                source: product.imageAsset,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                // No fake "0.0 (0)" for unrated products.
                if (product.ratingCount > 0) ...[
                  RatingStars(
                    rating: product.rating,
                    count: product.ratingCount,
                  ),
                  const SizedBox(height: 7),
                ],
                PriceText(product: product),
                const SizedBox(height: 5),
                Text(
                  !product.isActive
                      ? 'No longer available'
                      : !product.inStock
                      ? 'Out of stock'
                      : product.stock <= 5
                      ? 'Only ${product.stock} left'
                      : 'In stock',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: product.inStock
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: () {
                  ref.read(shopProvider.notifier).toggleWishlist(product.id);
                  // Audit P1-13: removal is undoable.
                  ScaffoldMessenger.of(context).clearSnackBars();
                  showShopToast(
                    context,
                    'Removed from wishlist',
                    actionLabel: 'Undo',
                    onAction: () => ref
                        .read(shopProvider.notifier)
                        .toggleWishlist(product.id),
                  );
                },
                icon: Icon(
                  Icons.close,
                  semanticLabel: 'Remove ${product.name} from wishlist',
                ),
              ),
              FilledButton(
                onPressed: product.isActive && product.inStock
                    ? () => _addToBag(context, ref)
                    : null,
                style: FilledButton.styleFrom(
                  // Audit P1-3: 48dp target (was 42dp).
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: Text(
                  !product.isActive
                      ? 'Unavailable'
                      : product.inStock
                      ? 'Add to bag'
                      : 'Out of stock',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bluorng-style empty-wishlist recommendations: the empty page still
/// shops. Heart saves straight back into the wishlist.
class _EmptyRecommendations extends ConsumerWidget {
  const _EmptyRecommendations({required this.products});
  final List<Product> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pool = products.where((p) => p.isActive && p.inStock).toList()
      ..sort((a, b) {
        int score(Product p) => (p.isFeatured ? 2 : 0) + (p.isNew ? 1 : 0);
        final byScore = score(b).compareTo(score(a));
        return byScore != 0 ? byScore : a.name.compareTo(b.name);
      });
    final recommended = pool.take(8).toList();
    if (recommended.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          header: true,
          child: Text(
            'Recommended for you',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: recommended.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final product = recommended[i];
              return SizedBox(
                width: 148,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        Pressable(
                          semanticLabel: 'View ${product.name}',
                          onTap: () => context.push('/product/${product.id}'),
                          child: SizedBox(
                            width: 148,
                            height: 150,
                            child: ShopImage(
                              source: product.imageAsset,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 6,
                          right: 6,
                          child: IconButton(
                            onPressed: () {
                              ref
                                  .read(shopProvider.notifier)
                                  .toggleWishlist(product.id);
                              ScaffoldMessenger.of(context).clearSnackBars();
                              showShopToast(
                                context,
                                'Saved to wishlist',
                                actionLabel: 'View wishlist',
                                onAction: () => context.go('/wishlist'),
                              );
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.white,
                              minimumSize: const Size(44, 44),
                            ),
                            icon: Icon(
                              Icons.favorite_border,
                              size: 20,
                              color: AppColors.charcoal,
                              semanticLabel: 'Save ${product.name} to wishlist',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    PriceText(product: product),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Shop collections',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final department in Department.values)
              ActionChip(
                label: Text(department.label),
                backgroundColor: AppColors.peach,
                side: const BorderSide(color: AppColors.border),
                onPressed: () {
                  ref.read(shopProvider.notifier).setDepartment(department);
                  context.go('/shop/${department.name}/all');
                },
              ),
          ],
        ),
      ],
    );
  }
}
