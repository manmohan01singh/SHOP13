import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/fly_to_cart.dart';
import '../../core/widgets/product_card.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key, required this.productId});
  final String productId;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  String? _size;
  String? _colour;
  int _quantity = 1;
  int _imageIndex = 0;
  final _galleryKey = GlobalKey();

  @override
  void didUpdateWidget(ProductScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Audit P0-25: a new product must not inherit the previous product's
    // size/colour/quantity/gallery position (they may not exist on it).
    if (oldWidget.productId != widget.productId) {
      _size = null;
      _colour = null;
      _quantity = 1;
      _imageIndex = 0;
    }
  }

  ({String size, String colour, int quantity}) _selection(Product product) {
    final defaultSize = product.sizes.length > 1
        ? product.sizes[1]
        : product.sizes.first;
    return (
      size: product.sizes.contains(_size) ? _size! : defaultSize,
      colour: product.colours.any((c) => c.name == _colour)
          ? _colour!
          : product.colours.first.name,
      quantity: _quantity.clamp(1, product.stock > 0 ? product.stock : 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final loadedProduct = productsAsync.value
        ?.where((p) => p.id == widget.productId)
        .firstOrNull;
    final stickyProduct =
        loadedProduct != null &&
            loadedProduct.isActive &&
            loadedProduct.sizes.isNotEmpty &&
            loadedProduct.colours.isNotEmpty
        ? loadedProduct
        : null;
    return Scaffold(
      appBar: const ShopAppBar(title: 'Product'),
      // Sticky buy bar on mobile (audit P1-9): the CTA used to scroll
      // away above reviews/related, forcing a scroll back up to buy.
      bottomNavigationBar: !desktop && stickyProduct != null
          ? _stickyBuyBar(context, stickyProduct)
          : null,
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Could not load this product',
          message: 'Please check your connection and try again.',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(productsProvider),
        ),
        data: (products) {
          final product = products
              .where((p) => p.id == widget.productId)
              .firstOrNull;
          if (product == null ||
              !product.isActive ||
              product.sizes.isEmpty ||
              product.colours.isEmpty) {
            return EmptyState(
              icon: Icons.search_off_outlined,
              title: 'Product not found',
              message: 'This item may have been removed from the store.',
              actionLabel: 'Back to shop',
              onAction: () => context.go('/home'),
            );
          }
          // Derive the effective selection without mutating state in build
          // (audit P0-25); a stale value that this product does not offer
          // falls back to the default instead of being carried over.
          final selection = _selection(product);
          final size = selection.size;
          final colour = selection.colour;
          final quantity = selection.quantity;
          final imageIndex = _imageIndex.clamp(0, product.allImages.length - 1);
          final related =
              products
                  .where(
                    (p) =>
                        p.id != product.id &&
                        p.department == product.department &&
                        p.isActive,
                  )
                  .toList()
                // Same category first, in-stock before out-of-stock (P1-9).
                ..sort((a, b) {
                  final aScore =
                      (a.categoryId == product.categoryId ? 2 : 0) +
                      (a.inStock ? 1 : 0);
                  final bScore =
                      (b.categoryId == product.categoryId ? 2 : 0) +
                      (b.inStock ? 1 : 0);
                  return bScore.compareTo(aScore);
                });
          final relatedTop = related.take(8).toList();

          final gallery = _Gallery(
            key: _galleryKey,
            product: product,
            index: imageIndex,
            onIndexChanged: (i) => setState(() => _imageIndex = i),
          );
          final details = _Details(
            product: product,
            size: size,
            colour: colour,
            quantity: quantity,
            onSize: (s) => setState(() => _size = s),
            onColour: (c) => setState(() => _colour = c),
            onQuantity: (q) => setState(() => _quantity = q),
            onAddToCart: () => _addToCart(
              product,
              size: size,
              colour: colour,
              quantity: quantity,
            ),
            onBuyNow: () => _buyNow(
              product,
              size: size,
              colour: colour,
              quantity: quantity,
            ),
            // Mobile uses the sticky buy bar instead of duplicating CTAs.
            showCta: desktop,
          );

          return SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (desktop)
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.page),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 6, child: gallery),
                            const SizedBox(width: AppSpacing.xl),
                            Expanded(flex: 5, child: details),
                          ],
                        ),
                      )
                    else ...[
                      gallery,
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.page),
                        child: details,
                      ),
                    ],
                    const SectionHeader(title: 'You may also like'),
                    ProductRail(products: relatedTop),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _stickyBuyBar(BuildContext context, Product product) {
    final selection = _selection(product);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    formatRupees(product.pricePaise * selection.quantity),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${selection.colour} · Size ${selection.size}'
                      '${selection.quantity > 1 ? ' · Qty ${selection.quantity}' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  if (product.savingsPaise > 0)
                    Text(
                      'Save ${formatRupees(product.savingsPaise * selection.quantity)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (!product.inStock)
                const FilledButton(onPressed: null, child: Text('Out of stock'))
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _addToCart(
                          product,
                          size: selection.size,
                          colour: selection.colour,
                          quantity: selection.quantity,
                        ),
                        icon: const Icon(Icons.shopping_bag_outlined),
                        label: const Text('Add to Bag'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _buyNow(
                          product,
                          size: selection.size,
                          colour: selection.colour,
                          quantity: selection.quantity,
                        ),
                        icon: const Icon(Icons.bolt),
                        label: const Text('Buy Now'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _addToCart(
    Product product, {
    required String size,
    required String colour,
    required int quantity,
  }) {
    ref
        .read(shopProvider.notifier)
        .addToCart(product, size: size, colourName: colour, quantity: quantity);
    final galleryContext = _galleryKey.currentContext;
    if (galleryContext != null) {
      flyToCartFrom(galleryContext, product.imageAsset);
    }
    showShopToast(
      context,
      'Added to bag',
      actionLabel: 'View bag',
      onAction: () => context.go('/cart'),
    );
  }

  /// Audit P0-16: Buy Now is an isolated line. It does not add to (or
  /// check out) the existing bag; checkout reads these parameters and
  /// orders only this item.
  void _buyNow(
    Product product, {
    required String size,
    required String colour,
    required int quantity,
  }) {
    final uri = Uri(
      path: '/checkout',
      queryParameters: {
        'buyNow': product.id,
        'size': size,
        'colour': colour,
        'qty': '$quantity',
      },
    );
    context.go(uri.toString());
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({
    super.key,
    required this.product,
    required this.index,
    required this.onIndexChanged,
  });
  final Product product;
  final int index;
  final ValueChanged<int> onIndexChanged;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  final _controller = PageController();

  @override
  void didUpdateWidget(_Gallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the pager in sync with the reset index on a product change
    // (audit P0-25); otherwise it stays on the old product's page.
    if (oldWidget.product.id != widget.product.id && _controller.hasClients) {
      _controller.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final index = widget.index;
    final onIndexChanged = widget.onIndexChanged;
    final images = product.allImages;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(wide ? AppRadius.lg : 0),
              child: AspectRatio(
                // Fashion portrait crop; the old 0.92 near-square cut
                // garments off and pushed price/CTA far down mobile.
                aspectRatio: wide ? 0.85 : 0.82,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: images.length,
                  onPageChanged: onIndexChanged,
                  itemBuilder: (context, i) => Hero(
                    tag: i == 0
                        ? 'product-${product.id}'
                        : 'product-${product.id}-$i',
                    child: ShopImage(source: images[i]),
                  ),
                ),
              ),
            ),
            if (images.length > 1) ...[
              const SizedBox(height: 12),
              // Thumbnails alone (dots duplicated the same signal and
              // added a second row of chrome under the photo).
              SizedBox(
                height: 76,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 0 : AppSpacing.page,
                  ),
                  itemCount: images.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) => Pressable(
                    semanticLabel:
                        'Show photo ${i + 1} of ${images.length}'
                        '${index == i ? ', selected' : ''}',
                    onTap: () => _controller.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOut,
                    ),
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      width: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(
                          color: index == i
                              ? AppColors.charcoal
                              : AppColors.border,
                          width: index == i ? 2.4 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ShopImage(source: images[i]),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({
    required this.product,
    required this.size,
    required this.colour,
    required this.quantity,
    required this.onSize,
    required this.onColour,
    required this.onQuantity,
    required this.onAddToCart,
    required this.onBuyNow,
    this.showCta = true,
  });

  final Product product;
  final String size;
  final String colour;
  final int quantity;
  final ValueChanged<String> onSize;
  final ValueChanged<String> onColour;
  final ValueChanged<int> onQuantity;
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;
  final bool showCta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlisted = ref.watch(
      shopProvider.select((s) => s.wishlist.contains(product.id)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                // Owner: no "Manjit Collections" text; own-brand products
                // show just the department.
                product.brand.toUpperCase().startsWith('MANJIT')
                    ? product.department.label.toUpperCase()
                    : '${product.brand.toUpperCase()} · ${product.department.label.toUpperCase()}',
                style: const TextStyle(
                  fontSize: 12,
                  letterSpacing: 1.3,
                  fontWeight: FontWeight.w700,
                  color: AppColors.warmGrey,
                ),
              ),
            ),
            IconButton(
              tooltip: wishlisted ? 'Remove from wishlist' : 'Add to wishlist',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.peach,
                minimumSize: const Size(44, 44),
              ),
              onPressed: () {
                final added = ref
                    .read(shopProvider.notifier)
                    .toggleWishlist(product.id);
                showShopToast(
                  context,
                  added ? 'Saved to your wishlist' : 'Removed from wishlist',
                );
              },
              icon: AnimatedScale(
                scale: wishlisted ? 1.2 : 1,
                duration: AppMotion.normal,
                curve: Curves.easeOutBack,
                child: Icon(
                  wishlisted ? Icons.favorite : Icons.favorite_border,
                  color: wishlisted ? AppColors.terracotta : AppColors.charcoal,
                  size: 27,
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Share',
              style: IconButton.styleFrom(
                backgroundColor: AppColors.peach,
                minimumSize: const Size(44, 44),
              ),
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(
                    text:
                        '${product.name} — ${formatRupees(product.pricePaise)} at Manjit Collections https://shop13-two.vercel.app/product/${product.id}',
                  ),
                );
                if (context.mounted) {
                  showShopToast(context, 'Product details copied to share');
                }
              },
              icon: const Icon(Icons.share_outlined, size: 24),
            ),
          ],
        ),
        Text(
          product.name,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            height: 1.2,
            color: AppColors.charcoal,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            // No ratings yet means no stars at all, never "0.0 (0)".
            if (product.hasRating) ...[
              RatingStars(
                rating: product.rating,
                count: product.ratingCount,
                size: 17,
              ),
              const SizedBox(width: 14),
            ],
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.peach,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                product.inStock
                    ? product.lowStock
                          ? 'Only ${product.stock} left'
                          : 'In stock'
                    : 'Out of stock',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: product.inStock
                      ? (product.lowStock ? AppColors.error : AppColors.success)
                      : AppColors.error,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        PriceText(product: product, large: true),
        const SizedBox(height: 4),
        Wrap(
          spacing: 10,
          children: [
            if (product.savingsPaise > 0)
              Text(
                'You save ${formatRupees(product.savingsPaise)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            const Text(
              'Inclusive of all taxes',
              style: TextStyle(fontSize: 13, color: AppColors.warmGrey),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Colour: $colour',
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        if (product.colours.length > 1) ...[
          const SizedBox(height: 4),
          Text(
            'The photo shows one colour only. Your selected colour '
            '($colour) is the one that will be packed.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 6,
          runSpacing: 8,
          children: [
            for (final c in product.colours)
              Pressable(
                semanticLabel:
                    'Colour ${c.name}${colour == c.name ? ', selected' : ''}',
                onTap: () => onColour(c.name),
                child: SizedBox(
                  width: 64,
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: AppMotion.normal,
                        width: 46,
                        height: 46,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colour == c.name
                                ? AppColors.charcoal
                                : AppColors.border,
                            width: colour == c.name ? 2.4 : 1.2,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Color(c.hex),
                            shape: BoxShape.circle,
                          ),
                          child: colour == c.name
                              ? Icon(
                                  Icons.check,
                                  // Dark check on light swatches (e.g. Cream)
                                  // so the selection stays visible.
                                  color: Color(c.hex).computeLuminance() > 0.6
                                      ? AppColors.charcoal
                                      : AppColors.white,
                                  size: 18,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: colour == c.name
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: colour == c.name
                              ? AppColors.charcoal
                              : AppColors.warmGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Text(
              'Size: $size',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const Spacer(),
            // The chest/waist guide only fits adult letter sizes; showing
            // it for kids ages, waist inches, saree or makeup was wrong.
            if (_hasAdultSizeGuide)
              TextButton(
                onPressed: () => _showSizeGuide(context),
                style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
                child: const Text('Size guide'),
              ),
          ],
        ),
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final s in product.sizes)
              ChoiceChip(
                label: Text(s),
                selected: size == s,
                showCheckmark: false,
                materialTapTargetSize: MaterialTapTargetSize.padded,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: size == s ? AppColors.white : AppColors.charcoal,
                ),
                onSelected: (_) => onSize(s),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            const Text(
              'Quantity',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(width: AppSpacing.md),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Decrease quantity',
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: quantity > 1
                        ? () => onQuantity(quantity - 1)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Semantics(
                    label: 'Quantity $quantity',
                    liveRegion: true,
                    child: ExcludeSemantics(
                      child: SizedBox(
                        width: 34,
                        child: Text(
                          '$quantity',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Increase quantity',
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: quantity < product.stock
                        ? () => onQuantity(quantity + 1)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (showCta) ...[
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: product.inStock ? onAddToCart : null,
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('Add to Bag'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: product.inStock ? onBuyNow : null,
                  icon: const Icon(Icons.bolt),
                  label: const Text('Buy Now'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    side: const BorderSide(
                      color: AppColors.charcoal,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        const Divider(),
        const SizedBox(height: AppSpacing.md),
        Text('About this piece', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.sm),
        Text(product.description, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.md),
        _InfoRow(
          icon: Icons.local_shipping_outlined,
          title: 'Delivery',
          text:
              'Free delivery above '
              '${formatRupees(DeliveryPolicy.freeStandardAbovePaise)} · '
              'arrives in ${DeliveryPolicy.standardWindowLabel}',
        ),
        _InfoRow(
          icon: Icons.assignment_return_outlined,
          title: 'Returns & exchange',
          text: '7-day size/colour exchange planned at launch',
        ),
        _InfoRow(
          icon: Icons.payments_outlined,
          title: 'Cash on Delivery',
          text: 'Pay when your order reaches you',
        ),
        _InfoRow(
          icon: Icons.qr_code_2_outlined,
          title: 'SKU',
          text: product.sku,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Ratings & reviews',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (!product.hasRating)
          const Text(
            'No reviews yet. Ratings will appear here once customers '
            'have reviewed this piece.',
          )
        else ...[
          Row(
            children: [
              Text(
                product.rating.toStringAsFixed(1),
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingStars(rating: product.rating, size: 18),
                  Text(
                    product.ratingCount == 1
                        ? '1 rating'
                        : '${product.ratingCount} ratings',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text('Written reviews are not shown yet.'),
        ],
      ],
    );
  }

  bool get _hasAdultSizeGuide =>
      product.sizes.isNotEmpty &&
      product.sizes.every(
        (s) => const {'XS', 'S', 'M', 'L', 'XL', 'XXL'}.contains(s),
      );

  void _showSizeGuide(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Size guide',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              const _SizeRow(size: 'S', chest: '38"', waist: '30"'),
              const _SizeRow(size: 'M', chest: '40"', waist: '32"'),
              const _SizeRow(size: 'L', chest: '42"', waist: '34"'),
              const _SizeRow(size: 'XL', chest: '44"', waist: '36"'),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'General adult guide, not this product\'s exact '
                'measurements. Between sizes? We recommend sizing up '
                'for a relaxed fit.',
                style: TextStyle(color: AppColors.warmGrey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SizeRow extends StatelessWidget {
  const _SizeRow({
    required this.size,
    required this.chest,
    required this.waist,
  });
  final String size;
  final String chest;
  final String waist;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              size,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(child: Text('Chest $chest')),
          Expanded(child: Text('Waist $waist')),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: AppColors.peach,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.charcoal, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(text, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
