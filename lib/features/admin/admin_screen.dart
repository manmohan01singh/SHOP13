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
    (Icons.local_offer_outlined, 'Offers'),
  ];

  @override
  Widget build(BuildContext context) {
    // Audit P0-9 defence-in-depth (route guard lives in app.dart): in a
    // live build a guest never sees the dashboard. Demo mode is allowed
    // only because it is labelled sample data everywhere below.
    final signedIn = ref.watch(shopProvider.select((s) => s.user)) != null;
    if (!AppConfig.mockMode && !signedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Owner Dashboard')),
        body: EmptyState(
          icon: Icons.lock_outline,
          title: 'Admin sign-in required',
          message: 'Sign in with the store owner account to manage SHOP13.',
          actionLabel: 'Sign in',
          onAction: () => context.go('/auth'),
        ),
      );
    }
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
          tooltip: 'Back to profile',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/profile'),
        ),
        title: const Row(
          children: [
            ShopLogo(fontSize: 19),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Owner Dashboard',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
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
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Demo admin: sample data, changes show in this device\'s storefront only.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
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
    // Include sold-out (stock 0): lowStock getter excludes it, so a
    // sold-out product got no alert at all (audit P2-12).
    final lowStock = admin.products
        .where((p) => p.isActive && p.stock <= 5)
        .toList();

    final stats = [
      (Icons.receipt_long_outlined, '${orders.length}', 'Total orders'),
      (Icons.payments_outlined, formatRupees(sales), 'Total sales'),
      (Icons.pending_actions_outlined, '$pending', 'Pending orders'),
      (Icons.inventory_2_outlined, '$inStock', 'Live, in stock'),
      (
        Icons.warning_amber_outlined,
        '${lowStock.length}',
        'Low / out of stock',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        Text(
          'Store overview',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 4),
        Text(
          AppConfig.mockMode
              ? 'All-time demo figures, including the sample order.'
              : 'All-time orders, sales and stock at a glance.',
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
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          stats[i].$2,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Text(
                        stats[i].$3,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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
        Text(
          'Sales — last 7 days',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        _SalesChart(orders: orders),
        const SizedBox(height: AppSpacing.xl),
        Text('Recent orders', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        if (orders.isEmpty)
          const Text(
            'No orders yet. New orders will appear here.',
            style: TextStyle(color: AppColors.warmGrey),
          )
        else
          for (final order in orders.take(5))
            _AdminOrderTile(order: order, compact: true),
        if (lowStock.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          Text('Stock alerts', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          for (final product in lowStock)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.peach,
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
                  Expanded(
                    child: Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    product.stock == 0
                        ? 'Out of stock'
                        : '${product.stock} left',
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

/// Bar chart computed from real orders in state (audit P0-17) — no
/// hard-coded demo figures. In mock mode the sample order is included
/// and the overview copy says so.
class _SalesChart extends StatelessWidget {
  const _SalesChart({required this.orders});
  final List<ShopOrder> orders;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = [
      for (var i = 6; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];
    const weekday = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final totals = [
      for (final day in days)
        orders
            .where(
              (o) =>
                  o.placedAt.year == day.year &&
                  o.placedAt.month == day.month &&
                  o.placedAt.day == day.day,
            )
            .fold(0, (sum, o) => sum + o.totalPaise),
    ];
    final maxTotal = totals.fold(0, (a, b) => a > b ? a : b);
    return Container(
      height: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.border),
      ),
      child: maxTotal == 0
          ? const Center(
              child: Text(
                'No orders in the last 7 days yet.',
                style: TextStyle(color: AppColors.warmGrey),
              ),
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            totals[i] == 0 ? '' : formatRupees(totals[i]),
                            maxLines: 1,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: totals[i] / maxTotal),
                          duration: reducedMotion(context)
                              ? Duration.zero
                              : Duration(milliseconds: 700 + i * 90),
                          curve: AppMotion.easeOut,
                          builder: (context, t, _) => Container(
                            width: 34,
                            height: 120 * t,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  AppColors.terracotta,
                                  AppColors.softOrange,
                                ],
                              ),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(9),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          weekday[days[i].weekday - 1],
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ProductsTab extends ConsumerStatefulWidget {
  const _ProductsTab();

  @override
  ConsumerState<_ProductsTab> createState() => _ProductsTabState();
}

class _ProductsTabState extends ConsumerState<_ProductsTab> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = ref.watch(adminProvider);
    final live = admin.products.where((p) => p.isActive).length;
    final q = _query.trim().toLowerCase();
    final visible = q.isEmpty
        ? admin.products
        : admin.products
              .where(
                (p) =>
                    p.name.toLowerCase().contains(q) ||
                    p.sku.toLowerCase().contains(q) ||
                    p.department.label.toLowerCase().contains(q),
              )
              .toList();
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
        const SizedBox(height: 4),
        Text(
          '$live live · ${admin.products.length - live} archived',
          style: const TextStyle(color: AppColors.warmGrey),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _search,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Search name, SKU or department',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() {
                      _search.clear();
                      _query = '';
                    }),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (visible.isEmpty)
          EmptyState(
            icon: Icons.inventory_2_outlined,
            title: q.isEmpty ? 'No products yet' : 'No matches',
            message: q.isEmpty
                ? 'Add your first product to start selling.'
                : 'Nothing matches "$_query". Try another search.',
          ),
        for (final product in visible)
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${product.department.label} · ${product.sku}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _MiniChip(formatRupees(product.pricePaise)),
                          _MiniChip(
                            product.stock == 0
                                ? 'Out of stock'
                                : 'Stock ${product.stock}',
                          ),
                          if (!product.isActive) const _MiniChip('Archived'),
                        ],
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
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('Archive product?'),
                          content: Text(
                            '${product.name} will stop showing in the store.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              child: const Text('Archive'),
                            ),
                          ],
                        ),
                      );
                      if (ok != true || !context.mounted) return;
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
                    autofocus: existing == null,
                    textInputAction: TextInputAction.next,
                    maxLength: 80,
                    decoration: const InputDecoration(
                      labelText: 'Product name',
                      counterText: '',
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
                            helperText: 'Whole rupees',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: stock,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Stock',
                            helperText: '0 = sold out',
                          ),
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
                    'Demo editor: name, price, stock, department and category only.',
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
                      priceValue <= 0 ||
                      stockValue == null ||
                      stockValue < 0 ||
                      categoryId == null) {
                    showShopToast(
                      context,
                      'Fill name, a price above ₹0, stock (0 or more) and category',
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
                        isActive: existing.isActive,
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
    ).then((_) {
      for (final c in [name, price, stock]) {
        c.dispose();
      }
    });
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.peach,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _OrdersTab extends ConsumerStatefulWidget {
  const _OrdersTab();

  @override
  ConsumerState<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends ConsumerState<_OrdersTab> {
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(shopProvider.select((s) => s.orders));
    final visible = _filter == null
        ? orders
        : orders.where((o) => o.status == _filter).toList();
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
        const SizedBox(height: AppSpacing.md),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: Text('All (${orders.length})'),
                selected: _filter == null,
                onSelected: (_) => setState(() => _filter = null),
              ),
              for (final status in OrderStatus.values) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(
                    '${status.label} (${orders.where((o) => o.status == status).length})',
                  ),
                  selected: _filter == status,
                  onSelected: (_) => setState(() => _filter = status),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (visible.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: orders.isEmpty ? 'No orders yet' : 'No orders here',
            message: orders.isEmpty
                ? 'New customer orders will appear here.'
                : 'No orders with this status right now.',
          ),
        for (final order in visible) _AdminOrderTile(order: order),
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
                      'Order ${order.number} · ${order.customerName}'
                      '${order.id == 'order-sample' ? ' (sample)' : ''}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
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
                Semantics(
                  label: 'Order status',
                  child: DropdownButton<OrderStatus>(
                    value: order.status,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final status in OrderStatus.values)
                        DropdownMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                    ],
                    onChanged: (status) async {
                      if (status == null || status == order.status) return;
                      if (status.index < order.status.index) {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Move order backwards?'),
                            content: Text(
                              'Order ${order.number} will go from '
                              '${order.status.label} back to ${status.label}.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: const Text('Move back'),
                              ),
                            ],
                          ),
                        );
                        if (ok != true || !context.mounted) return;
                      }
                      ref
                          .read(shopProvider.notifier)
                          .updateOrderStatus(order.id, status);
                      if (context.mounted) {
                        showShopToast(
                          context,
                          'Order ${order.number} marked ${status.label}',
                        );
                      }
                    },
                  ),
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
        const SizedBox(height: 4),
        const Text(
          'Hidden categories do not show in the store.',
          style: TextStyle(color: AppColors.warmGrey),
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
                subtitle: Text(
                  '${admin.products.where((p) => p.categoryId == category.id && p.isActive).length} live products · '
                  '${category.isActive ? 'Shown in store' : 'Hidden'}',
                ),
                trailing: Semantics(
                  label: 'Show ${category.name} in store',
                  toggled: category.isActive,
                  child: Switch(
                    value: category.isActive,
                    activeThumbColor: AppColors.terracotta,
                    onChanged: (value) {
                      ref
                          .read(adminProvider.notifier)
                          .toggleCategory(category.id);
                      showShopToast(
                        context,
                        '${category.name} ${value ? 'shown in store' : 'hidden'}',
                      );
                    },
                  ),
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
                autofocus: true,
                maxLength: 40,
                decoration: const InputDecoration(
                  labelText: 'Category name',
                  counterText: '',
                ),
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
                if (slug.isEmpty ||
                    ref
                        .read(adminProvider)
                        .categories
                        .any(
                          (c) => c.department == department && c.slug == slug,
                        )) {
                  showShopToast(context, 'That category already exists');
                  return;
                }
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
                'Offers',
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
        const SizedBox(height: 4),
        const Text(
          'Coupons customers can apply in their bag, and home banners.',
          style: TextStyle(color: AppColors.warmGrey),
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
                        '${coupon.description} · min ${formatRupees(coupon.minSubtotalPaise)} · max off ${formatRupees(coupon.maxDiscountPaise)}',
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
                'Home banners (newest first — shown on home)',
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
          Builder(
            builder: (context) {
              final shown =
                  admin.banners
                      .where((b) => b.department == banner.department)
                      .firstOrNull
                      ?.id ==
                  banner.id;
              return Container(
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
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                          Text(
                            '${banner.department.label} · ${shown ? 'Shown on home now' : 'Waiting — newer banner is showing'}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.peach),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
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
                autofocus: true,
                maxLength: 24,
                decoration: const InputDecoration(
                  labelText: 'Code (e.g. DIWALI20)',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: percent,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Percent off',
                  helperText: '1 to 100',
                ),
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
                  percentValue < 1 ||
                  percentValue > 100 ||
                  maxValue == null ||
                  maxValue <= 0 ||
                  minValue == null ||
                  minValue < 0 ||
                  ref
                      .read(adminProvider)
                      .coupons
                      .any((c) => c.code == codeValue)) {
                showShopToast(
                  context,
                  'Use a new code, 1–100% off, and valid amounts',
                );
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
    ).then((_) {
      for (final c in [code, percent, maxDiscount, minSubtotal]) {
        c.dispose();
      }
    });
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
                autofocus: true,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: 'Headline',
                  helperText: 'Shows first on home for its department',
                  counterText: '',
                ),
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
    ).then((_) {
      title.dispose();
      subtitle.dispose();
    });
  }
}
