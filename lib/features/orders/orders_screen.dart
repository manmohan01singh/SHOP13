import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/delivery_animation.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

String _formatDate(DateTime date) {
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
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(shopProvider.select((s) => s.orders));
    return Scaffold(
      appBar: const ShopAppBar(title: 'My Orders', showCart: false),
      body: orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'No orders yet',
              message: 'When you place an order, you can track it here.',
              actionLabel: 'Start shopping',
              onAction: () => context.go('/home'),
            )
          : ListView.builder(
              // Audit P0-14/P1-30: nav clearance, builder, keys.
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.page,
                AppSpacing.page,
                AppSpacing.bottomNavClearance,
              ),
              itemCount: orders.length,
              itemBuilder: (context, i) {
                final order = orders[i];
                final itemCount = order.lines.fold<int>(
                  0,
                  (sum, l) => sum + l.quantity,
                );
                final names = order.lines.isEmpty
                    ? ''
                    : order.lines.length == 1
                    ? order.lines.first.name
                    : '${order.lines.first.name} +${order.lines.length - 1} more';
                return Pressable(
                  key: ValueKey(order.id),
                  semanticLabel:
                      'Order ${order.number}, placed ${_formatDate(order.placedAt)}, '
                      '$itemCount ${itemCount == 1 ? 'item' : 'items'}, '
                      '${formatRupees(order.totalPaise)}, ${order.status.label}. View tracking',
                  onTap: () => context.push('/orders/${order.id}'),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 62,
                          height: 76,
                          child: order.lines.isEmpty
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.peach,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.receipt_long_outlined,
                                    color: AppColors.warmGrey,
                                  ),
                                )
                              : ShopImage(
                                  source: order.lines.first.imageAsset,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.md,
                                  ),
                                ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order ${order.number}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 3),
                              // Audit P1-15/P2-21: date, product
                              // names, real quantity count.
                              Text(
                                '$names\n${_formatDate(order.placedAt)} · $itemCount ${itemCount == 1 ? 'item' : 'items'} · ${formatRupees(order.totalPaise)}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 7),
                              _StatusChip(status: order.status),
                            ],
                          ),
                        ),
                        const ExcludeSemantics(
                          child: Icon(
                            Icons.chevron_right,
                            color: AppColors.warmGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final delivered = status == OrderStatus.delivered;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: delivered ? AppColors.peach : AppColors.peach,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            delivered ? Icons.check_circle : Icons.local_shipping_outlined,
            size: 14,
            color: delivered ? AppColors.success : AppColors.terracottaDark,
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: delivered ? AppColors.success : AppColors.terracottaDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Order confirmation + live tracking. The timeline is driven by the
/// order's real status (updated from the admin dashboard / backend),
/// never by a decorative timer.
class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({
    super.key,
    required this.orderId,
    this.justPlaced = false,
  });
  final String orderId;
  final bool justPlaced;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref
        .watch(shopProvider.select((s) => s.orders))
        .where((o) => o.id == orderId)
        .firstOrNull;

    if (order == null) {
      return Scaffold(
        appBar: const ShopAppBar(title: 'Order', showCart: false),
        body: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Order not found',
          message: 'This order could not be found on this device.',
          actionLabel: 'View my orders',
          onAction: () => context.go('/orders'),
        ),
      );
    }

    return Scaffold(
      appBar: const ShopAppBar(title: 'Track Order', showCart: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.page,
          AppSpacing.page,
          AppSpacing.bottomNavClearance,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (justPlaced) ...[
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: reducedMotion(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 700),
                    curve: Curves.easeOutBack,
                    builder: (context, t, child) =>
                        Transform.scale(scale: t, child: child),
                    // Audit P1-15: centred fixed circle, no 120dp
                    // margin that breaks on narrow screens.
                    child: Center(
                      child: Container(
                        width: 92,
                        height: 92,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF0F0F0),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 52,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Order placed successfully',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Thank you, ${order.customerName.split(' ').first}. '
                    'We will pack your order with care.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
                DeliveryAnimation(status: order.status),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Order ${order.number}',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                Text(
                                  'Placed ${_formatDate(order.placedAt)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          _StatusChip(status: order.status),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _TrackingTimeline(status: order.status),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Items',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final line in order.lines)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 54,
                                height: 66,
                                child: ShopImage(
                                  source: line.imageAsset,
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.sm,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      line.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'Size ${line.size} · ${line.colourName} · Qty ${line.quantity}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                formatRupees(line.totalPaise),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(),
                      const SizedBox(height: 8),
                      _TotalRow('Subtotal', formatRupees(order.subtotalPaise)),
                      if (order.discountPaise > 0)
                        _TotalRow(
                          'Discount',
                          '- ${formatRupees(order.discountPaise)}',
                          color: AppColors.success,
                        ),
                      _TotalRow(
                        'Delivery',
                        order.deliveryPaise == 0
                            ? 'FREE'
                            : formatRupees(order.deliveryPaise),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            formatRupees(order.totalPaise),
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.page),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        title: 'Delivery address',
                        text:
                            '${order.customerName}\n${order.addressLine}\n${order.phone}',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _DetailRow(
                        icon: Icons.payments_outlined,
                        title: 'Payment',
                        text: order.paymentMethod == 'Cash on Delivery'
                            ? 'Cash on Delivery — please keep ${formatRupees(order.totalPaise)} ready'
                            : order.paymentMethod,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                _ReorderButton(order: order),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () => context.go('/home'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.terracotta,
                    minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
                  ),
                  child: const Text('Continue shopping'),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => context.go('/orders'),
                  child: const Text('View all orders'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrackingTimeline extends StatelessWidget {
  const _TrackingTimeline({required this.status});
  final OrderStatus status;

  static const _icons = [
    Icons.receipt_long_outlined,
    Icons.verified_outlined,
    Icons.inventory_2_outlined,
    Icons.local_shipping_outlined,
    Icons.directions_bike_outlined,
    Icons.delivery_dining_outlined,
    Icons.home_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final current = status.index;
    return Column(
      children: [
        for (var i = 0; i < OrderStatus.values.length; i++)
          _TimelineStep(
            icon: _icons[i],
            label: OrderStatus.values[i].label,
            state: i < current
                ? _StepState.done
                : i == current
                ? _StepState.current
                : _StepState.upcoming,
            isLast: i == OrderStatus.values.length - 1,
            index: i,
            status: status,
          ),
      ],
    );
  }
}

enum _StepState { done, current, upcoming }

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.icon,
    required this.label,
    required this.state,
    required this.isLast,
    required this.index,
    required this.status,
  });
  final IconData icon;
  final String label;
  final _StepState state;
  final bool isLast;
  final int index;
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final done = state == _StepState.done;
    final current = state == _StepState.current;
    final stateLabel = done
        ? 'completed'
        : current
        ? (label == OrderStatus.delivered.label ? 'completed' : 'in progress')
        : 'upcoming';
    return Semantics(
      label: '$label, $stateLabel',
      child: ExcludeSemantics(
        child: FadeSlideIn(
          index: index,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    AnimatedContainer(
                      duration: AppMotion.normal,
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient:
                            (done || current) &&
                                status == OrderStatus.outForDelivery
                            ? const LinearGradient(
                                colors: [Color(0xFFF2B705), Color(0xFF2F9E44)],
                              )
                            : null,
                        color: done || current
                            ? (status == OrderStatus.delivered
                                  ? const Color(0xFF2F9E44)
                                  : const Color(0xFFF2B705))
                            : AppColors.peach,
                        shape: BoxShape.circle,
                        boxShadow: current ? AppShadows.soft : null,
                      ),
                      child: Icon(
                        done ? Icons.check : icon,
                        size: 21,
                        color: done || current
                            ? AppColors.white
                            : AppColors.terracottaDark,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 3,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            gradient:
                                done && status == OrderStatus.outForDelivery
                                ? const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color(0xFFF2B705),
                                      Color(0xFF2F9E44),
                                    ],
                                  )
                                : null,
                            color: done
                                ? (status == OrderStatus.delivered
                                      ? const Color(0xFF2F9E44)
                                      : const Color(0xFFF2B705))
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: current
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: state == _StepState.upcoming
                                ? AppColors.warmGrey
                                : AppColors.charcoal,
                          ),
                        ),
                        if (current)
                          Text(
                            label == OrderStatus.delivered.label
                                ? 'Completed'
                                : 'In progress',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.terracottaDark,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReorderButton extends ConsumerWidget {
  const _ReorderButton({required this.order});
  final ShopOrder order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider).value;
    if (products == null) return const SizedBox.shrink();
    final byId = {for (final p in products) p.id: p};
    final available = order.lines
        .where((l) => byId[l.productId]?.inStock ?? false)
        .toList();
    if (available.isEmpty) return const SizedBox.shrink();
    return OutlinedButton.icon(
      onPressed: () {
        for (final line in available) {
          ref
              .read(shopProvider.notifier)
              .addToCart(
                byId[line.productId]!,
                size: line.size,
                colourName: line.colourName,
                quantity: line.quantity,
              );
        }
        showShopToast(
          context,
          available.length == order.lines.length
              ? 'Items added to your bag'
              : 'Available items added to your bag',
          actionLabel: 'View bag',
          onAction: () => context.go('/cart'),
        );
      },
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
      ),
      icon: const Icon(Icons.replay),
      label: const Text('Reorder items'),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow(this.label, this.value, {this.color});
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.title,
    required this.text,
  });
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Icon(icon, color: AppColors.terracotta, size: 24),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(text, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
