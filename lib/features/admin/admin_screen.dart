import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
          message: 'Sign in with the store owner account to manage Manjit Collections.',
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
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Owner Dashboard',
                  maxLines: 1,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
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
          : SafeArea(
              top: false,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                child: Row(
                  children: [
                    for (var i = 0; i < _tabs.length; i++)
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          onTap: () => setState(() => _tab = i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _tab == i
                                  ? AppColors.peach
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _tabs[i].$1,
                                  size: 22,
                                  color: AppColors.charcoal,
                                ),
                                const SizedBox(height: 3),
                                // Full label always: scale down to fit,
                                // never ellipsis-truncate (retest FAIL).
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _tabs[i].$2,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: _tab == i
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: _tab == i
                                          ? AppColors.charcoal
                                          : AppColors.warmGrey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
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
                mainAxisExtent: 148,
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
                        maxLines: 3,
                        softWrap: true,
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
                  Expanded(child: Text(product.name, softWrap: true)),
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
                        softWrap: true,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${product.department.label} · ${product.sku}',
                        maxLines: 2,
                        softWrap: true,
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
                if (!product.isActive)
                  IconButton(
                    tooltip: 'Restore product',
                    onPressed: () {
                      ref
                          .read(adminProvider.notifier)
                          .setProductActive(product.id, true);
                      showShopToast(context, '${product.name} restored');
                    },
                    icon: const Icon(Icons.unarchive_outlined),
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
    final brand = TextEditingController(
      text: existing?.brand ?? 'Manjit Collections',
    );
    final description = TextEditingController(
      text: existing?.description ?? '',
    );
    final price = TextEditingController(
      text: existing == null ? '' : '${existing.pricePaise ~/ 100}',
    );
    final compareAt = TextEditingController(
      text: existing?.compareAtPaise == null
          ? ''
          : '${existing!.compareAtPaise! ~/ 100}',
    );
    final stock = TextEditingController(
      text: existing?.stock.toString() ?? '10',
    );
    final sku = TextEditingController(text: existing?.sku ?? '');
    final sizes = TextEditingController(
      text: (existing?.sizes ?? const ['S', 'M', 'L', 'XL']).join(', '),
    );
    final colours = TextEditingController(
      text: (existing?.colours.map((c) => c.name) ?? const ['Cream']).join(
        ', ',
      ),
    );
    final imageUrl = TextEditingController(
      text: (existing?.imageAsset.startsWith('http') ?? false)
          ? existing!.imageAsset
          : '',
    );
    var department = existing?.department ?? Department.men;
    var categoryId =
        existing?.categoryId ??
        admin.categories
            .where((c) => c.department == department)
            .firstOrNull
            ?.id;
    var isActive = existing?.isActive ?? true;
    var isNew = existing?.isNew ?? true;
    var isFeatured = existing?.isFeatured ?? false;
    var isTrending = existing?.isTrending ?? false;
    var isBestSeller = existing?.isBestSeller ?? false;
    var showAsBanner = false;
    final customHex = TextEditingController();
    final customHexes = <String, int>{};
    Uint8List? pickedBytes;
    var pickedName = '';
    var saving = false;
    String? error;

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
          final priceValue = int.tryParse(price.text.trim());
          final compareValue = int.tryParse(compareAt.text.trim());
          final discount =
              (priceValue != null &&
                  compareValue != null &&
                  compareValue > priceValue &&
                  compareValue > 0)
              ? ((compareValue - priceValue) * 100 / compareValue).round()
              : 0;
          final previewSource = imageUrl.text.trim().isNotEmpty
              ? imageUrl.text.trim()
              : (existing?.imageAsset ??
                    categories
                        .where((c) => c.id == categoryId)
                        .firstOrNull
                        ?.imageAsset ??
                    '');
          return AlertDialog(
            title: Text(existing == null ? 'Add product' : 'Edit product'),
            content: SizedBox(
              width: 560,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DialogError(error),
                    // ---- Photo: pick from device or paste a URL ----
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: SizedBox(
                        height: 190,
                        width: double.infinity,
                        child: pickedBytes != null
                            ? Image.memory(pickedBytes!, fit: BoxFit.cover)
                            : ShopImage(source: previewSource),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          onPressed: saving
                              ? null
                              : () async {
                                  final picked = await _pickImage();
                                  if (picked == null) return;
                                  setDialogState(() {
                                    pickedBytes = picked.$1;
                                    pickedName = picked.$2;
                                  });
                                },
                          icon: const Icon(Icons.photo_library_outlined),
                          label: Text(
                            pickedBytes == null
                                ? 'Pick new photo'
                                : 'Change photo',
                          ),
                        ),
                        if (pickedBytes != null)
                          TextButton(
                            onPressed: () => setDialogState(() {
                              pickedBytes = null;
                              pickedName = '';
                            }),
                            child: const Text('Remove'),
                          ),
                      ],
                    ),
                    if (pickedName.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          pickedName,
                          maxLines: 2,
                          softWrap: true,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        AppConfig.hasSupabase
                            ? 'Picked photo uploads to Supabase Storage '
                                  '(product-images bucket) on save.'
                            : 'Demo mode: picked photo is preview only — '
                                  'not uploaded, and the store keeps the '
                                  'current/URL photo. Connect Supabase to '
                                  'upload for real.',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.warmGrey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: imageUrl,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Photo URL (optional)',
                        hintText: 'https://…',
                        helperText: 'Used when no photo is picked/uploaded',
                      ),
                    ),
                    const SizedBox(height: 16),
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
                            controller: brand,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Brand',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: sku,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'SKU',
                              hintText: 'Auto if blank',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: description,
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 400,
                      decoration: const InputDecoration(
                        labelText: 'Description',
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
                            onChanged: (_) => setDialogState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Price (₹)',
                              helperText: 'Whole rupees',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: compareAt,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setDialogState(() {}),
                            decoration: InputDecoration(
                              labelText: 'Compare-at (₹)',
                              helperText: discount > 0
                                  ? '$discount% off shown in store'
                                  : 'Blank = no discount',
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
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<Department>(
                            isExpanded: true,
                            initialValue: department,
                            decoration: const InputDecoration(
                              labelText: 'Department',
                            ),
                            items: [
                              for (final d in Department.values)
                                DropdownMenuItem(
                                  value: d,
                                  child: Text(d.label),
                                ),
                            ],
                            onChanged: (value) => setDialogState(
                              () => department = value ?? department,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: categoryId,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                            ),
                            items: [
                              for (final c in categories)
                                DropdownMenuItem(
                                  value: c.id,
                                  child: Text(c.name, softWrap: true),
                                ),
                            ],
                            onChanged: (value) =>
                                setDialogState(() => categoryId = value),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: sizes,
                      decoration: const InputDecoration(
                        labelText: 'Sizes (comma separated)',
                        hintText: 'S, M, L, XL',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: colours,
                      onChanged: (_) => setDialogState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Colours (comma separated)',
                        hintText: 'Cream, Charcoal, Denim Blue',
                        helperText: 'Or tap swatches below to pick colours',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final (colourName, hex) in _colourPalette)
                          Builder(
                            builder: (context) {
                              final selected = colours.text
                                  .split(',')
                                  .map((e) => e.trim().toLowerCase())
                                  .contains(colourName.toLowerCase());
                              return Tooltip(
                                message: colourName,
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () {
                                    final list = colours.text
                                        .split(',')
                                        .map((e) => e.trim())
                                        .where((e) => e.isNotEmpty)
                                        .toList();
                                    if (selected) {
                                      list.removeWhere(
                                        (e) =>
                                            e.toLowerCase() ==
                                            colourName.toLowerCase(),
                                      );
                                    } else {
                                      list.add(colourName);
                                      customHexes[colourName.toLowerCase()] =
                                          hex;
                                    }
                                    colours.text = list.join(', ');
                                    setDialogState(() {});
                                  },
                                  child: Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: Color(hex),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.charcoal
                                            : AppColors.border,
                                        width: selected ? 3 : 1.2,
                                      ),
                                    ),
                                    child: selected
                                        ? Icon(
                                            Icons.check,
                                            size: 18,
                                            color:
                                                Color(hex).computeLuminance() >
                                                    0.6
                                                ? AppColors.charcoal
                                                : AppColors.white,
                                          )
                                        : null,
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: customHex,
                            decoration: const InputDecoration(
                              labelText: 'Custom colour hex',
                              hintText: '#7A5230',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: () {
                            final raw = customHex.text.trim().replaceAll(
                              '#',
                              '',
                            );
                            final value = int.tryParse(raw, radix: 16);
                            if (raw.length != 6 || value == null) {
                              setDialogState(
                                () => error =
                                    'Custom colour needs a 6-digit hex '
                                    'like #7A5230.',
                              );
                              return;
                            }
                            final hex = 0xFF000000 | value;
                            final colourName = 'Custom #${raw.toUpperCase()}';
                            customHexes[colourName.toLowerCase()] = hex;
                            final list = colours.text
                                .split(',')
                                .map((e) => e.trim())
                                .where((e) => e.isNotEmpty)
                                .toList();
                            if (!list.any(
                              (e) =>
                                  e.toLowerCase() == colourName.toLowerCase(),
                            )) {
                              list.add(colourName);
                            }
                            colours.text = list.join(', ');
                            customHex.clear();
                            setDialogState(() => error = null);
                          },
                          child: const Text('Add colour'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: const Text('Live in store'),
                          selected: isActive,
                          onSelected: (v) => setDialogState(() => isActive = v),
                        ),
                        FilterChip(
                          label: const Text('New Arrival'),
                          selected: isNew,
                          onSelected: (v) => setDialogState(() => isNew = v),
                        ),
                        FilterChip(
                          label: const Text('Featured'),
                          selected: isFeatured,
                          onSelected: (v) =>
                              setDialogState(() => isFeatured = v),
                        ),
                        FilterChip(
                          label: const Text('Trending'),
                          selected: isTrending,
                          onSelected: (v) =>
                              setDialogState(() => isTrending = v),
                        ),
                        FilterChip(
                          label: const Text('Bestseller'),
                          selected: isBestSeller,
                          onSelected: (v) =>
                              setDialogState(() => isBestSeller = v),
                        ),
                      ],
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Show as home banner'),
                      subtitle: Text(
                        showAsBanner
                            ? 'This item becomes the newest banner for '
                                  'its department on home'
                            : 'Off: no banner for this item',
                      ),
                      value: showAsBanner,
                      activeThumbColor: AppColors.charcoal,
                      onChanged: (v) => setDialogState(() => showAsBanner = v),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        // Parse fresh at save time: builder-closure
                        // values can be stale if a rebuild was missed.
                        final priceValue = int.tryParse(price.text.trim());
                        final compareValue = int.tryParse(
                          compareAt.text.trim(),
                        );
                        final stockValue = int.tryParse(stock.text.trim());
                        final sizeList = _dedupe(
                          sizes.text
                              .split(',')
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList(),
                        );
                        final colourList =
                            _dedupe(
                                  colours.text
                                      .split(',')
                                      .map((e) => e.trim())
                                      .where((e) => e.isNotEmpty)
                                      .toList(),
                                )
                                .map(
                                  (n) =>
                                      ProductColour(n, _colourHex(n, existing)),
                                )
                                .toList();
                        final skuValue = sku.text.trim().isEmpty
                            ? (existing?.sku ??
                                  'S13-NEW-${DateTime.now().millisecondsSinceEpoch % 100000}')
                            : sku.text.trim();
                        final skuTaken = admin.products.any(
                          (p) => p.sku == skuValue && p.id != existing?.id,
                        );
                        final problem = name.text.trim().length < 3
                            ? 'Product name needs at least 3 characters.'
                            : (priceValue == null || priceValue <= 0)
                            ? 'Enter a price above ₹0 (whole rupees).'
                            : priceValue > 1000000
                            ? 'Price looks too high (max ₹10,00,000). '
                                  'Check for an extra zero.'
                            : (compareValue != null && compareValue > 1000000)
                            ? 'Compare-at price looks too high '
                                  '(max ₹10,00,000).'
                            : (compareAt.text.trim().isNotEmpty &&
                                  (compareValue == null ||
                                      compareValue <= priceValue))
                            ? 'Compare-at price must be higher than the '
                                  'price, or leave it blank.'
                            : (stockValue == null || stockValue < 0)
                            ? 'Enter stock as 0 or more (0 = sold out).'
                            : stockValue > 9999
                            ? 'Stock looks too high (max 9999). '
                                  'Check for an extra digit.'
                            : categoryId == null
                            ? 'Pick a category for this product.'
                            : sizeList.isEmpty
                            ? 'Add at least one size, comma separated '
                                  '(e.g. S, M, L).'
                            : sizeList.length > 12
                            ? 'Too many sizes (max 12). Remove some.'
                            : colourList.isEmpty
                            ? 'Add at least one colour, comma separated '
                                  '(e.g. Black, Cream).'
                            : colourList.length > 12
                            ? 'Too many colours (max 12). Remove some.'
                            : !_validPhotoUrl(imageUrl.text.trim())
                            ? 'Photo URL must start with http:// or '
                                  'https:// — or leave it blank.'
                            : !RegExp(r'^[A-Za-z0-9][A-Za-z0-9-]*$')
                                  .hasMatch(skuValue)
                            ? 'SKU can use letters, numbers and dashes '
                                  'only (no spaces).'
                            : skuTaken
                            ? 'That SKU is already used by another '
                                  'product. Change it or leave it blank.'
                            : null;
                        if (problem != null) {
                          setDialogState(() => error = problem);
                          return;
                        }
                        setDialogState(() {
                          error = null;
                          saving = true;
                        });
                        final category = categories.firstWhere(
                          (c) => c.id == categoryId,
                        );
                        final productId =
                            existing?.id ??
                            'p-${DateTime.now().millisecondsSinceEpoch}';
                        var imageAsset = imageUrl.text.trim().isNotEmpty
                            ? imageUrl.text.trim()
                            : (existing?.imageAsset ?? category.imageAsset);
                        var demoPhotoNote = false;
                        if (pickedBytes != null) {
                          if (AppConfig.hasSupabase) {
                            setDialogState(() => saving = true);
                            try {
                              imageAsset = await _uploadImage(
                                bucket: 'product-images',
                                path:
                                    'products/$productId-${DateTime.now().millisecondsSinceEpoch}${_extension(pickedName)}',
                                bytes: pickedBytes!,
                              );
                            } catch (_) {
                              if (dialogContext.mounted) {
                                setDialogState(() {
                                  saving = false;
                                  error =
                                      'Photo upload failed. Check Supabase '
                                      'storage and admin login, then save '
                                      'again. Nothing was saved yet.';
                                });
                              }
                              return;
                            }
                          } else {
                            demoPhotoNote = true;
                          }
                        }
                        final product = Product(
                          id: productId,
                          department: department,
                          categoryId: categoryId!,
                          brand: brand.text.trim().isEmpty
                              ? 'SHOP13'
                              : brand.text.trim(),
                          name: name.text.trim(),
                          description: description.text.trim().isEmpty
                              ? 'New arrival at Manjit Collections.'
                              : description.text.trim(),
                          pricePaise: priceValue! * 100,
                          compareAtPaise: compareValue == null
                              ? null
                              : compareValue * 100,
                          rating: existing?.rating ?? 0,
                          ratingCount: existing?.ratingCount ?? 0,
                          imageAsset: imageAsset,
                          galleryAssets: [imageAsset],
                          sizes: sizeList,
                          colours: colourList,
                          stock: stockValue!,
                          sku: skuValue,
                          isFeatured: isFeatured,
                          isNew: isNew,
                          isTrending: isTrending,
                          isBestSeller: isBestSeller,
                          isActive: isActive,
                        );
                        ref.read(adminProvider.notifier).upsertProduct(product);
                        if (showAsBanner) {
                          ref
                              .read(adminProvider.notifier)
                              .addBanner(
                                BannerItem(
                                  id: 'banner-${DateTime.now().millisecondsSinceEpoch}',
                                  department: department,
                                  title: product.name,
                                  subtitle:
                                      '${category.name} · New at Manjit Collections',
                                  imageAsset: imageAsset,
                                  categorySlug: category.slug,
                                ),
                              );
                        }
                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext);
                        showShopToast(
                          context,
                          demoPhotoNote
                              ? 'Saved. Demo mode: picked photo was preview '
                                    'only, not uploaded'
                              : (existing == null
                                    ? 'Product added — live in store'
                                    : 'Product updated — live in store'),
                        );
                      },
                child: Text(saving ? 'Uploading…' : 'Save'),
              ),
            ],
          );
        },
      ),
    ).then((_) {
      // Dispose after exit animation; disposing immediately throws
      // 'controller used after disposed' during the closing rebuild.
      Future.delayed(const Duration(milliseconds: 450), () {
        for (final c in [
          name,
          brand,
          description,
          price,
          compareAt,
          stock,
          sku,
          sizes,
          colours,
          imageUrl,
          customHex,
        ]) {
          c.dispose();
        }
      });
    });
  }
}

