import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/models.dart';
import '../../features/shop/shop_state.dart';
import '../theme/app_theme.dart';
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
      semanticLabel:
          '${product.name}, ${formatRupees(product.pricePaise)}'
          '${product.colours.isEmpty ? '' : ', colours ${product.colours.map((c) => c.name).join(', ')}'}',
      onTap: () {
        ref.read(shopProvider.notifier).markViewed(product.id);
        context.push('/product/${product.id}');
      },
      child: Container(
        width: width,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: const Color(0xFFE7E7E7)),
        ),
        // Clip so photo + info strip follow the rounded card corners
        // (strip's square corners used to poke past the radius).
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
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
                          top: Radius.circular(AppRadius.md),
                        ),
                      ),
                    ),
                    if (_badgeLabel(product) != null)
                      Positioned(
                        left: 10,
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            _badgeLabel(product)!,
                            style: const TextStyle(
                              color: AppColors.charcoal,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),
                    if (!product.inStock)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.72),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(AppRadius.md),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.charcoal,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: const Text(
                              'Out of stock',
                              style: TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      right: 4,
                      top: 4,
                      child: _WishlistButton(
                        product: product,
                        wishlisted: wishlisted,
                      ),
                    ),
                  ],
                ),
              ),
              // Reference card: photo full on top, then name + price +
              // colour dots below it. No brand/studio text on the card.
              Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 12),
                decoration: BoxDecoration(
                  // Near-solid strip: name/price contrast no longer
                  // depends on how dark the photo is underneath.
                  color: AppColors.white,
                  border: const Border(
                    top: BorderSide(color: Color(0xFFE7E7E7)),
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
                            // 2 lines (audit P1-6): names were cut
                            // to "Oversized Clo…" on one line.
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                              color: AppColors.charcoal,
                            ),
                          ),
                          const SizedBox(height: 3),
                          ProductPriceLine(product: product),
                          const SizedBox(height: 7),
                          _ColourwaySwatches(product: product),
                        ],
                      ),
                    ),
                    _AddButton(product: product, imageKey: _imageKey),
                  ],
                ),
              ),
            ],
          ),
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
    return Semantics(
      button: true,
      label: wishlisted
          ? 'Remove ${product.name} from wishlist'
          : 'Save ${product.name} to wishlist',
      child: Material(
        color: AppColors.white,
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
          // 44dp touch target (audit P1-3): 20 icon + 12 padding x2.
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: AnimatedScale(
              scale: wishlisted ? 1.18 : 1,
              duration: AppMotion.normal,
              curve: Curves.easeOutBack,
              child: Icon(
                wishlisted ? Icons.favorite : Icons.favorite_border,
                size: 20,
                color: AppColors.charcoal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String? _badgeLabel(Product product) {
  if (!product.inStock) return 'SOLD OUT';
  if (product.isBestSeller) return 'BESTSELLER';
  if (product.isNew) return 'NEW';
  if (product.isTrending) return 'TRENDING';
  if (product.discountPercent > 0) return '${product.discountPercent}% OFF';
  return null;
}

bool _quickAddOpen = false;

class _AddButton extends ConsumerWidget {
  const _AddButton({required this.product, required this.imageKey});
  final Product product;
  final GlobalKey imageKey;

  Future<void> _quickAdd(BuildContext context, WidgetRef ref) async {
    if (_quickAddOpen) return; // double-tap: one sheet only
    _quickAddOpen = true;
    try {
      await _quickAddInner(context, ref);
    } finally {
      _quickAddOpen = false;
    }
  }

  Future<void> _quickAddInner(BuildContext context, WidgetRef ref) async {
    // Quick-add sheet always opens (even sold out) so sizes show
    // their sold-out state instead of a dead button.
    final choice = await showModalBottomSheet<({String size, String? colour})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _QuickAddSheet(product: product),
    );
    if (choice == null || !context.mounted || !product.inStock) return;
    // Let the sheet finish closing so the fly-to-cart is visible.
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!context.mounted) return;
    ref
        .read(shopProvider.notifier)
        .addToCart(product, size: choice.size, colourName: choice.colour);
    final imageContext = imageKey.currentContext;
    if (imageContext != null) {
      flyToCartFrom(imageContext, product.imageAsset);
    } else {
      flyToCartFrom(context, product.imageAsset);
    }
    Future<void>.delayed(const Duration(milliseconds: 2900), () {
      if (context.mounted) {
        showShopToast(
          context,
          'Added to bag · Size ${choice.size}',
          actionLabel: 'View bag',
          onAction: () => context.go('/cart'),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: product.inStock
          ? 'Quick add ${product.name} to bag'
          : '${product.name} sold out, view sizes',
      child: Container(
        // Bigger + (Bluorng v2): 44 visual, 24 icon.
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: product.inStock ? AppColors.charcoal : AppColors.peach,
          shape: BoxShape.circle,
          border: product.inStock ? null : Border.all(color: AppColors.border),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _quickAdd(context, ref),
            child: Icon(
              Icons.add,
              size: 24,
              color: product.inStock ? AppColors.white : AppColors.warmGrey,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bluorng-style quick add: thumb + name + price, colour chips when
/// there is a choice, size pills; sold-out sizes are strikethrough
/// and disabled. Stock is product-level in the catalogue, so a
/// sold-out product strikes through every size honestly.
class _QuickAddSheet extends StatefulWidget {
  const _QuickAddSheet({required this.product});
  final Product product;

  @override
  State<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<_QuickAddSheet> {
  String? _colour;
  String? _size;

  @override
  void initState() {
    super.initState();
    _colour = widget.product.colours.firstOrNull?.name;
    if (widget.product.sizes.length <= 1) {
      _size = widget.product.sizes.firstOrNull ?? 'Free Size';
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final soldOut = !product.inStock;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 80,
                  child: ShopImage(
                    source: product.imageAsset,
                    borderRadius: BorderRadius.circular(AppRadius.md),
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
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ProductPriceLine(product: product),
                      if (soldOut) ...[
                        const SizedBox(height: 4),
                        const Text(
                          'Sold out',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.charcoal,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (product.colours.length > 1) ...[
              const SizedBox(height: 18),
              Text(
                'Colour: ${_colour ?? ''}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final c in product.colours)
                    Semantics(
                      button: true,
                      selected: _colour == c.name,
                      label: 'Colour ${c.name}',
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setState(() => _colour = c.name),
                        child: Container(
                          width: 40,
                          height: 40,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: _colour == c.name
                                  ? AppColors.charcoal
                                  : AppColors.border,
                              width: _colour == c.name ? 2.2 : 1,
                            ),
                          ),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color.lerp(
                                AppColors.charcoal,
                                AppColors.white,
                                Color(c.hex).computeLuminance(),
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.warmGrey),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            const Text(
              'Select size',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final size
                    in product.sizes.isEmpty
                        ? const ['Free Size']
                        : product.sizes)
                  Semantics(
                    button: true,
                    enabled: !soldOut,
                    label: soldOut ? 'Size $size, sold out' : 'Size $size',
                    child: OutlinedButton(
                      onPressed: soldOut
                          ? null
                          : () => setState(() => _size = size),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(60, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        disabledForegroundColor: AppColors.charcoal,
                        backgroundColor: soldOut
                            ? AppColors.peach
                            : _size == size
                            ? AppColors.charcoal
                            : AppColors.white,
                        foregroundColor: _size == size && !soldOut
                            ? AppColors.white
                            : AppColors.charcoal,
                        side: BorderSide(
                          color: soldOut
                              ? AppColors.border
                              : AppColors.charcoal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                      child: Text(
                        size,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          decoration: soldOut
                              ? TextDecoration.lineThrough
                              : null,
                          decorationThickness: 2.5,
                          decorationColor: AppColors.charcoal,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (soldOut) ...[
              const SizedBox(height: 16),
              const Text(
                'All sizes are sold out right now. Save it to your '
                'wishlist and check back soon.',
                style: TextStyle(fontSize: 13, color: AppColors.warmGrey),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  backgroundColor: AppColors.charcoal,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: AppColors.peach,
                  disabledForegroundColor: AppColors.warmGrey,
                ),
                onPressed: soldOut || _size == null
                    ? null
                    : () => Navigator.pop(context, (
                        size: _size!,
                        colour: _colour,
                      )),
                child: Text(
                  soldOut
                      ? 'Sold out'
                      : _size == null
                      ? 'Select a size'
                      : 'Add to Bag · ${formatRupees(product.pricePaise)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single price line used by card, quick-add and search rows so
/// grid and upsell/search can never show different prices.
class ProductPriceLine extends StatelessWidget {
  const ProductPriceLine({super.key, required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          formatRupees(product.pricePaise),
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        if (product.compareAtPaise != null &&
            product.compareAtPaise! > product.pricePaise)
          Text(
            formatRupees(product.compareAtPaise!),
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.warmGrey,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}

/// Listing swatches: same brand/type colourways as photo dots.
class _ColourwaySwatches extends ConsumerWidget {
  const _ColourwaySwatches({required this.product});
  final Product product;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(productsProvider).value ?? const <Product>[];
    final ways = all
        .where(
          (p) =>
              p.isActive &&
              p.categoryId == product.categoryId &&
              p.brand == product.brand,
        )
        .take(6)
        .toList();
    if (ways.length <= 1) return _ColourDots(colours: product.colours);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final p in ways)
          GestureDetector(
            onTap: p.id == product.id
                ? null
                : () => context.push('/product/${p.id}'),
            child: Container(
              width: 20,
              height: 20,
              margin: const EdgeInsets.only(right: 5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: p.id == product.id
                      ? AppColors.charcoal
                      : AppColors.border,
                  width: p.id == product.id ? 2 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: ShopImage(source: p.imageAsset, fit: BoxFit.cover),
            ),
          ),
        if (all
                .where(
                  (p) =>
                      p.categoryId == product.categoryId &&
                      p.brand == product.brand,
                )
                .length >
            6)
          const Text('+', style: TextStyle(fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _ColourDots extends StatelessWidget {
  const _ColourDots({required this.colours});
  final List<ProductColour> colours;

  @override
  Widget build(BuildContext context) {
    final shown = colours.take(4).toList();
    return Semantics(
      label: 'Colours: ${colours.map((c) => c.name).join(', ')}',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in shown)
              Container(
                width: 14,
                height: 14,
                margin: const EdgeInsets.only(right: 5),
                decoration: BoxDecoration(
                  color: Color.lerp(
                    AppColors.charcoal,
                    AppColors.white,
                    Color(c.hex).computeLuminance(),
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.warmGrey, width: 0.8),
                ),
              ),
            if (colours.length > shown.length)
              Text(
                '+${colours.length - shown.length}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.warmGrey,
                ),
              ),
          ],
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
    // Flexible rail height (audit P1-4): grows with text scaling so
    // the 2-line name + price strip never clips at 1.3x/2x fonts.
    final textScale = (MediaQuery.textScalerOf(context).scale(14.5) / 14.5)
        .clamp(1.0, 1.6);
    return SizedBox(
      height: 390 + (textScale - 1) * 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        // ~half a card of lookahead instead of the 250px default:
        // fewer off-screen cards/images built per rail (audit P0-1).
        scrollCacheExtent: const ScrollCacheExtent.pixels(120),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) => RepaintBoundary(
          child: FadeSlideIn(
            index: index,
            child: ProductCard(
              product: products[index],
              width: 182,
              heroSuffix: heroSuffix,
            ),
          ),
        ),
      ),
    );
  }
}
