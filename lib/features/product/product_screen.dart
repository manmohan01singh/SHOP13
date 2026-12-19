import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/aurora.dart';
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
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    return Scaffold(
      appBar: const ShopAppBar(title: 'Product'),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Could not load this product',
          message: 'Please check your connection and try again.',
        ),
        data: (products) {
          final product = products
              .where((p) => p.id == widget.productId)
              .firstOrNull;
          if (product == null) {
            return EmptyState(
              icon: Icons.search_off_outlined,
              title: 'Product not found',
              message: 'This item may have been removed from the store.',
              actionLabel: 'Back to shop',
              onAction: () => context.go('/home'),
            );
          }
          _size ??= product.sizes.length > 1
              ? product.sizes[1]
              : product.sizes.first;
          _colour ??= product.colours.first.name;
          final related = products
              .where(
                (p) =>
                    p.id != product.id &&
                    p.department == product.department &&
                    p.isActive,
              )
              .take(8)
              .toList();
          final desktop = MediaQuery.sizeOf(context).width >= 900;

          final gallery = _Gallery(
            key: _galleryKey,
            product: product,
            index: _imageIndex,
            onIndexChanged: (i) => setState(() => _imageIndex = i),
          );
          final details = _Details(
            product: product,
            size: _size!,
            colour: _colour!,
            quantity: _quantity,
            onSize: (s) => setState(() => _size = s),
            onColour: (c) => setState(() => _colour = c),
            onQuantity: (q) => setState(() => _quantity = q),
            onAddToCart: () => _addToCart(product, buyNow: false),
            onBuyNow: () => _addToCart(product, buyNow: true),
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
                    ProductRail(products: related),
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

  void _addToCart(Product product, {required bool buyNow}) {
    ref
        .read(shopProvider.notifier)
        .addToCart(
          product,
          size: _size,
          colourName: _colour,
          quantity: _quantity,
        );
    final galleryContext = _galleryKey.currentContext;
    if (galleryContext != null) {
      flyToCartFrom(galleryContext, product.imageAsset);
    }
    if (buyNow) {
      context.go('/checkout');
    } else {
      showShopToast(
        context,
        '${product.name} added to bag',
        actionLabel: 'View bag',
        onAction: () => context.go('/cart'),
      );
    }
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
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 0.92,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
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
              if (product.discountPercent > 0)
                Positioned(
                  left: 16,
                  top: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.terracotta,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '${product.discountPercent}% OFF',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < images.length; i++)
                AnimatedContainer(
                  duration: AppMotion.normal,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: index == i ? 26 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: index == i ? AppColors.terracotta : AppColors.peach,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) => Pressable(
                onTap: () => _controller.animateToPage(
                  i,
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                ),
                child: Container(
                  width: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: index == i
                          ? AppColors.terracotta
                          : AppColors.border,
                      width: index == i ? 2.2 : 1,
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
                '${product.brand.toUpperCase()} · ${product.department.label.toUpperCase()}',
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
            IconButton(
              tooltip: 'Share',
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(
                    text:
                        '${product.name} — ${formatRupees(product.pricePaise)} at SHOP13 https://shop13-two.vercel.app/#/product/${product.id}',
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
        Text(product.name, style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Row(
          children: [
            RatingStars(
              rating: product.rating,
              count: product.ratingCount,
              size: 17,
            ),
            const SizedBox(width: 14),
            Text(
              product.inStock
                  ? product.lowStock
                        ? 'Only ${product.stock} left'
                        : 'In stock'
                  : 'Out of stock',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: product.inStock
                    ? (product.lowStock
                          ? AppColors.terracottaDark
                          : AppColors.success)
                    : AppColors.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        PriceText(product: product, large: true),
        const Text(
          'Inclusive of all taxes',
          style: TextStyle(fontSize: 12.5, color: AppColors.warmGrey),
        ),
        const SizedBox(height: AppSpacing.lg),
        const Text(
          'Colour',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: 10,
          children: [
            for (final c in product.colours)
              Pressable(
                semanticLabel: 'Colour ${c.name}',
                onTap: () => onColour(c.name),
                child: Column(
                  children: [
                    AnimatedContainer(
                      duration: AppMotion.normal,
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Color(c.hex),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colour == c.name
                              ? AppColors.terracotta
                              : AppColors.border,
                          width: colour == c.name ? 3 : 1.2,
                        ),
                      ),
                      child: colour == c.name
                          ? const Icon(
                              Icons.check,
                              color: AppColors.white,
                              size: 20,
                            )
                          : null,
                    ),
                    const SizedBox(height: 5),
                    Text(c.name, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            const Text(
              'Size',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => _showSizeGuide(context),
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
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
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
                    onPressed: quantity > 1
                        ? () => onQuantity(quantity - 1)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  SizedBox(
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
                  IconButton(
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
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: product.inStock ? onAddToCart : null,
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Add to Bag'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(58),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GradientButton(
                label: 'Add & checkout',
                icon: Icons.bolt,
                onPressed: product.inStock ? onBuyNow : null,
              ),
            ),
          ],
        ),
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
          text: 'Free delivery above ₹999 · arrives in 2–4 days',
        ),
        _InfoRow(
          icon: Icons.assignment_return_outlined,
          title: 'Returns & exchange',
          text: 'Easy 7-day exchange at the store or by pickup',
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
                  '${product.ratingCount} sample reviews (demo)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        const _ReviewTile(
          name: 'Simran K.',
          text: 'Quality is genuinely premium for the price. Fit was exactly as described.',
        ),
        const _ReviewTile(
          name: 'Arshdeep S.',
          text: 'Delivered quickly and the fabric feels great. Ordering again.',
        ),
      ],
    );
  }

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
                'Between sizes? We recommend sizing up for a relaxed fit.',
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
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.terracotta, size: 23),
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

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.name, required this.text});
  final String name;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.peach,
                child: Text(
                  name[0],
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.terracottaDark,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
              const Spacer(),
              const RatingStars(rating: 5),
            ],
          ),
          const SizedBox(height: 9),
          Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
