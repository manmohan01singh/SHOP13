import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/aurora.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/fly_to_cart.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _couponController = TextEditingController();
  String? _couponError;
  bool _applyingCoupon = false;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Audit P0-4: watch only what this screen renders.
    final (cart, cartCount, location, appliedCoupon) = ref.watch(
      shopProvider.select(
        (s) => (s.cart, s.cartCount, s.location, s.appliedCoupon),
      ),
    );
    final productsAsync = ref.watch(productsProvider);
    final desktop = MediaQuery.sizeOf(context).width >= 900;

    // Audit P0-20: loading/error are not an empty bag; error retries.
    return productsAsync.when(
      loading: () => const LoadingState(message: 'Loading your bag…'),
      error: (_, _) => LoadErrorState(
        message: 'Your bag could not be loaded. Please try again.',
        onRetry: () => ref.invalidate(productsProvider),
      ),
      data: (products) => _buildBag(
        context,
        products,
        cart,
        cartCount,
        location,
        appliedCoupon,
        desktop,
      ),
    );
  }

  final _prunedKeys = <String>{};

  void _prunePhantomItems(List<Product> products, List<CartItem> cart) {
    // Principal FAIL: a stale persisted item whose product no longer
    // exists sat in the bag as "unavailable" forever. Prune only
    // missing-id items; inactive/out-of-stock keep their tile.
    final ids = products.map((p) => p.id).toSet();
    final phantom = cart
        .where((c) => !ids.contains(c.productId) && _prunedKeys.add(c.key))
        .toList();
    if (phantom.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final item in phantom) {
        ref.read(shopProvider.notifier).removeFromCart(item.key);
      }
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).clearSnackBars();
      showShopToast(context, 'An unavailable item was removed from your bag');
    });
  }

  Widget _buildBag(
    BuildContext context,
    List<Product> products,
    List<CartItem> cart,
    int cartCount,
    String location,
    Coupon? appliedCoupon,
    bool desktop,
  ) {
    _prunePhantomItems(products, cart);
    final byId = {for (final p in products) p.id: p};
    final totals = cartTotals(cart, products, appliedCoupon);

    if (cart.isEmpty) {
      // Bluorng empty bag: header, black Shop now pill, then
      // recommendations + collections so the empty page still shops.
      return ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.page,
          AppSpacing.page,
          144,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(
              'Your Bag',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const Icon(
            Icons.shopping_bag_outlined,
            size: 44,
            color: AppColors.charcoal,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Your bag is empty',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            'Beautiful things are waiting. Add something you love.',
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
          _RecommendationRail(
            title: 'Recommended for you',
            products: _recommendations(products, excludeIds: const {}),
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

    final items = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Your Bag',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$cartCount ${cartCount == 1 ? 'item' : 'items'} · $location',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < cart.length; i++)
          if (byId[cart[i].productId] != null)
            _CartTile(
              key: ValueKey(cart[i].key),
              item: cart[i],
              product: byId[cart[i].productId]!,
            )
          else
            // Archived/removed product: say so instead of silently
            // dropping the line while it stays in the bag.
            _UnavailableTile(key: ValueKey(cart[i].key), item: cart[i]),
        _RecommendationRail(
          title: 'Best paired with',
          products: _recommendations(
            products,
            excludeIds: cart.map((c) => c.productId).toSet(),
            preferDepartment: cart.isEmpty
                ? null
                : byId[cart.first.productId]?.department,
          ),
        ),
      ],
    );

    final hasUnavailable = cart.any(
      (item) =>
          byId[item.productId] == null ||
          !byId[item.productId]!.isActive ||
          item.quantity > byId[item.productId]!.stock,
    );
    final summary = _SummaryCard(
      totals: totals,
      checkoutBlocked: hasUnavailable,
      coupon: appliedCoupon,
      couponController: _couponController,
      couponError: _couponError,
      onApplyCoupon: () => _applyCoupon(totals.subtotal),
      onRemoveCoupon: () {
        ref.read(shopProvider.notifier).applyCoupon(null);
        setState(() => _couponError = null);
      },
    );

    return SingleChildScrollView(
      // Audit P0-14: last row clears the floating nav.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.page,
        AppSpacing.page,
        144,
      ),
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: items),
                const SizedBox(width: AppSpacing.xl),
                Expanded(flex: 5, child: summary),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                items,
                const SizedBox(height: AppSpacing.lg),
                summary,
              ],
            ),
    );
  }

  Future<void> _applyCoupon(int subtotal) async {
    if (_applyingCoupon) return; // double-tap guard
    _applyingCoupon = true;
    try {
      await _applyCouponInner(subtotal);
    } finally {
      _applyingCoupon = false;
    }
  }

  Future<void> _applyCouponInner(int subtotal) async {
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _couponError = 'Enter a coupon code.');
      return;
    }
    final List<Coupon> coupons;
    try {
      coupons = await ref.read(couponsProvider.future);
    } catch (_) {
      if (mounted) {
        setState(
          () => _couponError = 'Coupons could not be loaded. Try again.',
        );
      }
      return;
    }
    final coupon = coupons.where((c) => c.code == code).firstOrNull;
    if (!mounted) return;
    if (coupon == null) {
      // Audit P1-10: do not give the working code away in the error.
      setState(() => _couponError = 'That code is not valid.');
      return;
    }
    if (subtotal < coupon.minSubtotalPaise) {
      setState(
        () => _couponError =
            '${coupon.code} needs a subtotal of ${formatRupees(coupon.minSubtotalPaise)} or more.',
      );
      return;
    }
    ref.read(shopProvider.notifier).applyCoupon(coupon);
    _couponController.clear();
    setState(() => _couponError = null);
    ScaffoldMessenger.of(context).clearSnackBars();
    showShopToast(
      context,
      '${coupon.code} applied — you saved ${formatRupees(coupon.discountFor(subtotal))}',
    );
  }
}