/// Admin colour-picker palette: tap a swatch to add/remove that
/// colour on the product. Name + exact hex travel together.
const _colourPalette = <(String, int)>[
  ('Black', 0xFF111111),
  ('Charcoal', 0xFF3A3A3A),
  ('Grey', 0xFF8A8A8A),
  ('White', 0xFFFFFFFF),
  ('Cream', 0xFFF3E5D3),
  ('Beige', 0xFFD9C6A5),
  ('Brown', 0xFF7A5230),
  ('Maroon', 0xFF6E1423),
  ('Red', 0xFFB3261E),
  ('Pink', 0xFFE8A0B4),
  ('Orange', 0xFFE07B39),
  ('Mustard', 0xFFD9A441),
  ('Olive', 0xFF7A7C5A),
  ('Green', 0xFF2F6B3E),
  ('Teal', 0xFF177E7A),
  ('Denim Blue', 0xFF4A6572),
  ('Navy', 0xFF1F2A44),
  ('Purple', 0xFF5B3A8E),
];

int _colourHex(String name, Product? existing) {
  for (final c in existing?.colours ?? const <ProductColour>[]) {
    if (c.name.toLowerCase() == name.toLowerCase()) return c.hex;
  }
  return switch (name.toLowerCase()) {
    'cream' || 'white' || 'ivory' => 0xFFF3E5D3,
    'black' || 'charcoal' => 0xFF292522,
    'terracotta' || 'rust' => 0xFFD9774E,
    'olive' || 'green' => 0xFF7A7C5A,
    'denim blue' || 'blue' || 'navy' => 0xFF4A6572,
    'maroon' || 'wine' => 0xFF6E2B2B,
    'mustard' || 'yellow' => 0xFFE3A72F,
    'blush' || 'pink' => 0xFFF2C9BB,
    'tan' || 'brown' => 0xFFB07D4F,
    'grey' || 'gray' => 0xFF9E9E9E,
    'red' => 0xFFB3261E,
    _ => 0xFF9E9E9E,
  };
}

