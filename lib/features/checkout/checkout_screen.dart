import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/services/payment_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/aurora.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/packing_animation.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

/// Checkout: customer details, address, delivery method, payment (COD for
/// the MVP; UPI/Razorpay interfaces exist but stay disabled until real
/// provider setup) and the signature packing animation tied to the actual
/// order-placement steps.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController(text: 'Firozpur');
  final _pin = TextEditingController();
  bool _express = false;
  PaymentMethod _payment = PaymentMethod.cod;
  bool _placing = false;
  bool _submitted = false;
  final _scrollController = ScrollController();
  PackingStage _stage = PackingStage.validating;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _city.dispose();
    _pin.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(shopProvider);
    final productsAsync = ref.watch(productsProvider);
    // Audit P0-20: loading/error must not masquerade as an empty bag with
    // ₹0 totals and a tappable checkout.
    return productsAsync.when(
      loading: () => const Scaffold(
        appBar: ShopAppBar(
          title: 'Checkout',
          showCart: false,
          backRoute: '/cart',
        ),
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: const ShopAppBar(
          title: 'Checkout',
          showCart: false,
          backRoute: '/cart',
        ),
        body: EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Could not load checkout',
          message: 'Please check your connection and try again.',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(productsProvider),
        ),
      ),
      data: (products) => _buildCheckout(context, shop, products),
    );
  }

  Widget _buildCheckout(
    BuildContext context,
    ShopState shop,
    List<Product> products,
  ) {
    // Audit P0-16: Buy Now arrives as query parameters and checks out only
    // that one line; the existing bag (and its coupon) is left untouched.
    var params = const <String, String>{};
    try {
      params = GoRouterState.of(context).uri.queryParameters;
    } catch (_) {
      params = const <String, String>{};
    }
    CartItem? buyNowItem;
    var buyNowInvalid = false;
    final buyNowId = params['buyNow'];
    if (buyNowId != null) {
      final product = products.where((p) => p.id == buyNowId).firstOrNull;
      final size = params['size'];
      final colour = params['colour'];
      final quantity = int.tryParse(params['qty'] ?? '');
      if (product == null ||
          !product.isActive ||
          size == null ||
          !product.sizes.contains(size) ||
          colour == null ||
          !product.colours.any((c) => c.name == colour) ||
          quantity == null ||
          quantity < 1 ||
          quantity > product.stock) {
        buyNowInvalid = true;
      } else {
        buyNowItem = CartItem(
          productId: product.id,
          size: size,
          colourName: colour,
          quantity: quantity,
        );
      }
    }
    if (buyNowInvalid) {
      return Scaffold(
        appBar: const ShopAppBar(
          title: 'Checkout',
          showCart: false,
          backRoute: '/cart',
        ),
        body: EmptyState(
          icon: Icons.search_off_outlined,
          title: 'This item is not available',
          message:
              'The item you tried to buy is no longer available in that '
              'size, colour or quantity. Your bag has not been changed.',
          actionLabel: 'Back to shop',
          onAction: () => context.go('/home'),
        ),
      );
    }
    final items = buyNowItem != null ? [buyNowItem] : shop.cart;
    final coupon = buyNowItem != null ? null : shop.appliedCoupon;
    final totals = cartTotals(items, products, coupon, express: _express);
    // Audit P0-24: the standard tile's price is computed on its own, so
    // selecting Express never makes free standard delivery look like ₹49.
    final standardTotals = cartTotals(items, products, coupon);
    final desktop = MediaQuery.sizeOf(context).width >= 900;

    if (items.isEmpty && !_placing) {
      return Scaffold(
        appBar: const ShopAppBar(
          title: 'Checkout',
          showCart: false,
          backRoute: '/cart',
        ),
        body: EmptyState(
          icon: Icons.shopping_bag_outlined,
          title: 'Nothing to check out',
          message: 'Your bag is empty. Add something first.',
          actionLabel: 'Browse the store',
          onAction: () => context.go('/home'),
        ),
      );
    }

    final form = Form(
      key: _formKey,
      // Errors appear live only after the first Place Order attempt,
      // so the form does not shout while the user is still typing.
      autovalidateMode: _submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(number: '1', title: 'Your details'),
          TextFormField(
            controller: _name,
            autofillHints: const [AutofillHints.name],
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (v) => (v == null || v.trim().length < 3)
                ? 'Enter your full name'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phone,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Mobile number',
              prefixText: '+91 ',
              counterText: '',
              prefixIcon: Icon(Icons.phone_outlined),
            ),
            validator: (v) =>
                (v == null || !RegExp(r'^[6-9]\d{9}$').hasMatch(v))
                ? 'Enter a valid 10-digit mobile number'
                : null,
          ),
          const SizedBox(height: AppSpacing.xl),
          _SectionTitle(number: '2', title: 'Delivery address'),
          if (shop.addresses.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              children: [
                for (final saved in shop.addresses)
                  ActionChip(
                    avatar: const Icon(Icons.home_outlined, size: 17),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    label: Text('Use saved ${saved.label}'),
                    onPressed: () => setState(() {
                      _name.text = saved.name;
                      _phone.text =
                          saved.phone.replaceAll(RegExp(r'\D'), '').length >= 10
                          ? saved.phone
                                .replaceAll(RegExp(r'\D'), '')
                                .substring(
                                  saved.phone
                                          .replaceAll(RegExp(r'\D'), '')
                                          .length -
                                      10,
                                )
                          : '';
                      _address.text = saved.line;
                      _city.text = saved.city;
                      _pin.text = saved.pinCode;
                      // Re-validate so stale red errors clear at once.
                      if (_submitted) _formKey.currentState?.validate();
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: _address,
            autofillHints: const [AutofillHints.streetAddressLine1],
            textInputAction: TextInputAction.next,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'House / street / landmark',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            validator: (v) => (v == null || v.trim().length < 8)
                ? 'Enter your full address'
                : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _city,
                  autofillHints: const [AutofillHints.addressCity],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter city' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _pin,
                  autofillHints: const [AutofillHints.postalCode],
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'PIN code',
                    counterText: '',
                  ),
                  validator: (v) =>
                      (v == null || !RegExp(r'^[1-9]\d{5}$').hasMatch(v))
                      ? 'Enter a valid 6-digit PIN'
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _SectionTitle(number: '3', title: 'Delivery method'),
          _ChoiceTile(
            icon: Icons.local_shipping_outlined,
            title: 'Standard delivery',
            subtitle:
                '${DeliveryPolicy.standardWindowLabel} · Free above '
                '${formatRupees(DeliveryPolicy.freeStandardAbovePaise)}',
            trailing: standardTotals.delivery == 0
                ? 'FREE'
                : formatRupees(DeliveryPolicy.standardFeePaise),
            selected: !_express,
            onTap: () => setState(() => _express = false),
          ),
          _ChoiceTile(
            icon: Icons.bolt_outlined,
            title: 'Express delivery',
            subtitle: 'Tomorrow, ${_expressDateLabel()} · priority packing',
            trailing: formatRupees(DeliveryPolicy.expressFeePaise),
            selected: _express,
            onTap: () => setState(() => _express = true),
          ),
          const SizedBox(height: AppSpacing.xl),
          _SectionTitle(number: '4', title: 'Payment method'),
          for (final method in PaymentMethod.values)
            _ChoiceTile(
              icon: switch (method) {
                PaymentMethod.cod => Icons.payments_outlined,
                PaymentMethod.upi => Icons.qr_code_2_outlined,
                PaymentMethod.razorpay => Icons.credit_card_outlined,
              },
              title: method.label,
              subtitle: method.subtitle,
              trailing: method.isAvailable ? '' : 'Soon',
              selected: _payment == method,
              enabled: method.isAvailable,
              onTap: () => setState(() => _payment = method),
            ),
          if (AppConfig.mockMode)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'Demo checkout: this creates a sample order on this device only. '
                'No real payment is taken.',
                style: TextStyle(fontSize: 13, color: AppColors.warmGrey),
              ),
            ),
        ],
      ),
    );

    final summary = _CheckoutSummary(
      items: items,
      products: products,
      totals: totals,
      couponCode: coupon?.code,
      isBuyNow: buyNowItem != null,
      express: _express,
      placing: _placing,
      onPlaceOrder: () =>
          _placeOrder(totals, items: items, isBuyNow: buyNowItem != null),
    );

    return PopScope(
      // Back always lands on Cart (retest FAIL), never Home; while an
      // order is placing, back is held.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_placing) context.go('/cart');
      },
      child: Scaffold(
        appBar: const ShopAppBar(
          title: 'Checkout',
          showCart: false,
          backRoute: '/cart',
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppSpacing.maxContentWidth,
                  ),
                  child: desktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 7, child: form),
                            const SizedBox(width: AppSpacing.xl),
                            Expanded(flex: 5, child: summary),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            form,
                            const SizedBox(height: AppSpacing.xl),
                            summary,
                          ],
                        ),
                ),
              ),
            ),
            if (_placing)
              Positioned.fill(
                child: Container(
                  color: AppColors.cream.withValues(alpha: 0.96),
                  child: Center(child: PackingAnimation(stage: _stage)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _expressDateLabel() {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${tomorrow.day} ${months[tomorrow.month - 1]}';
  }

  Future<void> _placeOrder(
    ({int subtotal, int discount, int delivery, int total}) totals, {
    required List<CartItem> items,
    required bool isBuyNow,
  }) async {
    if (_placing) return; // double-tap guard
    setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) {
      showShopToast(context, 'Please complete the highlighted fields');
      // Errors may be off-screen above the Place Order button; take
      // the user to them instead of leaving a toast-only failure.
      if (_scrollController.hasClients) {
        await _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
        );
      }
      return;
    }
    final shop = ref.read(shopProvider);
    final products = ref.read(productsProvider).value ?? const <Product>[];
    final byId = {for (final p in products) p.id: p};

    setState(() {
      _placing = true;
      _stage = PackingStage.validating;
    });

    // Each animation stage maps to a real step of placing the order.
    // 1) Validate stock for every line.
    await Future<void>.delayed(const Duration(milliseconds: 650));
    for (final item in items) {
      final product = byId[item.productId];
      if (product == null || product.stock < item.quantity) {
        if (!mounted) return;
        setState(() => _placing = false);
        showShopToast(
          context,
          '${product?.name ?? 'An item'} just went out of stock. Please review your bag.',
        );
        return;
      }
    }

    // 2) Authorize payment (COD collects nothing now; other methods throw
    //    until a real provider is configured — never faked).
    if (!mounted) return;
    setState(() => _stage = PackingStage.folding);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    try {
      await const CodPaymentService().authorize(
        method: _payment,
        amountPaise: totals.total,
        orderReference: 'pending',
      );
    } on PaymentNotConfiguredException catch (e) {
      if (!mounted) return;
      setState(() => _placing = false);
      showShopToast(context, e.toString());
      return;
    } catch (_) {
      // Never leave the packing overlay stuck on an unknown failure.
      if (!mounted) return;
      setState(() => _placing = false);
      showShopToast(
        context,
        'Something went wrong placing your order. Please try again.',
      );
      return;
    }

    // 3) Create the order (mock: local state; production: place_order RPC
    //    which recomputes totals and decrements stock server-side).
    if (!mounted) return;
    setState(() => _stage = PackingStage.packing);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final now = DateTime.now();
    final order = ShopOrder(
      id: 'order-${now.millisecondsSinceEpoch}',
      number: 'S13-${1000 + shop.orders.length + 1}',
      lines: [
        for (final item in items)
          OrderLine(
            productId: item.productId,
            name: byId[item.productId]!.name,
            imageAsset: byId[item.productId]!.imageAsset,
            size: item.size,
            colourName: item.colourName,
            quantity: item.quantity,
            unitPricePaise: byId[item.productId]!.pricePaise,
          ),
      ],
      subtotalPaise: totals.subtotal,
      deliveryPaise: totals.delivery,
      discountPaise: totals.discount,
      totalPaise: totals.total,
      status: OrderStatus.placed,
      placedAt: now,
      customerName: _name.text.trim(),
      phone: '+91 ${_phone.text.trim()}',
      addressLine:
          '${_address.text.trim()}, ${_city.text.trim()} — ${_pin.text.trim()}',
      paymentMethod: _payment.label,
    );

    if (!mounted) return;
    setState(() => _stage = PackingStage.sealing);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    // Snapshot the bag before placeOrder clears it, so a Buy Now order
    // leaves the customer's existing bag and coupon exactly as they were.
    final savedCart = isBuyNow ? [...shop.cart] : const <CartItem>[];
    final savedCoupon = isBuyNow ? shop.appliedCoupon : null;
    ref.read(shopProvider.notifier).placeOrder(order);
    if (isBuyNow) {
      final notifier = ref.read(shopProvider.notifier);
      for (final item in savedCart) {
        final product = byId[item.productId];
        if (product != null) {
          notifier.addToCart(
            product,
            size: item.size,
            colourName: item.colourName,
            quantity: item.quantity,
          );
        }
      }
      if (savedCoupon != null) notifier.applyCoupon(savedCoupon);
    }

    if (!mounted) return;
    setState(() => _stage = PackingStage.labelling);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _stage = PackingStage.done);
    await Future<void>.delayed(const Duration(milliseconds: 550));

    if (!mounted) return;
    context.go('/orders/${order.id}?placed=1');
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.number, required this.title});
  final String number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 15,
            backgroundColor: AppColors.charcoal,
            child: Text(
              number,
              style: const TextStyle(
                color: AppColors.white,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String trailing;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tile = AnimatedContainer(
      duration: AppMotion.normal,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: !enabled
            ? AppColors.peach
            : selected
            ? AppColors.peach
            : AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: selected ? AppColors.terracotta : AppColors.border,
          width: selected ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: enabled ? AppColors.terracotta : AppColors.warmGrey,
            size: 26,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: enabled ? AppColors.charcoal : AppColors.warmGrey,
                  ),
                ),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (trailing.isNotEmpty)
            Text(
              trailing,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: enabled ? AppColors.charcoal : AppColors.warmGrey,
              ),
            ),
          const SizedBox(width: 10),
          Icon(
            selected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            // Unselected ring was border-grey on white (1.24:1).
            color: selected ? AppColors.charcoal : AppColors.warmGrey,
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: enabled
          ? Semantics(
              button: true,
              selected: selected,
              label:
                  '$title, $subtitle'
                  '${trailing.isEmpty ? '' : ', $trailing'}',
              onTap: onTap,
              child: ExcludeSemantics(
                child: Pressable(onTap: onTap, child: tile),
              ),
            )
          // Disabled tiles (UPI/card "Soon") must not be announced as
          // tappable buttons that do nothing (audit P1-2).
          : Semantics(
              label: '$title, $subtitle, not available yet',
              child: ExcludeSemantics(child: tile),
            ),
    );
  }
}

