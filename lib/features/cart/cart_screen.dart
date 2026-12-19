import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/aurora.dart';
import '../../core/widgets/common.dart';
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

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(shopProvider);
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final byId = {for (final p in products) p.id: p};
    final totals = cartTotals(shop.cart, products, shop.appliedCoupon);
    final desktop = MediaQuery.sizeOf(context).width >= 900;

    if (shop.cart.isEmpty) {
      return EmptyState(
        icon: Icons.shopping_bag_outlined,
        title: 'Your bag is empty',
        message: 'Beautiful things are waiting. Add something you love.',
        actionLabel: 'Browse the store',
        onAction: () => context.go('/home'),
      );
    }

    final items = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your Bag', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 4),
        Text(
          '${shop.cartCount} ${shop.cartCount == 1 ? 'item' : 'items'} · ${shop.location}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        for (var i = 0; i < shop.cart.length; i++)
          if (byId[shop.cart[i].productId] != null)
            FadeSlideIn(
              index: i,
              child: _CartTile(
                item: shop.cart[i],
                product: byId[shop.cart[i].productId]!,
              ),
            ),
      ],
    );

    final summary = _SummaryCard(
      totals: totals,
      coupon: shop.appliedCoupon,
      couponController: _couponController,
      couponError: _couponError,
      onApplyCoupon: () => _applyCoupon(totals.subtotal),
      onRemoveCoupon: () {
        ref.read(shopProvider.notifier).applyCoupon(null);
        setState(() => _couponError = null);
      },
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.page),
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
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) {
      setState(() => _couponError = 'Enter a coupon code.');
      return;
    }
    final coupons = await ref.read(couponsProvider.future);
    final coupon = coupons.where((c) => c.code == code).firstOrNull;
    if (!mounted) return;
    if (coupon == null) {
      setState(() => _couponError = 'That code is not valid. Try WELCOME10.');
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
    setState(() => _couponError = null);
    showShopToast(
      context,
      '${coupon.code} applied — you saved ${formatRupees(coupon.discountFor(subtotal))}',
    );
  }
}

class _CartTile extends ConsumerWidget {
  const _CartTile({required this.item, required this.product});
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
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Pressable(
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
                  style: const TextStyle(
                    fontSize: 15.5,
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
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () => ref
                                .read(shopProvider.notifier)
                                .updateQuantity(item.key, item.quantity - 1),
                            icon: const Icon(Icons.remove, size: 19),
                          ),
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${item.quantity}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: item.quantity < product.stock
                                ? () => ref
                                      .read(shopProvider.notifier)
                                      .updateQuantity(
                                        item.key,
                                        item.quantity + 1,
                                      )
                                : null,
                            icon: const Icon(Icons.add, size: 19),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      formatRupees(product.pricePaise * item.quantity),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove item',
            onPressed: () {
              ref.read(shopProvider.notifier).removeFromCart(item.key);
              showShopToast(context, '${product.name} removed');
            },
            icon: const Icon(Icons.delete_outline, color: AppColors.warmGrey),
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
  });

  final ({int subtotal, int discount, int delivery, int total}) totals;
  final Coupon? coupon;
  final TextEditingController couponController;
  final String? couponError;
  final VoidCallback onApplyCoupon;
  final VoidCallback onRemoveCoupon;

  @override
  Widget build(BuildContext context) {
    final toFreeDelivery = 99900 - (totals.subtotal - totals.discount);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.soft,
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
                    decoration: const InputDecoration(
                      hintText: 'Coupon code (try WELCOME10)',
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
              Text(
                couponError!,
                style: const TextStyle(color: AppColors.error, fontSize: 13.5),
              ),
            ],
          ] else
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3EC),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.success),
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
              valueColor: AppColors.success,
            ),
          _SummaryRow(
            label: 'Delivery',
            value: totals.delivery == 0
                ? 'FREE'
                : formatRupees(totals.delivery),
            valueColor: totals.delivery == 0 ? AppColors.success : null,
          ),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: ((totals.subtotal - totals.discount) / 99900).clamp(
                  0,
                  1,
                ),
                minHeight: 7,
                backgroundColor: AppColors.peach,
                color: AppColors.terracotta,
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
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          GradientButton(
            label: 'Proceed to Checkout',
            icon: Icons.arrow_forward,
            onPressed: () => context.go('/checkout'),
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