String _extension(String fileName) {
  final dot = fileName.lastIndexOf('.');
  if (dot < 0) return '.jpg';
  final ext = fileName.substring(dot).toLowerCase();
  return const ['.jpg', '.jpeg', '.png', '.webp'].contains(ext) ? ext : '.jpg';
}

/// Pick one image from the device; returns bytes + file name, or null
/// when the admin cancels. No upload happens here.
Future<(Uint8List, String)?> _pickImage() async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    imageQuality: 88,
  );
  if (picked == null) return null;
  return (await picked.readAsBytes(), picked.name);
}

/// Upload to a Supabase Storage bucket and return the public URL.
/// Only called when Supabase is configured; throws on failure so the
/// caller can keep the form open instead of claiming success.
Future<String> _uploadImage({
  required String bucket,
  required String path,
  required Uint8List bytes,
}) async {
  final storage = Supabase.instance.client.storage.from(bucket);
  await storage.uploadBinary(
    path,
    bytes,
    fileOptions: const FileOptions(upsert: true),
  );
  return storage.getPublicUrl(path);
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

/// Photo URL must be a real http(s) link; a typo'd asset path would
/// silently render a broken image in the store.
bool _validPhotoUrl(String value) {
  if (value.isEmpty) return true;
  final uri = Uri.tryParse(value);
  return uri != null &&
      (uri.scheme == 'http' || uri.scheme == 'https') &&
      uri.host.isNotEmpty;
}

/// Case-insensitive dedupe keeping first spelling (S, s, M -> S, M).
List<String> _dedupe(List<String> values) {
  final seen = <String>{};
  return [
    for (final v in values)
      if (seen.add(v.toLowerCase())) v,
  ];
}

/// Inline dialog error. Validation used to go through a SnackBar,
/// which renders UNDER the modal dialog — Save looked silent. This
/// banner sits at the top of the dialog where the admin can see it,
/// with the specific field that needs fixing, wrapping in full.
class _DialogError extends StatelessWidget {
  const _DialogError(this.message);
  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.charcoal.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.charcoal),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppColors.charcoal, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message!,
              style: const TextStyle(
                color: AppColors.charcoal,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Photo picker + preview + URL field used by category/banner editors.
/// Picked bytes are handed to the caller; upload (or honest demo-mode
/// preview-only handling) happens on save in the caller.
class _ImagePickerField extends StatefulWidget {
  const _ImagePickerField({
    required this.initialSource,
    required this.urlController,
    required this.onPicked,
  });
  final String initialSource;
  final TextEditingController urlController;
  final void Function(Uint8List? bytes, String name) onPicked;

  @override
  State<_ImagePickerField> createState() => _ImagePickerFieldState();
}

class _ImagePickerFieldState extends State<_ImagePickerField> {
  Uint8List? _bytes;
  var _name = '';

  @override
  Widget build(BuildContext context) {
    final source = widget.urlController.text.trim().isNotEmpty
        ? widget.urlController.text.trim()
        : widget.initialSource;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: SizedBox(
            height: 150,
            width: double.infinity,
            child: _bytes != null
                ? Image.memory(_bytes!, fit: BoxFit.cover)
                : ShopImage(source: source),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () async {
                final picked = await _pickImage();
                if (picked == null) return;
                setState(() {
                  _bytes = picked.$1;
                  _name = picked.$2;
                });
                widget.onPicked(_bytes, _name);
              },
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(_bytes == null ? 'Pick new photo' : 'Change photo'),
            ),
            if (_bytes != null)
              TextButton(
                onPressed: () {
                  setState(() {
                    _bytes = null;
                    _name = '';
                  });
                  widget.onPicked(null, '');
                },
                child: const Text('Remove'),
              ),
          ],
        ),
        if (_name.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _name,
              maxLines: 3,
              softWrap: true,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            AppConfig.hasSupabase
                ? 'Picked photo uploads to Supabase Storage on save.'
                : 'Demo mode: picked photo is preview only — not uploaded.',
            style: const TextStyle(fontSize: 12.5, color: AppColors.warmGrey),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: widget.urlController,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Photo URL (optional)',
            hintText: 'https://…',
          ),
        ),
      ],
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
                      softWrap: true,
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
              onPressed: () => _editCategory(context, ref, null),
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
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit category',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _editCategory(context, ref, category),
                    ),
                    Semantics(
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
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ],
    );
  }

  void _editCategory(BuildContext context, WidgetRef ref, Category? existing) {
    final name = TextEditingController(text: existing?.name ?? '');
    final imageUrl = TextEditingController(
      text: (existing?.imageAsset.startsWith('http') ?? false)
          ? existing!.imageAsset
          : '',
    );
    var department = existing?.department ?? Department.men;
    var isActive = existing?.isActive ?? true;
    Uint8List? pickedBytes;
    var pickedName = '';
    var saving = false;
    String? error;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add category' : 'Edit category'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DialogError(error),
                  _ImagePickerField(
                    initialSource:
                        existing?.imageAsset ??
                        'assets/images/banner-${department.name}.jpg',
                    urlController: imageUrl,
                    onPicked: (bytes, fileName) {
                      pickedBytes = bytes;
                      pickedName = fileName;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: name,
                    autofocus: existing == null,
                    maxLength: 40,
                    decoration: const InputDecoration(
                      labelText: 'Category name',
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<Department>(
                    isExpanded: true,
                    initialValue: department,
                    decoration: const InputDecoration(labelText: 'Department'),
                    items: [
                      for (final d in Department.values)
                        DropdownMenuItem(value: d, child: Text(d.label)),
                    ],
                    onChanged: (value) =>
                        setDialogState(() => department = value ?? department),
                  ),
                  const SizedBox(height: 8),
                  FilterChip(
                    label: const Text('Shown in store'),
                    selected: isActive,
                    onSelected: (v) => setDialogState(() => isActive = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      final value = name.text.trim();
                      final slug =
                          existing?.slug ??
                          value
                              .toLowerCase()
                              .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                              .replaceAll(RegExp(r'^-|-$'), '');
                      final duplicate = ref
                          .read(adminProvider)
                          .categories
                          .any(
                            (c) =>
                                c.department == department &&
                                c.slug == slug &&
                                c.id != existing?.id,
                          );
                      if (value.isEmpty || slug.isEmpty || duplicate) {
                        setDialogState(
                          () => error = duplicate
                              ? 'That category already exists in this '
                                    'department. Use a different name.'
                              : 'Enter a category name.',
                        );
                        return;
                      }
                      if (!_validPhotoUrl(imageUrl.text.trim())) {
                        setDialogState(
                          () => error =
                              'Photo URL must start with http:// or '
                              'https:// — or leave it blank.',
                        );
                        return;
                      }
                      setDialogState(() {
                        error = null;
                        saving = true;
                      });
                      final categoryId =
                          existing?.id ??
                          '${department.name}-$slug-${DateTime.now().millisecondsSinceEpoch}';
                      var imageAsset = imageUrl.text.trim().isNotEmpty
                          ? imageUrl.text.trim()
                          : (existing?.imageAsset ??
                                'assets/images/banner-${department.name}.jpg');
                      var demoPhotoNote = false;
                      if (pickedBytes != null) {
                        if (AppConfig.hasSupabase) {
                          setDialogState(() => saving = true);
                          try {
                            imageAsset = await _uploadImage(
                              bucket: 'product-images',
                              path:
                                  'categories/$categoryId-${DateTime.now().millisecondsSinceEpoch}${_extension(pickedName)}',
                              bytes: pickedBytes!,
                            );
                          } catch (_) {
                            if (dialogContext.mounted) {
                              setDialogState(() {
                                saving = false;
                                error =
                                    'Photo upload failed. Check Supabase '
                                    'storage and admin login, then save '
                                    'again. Nothing was saved yet.';
                              });
                            }
                            return;
                          }
                        } else {
                          demoPhotoNote = true;
                        }
                      }
                      ref
                          .read(adminProvider.notifier)
                          .upsertCategory(
                            Category(
                              id: categoryId,
                              department: department,
                              name: value,
                              slug: slug,
                              imageAsset: imageAsset,
                              parentId: existing?.parentId,
                              isActive: isActive,
                            ),
                          );
                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);
                      showShopToast(
                        context,
                        demoPhotoNote
                            ? 'Saved. Demo mode: picked photo was preview only'
                            : 'Category saved — live in store',
                      );
                    },
              child: Text(saving ? 'Uploading…' : 'Save'),
            ),
          ],
        ),
      ),
    ).then((_) {
      Future.delayed(const Duration(milliseconds: 450), () {
        name.dispose();
        imageUrl.dispose();
      });
    });
  }
}