class _CheckoutSummary extends StatelessWidget {
  const _CheckoutSummary({
    required this.items,
    required this.products,
    required this.totals,
    required this.couponCode,
    required this.isBuyNow,
    required this.express,
    required this.placing,
    required this.onPlaceOrder,
  });

  final List<CartItem> items;
  final List<Product> products;
  final String? couponCode;
  final bool isBuyNow;
  final bool express;
  final ({int subtotal, int discount, int delivery, int total}) totals;
  final bool placing;
  final VoidCallback onPlaceOrder;

  @override
  Widget build(BuildContext context) {
    final byId = {for (final p in products) p.id: p};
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
          if (isBuyNow) ...[
            const SizedBox(height: 6),
            Text(
              'Buy Now: only this item. Your bag stays as it is.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          for (final item in items)
            if (byId[item.productId] != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      height: 64,
                      child: ShopImage(
                        source: byId[item.productId]!.imageAsset,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            byId[item.productId]!.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Size ${item.size} · ${item.colourName} · Qty ${item.quantity}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatRupees(
                        byId[item.productId]!.pricePaise * item.quantity,
                      ),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          const Divider(),
          const SizedBox(height: 8),
          _Row(label: 'Subtotal', value: formatRupees(totals.subtotal)),
          if (totals.discount > 0)
            _Row(
              label: 'Discount ($couponCode)',
              value: '- ${formatRupees(totals.discount)}',
              color: AppColors.success,
            ),
          _Row(
            label: 'Delivery',
            value: totals.delivery == 0
                ? 'FREE'
                : formatRupees(totals.delivery),
            color: totals.delivery == 0 ? AppColors.success : null,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          Row(
            children: [
              const Text(
                'Total to pay',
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
          if (!express && totals.delivery > 0) ...[
            Text(
              'Add ${formatRupees(DeliveryPolicy.freeStandardAbovePaise - (totals.subtotal - totals.discount))} '
              'more for free standard delivery',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.warmGrey,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          GradientButton(
            label: placing
                ? 'Placing your order…'
                : 'Place Order · ${formatRupees(totals.total)}',
            icon: Icons.inventory_2_outlined,
            onPressed: placing ? null : onPlaceOrder,
          ),
          const SizedBox(height: 10),
          const Text(
            'Only Cash on Delivery right now — pay when your order reaches you. UPI/card are not available yet.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: AppColors.warmGrey),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: color ?? AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}