class _CartTile extends ConsumerWidget {
  const _CartTile({super.key, required this.item, required this.product});
  final CartItem item;
  final Product product;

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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                const SizedBox(height: 4),
                Text(
                  'Size ${item.size} · ${item.colourName}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                PriceText(product: product),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Audit P1-3/P1-1: 44dp steppers with labels;
                          // minus at 1 removes with Undo, never silently.
                          IconButton(
                            onPressed: () {
                              if (item.quantity == 1) {
                                _removeWithUndo(context, ref);
                              } else {
                                ref
                                    .read(shopProvider.notifier)
                                    .updateQuantity(
                                      item.key,
                                      item.quantity - 1,
                                    );
                              }
                            },
                            icon: Icon(
                              Icons.remove,
                              size: 19,
                              semanticLabel: item.quantity == 1
                                  ? 'Remove ${product.name}'
                                  : 'Decrease quantity of ${product.name}',
                            ),
                          ),
                          Semantics(
                            liveRegion: true,
                            label: 'Quantity ${item.quantity}',
                            child: ExcludeSemantics(
                              child: SizedBox(
                                width: 28,
                                child: Text(
                                  '${item.quantity}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: item.quantity < product.stock
                                ? () => ref
                                      .read(shopProvider.notifier)
                                      .updateQuantity(
                                        item.key,
                                        item.quantity + 1,
                                      )
                                : null,
                            icon: Icon(
                              Icons.add,
                              size: 19,
                              semanticLabel:
                                  'Increase quantity of ${product.name}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    formatRupees(product.pricePaise * item.quantity),
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (item.quantity >= product.stock)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Maximum available quantity in bag',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.warmGrey,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _removeWithUndo(context, ref),
            icon: Icon(
              Icons.delete_outline,
              color: AppColors.warmGrey,
              semanticLabel: 'Remove ${product.name} from bag',
            ),
          ),
        ],
      ),
    );
  }
}

extension on _CartTile {
  void _removeWithUndo(BuildContext context, WidgetRef ref) {
    ref.read(shopProvider.notifier).removeFromCart(item.key);
    ScaffoldMessenger.of(context).clearSnackBars();
    showShopToast(
      context,
      '${product.name} removed',
      actionLabel: 'Undo',
      onAction: () => ref
          .read(shopProvider.notifier)
          .addToCart(
            product,
            size: item.size,
            colourName: item.colourName,
            quantity: item.quantity,
          ),
    );
  }
}

class _UnavailableTile extends ConsumerWidget {
  const _UnavailableTile({super.key, required this.item});
  final CartItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.peach,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.warmGrey),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'An item in your bag is no longer available and will not be charged.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () =>
                ref.read(shopProvider.notifier).removeFromCart(item.key),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.totals,
    required this.coupon,
    required this.couponController,
    required this.couponError,
    required this.onApplyCoupon,
    required this.onRemoveCoupon,
    this.checkoutBlocked = false,
  });

  final ({int subtotal, int discount, int delivery, int total}) totals;
  final Coupon? coupon;
  final TextEditingController couponController;
  final String? couponError;
  final VoidCallback onApplyCoupon;
  final VoidCallback onRemoveCoupon;
  final bool checkoutBlocked;

  @override
  Widget build(BuildContext context) {
    final toFreeDelivery = 99900 - (totals.subtotal - totals.discount);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.page),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Order summary', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (coupon == null) ...[
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: couponController,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      hintText: 'Coupon code',
                      prefixIcon: Icon(Icons.local_offer_outlined),
                    ),
                    onSubmitted: (_) => onApplyCoupon(),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  onPressed: onApplyCoupon,
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 54)),
                  child: const Text('Apply'),
                ),
              ],
            ),
            if (couponError != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  couponError!,
                  style: const TextStyle(
                    color: AppColors.charcoal,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ] else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.peach,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.charcoal),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          coupon!.code,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          coupon!.description,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        // Audit P1-10: applied coupon that no longer
                        // discounts (below minimum) must say so.
                        if (totals.discount == 0)
                          Text(
                            'Add ${formatRupees(coupon!.minSubtotalPaise - totals.subtotal)} more to use this coupon',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.charcoal,
                            ),
                          ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: onRemoveCoupon,
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
          _SummaryRow(label: 'Subtotal', value: formatRupees(totals.subtotal)),
          if (totals.discount > 0)
            _SummaryRow(
              label: 'Coupon discount',
              value: '- ${formatRupees(totals.discount)}',
              valueColor: AppColors.charcoal,
            ),
          _SummaryRow(
            label: 'Delivery',
            value: totals.delivery == 0
                ? 'FREE'
                : formatRupees(totals.delivery),
            valueColor: totals.delivery == 0 ? AppColors.charcoal : null,
          ),
          if (toFreeDelivery <= 0 && totals.subtotal > 0) ...[
            const SizedBox(height: 6),
            const Row(
              children: [
                Icon(Icons.check_circle, size: 18, color: AppColors.charcoal),
                SizedBox(width: 6),
                Text(
                  'Free delivery unlocked',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
              ],
            ),
          ],
          if (toFreeDelivery > 0) ...[
            const SizedBox(height: 6),
            Text(
              'Add ${formatRupees(toFreeDelivery)} more for free delivery',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.terracottaDark,
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              label: '${formatRupees(toFreeDelivery)} away from free delivery',
              child: ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: ((totals.subtotal - totals.discount) / 99900).clamp(
                      0,
                      1,
                    ),
                    minHeight: 7,
                    backgroundColor: AppColors.border,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(),
          ),
          Row(
            children: [
              const Text(
                'Total',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              Text(
                formatRupees(totals.total),
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (checkoutBlocked) ...[
            const Text(
              'Remove unavailable items or reduce quantity to continue.',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 10),
          ],
          GradientButton(
            label: 'Proceed to checkout',
            icon: Icons.arrow_forward,
            onPressed: checkoutBlocked ? null : () => context.go('/checkout'),
          ),
          const SizedBox(height: 10),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline, size: 16, color: AppColors.warmGrey),
              SizedBox(width: 6),
              Text(
                'Cash on Delivery available',
                style: TextStyle(fontSize: 13, color: AppColors.warmGrey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: valueColor ?? AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bluorng-style recommendation rail: empty bag and "best paired with"
/// upsell share this. Plain horizontal list, no blur/carousel decode
/// storm; each card has a quick-add that asks size first.
class _RecommendationRail extends ConsumerWidget {
  const _RecommendationRail({required this.title, required this.products});
  final String title;
  final List<Product> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (products.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpacing.xl),
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 232,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => _MiniProductCard(product: products[i]),
          ),
        ),
      ],
    );
  }
}

bool _sheetOpen = false;

class _MiniProductCard extends ConsumerWidget {
  const _MiniProductCard({required this.product});
  final Product product;

  Future<void> _quickAdd(BuildContext context, WidgetRef ref) async {
    if (_sheetOpen) return; // double-tap: one sheet only
    _sheetOpen = true;
    try {
      await _quickAddInner(context, ref);
    } finally {
      _sheetOpen = false;
    }
  }

  Future<void> _quickAddInner(BuildContext context, WidgetRef ref) async {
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
                  product.name,
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatRupees(product.pricePaise)}'
                  '${product.colours.isEmpty ? '' : ' · ${product.colours.first.name}'}',
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'Choose a size',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final s in product.sizes)
                      OutlinedButton(
                        onPressed: () => Navigator.pop(sheetContext, s),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(56, 48),
                        ),
                        child: Text(s),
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
        'Added to bag',
        actionLabel: 'View bag',
        onAction: () => context.go('/cart'),
      );
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: 148,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(height: 8),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(child: PriceText(product: product)),
              IconButton(
                onPressed: product.inStock
                    ? () => _quickAdd(context, ref)
                    : null,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.charcoal,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size(44, 44),
                ),
                icon: Icon(
                  Icons.add,
                  size: 20,
                  semanticLabel: 'Add ${product.name} to bag',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

List<Product> _recommendations(
  List<Product> products, {
  required Set<String> excludeIds,
  Department? preferDepartment,
  int take = 8,
}) {
  final pool = products
      .where((p) => p.isActive && p.inStock && !excludeIds.contains(p.id))
      .toList();
  pool.sort((a, b) {
    int score(Product p) =>
        (preferDepartment != null && p.department == preferDepartment ? 4 : 0) +
        (p.isFeatured ? 2 : 0) +
        (p.isNew ? 1 : 0);
    final byScore = score(b).compareTo(score(a));
    return byScore != 0 ? byScore : a.name.compareTo(b.name);
  });
  return pool.take(take).toList();
}
