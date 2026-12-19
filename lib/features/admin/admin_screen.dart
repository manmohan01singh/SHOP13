import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/common.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

/// Store-owner dashboard (responsive web-first). In mock mode it manages
/// local copies and is clearly labelled demo; in production every write
/// goes through Supabase with admin-role RLS — hiding this screen is
/// never the security boundary.
class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  int _tab = 0;
  static const _tabs = [
    (Icons.dashboard_outlined, 'Overview'),
    (Icons.inventory_2_outlined, 'Products'),
    (Icons.receipt_long_outlined, 'Orders'),
    (Icons.category_outlined, 'Categories'),
    (Icons.local_offer_outlined, 'Promotions'),
  ];

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    final content = switch (_tab) {
      0 => const _OverviewTab(),
      1 => const _ProductsTab(),
      2 => const _OrdersTab(),
      3 => const _CategoriesTab(),
      _ => const _PromotionsTab(),
    };

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
        title: const Row(
          children: [
            ShopLogo(fontSize: 19),
            SizedBox(width: 12),
            Text(
              'Owner Dashboard',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (AppConfig.mockMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              color: AppColors.peach,
              child: const Text(
                'Demo admin: changes stay on this device. Connect Supabase and '
                'sign in with an admin account for live store management.',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          Expanded(
            child: desktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 228,
                        decoration: const BoxDecoration(
                          color: AppColors.white,
                          border: Border(
                            right: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: ListView(
                          padding: const EdgeInsets.all(14),
                          children: [
                            for (var i = 0; i < _tabs.length; i++)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: ListTile(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.md,
                                    ),
                                  ),
                                  selected: _tab == i,
                                  selectedTileColor: AppColors.peach,
                                  leading: Icon(_tabs[i].$1),
                                  title: Text(
                                    _tabs[i].$2,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  onTap: () => setState(() => _tab = i),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(child: content),
                    ],
                  )
                : content,
          ),
        ],
      ),
      bottomNavigationBar: desktop
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              backgroundColor: AppColors.white,
              indicatorColor: AppColors.peach,
              destinations: [
                for (final tab in _tabs)
                  NavigationDestination(icon: Icon(tab.$1), label: tab.$2),
              ],
            ),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminProvider);
    final orders = ref.watch(shopProvider.select((s) => s.orders));
    final sales = orders.fold(0, (sum, o) => sum + o.totalPaise);
    final pending = orders
        .where((o) => o.status.index < OrderStatus.shipped.index)
        .length;
    final inStock = admin.products.where((p) => p.inStock && p.isActive).length;
    final lowStock = admin.products.where((p) => p.lowStock).toList();

    final stats = [
      (Icons.receipt_long_outlined, '${orders.length}', 'Total orders'),
      (Icons.payments_outlined, formatRupees(sales), 'Total sales'),
      (Icons.pending_actions_outlined, '$pending', 'Pending orders'),
      (Icons.inventory_2_outlined, '$inStock', 'Products in stock'),
      (Icons.warning_amber_outlined, '${lowStock.length}', 'Low stock'),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text(
          'Store overview',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 4),
        const Text(
          'Today at SHOP13 — orders, sales and stock at a glance.',
          style: TextStyle(color: AppColors.warmGrey),
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1000
                ? 5
                : constraints.maxWidth >= 640
                ? 3
                : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: stats.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisExtent: 132,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              itemBuilder: (context, i) => FadeSlideIn(
                index: i,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppShadows.card,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(stats[i].$1, color: AppColors.terracotta, size: 27),
                      const SizedBox(height: 10),
                      Text(
                        stats[i].$2,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        stats[i].$3,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.xl),
        Text('Sales overview', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        const _SalesChart(),
        const SizedBox(height: AppSpacing.xl),
        Text('Recent orders', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        if (orders.isEmpty)
          const Text('No orders yet.')
        else
          for (final order in orders.take(5))
            _AdminOrderTile(order: order, compact: true),
        if (lowStock.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Low-stock alerts',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          for (final product in lowStock)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E2),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.peach),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_outlined,
                    color: AppColors.terracottaDark,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(product.name)),
                  Text(
                    '${product.stock} left',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.terracottaDark,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

/// Simple animated bar chart of the last 7 days (demo figures in mock mode).
class _SalesChart extends StatelessWidget {
  const _SalesChart();

  @override
  Widget build(BuildContext context) {
    const values = [0.42, 0.58, 0.5, 0.72, 0.66, 0.9, 0.8];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Container(
      height: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: values[i]),
                    duration: reducedMotion(context)
                        ? Duration.zero
                        : Duration(milliseconds: 700 + i * 90),
                    curve: AppMotion.easeOut,
                    builder: (context, t, _) => Container(
                      width: 34,
                      height: 140 * t,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [AppColors.terracotta, AppColors.softOrange],
                        ),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(9),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(days[i], style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ProductsTab extends ConsumerWidget {
  const _ProductsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminProvider);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Products',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            FilledButton.icon(
              onPressed: () => _editProduct(context, ref, null),
              icon: const Icon(Icons.add),
              label: const Text('Add product'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.terracotta,
                minimumSize: const Size(0, 50),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (admin.products.isEmpty)
          const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'No products yet',
            message: 'Add your first product to start selling.',
          ),
        for (final product in admin.products)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 58,
                  height: 72,
                  child: ShopImage(
                    source: product.imageAsset,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${product.department.label} · ${product.sku} · '
                        '${formatRupees(product.pricePaise)} · Stock ${product.stock}'
                        '${product.isActive ? '' : ' · Archived'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit product',
                  onPressed: () => _editProduct(context, ref, product),
                  icon: const Icon(Icons.edit_outlined),
                ),
                if (product.isActive)
                  IconButton(
                    tooltip: 'Archive product',
                    onPressed: () {
                      ref
                          .read(adminProvider.notifier)
                          .archiveProduct(product.id);
                      showShopToast(context, '${product.name} archived');
                    },
                    icon: const Icon(Icons.archive_outlined),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  void _editProduct(BuildContext context, WidgetRef ref, Product? existing) {
    final admin = ref.read(adminProvider);
    final name = TextEditingController(text: existing?.name ?? '');
    final price = TextEditingController(
      text: existing == null ? '' : '${existing.pricePaise ~/ 100}',
    );
    final stock = TextEditingController(
      text: existing?.stock.toString() ?? '10',
    );
    var department = existing?.department ?? Department.men;
    var categoryId =
        existing?.categoryId ??
        admin.categories
            .where((c) => c.department == department)
            .firstOrNull
            ?.id;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final categories = admin.categories
              .where((c) => c.department == department)
              .toList();
          if (!categories.any((c) => c.id == categoryId)) {
            categoryId = categories.firstOrNull?.id;
          }
          return AlertDialog(
            title: Text(existing == null ? 'Add product' : 'Edit product'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    decoration: const InputDecoration(
                      labelText: 'Product name',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: price,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Price (₹)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: stock,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: 'Stock'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Department>(
                    initialValue: department,
                    decoration: const InputDecoration(labelText: 'Department'),
                    items: [
                      for (final d in Department.values)
                        DropdownMenuItem(value: d, child: Text(d.label)),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => department = value ?? department),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: categoryId,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final c in categories)
                        DropdownMenuItem(value: c.id, child: Text(c.name)),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => categoryId = value),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Sizes, colours and multiple images are managed per variant '
                    'in the full catalogue editor / Supabase storage.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.warmGrey),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final priceValue = int.tryParse(price.text.trim());
                  final stockValue = int.tryParse(stock.text.trim());
                  if (name.text.trim().isEmpty ||
                      priceValue == null ||
                      stockValue == null ||
                      categoryId == null) {
                    showShopToast(
                      context,
                      'Fill name, price, stock and category',
                    );
                    return;
                  }
                  final category = categories.firstWhere(
                    (c) => c.id == categoryId,
                  );
                  final product =
                      existing?.copyWith(
                        name: name.text.trim(),
                        pricePaise: priceValue * 100,
                        stock: stockValue,
                        department: department,
                        categoryId: categoryId,
                        isActive: true,
                      ) ??
                      Product(
                        id: 'p-${DateTime.now().millisecondsSinceEpoch}',
                        department: department,
                        categoryId: categoryId!,
                        brand: 'SHOP13',
                        name: name.text.trim(),
                        description: 'New arrival at SHOP13.',
                        pricePaise: priceValue * 100,
                        rating: 0,
                        ratingCount: 0,
                        imageAsset: category.imageAsset,
                        sizes: const ['S', 'M', 'L', 'XL'],
                        colours: const [ProductColour('Cream', 0xFFF3E5D3)],
                        stock: stockValue,
                        sku:
                            'S13-NEW-${DateTime.now().millisecondsSinceEpoch % 100000}',
                        isNew: true,
                      );
                  ref.read(adminProvider.notifier).upsertProduct(product);
                  Navigator.pop(dialogContext);
                  showShopToast(
                    context,
                    existing == null ? 'Product added' : 'Product updated',
                  );
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OrdersTab extends ConsumerWidget {
  const _OrdersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(shopProvider.select((s) => s.orders));
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text('Orders', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 4),
        const Text(
          'Update packing and delivery status — customers see it instantly '
          'on their tracking screen.',
          style: TextStyle(color: AppColors.warmGrey),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (orders.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No orders yet',
            message: 'New customer orders will appear here.',
          ),
        for (final order in orders) _AdminOrderTile(order: order),
      ],
    );
  }
}

class _AdminOrderTile extends ConsumerWidget {
  const _AdminOrderTile({required this.order, this.compact = false});
  final ShopOrder order;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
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
                      'Order ${order.number} · ${order.customerName}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${order.lines.length} ${order.lines.length == 1 ? 'item' : 'items'} · ${formatRupees(order.totalPaise)} · ${order.paymentMethod}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (!compact)
                      Text(
                        '${order.addressLine} · ${order.phone}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              if (compact)
                Chip(
                  label: Text(order.status.label),
                  backgroundColor: AppColors.peach,
                )
              else
                DropdownButton<OrderStatus>(
                  value: order.status,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final status in OrderStatus.values)
                      DropdownMenuItem(
                        value: status,
                        child: Text(status.label),
                      ),
                  ],
                  onChanged: (status) {
                    if (status == null) return;
                    ref
                        .read(shopProvider.notifier)
                        .updateOrderStatus(order.id, status);
                    showShopToast(
                      context,
                      'Order ${order.number} marked ${status.label}',
                    );
                  },
                ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(height: 10),
            for (final line in order.lines)
              Text(
                '• ${line.name} — Size ${line.size}, ${line.colourName} × ${line.quantity}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ],
      ),
    );
  }
}

class _CategoriesTab extends ConsumerWidget {
  const _CategoriesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminProvider);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Categories',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            FilledButton.icon(
              onPressed: () => _addCategory(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Add category'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.terracotta,
                minimumSize: const Size(0, 50),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        for (final department in Department.values) ...[
          Text(
            department.label.toUpperCase(),
            style: const TextStyle(
              letterSpacing: 1.4,
              fontWeight: FontWeight.w800,
              color: AppColors.warmGrey,
            ),
          ),
          const SizedBox(height: 10),
          for (final category in admin.categories.where(
            (c) => c.department == department,
          ))
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: ListTile(
                leading: SizedBox(
                  width: 46,
                  height: 46,
                  child: ShopImage(
                    source: category.imageAsset,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
                title: Text(
                  category.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('/${department.name}/${category.slug}'),
                trailing: Switch(
                  value: category.isActive,
                  activeThumbColor: AppColors.terracotta,
                  onChanged: (_) => ref
                      .read(adminProvider.notifier)
                      .toggleCategory(category.id),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }

  void _addCategory(BuildContext context, WidgetRef ref) {
    final name = TextEditingController();
    var department = Department.men;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('Add category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Category name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Department>(
                initialValue: department,
                decoration: const InputDecoration(labelText: 'Department'),
                items: [
                  for (final d in Department.values)
                    DropdownMenuItem(value: d, child: Text(d.label)),
                ],
                onChanged: (value) =>
                    setDialogState(() => department = value ?? department),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = name.text.trim();
                if (value.isEmpty) {
                  showShopToast(context, 'Enter a category name');
                  return;
                }
                final slug = value
                    .toLowerCase()
                    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                    .replaceAll(RegExp(r'^-|-$'), '');
                ref
                    .read(adminProvider.notifier)
                    .addCategory(
                      Category(
                        id: '${department.name}-$slug-${DateTime.now().millisecondsSinceEpoch}',
                        department: department,
                        name: value,
                        slug: slug,
                        imageAsset:
                            'assets/images/banner-${department.name}.jpg',
                      ),
                    );
                Navigator.pop(dialogContext);
                showShopToast(context, 'Category added');
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromotionsTab extends ConsumerWidget {
  const _PromotionsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminProvider);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Promotions',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            FilledButton.icon(
              onPressed: () => _addCoupon(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('New coupon'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.terracotta,
                minimumSize: const Size(0, 50),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Coupons', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        for (final coupon in admin.coupons)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_offer_outlined,
                  color: AppColors.terracotta,
                  size: 27,
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coupon.code,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                      Text(
                        coupon.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Chip(
                  label: Text('${coupon.percentOff}% OFF'),
                  backgroundColor: AppColors.peach,
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          children: [
            Expanded(
              child: Text(
                'Home banners',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _addBanner(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('New banner'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        for (final banner in admin.banners)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 104,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ShopImage(source: banner.imageAsset),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.charcoal.withValues(alpha: 0.65),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        banner.title.replaceAll('\n', ' '),
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        '${banner.department.label} · links to ${banner.categorySlug}',
                        style: const TextStyle(color: AppColors.peach),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _addCoupon(BuildContext context, WidgetRef ref) {
    final code = TextEditingController();
    final percent = TextEditingController(text: '10');
    final maxDiscount = TextEditingController(text: '300');
    final minSubtotal = TextEditingController(text: '999');
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New coupon'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: code,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Code (e.g. DIWALI20)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: percent,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Percent off'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: maxDiscount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Max discount (₹)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: minSubtotal,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Minimum subtotal (₹)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final codeValue = code.text.trim().toUpperCase();
              final percentValue = int.tryParse(percent.text.trim());
              final maxValue = int.tryParse(maxDiscount.text.trim());
              final minValue = int.tryParse(minSubtotal.text.trim());
              if (codeValue.isEmpty ||
                  percentValue == null ||
                  maxValue == null ||
                  minValue == null) {
                showShopToast(context, 'Fill every coupon field');
                return;
              }
              ref
                  .read(adminProvider.notifier)
                  .addCoupon(
                    Coupon(
                      code: codeValue,
                      description:
                          '$percentValue% off up to ₹$maxValue on orders above ₹$minValue',
                      percentOff: percentValue,
                      maxDiscountPaise: maxValue * 100,
                      minSubtotalPaise: minValue * 100,
                    ),
                  );
              Navigator.pop(dialogContext);
              showShopToast(context, 'Coupon $codeValue created');
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _addBanner(BuildContext context, WidgetRef ref) {
    final title = TextEditingController();
    final subtitle = TextEditingController();
    var department = Department.women;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('New banner'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: title,
                decoration: const InputDecoration(labelText: 'Headline'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subtitle,
                decoration: const InputDecoration(labelText: 'Subtitle'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Department>(
                initialValue: department,
                decoration: const InputDecoration(labelText: 'Department'),
                items: [
                  for (final d in Department.values)
                    DropdownMenuItem(value: d, child: Text(d.label)),
                ],
                onChanged: (value) =>
                    setDialogState(() => department = value ?? department),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (title.text.trim().isEmpty) {
                  showShopToast(context, 'Enter a headline');
                  return;
                }
                ref
                    .read(adminProvider.notifier)
                    .addBanner(
                      BannerItem(
                        id: 'banner-${DateTime.now().millisecondsSinceEpoch}',
                        department: department,
                        title: title.text.trim(),
                        subtitle: subtitle.text.trim(),
                        imageAsset:
                            'assets/images/banner-${department.name}.jpg',
                        categorySlug: 'all',
                      ),
                    );
                Navigator.pop(dialogContext);
                showShopToast(context, 'Banner created');
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}
