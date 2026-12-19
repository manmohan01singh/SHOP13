import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/models.dart';
import '../../features/shop/shop_state.dart';
import '../theme/app_theme.dart';
import 'aurora.dart';
import 'common.dart';
import 'fly_to_cart.dart';

/// Premium product card used in rails and grids everywhere.
class ProductCard extends ConsumerStatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.width,
    this.heroSuffix = '',
  });
  final Product product;
  final double? width;
  final String heroSuffix;

  @override
  ConsumerState<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<ProductCard> {
  final _imageKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final width = widget.width;
    final wishlisted = ref.watch(
      shopProvider.select((s) => s.wishlist.contains(product.id)),
    );
    final card = Pressable(
      semanticLabel: '${product.name}, ${formatRupees(product.pricePaise)}',
      onTap: () {
        ref.read(shopProvider.notifier).markViewed(product.id);
        context.push('/product/${product.id}');
      },
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'product-${product.id}${widget.heroSuffix}',
                    child: ShopImage(
                      key: _imageKey,
                      source: product.imageAsset,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadius.lg),
                      ),
                    ),
                  ),
                  if (product.discountPercent > 0)
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: AppGradients.primary,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          boxShadow: AppGlow.terracotta,
                        ),
                        child: Text(
                          '-${product.discountPercent}%',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (!product.inStock)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.cream.withValues(alpha: 0.72),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(AppRadius.lg),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          'Out of stock',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  // Frosted blur strip at the photo bottom, text on it
                  // (owner reference: har photo thalle blur strip, os
                  // uper text). Translucent gradient, no BackdropFilter
                  // (stability on phone web).
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    // Frosted glass strip. NOT BackdropFilter: real blur
                    // on every card killed scroll FPS on the owner's
                    // phone (2/10). Nav keeps the one real blur.
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.white.withValues(alpha: 0.45),
                            AppColors.white.withValues(alpha: 0.88),
                          ],
                        ),
                        border: Border(
                          top: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.7),
                          ),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  product.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                PriceText(product: product),
                              ],
                            ),
                          ),
                          _AddButton(product: product, imageKey: _imageKey),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: _WishlistButton(
                      product: product,
                      wishlisted: wishlisted,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 9, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      product.brand.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w700,
                        color: AppColors.warmGrey,
                      ),
                    ),
                  ),
                  RatingStars(
                    rating: product.rating,
                    count: product.ratingCount,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return card;
  }
}

class _WishlistButton extends ConsumerWidget {
  const _WishlistButton({required this.product, required this.wishlisted});
  final Product product;
  final bool wishlisted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () {
          final added = ref
              .read(shopProvider.notifier)
              .toggleWishlist(product.id);
          showShopToast(
            context,
            added ? 'Saved to your wishlist' : 'Removed from wishlist',
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: AnimatedScale(
            scale: wishlisted ? 1.18 : 1,
            duration: AppMotion.normal,
            curve: Curves.easeOutBack,
            child: Icon(
              wishlisted ? Icons.favorite : Icons.favorite_border,
              size: 20,
              color: wishlisted ? AppColors.terracotta : AppColors.charcoal,
            ),
          ),
        ),
      ),
    );
  }
}

class _AddButton extends ConsumerWidget {
  const _AddButton({required this.product, required this.imageKey});
  final Product product;
  final GlobalKey imageKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        gradient: product.inStock ? AppGradients.primary : null,
        color: product.inStock ? null : AppColors.border,
        shape: BoxShape.circle,
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: product.inStock
              ? () async {
                  // Size picker (audit P0-15): never silently pick S.
                  String? chosenSize;
                  if (product.sizes.length > 1) {
                    chosenSize = await showModalBottomSheet<String>(
                      context: context,
                      builder: (sheetContext) => SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Select size — ${product.name}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 10,
                                children: [
                                  for (final size in product.sizes)
                                    ChoiceChip(
                                      label: Text(size),
                                      selected: false,
                                      onSelected: (_) =>
                                          Navigator.pop(sheetContext, size),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                    if (chosenSize == null || !context.mounted) return;
                  }
                  ref
                      .read(shopProvider.notifier)
                      .addToCart(product, size: chosenSize);
                  // Fly from the product photo itself, not the small button,
                  // so the packing flight is unmistakable.
                  final imageContext = imageKey.currentContext;
                  if (imageContext != null) {
                    flyToCartFrom(imageContext, product.imageAsset);
                  } else {
                    flyToCartFrom(context, product.imageAsset);
                  }
                  Future<void>.delayed(const Duration(milliseconds: 650), () {
                    if (context.mounted) {
                      showShopToast(
                        context,
                        '${product.name} added to bag',
                        actionLabel: 'View bag',
                        onAction: () => context.go('/cart'),
                      );
                    }
                  });
                }
              : null,
          child: const Padding(
            padding: EdgeInsets.all(9),
            child: Icon(Icons.add, size: 20, color: AppColors.white),
          ),
        ),
      ),
    );
  }
}

/// Horizontal product rail with staggered entrances.
class ProductRail extends StatelessWidget {
  const ProductRail({super.key, required this.products, this.heroSuffix = ''});
  final List<Product> products;
  final String heroSuffix;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.page,
          vertical: 12,
        ),
        child: Text('Nothing here yet — check back soon.'),
      );
    }
    return SizedBox(
      height: 342,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) => RepaintBoundary(
          child: FadeSlideIn(
            index: index,
            child: ProductCard(
              product: products[index],
              width: 196,
              heroSuffix: heroSuffix,
            ),
          ),
        ),
      ),
    );
  }
}
