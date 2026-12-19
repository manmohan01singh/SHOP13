import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/fly_to_cart.dart';
import '../shop/shop_state.dart';

class WishlistScreen extends ConsumerWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopProvider);
    final products = ref.watch(productsProvider).value ?? const [];
    final saved = products.where((p) => shop.wishlist.contains(p.id)).toList();

    if (saved.isEmpty) {
      return EmptyState(
        icon: Icons.favorite_border,
        title: 'Your wishlist is empty',
        message: 'Tap the heart on any product to save it here for later.',
        actionLabel: 'Start exploring',
        onAction: () => context.go('/home'),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text('Wishlist', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text(
          '${saved.length} saved ${saved.length == 1 ? 'piece' : 'pieces'}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < saved.length; i++)
          FadeSlideIn(
            index: i,
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              child: Row(
                children: [
                  Pressable(
                    onTap: () => context.push('/product/${saved[i].id}'),
                    child: SizedBox(
                      width: 84,
                      height: 104,
                      child: ShopImage(
                        source: saved[i].imageAsset,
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
                          saved[i].brand.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10.5,
                            letterSpacing: 1.1,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warmGrey,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          saved[i].name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        RatingStars(
                          rating: saved[i].rating,
                          count: saved[i].ratingCount,
                        ),
                        const SizedBox(height: 7),
                        PriceText(product: saved[i]),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      IconButton(
                        tooltip: 'Remove from wishlist',
                        onPressed: () {
                          ref
                              .read(shopProvider.notifier)
                              .toggleWishlist(saved[i].id);
                          showShopToast(context, 'Removed from wishlist');
                        },
                        icon: const Icon(Icons.close),
                      ),
                      FilledButton(
                        onPressed: saved[i].inStock
                            ? () {
                                ref
                                    .read(shopProvider.notifier)
                                    .addToCart(saved[i]);
                                flyToCartFrom(context, saved[i].imageAsset);
                                showShopToast(
                                  context,
                                  '${saved[i].name} added to bag',
                                  actionLabel: 'View bag',
                                  onAction: () => context.go('/cart'),
                                );
                              }
                            : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        child: Text(
                          saved[i].inStock ? 'Add to Bag' : 'Sold out',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
