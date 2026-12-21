import 'package:flutter/gestures.dart' show PointerDeviceKind;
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

  /// Default selected colour must match the garment in the photo
  /// (retest2 FAIL: black tee opened with Cream selected). Preferred
  /// names per photo, checked against the actual images; falls back
  /// to the first colour when none match.
  String _photoColour(Product product) {
    const preferred = <String, List<String>>{
      'men-tshirt-v2.jpg': ['Charcoal'],
      'men-jacket-v2.jpg': ['Charcoal', 'Terracotta'],
      'men-jeans-v2.jpg': ['Denim Blue', 'Charcoal'],
      'men-hoodie-v2.jpg': ['Olive', 'Cream'],
      'men-shirt-v2.jpg': ['Cream', 'Denim Blue'],
      'men-kurta-v2.jpg': ['Cream'],
      'women-jacket-v2.jpg': ['Terracotta', 'Cream'],
      'women-dress-v2.jpg': ['Blush', 'Terracotta'],
      'women-saree-v2.jpg': ['Maroon', 'Terracotta'],
      'women-hoodie-v2.jpg': ['Cream'],
      'women-handbag-v2.jpg': ['Tan'],
      'kids-hoodie-v2.jpg': ['Denim Blue', 'Cream'],
      'kids-set-v2.jpg': ['Olive', 'Cream'],
      'kids-tshirt-v2.jpg': ['Pink', 'Terracotta', 'Blush'],
    };
    final file = product.imageAsset.split('/').last;
    for (final name in preferred[file] ?? const <String>[]) {
      if (product.colours.any((c) => c.name == name)) return name;
    }
    return product.colours.firstOrNull?.name ?? 'Default';
  }

  ({String size, String colour, int quantity}) _selection(Product product) {
    final defaultSize = product.sizes.length > 1
        ? product.sizes[1]
        : product.sizes.firstOrNull ?? 'Free Size';
    return (
      size: product.sizes.contains(_size) ? _size! : defaultSize,
      colour: product.colours.any((c) => c.name == _colour)
          ? _colour!
          : _photoColour(product),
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
          final imageIndex = _imageIndex.clamp(
            0,
            _galleryViewCount(product) - 1,
          );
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
          // Colour palette subset: same brand + same style, only the
          // colour differs (colour words stripped from the name).
          String styleKey(Product p) {
            const colours = {
              'red',
              'navy',
              'blue',
              'green',
              'olive',
              'brown',
              'black',
              'white',
              'grey',
              'gray',
              'beige',
              'tan',
              'mustard',
              'pink',
              'cream',
              'charcoal',
              'pastel',
              'multicolour',
              'sage',
              'royal',
              'light',
              'dark',
              'classic',
              'small',
              'grid',
              'gingham',
              'tartan',
              'check',
              'faded',
              'indigo',
              'mid',
            };
            return p.name
                .toLowerCase()
                .split(RegExp(r'[^a-z]+'))
                .where((w) => w.isNotEmpty && !colours.contains(w))
                .join(' ');
          }

          final colourways = products
              .where(
                (p) =>
                    p.isActive &&
                    p.categoryId == product.categoryId &&
                    p.brand == product.brand &&
                    styleKey(p) == styleKey(product),
              )
              .toList();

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
            colourways: colourways,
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
    return SafeArea(
      top: false,
      child: Container(
        // Floating above the bottom edge / nav, like the main floating
        // nav, so the buy actions never sit flush against it.
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.soft,
        ),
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
                      maxLines: 2,
                      softWrap: true,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  if (product.savingsPaise > 0)
                    Text(
                      'Save ${formatRupees(product.savingsPaise * selection.quantity)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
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

  DateTime? _lastAddAt;

  void _addToCart(
    Product product, {
    required String size,
    required String colour,
    required int quantity,
  }) {
    if (product.stock <= 0) {
      showShopToast(context, 'Out of stock — cannot add to bag');
      return;
    }
    // Bag stock cap must never fail silently: say exactly what fits.
    final inBag = ref
        .read(shopProvider)
        .cart
        .where(
          (c) =>
              c.productId == product.id &&
              c.size == size &&
              c.colourName == colour,
        )
        .fold(0, (sum, c) => sum + c.quantity);
    if (inBag >= product.stock) {
      showShopToast(
        context,
        'Only ${product.stock} in stock — your bag already has $inBag',
        actionLabel: 'View bag',
        onAction: () => context.go('/cart'),
      );
      return;
    }
    final capped = inBag + quantity > product.stock;
    // Double-tap guard: a fast double tap must not add twice.
    final now = DateTime.now();
    if (_lastAddAt != null &&
        now.difference(_lastAddAt!) < const Duration(milliseconds: 800)) {
      return;
    }
    _lastAddAt = now;
    ref
        .read(shopProvider.notifier)
        .addToCart(product, size: size, colourName: colour, quantity: quantity);
    // Fly from a visible spot just above the sticky bar: the gallery
    // is usually scrolled off-screen when Add is tapped, so flying
    // from it was invisible. Product image rises up to the cart.
    final screen = MediaQuery.sizeOf(context);
    flyToCart(
      context,
      imageSource: product.imageAsset,
      fromRect: Rect.fromCenter(
        center: Offset(screen.width / 2, screen.height - 210),
        width: 150,
        height: 150,
      ),
    );
    Future<void>.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      showShopToast(
        context,
        capped
            ? 'Added up to stock limit (${product.stock} in bag)'
            : 'Added to bag',
        actionLabel: 'View bag',
        onAction: () => context.go('/cart'),
        // Above the sticky buy bar, never covering it.
        bottomMargin: 70,
      );
    });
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
    if (product.stock <= 0) {
      showShopToast(context, 'Out of stock — cannot buy right now');
      return;
    }
    final uri = Uri(
      path: '/checkout',
      queryParameters: {
        'buyNow': product.id,
        'size': size,
        'colour': colour,
        'qty': '${quantity.clamp(1, product.stock)}',
      },
    );
    context.go(uri.toString());
  }
}

/// Gallery views for a product. Real gallery photos are used as-is;
/// a single-photo product gets three honest views of the SAME garment
/// photo — full, detail crop and close-up crop — so the 1/3 counter
/// and swipe always work without inventing other garments' photos.
int _galleryViewCount(Product product) =>
    product.allImages.length > 1 ? product.allImages.length : 3;

const _viewLabels = ['Full view', 'Detail', 'Close-up'];
const _viewScales = [1.0, 1.55, 2.15];
const _viewAlignments = [
  Alignment.center,
  Alignment.center,
  Alignment.topCenter,
];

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
    final derived = images.length == 1;
    final viewCount = _galleryViewCount(product);
    final safeIndex = index.clamp(0, viewCount - 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        return Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(wide ? AppRadius.lg : 0),
                  child: AspectRatio(
                    // Fashion portrait crop; the old 0.92 near-square cut
                    // garments off and pushed price/CTA far down mobile.
                    aspectRatio: wide ? 0.85 : 0.82,
                    child: ScrollConfiguration(
                      // Mouse drag too: web retest swipe with a mouse
                      // did nothing with the default touch-only set.
                      behavior: ScrollConfiguration.of(context).copyWith(
                        dragDevices: {
                          PointerDeviceKind.touch,
                          PointerDeviceKind.mouse,
                          PointerDeviceKind.trackpad,
                          PointerDeviceKind.stylus,
                        },
                      ),
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: viewCount,
                        onPageChanged: onIndexChanged,
                        itemBuilder: (context, i) => Hero(
                          tag: i == 0
                              ? 'product-${product.id}'
                              : 'product-${product.id}-$i',
                          child: derived
                              ? ClipRect(
                                  child: Transform.scale(
                                    scale: _viewScales[i],
                                    alignment: _viewAlignments[i],
                                    child: GradientProductImage(
                                      product: product,
                                      source: images.first,
                                      inset: 14,
                                    ),
                                  ),
                                )
                              : GradientProductImage(
                                  product: product,
                                  source: images[i],
                                  inset: 14,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (viewCount > 1) ...[
                  Positioned(
                    left: 10,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _GalleryArrow(
                        icon: Icons.chevron_left,
                        label: 'Previous photo',
                        enabled: safeIndex > 0,
                        onTap: () => _controller.previousPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOut,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 10,
                    top: 0,
                    bottom: 0,
                    child: Center(
                      child: _GalleryArrow(
                        icon: Icons.chevron_right,
                        label: 'Next photo',
                        enabled: safeIndex < viewCount - 1,
                        onTap: () => _controller.nextPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOut,
                        ),
                      ),
                    ),
                  ),
                ],
                Positioned(
                  right: 14,
                  bottom: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.charcoal.withValues(alpha: 0.82),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '${safeIndex + 1} / $viewCount',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (derived)
                  Positioned(
                    left: 14,
                    bottom: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        _viewLabels[safeIndex],
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                if (product.discountPercent > 0)
                  Positioned(
                    left: 14,
                    top: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.charcoal,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${product.discountPercent}% OFF',
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (viewCount > 1) ...[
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
                  itemCount: viewCount,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, i) => Pressable(
                    semanticLabel:
                        'Show photo ${i + 1} of $viewCount'
                        '${derived ? ', ${_viewLabels[i]}' : ''}'
                        '${safeIndex == i ? ', selected' : ''}',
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
                          color: safeIndex == i
                              ? const Color(0xFFBDBDBD)
                              : AppColors.border,
                          width: safeIndex == i ? 1.4 : 1,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: derived
                          ? ClipRect(
                              child: Transform.scale(
                                scale: _viewScales[i],
                                alignment: _viewAlignments[i],
                                child: GradientProductImage(
                                  product: product,
                                  source: images.first,
                                  inset: 14,
                                ),
                              ),
                            )
                          : GradientProductImage(
                              product: product,
                              source: images[i],
                              inset: 14,
                            ),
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

class _GalleryArrow extends StatelessWidget {
  const _GalleryArrow({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: AppColors.white.withValues(alpha: enabled ? 0.94 : 0.55),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              size: 24,
              color: enabled ? AppColors.charcoal : AppColors.warmGrey,
            ),
          ),
        ),
      ),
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
    this.colourways = const [],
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
  final List<Product> colourways;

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
                        '${product.name} — ${formatRupees(product.pricePaise)} at Manjit Collections https://manjitcollections.vercel.app/product/${product.id}',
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
                      ? (product.lowStock
                            ? AppColors.charcoal
                            : AppColors.charcoal)
                      : AppColors.charcoal,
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
                  color: AppColors.charcoal,
                ),
              ),
            const Text(
              'Inclusive of all taxes',
              style: TextStyle(fontSize: 13, color: AppColors.warmGrey),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        // Feature pills: only facts from this product's own data/flags,
        // no invented fabric or quality claims.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (product.isNew) const _FeaturePill('New arrival'),
            if (product.isBestSeller) const _FeaturePill('Best seller'),
            if (product.isTrending) const _FeaturePill('Trending'),
            if (product.isFeatured) const _FeaturePill('Featured'),
            _FeaturePill(
              '${product.sizes.length} size${product.sizes.length == 1 ? '' : 's'}',
            ),
            _FeaturePill(
              '${colourways.length > 1 ? colourways.length : product.colours.length} colours',
            ),
            const _FeaturePill('Cash on Delivery'),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            const Icon(Icons.color_lens_outlined, size: 20),
            const SizedBox(width: 8),
            Text(
              'Colour: ${colour == 'As shown' ? product.name : colour}',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
          ],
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
        if (colourways.length > 1)
          // Asal colour palette: same brand/type colourways, tap to
          // switch product/image. Replaces the 'As shown' swatch.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in colourways)
                Pressable(
                  semanticLabel:
                      'Colour ${p.name}${p.id == product.id ? ', selected' : ''}',
                  onTap: p.id == product.id
                      ? () {}
                      : () => context.push('/product/${p.id}'),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: p.id == product.id
                            ? const Color(0xFFBDBDBD)
                            : AppColors.border,
                        width: p.id == product.id ? 1.4 : 1.2,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ShopImage(source: p.imageAsset, fit: BoxFit.cover),
                        if (p.id == product.id)
                          const Positioned(
                            right: 3,
                            top: 3,
                            child: CircleAvatar(
                              radius: 9,
                              backgroundColor: AppColors.charcoal,
                              child: Icon(
                                Icons.check,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in product.colours)
                Pressable(
                  semanticLabel:
                      'Colour ${c.name}${colour == c.name ? ', selected' : ''}',
                  onTap: () => onColour(c.name),
                  child: AnimatedContainer(
                    duration: AppMotion.normal,
                    constraints: const BoxConstraints(minHeight: 48),
                    padding: const EdgeInsets.fromLTRB(8, 7, 14, 7),
                    decoration: BoxDecoration(
                      color: colour == c.name
                          ? AppColors.peach
                          : AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(
                        color: colour == c.name
                            ? AppColors.charcoal
                            : AppColors.border,
                        width: colour == c.name ? 2 : 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Color(c.hex),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: colour == c.name
                              ? Icon(
                                  Icons.check,
                                  color: Color(c.hex).computeLuminance() > 0.6
                                      ? AppColors.charcoal
                                      : AppColors.white,
                                  size: 16,
                                )
                              : null,
                        ),
                        const SizedBox(width: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 200),
                          child: Text(
                            c.name,
                            softWrap: true,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: colour == c.name
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: AppColors.charcoal,
                            ),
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
            const Icon(Icons.aspect_ratio_outlined, size: 20),
            const SizedBox(width: 8),
            Text(
              'Size: $size',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const Spacer(),
            // The chest/waist guide only fits adult letter sizes; showing
            // it for kids ages, waist inches, saree or makeup was wrong.
            TextButton.icon(
              onPressed: () => _showSizeGuide(context),
              style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
              icon: const Icon(Icons.straighten_outlined, size: 18),
              label: const Text('Size guide'),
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
        const _TrustStrip(),
        const SizedBox(height: AppSpacing.lg),
        const _PincodeCheck(),
        const SizedBox(height: AppSpacing.xl),
        _ProductTabs(product: product),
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

  void _showSizeGuide(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _SizeGuideSheet(product: product),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.peach,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Honest trust strip: only policies that exist / are clearly marked
/// planned. No fake secure-payment or 24/7 claims in demo mode.
class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    final items = <(IconData, String)>[
      (Icons.payments_outlined, 'Cash on Delivery'),
      (
        Icons.local_shipping_outlined,
        'Free delivery ${formatRupees(DeliveryPolicy.freeStandardAbovePaise)}+',
      ),
      (Icons.assignment_return_outlined, '7-day exchange planned'),
      (Icons.verified_outlined, 'Garment-only photos'),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.peach,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (final item in items)
            Expanded(
              child: Column(
                children: [
                  Icon(item.$1, size: 24, color: AppColors.charcoal),
                  const SizedBox(height: 6),
                  Text(
                    item.$2,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    softWrap: true,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One-time demo pincode check: validates the PIN and states the
/// planned delivery window. No live courier lookup exists yet, and
/// the copy says so instead of faking a serviceability result.
class _PincodeCheck extends StatefulWidget {
  const _PincodeCheck();

  @override
  State<_PincodeCheck> createState() => _PincodeCheckState();
}

class _PincodeCheckState extends State<_PincodeCheck> {
  final _pin = TextEditingController();
  String? _result;
  bool _error = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _check() {
    final pin = _pin.text.trim();
    setState(() {
      if (!RegExp(r'^[1-9][0-9]{5}$').hasMatch(pin)) {
        _error = true;
        _result = 'Enter a valid 6-digit PIN code.';
      } else {
        _error = false;
        _result =
            'Demo check: delivery to $pin is planned in '
            '${DeliveryPolicy.standardWindowLabel}, Cash on Delivery '
            'available. Live courier check is not connected yet.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Check delivery',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _pin,
                keyboardType: TextInputType.number,
                maxLength: 6,
                autofillHints: const [AutofillHints.postalCode],
                onSubmitted: (_) => _check(),
                decoration: const InputDecoration(
                  labelText: 'PIN code',
                  hintText: 'e.g. 152002',
                  counterText: '',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
            ),
            const SizedBox(width: 10),
            FilledButton(
              onPressed: _check,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 56),
                padding: const EdgeInsets.symmetric(horizontal: 22),
              ),
              child: const Text('Check'),
            ),
          ],
        ),
        if (_result != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  _error ? Icons.error_outline : Icons.check_circle_outline,
                  size: 19,
                  color: _error ? AppColors.charcoal : AppColors.charcoal,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _result!,
                    style: TextStyle(
                      color: _error ? AppColors.charcoal : AppColors.charcoal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Details / Washcare / Shipping tabs. Washcare stays general and
/// points at the garment label — the catalogue has no per-product
/// fabric data to claim more than that.
class _ProductTabs extends StatefulWidget {
  const _ProductTabs({required this.product});
  final Product product;

  @override
  State<_ProductTabs> createState() => _ProductTabsState();
}

class _ProductTabsState extends State<_ProductTabs> {
  int _tab = 0;
  static const _tabs = ['Details', 'Washcare', 'Shipping'];

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.peach,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _tabs.length; i++)
                Expanded(
                  child: Pressable(
                    semanticLabel:
                        '${_tabs[i]} tab${_tab == i ? ', selected' : ''}',
                    onTap: () => setState(() => _tab = i),
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      constraints: const BoxConstraints(minHeight: 44),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _tab == i
                            ? AppColors.charcoal
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        _tabs[i],
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: _tab == i
                              ? AppColors.white
                              : AppColors.charcoal,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        switch (_tab) {
          0 => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              _InfoRow(
                icon: Icons.qr_code_2_outlined,
                title: 'SKU',
                text: product.sku,
              ),
              _InfoRow(
                icon: Icons.category_outlined,
                title: 'Department',
                text: product.department.label,
              ),
              _InfoRow(
                icon: Icons.straighten_outlined,
                leadingText: 'cm',
                title: 'Sizes',
                text: product.sizes.join(', '),
              ),
              _InfoRow(
                icon: Icons.palette_outlined,
                leadingText: '●',
                title: 'Colours',
                text: product.colours.map((c) => c.name).join(', '),
              ),
            ],
          ),
          1 => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _washcareText(product),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              const _InfoRow(
                icon: Icons.local_laundry_service_outlined,
                title: 'Always check the label',
                text:
                    'The garment label is the final word for this piece; '
                    'this guide is general care only.',
              ),
            ],
          ),
          _ => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoRow(
                icon: Icons.local_shipping_outlined,
                title: 'Delivery',
                text:
                    'Free delivery above '
                    '${formatRupees(DeliveryPolicy.freeStandardAbovePaise)} · '
                    'arrives in ${DeliveryPolicy.standardWindowLabel}. '
                    'Standard fee ${formatRupees(DeliveryPolicy.standardFeePaise)} below that.',
              ),
              _InfoRow(
                icon: Icons.bolt_outlined,
                title: 'Express',
                text:
                    'Express delivery ${formatRupees(DeliveryPolicy.expressFeePaise)} '
                    'where available at checkout.',
              ),
              const _InfoRow(
                icon: Icons.payments_outlined,
                title: 'Cash on Delivery',
                text: 'Only Cash on Delivery right now. Pay when your order reaches you; UPI/card are not available yet.',
              ),
              const _InfoRow(
                icon: Icons.assignment_return_outlined,
                title: 'Returns & exchange',
                text: 'Exchange/returns policy is not live yet — nothing is promised until it is confirmed at launch.',
              ),
            ],
          ),
        },
      ],
    );
  }

  String _washcareText(Product product) {
    final id = product.categoryId;
    if (id.contains('makeup') || id.contains('beauty')) {
      return 'Keep away from water and direct sunlight. Close caps '
          'tightly after use and check the expiry date on the pack.';
    }
    if (id.contains('accessories')) {
      return 'Wipe clean with a soft dry cloth. Keep away from water '
          'and store stuffed so it holds its shape.';
    }
    if (id.contains('saree') || id.contains('suit')) {
      return 'Dry clean recommended for festive pieces. Store folded '
          'with the embroidery facing in, away from direct sunlight.';
    }
    return 'Machine wash cold with similar colours, inside out. '
        'Do not bleach. Dry in shade and iron on medium heat.';
  }
}

/// Size guide with IN/CM toggle. The table adapts to the size system
/// this product actually uses: adult letters, waist inches, or kids
/// age sizes. Values are a general guide, labelled as such.
class _SizeGuideSheet extends StatefulWidget {
  const _SizeGuideSheet({required this.product});
  final Product product;

  @override
  State<_SizeGuideSheet> createState() => _SizeGuideSheetState();
}

class _SizeGuideSheetState extends State<_SizeGuideSheet> {
  bool _cm = false;

  String _v(double inches) =>
      _cm ? '${(inches * 2.54).round()} cm' : '${inches.round()}"';

  @override
  Widget build(BuildContext context) {
    final sizes = widget.product.sizes;
    final isKids = sizes.any((s) => s.contains('Y'));
    final isWaist = sizes.every((s) => int.tryParse(s) != null);
    // Rows are EXACTLY this product's sizes (principal fail: kids
    // products showed repeating adult rows, adults showed an XXL
    // the product does not sell). Kids columns are height/waist.
    const adult = <String, (double, double)>{
      'XS': (36, 28),
      'S': (38, 30),
      'M': (40, 32),
      'L': (42, 34),
      'XL': (44, 36),
      'XXL': (46, 38),
    };
    const kids = <String, (double, double)>{
      '2-3Y': (38, 20),
      '4-5Y': (43, 21),
      '6-7Y': (48, 22.5),
      '8-9Y': (53, 24),
      '10-11Y': (58, 25.5),
      '12-13Y': (62, 27),
    };
    // Any kids age size (5-6Y, 7-8Y, 9-10Y from live data too) gets
    // real height/waist figures, so IN/CM always changes the table.
    (double, double)? kidsMeasure(String size) {
      final m = RegExp(r'^(\d+)-(\d+)Y$').firstMatch(size);
      if (m == null) return kids[size];
      final midAge = (int.parse(m.group(1)!) + int.parse(m.group(2)!)) / 2;
      // Height ~ 33" + 2.5"/year, waist ~ 19" + 0.75"/year.
      return (33 + midAge * 2.5, 19 + midAge * 0.75);
    }

    final rows = <(String, double?, double?)>[
      for (final size in sizes)
        if (isKids && kidsMeasure(size) != null)
          (size, kidsMeasure(size)!.$1, kidsMeasure(size)!.$2)
        else if (isWaist)
          (size, double.parse(size) + 8, double.parse(size))
        else if (adult.containsKey(size))
          (size, adult[size]!.$1, adult[size]!.$2)
        else
          (size, null, null), // Free Size / Standard
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Size guide',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.peach,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final cm in [false, true])
                        Pressable(
                          semanticLabel:
                              '${cm ? 'Centimetres' : 'Inches'}'
                              '${_cm == cm ? ', selected' : ''}',
                          onTap: () => setState(() => _cm = cm),
                          child: AnimatedContainer(
                            duration: AppMotion.fast,
                            constraints: const BoxConstraints(
                              minWidth: 52,
                              minHeight: 44,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _cm == cm
                                  ? AppColors.charcoal
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Text(
                              cm ? 'CM' : 'IN',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: _cm == cm
                                    ? AppColors.white
                                    : AppColors.charcoal,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const SizedBox(
                  width: 72,
                  child: Text(
                    'Size',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  child: Text(
                    isKids ? 'Height' : 'Chest',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Waist',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const Divider(),
            for (final row in rows)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: sizes.contains(row.$1)
                      ? AppColors.peach
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 72,
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          row.$1,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(row.$2 == null ? 'One size' : _v(row.$2!)),
                    ),
                    Expanded(
                      child: Text(row.$3 == null ? 'fits most' : _v(row.$3!)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'General guide, not this product\'s exact measurements. '
              'Between sizes? Size up for a relaxed fit.',
              style: TextStyle(color: AppColors.warmGrey),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.text,
    this.leadingText,
  });
  final IconData icon;
  final String title;
  final String text;

  /// Text glyph shown instead of the icon when set — guaranteed to
  /// render even if an icon font glyph is missing (blank Sizes /
  /// Colours icons on the owner's screenshot).
  final String? leadingText;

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
            alignment: Alignment.center,
            child: leadingText == null
                ? Icon(icon, color: AppColors.charcoal, size: 20)
                : Text(
                    leadingText!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.charcoal,
                    ),
                  ),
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
