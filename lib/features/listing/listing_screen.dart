import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/fly_to_cart.dart';
import '../../core/widgets/product_card.dart';
import '../catalog/domain/models.dart';
import '../catalog/domain/search.dart';
import '../shop/shop_state.dart';

enum _Sort { featured, priceLow, priceHigh, rating, discount }

extension on _Sort {
  String get label => switch (this) {
    _Sort.featured => 'Featured',
    _Sort.priceLow => 'Price low',
    _Sort.priceHigh => 'Price high',
    _Sort.rating => 'Top rated',
    _Sort.discount => 'Discount',
  };
}

/// Department + category listing. The category is resolved inside the
/// selected department, so Men→Jackets and Women→Jackets never mix.
class ListingScreen extends ConsumerStatefulWidget {
  const ListingScreen({
    super.key,
    required this.department,
    required this.categorySlug,
    this.focusSearch = false,
    this.dealsOnly = false,
  });

  final Department department;
  final String categorySlug;
  final bool focusSearch;
  final bool dealsOnly;

  @override
  ConsumerState<ListingScreen> createState() => _ListingScreenState();
}

class _ListingScreenState extends ConsumerState<ListingScreen> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _query = '';
  _Sort _sort = _Sort.featured;

  /// Null means "full catalogue range" — the max is derived from the
  /// catalogue in the filter sheet, never a hard-coded ₹5,000 cap that
  /// would hide pricier products entirely (audit P1-23).
  RangeValues? _priceRange;
  final Set<String> _sizes = {};
  final Set<String> _colours = {};
  bool _inStockOnly = false;
  bool _discountOnly = false;
  bool _searchAutoOpened = false;

  @override
  void initState() {
    super.initState();
    _discountOnly = widget.dealsOnly;
    if (widget.dealsOnly) _sort = _Sort.discount;
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilters =>
      _sizes.length +
      _colours.length +
      (_inStockOnly ? 1 : 0) +
      (_discountOnly ? 1 : 0) +
      (_priceRange != null ? 1 : 0);

  List<Product> _apply(
    List<Product> products,
    Category? category,
    Map<String, String> categoryNames, {
    Set<String>? sizes,
    Set<String>? colours,
    bool? inStockOnly,
    bool? discountOnly,
    RangeValues? priceRange,
    bool priceRangeSet = false,
    Set<String> hiddenCategoryIds = const {},
  }) {
    final sizesSel = sizes ?? _sizes;
    final coloursSel = colours ?? _colours;
    final inStockSel = inStockOnly ?? _inStockOnly;
    final discountSel = discountOnly ?? _discountOnly;
    final rangeSel = priceRangeSet ? priceRange : _priceRange;
    final searching = _query.trim().isNotEmpty;
    final scores = <String, int>{};
    var result = products.where((p) {
      if (p.department != widget.department || !p.isActive) return false;
      // A category the admin hid takes its products out of the store
      // too (night plan P1-7), including the All/search views.
      if (hiddenCategoryIds.contains(p.categoryId)) return false;
      // While searching, ignore the category filter so "shirt" finds
      // shirts even from the Jackets page.
      if (!searching && category != null && p.categoryId != category.id) {
        return false;
      }
      if (searching) {
        final score = productSearchScore(
          p,
          _query,
          categoryName: categoryNames[p.categoryId],
        );
        if (score == 0) return false;
        scores[p.id] = score;
      }
      final rupees = p.pricePaise / 100;
      if (rangeSel != null &&
          (rupees < rangeSel.start || rupees > rangeSel.end)) {
        return false;
      }
      if (sizesSel.isNotEmpty && !p.sizes.any(sizesSel.contains)) {
        return false;
      }
      if (coloursSel.isNotEmpty &&
          !p.colours.any((c) => coloursSel.contains(c.name))) {
        return false;
      }
      if (inStockSel && !p.inStock) return false;
      if (discountSel && p.discountPercent == 0) return false;
      return true;
    }).toList();

    if (searching && _sort == _Sort.featured) {
      result.sort((a, b) => (scores[b.id] ?? 0).compareTo(scores[a.id] ?? 0));
      return result;
    }
    result.sort(switch (_sort) {
      _Sort.featured => (a, b) => (b.isFeatured ? 1 : 0).compareTo(
        a.isFeatured ? 1 : 0,
      ),
      _Sort.priceLow => (a, b) => a.pricePaise.compareTo(b.pricePaise),
      _Sort.priceHigh => (a, b) => b.pricePaise.compareTo(a.pricePaise),
      _Sort.rating => (a, b) => b.rating.compareTo(a.rating),
      _Sort.discount => (a, b) => b.discountPercent.compareTo(
        a.discountPercent,
      ),
    });
    return result;
  }

  /// Natural size order (audit P1-8): letter sizes in wearing order,
  /// waist inches and kids ages numerically — never alphabetical
  /// "10-11Y, 30, 4-5Y, L, M, S".
  static int _compareSizes(String a, String b) {
    const letters = ['XS', 'S', 'M', 'L', 'XL', 'XXL', 'Free Size', 'Standard'];
    final ai = letters.indexOf(a);
    final bi = letters.indexOf(b);
    if (ai >= 0 && bi >= 0) return ai.compareTo(bi);
    if (ai >= 0) return -1;
    if (bi >= 0) return 1;
    final an = int.tryParse(RegExp(r'^\d+').firstMatch(a)?.group(0) ?? '');
    final bn = int.tryParse(RegExp(r'^\d+').firstMatch(b)?.group(0) ?? '');
    if (an != null && bn != null) return an.compareTo(bn);
    return a.compareTo(b);
  }

  /// Raw department slug from the route, if this screen was reached by URL.
  /// The router's lenient parsing would otherwise turn an unknown
  /// department into Men before this screen ever sees it (audit P0-19).
  String? _routeDepartmentSlug() {
    try {
      return GoRouterState.of(context).pathParameters['department'];
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final categories = categoriesAsync.value ?? const <Category>[];
    final routeDepartment = _routeDepartmentSlug();
    final unknownDepartment =
        routeDepartment != null &&
        Department.tryFromSlug(routeDepartment) != widget.department;
    // Empty categories (e.g. Kids Boys with no active product) hide.
    final activeCategoryIds = (ref.watch(productsProvider).value ?? const [])
        .where((p) => p.isActive)
        .map((p) => p.categoryId)
        .toSet();
    final departmentCategories = categories
        .where(
          (c) =>
              c.department == widget.department &&
              c.isActive &&
              (activeCategoryIds.isEmpty ||
                  activeCategoryIds.contains(c.id) ||
                  c.slug == widget.categorySlug),
        )
        .toList();
    final category = widget.categorySlug == 'all'
        ? null
        : departmentCategories
              .where((c) => c.slug == widget.categorySlug)
              .firstOrNull;
    final unknownCategory =
        categoriesAsync.hasValue &&
        widget.categorySlug != 'all' &&
        category == null;
    final title = unknownDepartment
        ? 'Collection not found'
        : unknownCategory
        ? 'Category not found'
        : category == null
        ? '${widget.department.label} Collection'
        : '${widget.department.label} ${category.name}';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(
              'Manjit Collections · ${widget.department.label}',
              style: const TextStyle(fontSize: 12, color: AppColors.warmGrey),
            ),
          ],
        ),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final (count, pulse) = ref.watch(
                shopProvider.select((s) => (s.cartCount, s.cartPulse)),
              );
              return CartIconButton(
                count: count,
                pulse: pulse,
                flyTarget: true,
                onTap: () => context.go('/cart'),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: unknownDepartment
              ? EmptyState(
                  icon: Icons.search_off_outlined,
                  title: 'Collection not found',
                  message:
                      'There is no "$routeDepartment" collection at Manjit Collections.',
                  actionLabel: 'Back to shop',
                  onAction: () => context.go('/home'),
                )
              : categoriesAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => EmptyState(
                    icon: Icons.cloud_off_outlined,
                    title: 'Could not load categories',
                    message: 'Please check your connection and try again.',
                    actionLabel: 'Retry',
                    onAction: () {
                      ref.invalidate(categoriesProvider);
                      ref.invalidate(productsProvider);
                    },
                  ),
                  data: (_) => productsAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) => EmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: 'Could not load products',
                      message: 'Please check your connection and try again.',
                      actionLabel: 'Retry',
                      onAction: () => ref.invalidate(productsProvider),
                    ),
                    data: (allProducts) {
                      // Audit P0-19: an unknown category slug is a
                      // not-found state, never the whole collection.
                      if (unknownCategory) {
                        return EmptyState(
                          icon: Icons.search_off_outlined,
                          title: 'Category not found',
                          message:
                              'There is no "${widget.categorySlug}" category '
                              'in ${widget.department.label}.',
                          actionLabel: 'View all ${widget.department.label}',
                          onAction: () =>
                              context.go('/shop/${widget.department.name}/all'),
                        );
                      }
                      // Home search routes here with focusSearch=1:
                      // open the search sheet straight away, once.
                      if (widget.focusSearch && !_searchAutoOpened) {
                        _searchAutoOpened = true;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!mounted) return;
                          _showSearch(
                            allProducts,
                            departmentCategories,
                            {for (final c in categories) c.id: c.name},
                            hiddenCategoryIds: {
                              for (final c in categories)
                                if (!c.isActive) c.id,
                            },
                          );
                        });
                      }
                      final products = _apply(
                        allProducts,
                        category,
                        {for (final c in categories) c.id: c.name},
                        hiddenCategoryIds: {
                          for (final c in categories)
                            if (!c.isActive) c.id,
                        },
                      );
                      final hiddenIds = {
                        for (final c in categories)
                          if (!c.isActive) c.id,
                      };
                      final deptProducts = allProducts.where(
                        (p) =>
                            p.department == widget.department &&
                            p.isActive &&
                            !hiddenIds.contains(p.categoryId),
                      );
                      final categoryCounts = <String, int>{};
                      for (final p in deptProducts) {
                        categoryCounts[p.categoryId] =
                            (categoryCounts[p.categoryId] ?? 0) + 1;
                      }
                      final width = MediaQuery.sizeOf(context).width;
                      final columns = width >= 1100
                          ? 4
                          : width >= 760
                          ? 3
                          : 2;
                      return CustomScrollView(
                        slivers: [
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                AppSpacing.sm,
                                16,
                                0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    button: true,
                                    label:
                                        'Search in ${widget.department.label}',
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        AppRadius.pill,
                                      ),
                                      onTap: () => _showSearch(
                                        allProducts,
                                        departmentCategories,
                                        {
                                          for (final c in categories)
                                            c.id: c.name,
                                        },
                                        hiddenCategoryIds: hiddenIds,
                                      ),
                                      child: Container(
                                        height: 52,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.peach,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.pill,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.search,
                                              color: AppColors.warmGrey,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                _query.trim().isEmpty
                                                    ? 'Search in ${widget.department.label}…'
                                                    : _query.trim(),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  color: _query.trim().isEmpty
                                                      ? AppColors.warmGrey
                                                      : AppColors.charcoal,
                                                  fontWeight:
                                                      _query.trim().isEmpty
                                                      ? FontWeight.w400
                                                      : FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            if (_query.isNotEmpty)
                                              IconButton(
                                                tooltip: 'Clear search',
                                                icon: const Icon(Icons.clear),
                                                onPressed: () {
                                                  _searchDebounce?.cancel();
                                                  setState(() {
                                                    _query = '';
                                                    _searchController.clear();
                                                  });
                                                },
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_query.trim().isNotEmpty) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.peach,
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      child: Text(
                                        'Searching all '
                                        '${widget.department.label} — '
                                        'category filter paused',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.md),
                                  SizedBox(
                                    height: 48,
                                    child: ListView(
                                      scrollDirection: Axis.horizontal,
                                      children: [
                                        _CategoryChip(
                                          label: 'All',
                                          count: deptProducts.length,
                                          selected: category == null,
                                          onTap: () => context.go(
                                            '/shop/${widget.department.name}/all',
                                          ),
                                        ),
                                        for (final c in departmentCategories)
                                          _CategoryChip(
                                            label: c.name,
                                            count: categoryCounts[c.id] ?? 0,
                                            selected: category?.id == c.id,
                                            onTap: () => context.go(
                                              '/shop/${widget.department.name}/${c.slug}',
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Row(
                                    children: [
                                      Text(
                                        products.length == 1
                                            ? '1 product'
                                            : '${products.length} products',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.warmGrey,
                                        ),
                                      ),
                                      const Spacer(),
                                      OutlinedButton.icon(
                                        onPressed: () => _showFilters(
                                          allProducts,
                                          category,
                                          {
                                            for (final c in categories)
                                              c.id: c.name,
                                          },
                                          hiddenCategoryIds: {
                                            for (final c in categories)
                                              if (!c.isActive) c.id,
                                          },
                                        ),
                                        icon: const Icon(Icons.tune, size: 18),
                                        label: Text(
                                          _activeFilters == 0
                                              ? 'Filters'
                                              : 'Filters ($_activeFilters)',
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          minimumSize: const Size(0, 44),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Flexible(
                                        child: PopupMenuButton<_Sort>(
                                          tooltip: 'Sort products',
                                          initialValue: _sort,
                                          onSelected: (sort) =>
                                              setState(() => _sort = sort),
                                          itemBuilder: (context) => [
                                            for (final sort in _Sort.values)
                                              PopupMenuItem(
                                                value: sort,
                                                child: Text(sort.label),
                                              ),
                                          ],
                                          child: Container(
                                            constraints: const BoxConstraints(
                                              minHeight: 44,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 11,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.white,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppRadius.pill,
                                                  ),
                                              border: Border.all(
                                                color: AppColors.border,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.swap_vert,
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: Text(
                                                    _sort.label,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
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
                                  if (_activeFilters > 0) ...[
                                    const SizedBox(height: AppSpacing.sm),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        for (final size in _sizes)
                                          _ActiveFilterChip(
                                            label: 'Size $size',
                                            onRemove: () => setState(
                                              () => _sizes.remove(size),
                                            ),
                                          ),
                                        for (final colour in _colours)
                                          _ActiveFilterChip(
                                            label: colour,
                                            onRemove: () => setState(
                                              () => _colours.remove(colour),
                                            ),
                                          ),
                                        if (_inStockOnly)
                                          _ActiveFilterChip(
                                            label: 'In stock',
                                            onRemove: () => setState(
                                              () => _inStockOnly = false,
                                            ),
                                          ),
                                        if (_discountOnly)
                                          _ActiveFilterChip(
                                            label: 'On discount',
                                            onRemove: () => setState(
                                              () => _discountOnly = false,
                                            ),
                                          ),
                                        if (_priceRange != null)
                                          _ActiveFilterChip(
                                            label:
                                                '₹${_priceRange!.start.round()}–'
                                                '₹${_priceRange!.end.round()}',
                                            onRemove: () => setState(
                                              () => _priceRange = null,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.md),
                                ],
                              ),
                            ),
                          ),
                          if (products.isEmpty)
                            SliverFillRemaining(
                              child: EmptyState(
                                icon: Icons.search_off_outlined,
                                title: 'No matches found',
                                message: _query.trim().isNotEmpty
                                    ? 'No matches for "${_query.trim()}" in '
                                          '${widget.department.label}. Try a '
                                          'different search or clear some '
                                          'filters.'
                                    : 'Try a different search or clear some filters.',
                                actionLabel: 'Clear search & filters',
                                onAction: () {
                                  _searchDebounce?.cancel();
                                  setState(() {
                                    _query = '';
                                    _searchController.clear();
                                    _sizes.clear();
                                    _colours.clear();
                                    _inStockOnly = false;
                                    _discountOnly = false;
                                    _priceRange = null;
                                  });
                                },
                              ),
                            )
                          else
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                164,
                              ),
                              sliver: SliverGrid.builder(
                                itemCount: products.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      mainAxisSpacing: 20,
                                      crossAxisSpacing: 12,
                                      // Taller cells when the user enlarges
                                      // text, so card text is not clipped
                                      // (audit P1-4).
                                      childAspectRatio:
                                          MediaQuery.textScalerOf(context)
                                                      .scale(14) /
                                                  14 >
                                              1.3
                                          ? 0.5
                                          : 0.62,
                                    ),
                                itemBuilder: (context, index) =>
                                    RepaintBoundary(
                                      key: ValueKey(products[index].id),
                                      child: ProductCard(
                                        product: products[index],
                                      ),
                                    ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _showSearch(
    List<Product> allProducts,
    List<Category> departmentCategories,
    Map<String, String> categoryNames, {
    Set<String> hiddenCategoryIds = const {},
  }) async {
    final query = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _SearchSheet(
        department: widget.department,
        products: allProducts
            .where(
              (p) =>
                  p.department == widget.department &&
                  p.isActive &&
                  !hiddenCategoryIds.contains(p.categoryId),
            )
            .toList(),
        categories: departmentCategories,
        categoryNames: categoryNames,
        initialQuery: _query,
      ),
    );
    if (query == null || !mounted) return;
    setState(() {
      _query = query;
      _searchController.text = query;
    });
  }

  void _showFilters(
    List<Product> allProducts,
    Category? category,
    Map<String, String> categoryNames, {
    Set<String> hiddenCategoryIds = const {},
  }) {
    final searching = _query.trim().isNotEmpty;
    final baseProducts = allProducts
        .where(
          (p) =>
              p.department == widget.department &&
              p.isActive &&
              !hiddenCategoryIds.contains(p.categoryId) &&
              (searching || category == null || p.categoryId == category.id),
        )
        .toList();
    final sizes = <String>{for (final p in baseProducts) ...p.sizes}.toList()
      ..sort(_compareSizes);
    final colourHex = <String, int>{
      for (final p in baseProducts)
        for (final c in p.colours) c.name: c.hex,
    };
    final colours = colourHex.keys.toList()..sort();
    final maxPrice = math.max(
      500.0,
      (baseProducts.fold<int>(0, (m, p) => math.max(m, p.pricePaise)) /
                  100 /
                  100)
              .ceil() *
          100.0,
    );

    // Drawer-local state: edits preview a live count and only commit
    // to the listing on Apply.
    final localSizes = {..._sizes};
    final localColours = {..._colours};
    var localInStock = _inStockOnly;
    var localDiscount = _discountOnly;
    RangeValues? localPrice = _priceRange;
    var localSort = _sort;

    // Bluorng-style filter drawer sliding in from the right, with a
    // sticky Remove all / Apply footer. No blur.
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close filters',
      barrierColor: AppColors.charcoal.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 260),
      transitionBuilder: (context, animation, _, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
        child: child,
      ),
      pageBuilder: (drawerContext, _, _) => StatefulBuilder(
        builder: (drawerContext, setDrawerState) {
          final sliderValues = localPrice ?? RangeValues(0, maxPrice);
          final previewCount = _apply(
            allProducts,
            category,
            categoryNames,
            sizes: localSizes,
            colours: localColours,
            inStockOnly: localInStock,
            discountOnly: localDiscount,
            priceRange: localPrice,
            priceRangeSet: true,
            hiddenCategoryIds: hiddenCategoryIds,
          ).length;
          final width = math.min(
            380.0,
            MediaQuery.sizeOf(drawerContext).width * 0.88,
          );
          return Align(
            alignment: Alignment.centerRight,
            child: Material(
              color: AppColors.white,
              child: SizedBox(
                width: width,
                height: double.infinity,
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
                        child: Row(
                          children: [
                            Text(
                              'Filters',
                              style: Theme.of(drawerContext)
                                  .textTheme
                                  .headlineSmall,
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: 'Close filters',
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(drawerContext),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Sort by',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final sort in _Sort.values)
                                    ChoiceChip(
                                      label: Text(sort.label),
                                      selected: localSort == sort,
                                      showCheckmark: false,
                                      selectedColor: AppColors.charcoal,
                                      backgroundColor: AppColors.peach,
                                      side: BorderSide.none,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.padded,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      labelStyle: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: localSort == sort
                                            ? AppColors.white
                                            : AppColors.charcoal,
                                      ),
                                      onSelected: (_) => setDrawerState(
                                        () => localSort = sort,
                                      ),
                                    ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 18),
                                child: Divider(height: 1),
                              ),
                              Text(
                                'Price: ₹${sliderValues.start.round()} – '
                                '₹${sliderValues.end.round()}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              RangeSlider(
                                values: sliderValues,
                                min: 0,
                                max: maxPrice,
                                divisions: math.max(
                                  1,
                                  (maxPrice / 100).round(),
                                ),
                                activeColor: AppColors.charcoal,
                                labels: RangeLabels(
                                  '₹${sliderValues.start.round()}',
                                  '₹${sliderValues.end.round()}',
                                ),
                                onChanged: (values) => setDrawerState(() {
                                  localPrice =
                                      values.start <= 0 &&
                                          values.end >= maxPrice
                                      ? null
                                      : values;
                                }),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 18),
                                child: Divider(height: 1),
                              ),
                              const Text(
                                'Size',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final size in sizes)
                                    FilterChip(
                                      label: Text(size),
                                      selected: localSizes.contains(size),
                                      selectedColor: AppColors.charcoal,
                                      backgroundColor: AppColors.peach,
                                      checkmarkColor: AppColors.white,
                                      side: BorderSide.none,
                                      labelStyle: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: localSizes.contains(size)
                                            ? AppColors.white
                                            : AppColors.charcoal,
                                      ),
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.padded,
                                      onSelected: (selected) => setDrawerState(
                                        () => selected
                                            ? localSizes.add(size)
                                            : localSizes.remove(size),
                                      ),
                                    ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 18),
                                child: Divider(height: 1),
                              ),
                              const Text(
                                'Colour',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final colour in colours)
                                    FilterChip(
                                      avatar: CircleAvatar(
                                        backgroundColor: Color(
                                          colourHex[colour]!,
                                        ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.warmGrey,
                                            ),
                                          ),
                                        ),
                                      ),
                                      label: Text(colour),
                                      selected: localColours.contains(colour),
                                      selectedColor: AppColors.charcoal,
                                      backgroundColor: AppColors.peach,
                                      checkmarkColor: AppColors.white,
                                      side: BorderSide.none,
                                      labelStyle: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: localColours.contains(colour)
                                            ? AppColors.white
                                            : AppColors.charcoal,
                                      ),
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.padded,
                                      onSelected: (selected) => setDrawerState(
                                        () => selected
                                            ? localColours.add(colour)
                                            : localColours.remove(colour),
                                      ),
                                    ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.only(top: 18, bottom: 6),
                                child: Divider(height: 1),
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('In stock only'),
                                value: localInStock,
                                activeThumbColor: AppColors.charcoal,
                                onChanged: (value) =>
                                    setDrawerState(() => localInStock = value),
                              ),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                title: const Text('On discount only'),
                                value: localDiscount,
                                activeThumbColor: AppColors.charcoal,
                                onChanged: (value) =>
                                    setDrawerState(() => localDiscount = value),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(54),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  foregroundColor: AppColors.charcoal,
                                  side: const BorderSide(
                                    color: AppColors.charcoal,
                                  ),
                                ),
                                onPressed: () => setDrawerState(() {
                                  localSizes.clear();
                                  localColours.clear();
                                  localInStock = false;
                                  localDiscount = false;
                                  localPrice = null;
                                  localSort = _Sort.featured;
                                }),
                                child: const Text('Remove all'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(54),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _sizes
                                      ..clear()
                                      ..addAll(localSizes);
                                    _colours
                                      ..clear()
                                      ..addAll(localColours);
                                    _inStockOnly = localInStock;
                                    _discountOnly = localDiscount;
                                    _priceRange = localPrice;
                                    _sort = localSort;
                                  });
                                  Navigator.pop(drawerContext);
                                },
                                child: Text(
                                  previewCount == 1
                                      ? 'Apply · 1 product'
                                      : 'Apply · $previewCount products',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(count == null ? label : '$label · $count'),
        selected: selected,
        showCheckmark: false,
        selectedColor: AppColors.charcoal,
        backgroundColor: AppColors.peach,
        side: BorderSide.none,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected ? AppColors.white : AppColors.charcoal,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class _ActiveFilterChip extends StatelessWidget {
  const _ActiveFilterChip({required this.label, required this.onRemove});
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label),
      onDeleted: onRemove,
      deleteIcon: const Icon(Icons.close, size: 16),
      deleteButtonTooltipMessage: 'Remove $label filter',
      backgroundColor: AppColors.charcoal,
      labelStyle: const TextStyle(
        color: AppColors.white,
        fontWeight: FontWeight.w600,
        fontSize: 13,
      ),
      deleteIconColor: AppColors.white,
      side: BorderSide.none,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

/// Bluorng-style search sheet: popular chips + recommended when the
/// field is empty, live fuzzy results while typing, honest empty
/// state with popular chips when nothing matches.
class _SearchSheet extends StatefulWidget {
  const _SearchSheet({
    required this.department,
    required this.products,
    required this.categories,
    required this.categoryNames,
    required this.initialQuery,
  });
  final Department department;
  final List<Product> products;
  final List<Category> categories;
  final Map<String, String> categoryNames;
  final String initialQuery;

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  late final _controller = TextEditingController(text: widget.initialQuery);
  Timer? _debounce;
  late String _query = widget.initialQuery;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  List<String> get _popular {
    final terms = <String>[
      for (final c in widget.categories) c.name,
      'Shirt',
      'Jeans',
      'Hoodie',
      'Jacket',
      'T-Shirt',
    ];
    final seen = <String>{};
    return [
      for (final t in terms)
        if (seen.add(t.toLowerCase())) t,
    ].take(8).toList();
  }

  List<Product> get _recommended {
    final flagged = widget.products
        .where((p) => p.isBestSeller || p.isTrending || p.isFeatured)
        .toList();
    return (flagged.isEmpty ? widget.products : flagged).take(6).toList();
  }

  List<Product> get _results {
    final scored = <(int, Product)>[];
    for (final p in widget.products) {
      final score = productSearchScore(
        p,
        _query,
        categoryName: widget.categoryNames[p.categoryId],
      );
      if (score > 0) scored.add((score, p));
    }
    scored.sort((a, b) => b.$1.compareTo(a.$1));
    return scored.take(12).map((e) => e.$2).toList();
  }

  void _setQuery(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    setState(() => _query = value);
  }

  Widget _popularChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final term in _popular)
          ActionChip(
            label: Text(term),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            backgroundColor: AppColors.peach,
            side: BorderSide.none,
            labelStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.charcoal,
            ),
            onPressed: () => _setQuery(term),
          ),
      ],
    );
  }

  Widget _productRow(Product product) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        context.push('/product/${product.id}');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              height: 64,
              child: ShopImage(
                source: product.imageAsset,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 3),
                  ProductPriceLine(product: product),
                ],
              ),
            ),
            const Icon(Icons.north_west, size: 18, color: AppColors.warmGrey),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final searching = _query.trim().isNotEmpty;
    final results = searching ? _results : const <Product>[];
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.88,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _controller,
                autofocus: true,
                textInputAction: TextInputAction.search,
                onChanged: (value) {
                  _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 200), () {
                    if (mounted) setState(() => _query = value);
                  });
                },
                onSubmitted: (value) => Navigator.pop(context, value.trim()),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.peach,
                  hintText: 'Search in ${widget.department.label}…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () => _setQuery(''),
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: const BorderSide(
                      color: AppColors.charcoal,
                      width: 1.4,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: !searching
                    ? ListView(
                        children: [
                          const Text(
                            'Popular searches',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _popularChips(),
                          const SizedBox(height: 24),
                          const Text(
                            'Recommended for you',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          for (final p in _recommended) _productRow(p),
                        ],
                      )
                    : results.isEmpty
                    ? ListView(
                        children: [
                          const SizedBox(height: 32),
                          const Icon(
                            Icons.search_off_outlined,
                            size: 44,
                            color: AppColors.warmGrey,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'No matches for "${_query.trim()}"',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Check the spelling or try a popular search.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.warmGrey),
                          ),
                          const SizedBox(height: 20),
                          _popularChips(),
                        ],
                      )
                    : ListView(
                        children: [
                          Text(
                            results.length == 1
                                ? '1 result'
                                : '${results.length} results',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.warmGrey,
                            ),
                          ),
                          const SizedBox(height: 6),
                          for (final p in results) _productRow(p),
                        ],
                      ),
              ),
              if (searching && results.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                    onPressed: () => Navigator.pop(context, _query.trim()),
                    child: const Text('See all results'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