Future<bool> _confirmDelete(
  BuildContext context,
  String title,
  String message,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return ok ?? false;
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
              onPressed: () => _editCoupon(context, ref, null),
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
                        '${coupon.code} · ${coupon.percentOff}% OFF',
                        softWrap: true,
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
                IconButton(
                  tooltip: 'Edit coupon',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _editCoupon(context, ref, coupon),
                ),
                IconButton(
                  tooltip: 'Delete coupon',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final ok = await _confirmDelete(
                      context,
                      'Delete coupon ${coupon.code}?',
                      'Customers will no longer be able to apply it.',
                    );
                    if (!ok || !context.mounted) return;
                    ref.read(adminProvider.notifier).deleteCoupon(coupon.code);
                    showShopToast(context, 'Coupon ${coupon.code} deleted');
                  },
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
              onPressed: () => _editBanner(context, ref, null),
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
                height: 152,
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
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit banner',
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppColors.white,
                            ),
                            onPressed: () => _editBanner(context, ref, banner),
                          ),
                          IconButton(
                            tooltip: 'Delete banner',
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.white,
                            ),
                            onPressed: () async {
                              final ok = await _confirmDelete(
                                context,
                                'Delete this banner?',
                                'It will stop showing on home.',
                              );
                              if (!ok || !context.mounted) return;
                              ref
                                  .read(adminProvider.notifier)
                                  .deleteBanner(banner.id);
                              showShopToast(context, 'Banner deleted');
                            },
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      // Right padding keeps title clear of edit/delete.
                      padding: const EdgeInsets.fromLTRB(18, 18, 104, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            banner.title.replaceAll('\n', ' '),
                            maxLines: 3,
                            softWrap: true,
                            style: const TextStyle(
                              color: AppColors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                          Text(
                            '${banner.department.label} · ${shown ? 'Shown on home now' : 'Waiting — newer banner is showing'}',
                            maxLines: 3,
                            softWrap: true,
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

  void _editCoupon(BuildContext context, WidgetRef ref, Coupon? existing) {
    final code = TextEditingController(text: existing?.code ?? '');
    final percent = TextEditingController(
      text: '${existing?.percentOff ?? 10}',
    );
    final maxDiscount = TextEditingController(
      text: '${(existing?.maxDiscountPaise ?? 30000) ~/ 100}',
    );
    final minSubtotal = TextEditingController(
      text: '${(existing?.minSubtotalPaise ?? 99900) ~/ 100}',
    );
    final error = ValueNotifier<String?>(null);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'New coupon' : 'Edit coupon'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ValueListenableBuilder<String?>(
                valueListenable: error,
                builder: (_, message, _) => _DialogError(message),
              ),
              TextField(
                controller: code,
                textCapitalization: TextCapitalization.characters,
                autofocus: existing == null,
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
              final duplicateCode = ref
                  .read(adminProvider)
                  .coupons
                  .any((c) => c.code == codeValue && c.code != existing?.code);
              final problem = codeValue.isEmpty
                  ? 'Enter a coupon code (e.g. DIWALI20).'
                  : !RegExp(r'^[A-Z0-9][A-Z0-9-]*$').hasMatch(codeValue)
                  ? 'Code can use letters, numbers and dashes only '
                        '(no spaces).'
                  : duplicateCode
                  ? 'That code already exists. Use a different code.'
                  : (percentValue == null ||
                        percentValue < 1 ||
                        percentValue > 100)
                  ? 'Percent off must be between 1 and 100.'
                  : (maxValue == null || maxValue <= 0)
                  ? 'Enter a max discount above ₹0.'
                  : (minValue == null || minValue < 0)
                  ? 'Enter a minimum subtotal of ₹0 or more.'
                  : (maxValue > 100000 || minValue > 1000000)
                  ? 'Amounts look too high. Check for an extra zero.'
                  : null;
              if (problem != null) {
                error.value = problem;
                return;
              }
              error.value = null;
              final coupon = Coupon(
                code: codeValue,
                description:
                    '$percentValue% off up to ₹$maxValue on orders above ₹$minValue',
                percentOff: percentValue!,
                maxDiscountPaise: maxValue! * 100,
                minSubtotalPaise: minValue! * 100,
              );
              if (existing == null) {
                ref.read(adminProvider.notifier).addCoupon(coupon);
              } else {
                ref
                    .read(adminProvider.notifier)
                    .updateCoupon(existing.code, coupon);
              }
              Navigator.pop(dialogContext);
              showShopToast(context, 'Coupon $codeValue saved — live in bag');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ).then((_) {
      // Dispose after exit animation; disposing immediately throws
      // 'controller used after disposed' during the closing rebuild.
      Future.delayed(const Duration(milliseconds: 450), () {
        for (final c in [code, percent, maxDiscount, minSubtotal]) {
          c.dispose();
        }
        error.dispose();
      });
    });
  }

  void _editBanner(BuildContext context, WidgetRef ref, BannerItem? existing) {
    final admin = ref.read(adminProvider);
    final title = TextEditingController(
      text: existing?.title.replaceAll('\n', ' ') ?? '',
    );
    final subtitle = TextEditingController(text: existing?.subtitle ?? '');
    final imageUrl = TextEditingController(
      text: (existing?.imageAsset.startsWith('http') ?? false)
          ? existing!.imageAsset
          : '',
    );
    var department = existing?.department ?? Department.women;
    var categorySlug = existing?.categorySlug ?? 'all';
    Uint8List? pickedBytes;
    var pickedName = '';
    var saving = false;
    String? error;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final slugs = <String>{
            'all',
            ...admin.categories
                .where((c) => c.department == department)
                .map((c) => c.slug),
          }.toList();
          if (!slugs.contains(categorySlug)) categorySlug = 'all';
          return AlertDialog(
            title: Text(existing == null ? 'New banner' : 'Edit banner'),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DialogError(error),
                    _ImagePickerField(
                      initialSource:
                          existing?.imageAsset ??
                          'assets/images/banner-${department.name}.jpg',
                      urlController: imageUrl,
                      onPicked: (bytes, fileName) {
                        pickedBytes = bytes;
                        pickedName = fileName;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: title,
                      autofocus: existing == null,
                      maxLength: 60,
                      decoration: const InputDecoration(
                        labelText: 'Headline',
                        helperText:
                            'New banner shows first on home for its department',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: subtitle,
                      maxLength: 90,
                      decoration: const InputDecoration(
                        labelText: 'Subtitle',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<Department>(
                            isExpanded: true,
                            initialValue: department,
                            decoration: const InputDecoration(
                              labelText: 'Department',
                            ),
                            items: [
                              for (final d in Department.values)
                                DropdownMenuItem(
                                  value: d,
                                  child: Text(d.label),
                                ),
                            ],
                            onChanged: (value) => setDialogState(
                              () => department = value ?? department,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: categorySlug,
                            decoration: const InputDecoration(
                              labelText: 'Opens category',
                            ),
                            items: [
                              for (final slug in slugs)
                                DropdownMenuItem(
                                  value: slug,
                                  child: Text(
                                    slug == 'all' ? 'All products' : slug,
                                    softWrap: true,
                                  ),
                                ),
                            ],
                            onChanged: (value) => setDialogState(
                              () => categorySlug = value ?? 'all',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving ? null : () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        if (title.text.trim().isEmpty) {
                          setDialogState(
                            () => error = 'Enter a banner headline.',
                          );
                          return;
                        }
                        if (!_validPhotoUrl(imageUrl.text.trim())) {
                          setDialogState(
                            () => error =
                                'Photo URL must start with http:// or '
                                'https:// — or leave it blank.',
                          );
                          return;
                        }
                        setDialogState(() {
                          error = null;
                          saving = true;
                        });
                        final bannerId =
                            existing?.id ??
                            'banner-${DateTime.now().millisecondsSinceEpoch}';
                        var imageAsset = imageUrl.text.trim().isNotEmpty
                            ? imageUrl.text.trim()
                            : (existing?.imageAsset ??
                                  'assets/images/banner-${department.name}.jpg');
                        var demoPhotoNote = false;
                        if (pickedBytes != null) {
                          if (AppConfig.hasSupabase) {
                            setDialogState(() => saving = true);
                            try {
                              imageAsset = await _uploadImage(
                                bucket: 'banners',
                                path:
                                    '$bannerId-${DateTime.now().millisecondsSinceEpoch}${_extension(pickedName)}',
                                bytes: pickedBytes!,
                              );
                            } catch (_) {
                              if (dialogContext.mounted) {
                                setDialogState(() {
                                  saving = false;
                                  error =
                                      'Photo upload failed. Check Supabase '
                                      'storage and admin login, then save '
                                      'again. Nothing was saved yet.';
                                });
                              }
                              return;
                            }
                          } else {
                            demoPhotoNote = true;
                          }
                        }
                        final banner = BannerItem(
                          id: bannerId,
                          department: department,
                          title: title.text.trim(),
                          subtitle: subtitle.text.trim(),
                          imageAsset: imageAsset,
                          categorySlug: categorySlug,
                        );
                        if (existing == null) {
                          ref.read(adminProvider.notifier).addBanner(banner);
                        } else {
                          ref.read(adminProvider.notifier).updateBanner(banner);
                        }
                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext);
                        showShopToast(
                          context,
                          demoPhotoNote
                              ? 'Saved. Demo mode: picked photo was preview only'
                              : 'Banner saved — live on home',
                        );
                      },
                child: Text(saving ? 'Uploading…' : 'Save'),
              ),
            ],
          );
        },
      ),
    ).then((_) {
      Future.delayed(const Duration(milliseconds: 450), () {
        title.dispose();
        subtitle.dispose();
        imageUrl.dispose();
      });
    });
  }
}
