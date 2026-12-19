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
  PackingStage _stage = PackingStage.validating;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _city.dispose();
    _pin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(shopProvider);
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final totals = cartTotals(
      shop.cart,
      products,
      shop.appliedCoupon,
      express: _express,
    );
    final desktop = MediaQuery.sizeOf(context).width >= 900;

    if (shop.cart.isEmpty && !_placing) {
      return Scaffold(
        appBar: const ShopAppBar(title: 'Checkout', showCart: false),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(number: '1', title: 'Your details'),
          TextFormField(
            controller: _name,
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
          const SizedBox(height: AppSpacing.lg),
          _SectionTitle(number: '2', title: 'Delivery address'),
          if (shop.addresses.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              children: [
                for (final saved in shop.addresses)
                  ActionChip(
                    avatar: const Icon(Icons.home_outlined, size: 17),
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
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          TextFormField(
            controller: _address,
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
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Enter city' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _pin,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'PIN code',
                    counterText: '',
                  ),
                  validator: (v) =>
                      (v == null || v.length != 6) ? 'Enter 6-digit PIN' : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _SectionTitle(number: '3', title: 'Delivery method'),
          _ChoiceTile(
            icon: Icons.local_shipping_outlined,
            title: 'Standard delivery',
            subtitle: '2–4 days · Free above ₹999',
            trailing: totals.delivery == 0 && !_express
                ? 'FREE'
                : formatRupees(4900),
            selected: !_express,
            onTap: () => setState(() => _express = false),
          ),
          _ChoiceTile(
            icon: Icons.bolt_outlined,
            title: 'Express delivery',
            subtitle: 'Tomorrow, priority packing',
            trailing: formatRupees(14900),
            selected: _express,
            onTap: () => setState(() => _express = true),
          ),
          const SizedBox(height: AppSpacing.lg),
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
      shop: shop,
      products: products,
      totals: totals,
      placing: _placing,
      onPlaceOrder: () => _placeOrder(totals),
    );

    return PopScope(
      canPop: !_placing,
      child: Scaffold(
        appBar: const ShopAppBar(title: 'Checkout', showCart: false),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.page),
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

  Future<void> _placeOrder(
    ({int subtotal, int discount, int delivery, int total}) totals,
  ) async {
    if (!_formKey.currentState!.validate()) {
      showShopToast(context, 'Please complete the highlighted fields');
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
    for (final item in shop.cart) {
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
        for (final item in shop.cart)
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
    ref.read(shopProvider.notifier).placeOrder(order);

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
                fontSize: 13.5,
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: enabled ? onTap : () {},
        child: AnimatedContainer(
          duration: AppMotion.normal,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: enabled ? AppColors.white : AppColors.cream,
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
                        color: enabled
                            ? AppColors.charcoal
                            : AppColors.warmGrey,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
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
                color: selected ? AppColors.terracotta : AppColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckoutSummary extends StatelessWidget {
  const _CheckoutSummary({
    required this.shop,
    required this.products,
    required this.totals,
    required this.placing,
    required this.onPlaceOrder,
  });

  final ShopState shop;
  final List<Product> products;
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
          const SizedBox(height: AppSpacing.md),
          for (final item in shop.cart)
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
              label: 'Discount (${shop.appliedCoupon?.code})',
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
                style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800),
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
            label: placing
                ? 'Placing your order…'
                : 'Place Order · ${formatRupees(totals.total)}',
            icon: Icons.inventory_2_outlined,
            onPressed: placing ? null : onPlaceOrder,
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
