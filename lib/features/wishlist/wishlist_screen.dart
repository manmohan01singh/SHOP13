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
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.page,
                  AppSpacing.page,
                  0,
                ),
                child: Semantics(
                  header: true,
                  child: Text(
                    'Wishlist',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
              ),
              Expanded(
                child: EmptyState(
                  icon: Icons.favorite_border,
                  title: 'Your wishlist is empty',
                  message:
                      'Tap the heart on any product to save it here for later.',
                  actionLabel: 'Start exploring',
                  onAction: () => context.go('/home'),
                ),
              ),
            ],
          );
        }
        // Audit P1-30/P0-14: builder list with keys + nav clearance.
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.page,
            AppSpacing.page,
            AppSpacing.bottomNavClearance,
          ),
          itemCount: saved.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      'Wishlist',
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                  ),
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

class _WishlistTile extends ConsumerWidget {
  const _WishlistTile({super.key, required this.product});
  final Product product;

  Future<void> _addToBag(BuildContext context, WidgetRef ref) async {
    // Audit P0-15: never silently pick a size. One size = no sheet.
    String? size = product.sizes.length == 1 ? product.sizes.first : null;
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
    showShopToast(
      context,
      '${product.name} (size $size) added to bag',
      actionLabel: 'View bag',
      onAction: () => context.go('/cart'),
    );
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
                  product.brand.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warmGrey,
                  ),
                ),
                const SizedBox(height: 3),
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
                  !product.inStock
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
                tooltip: 'Remove ${product.name} from wishlist',
                onPressed: () {
                  ref.read(shopProvider.notifier).toggleWishlist(product.id);
                  // Audit P1-13: removal is undoable.
                  showShopToast(
                    context,
                    'Removed from wishlist',
                    actionLabel: 'Undo',
                    onAction: () => ref
                        .read(shopProvider.notifier)
                        .toggleWishlist(product.id),
                  );
                },
                icon: const Icon(Icons.close),
              ),
              FilledButton(
                onPressed: product.inStock
                    ? () => _addToBag(context, ref)
                    : null,
                style: FilledButton.styleFrom(
                  // Audit P1-3: 48dp target (was 42dp).
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: Text(product.inStock ? 'Add to bag' : 'Out of stock'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
