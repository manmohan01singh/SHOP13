import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/product_card.dart';
import '../catalog/domain/models.dart';
import '../catalog/domain/search.dart';
import '../shop/shop_state.dart';

enum _Sort { featured, priceLow, priceHigh, rating, discount }

extension on _Sort {
  String get label => switch (this) {
    _Sort.featured => 'Featured',
    _Sort.priceLow => 'Price: Low to High',
    _Sort.priceHigh => 'Price: High to Low',
    _Sort.rating => 'Top Rated',
    _Sort.discount => 'Biggest Discount',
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
    final departmentCategories = categories
        .where((c) => c.department == widget.department && c.isActive)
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
                      final products = _apply(
                        allProducts,
                        category,
                        {for (final c in categories) c.id: c.name},
                        hiddenCategoryIds: {
                          for (final c in categories)
                            if (!c.isActive) c.id,
                        },
                      );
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
                                  TextField(
                                    controller: _searchController,
                                    autofocus: widget.focusSearch,
                                    // Debounced so each keystroke does not
                                    // re-score the whole listing (P1-22).
                                    onChanged: (value) {
                                      _searchDebounce?.cancel();
                                      _searchDebounce = Timer(
                                        const Duration(milliseconds: 200),
                                        () {
                                          if (mounted) {
                                            setState(() => _query = value);
                                          }
                                        },
                                      );
                                    },
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: AppColors.peach,
                                      hintText:
                                          'Search in ${widget.department.label}…',
                                      prefixIcon: const Icon(Icons.search),
                                      suffixIcon: _query.isEmpty
                                          ? null
                                          : IconButton(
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
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                        borderSide: BorderSide.none,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          AppRadius.pill,
                                        ),
                                        borderSide: const BorderSide(
                                          color: AppColors.charcoal,
                                          width: 1.4,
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
                                          selected: category == null,
                                          onTap: () => context.go(
                                            '/shop/${widget.department.name}/all',
                                          ),
                                        ),
                                        for (final c in departmentCategories)
                                          _CategoryChip(
                                            label: c.name,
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
                                AppSpacing.xxl,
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

  void _showFilters(
    List<Product> allProducts,
    Category? category,
    Map<String, String> categoryNames, {
    Set<String> hiddenCategoryIds = const {},
  }) {
    // Facets come from what the user is actually browsing: the selected
    // category, or the whole department while searching / on "All".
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
    // Price ceiling derived from the catalogue (audit P1-23).
    final maxPrice = math.max(
      500.0,
      (baseProducts.fold<int>(0, (m, p) => math.max(m, p.pricePaise)) /
                  100 /
                  100)
              .ceil() *
          100.0,
    );

    // Sheet-local state (audit P1-22): edits preview a live count here
    // and only commit to the listing on "Show N products".
    final localSizes = {..._sizes};
    final localColours = {..._colours};
    var localInStock = _inStockOnly;
    var localDiscount = _discountOnly;
    RangeValues? localPrice = _priceRange;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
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
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          'Filters',
                          style: Theme.of(sheetContext).textTheme.headlineSmall,
                        ),
                        const Spacer(),
                        TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size(44, 44),
                          ),
                          onPressed: () => setSheetState(() {
                            localSizes.clear();
                            localColours.clear();
                            localInStock = false;
                            localDiscount = false;
                            localPrice = null;
                          }),
                          child: const Text('Clear all'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Price: ₹${sliderValues.start.round()} – '
                      '₹${sliderValues.end.round()}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    RangeSlider(
                      values: sliderValues,
                      min: 0,
                      max: maxPrice,
                      divisions: math.max(1, (maxPrice / 100).round()),
                      activeColor: AppColors.charcoal,
                      labels: RangeLabels(
                        '₹${sliderValues.start.round()}',
                        '₹${sliderValues.end.round()}',
                      ),
                      onChanged: (values) => setSheetState(() {
                        // Full range means no price filter at all.
                        localPrice = values.start <= 0 && values.end >= maxPrice
                            ? null
                            : values;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.md),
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
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            onSelected: (selected) => setSheetState(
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
                              backgroundColor: Color(colourHex[colour]!),
                              // Ring so light colours (Cream) stay
                              // visible on the white chip.
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.warmGrey),
                                ),
                              ),
                            ),
                            label: Text(colour),
                            selected: localColours.contains(colour),
                            materialTapTargetSize: MaterialTapTargetSize.padded,
                            onSelected: (selected) => setSheetState(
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
                          setSheetState(() => localInStock = value),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('On discount only'),
                      value: localDiscount,
                      activeThumbColor: AppColors.charcoal,
                      onChanged: (value) =>
                          setSheetState(() => localDiscount = value),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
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
                          });
                          Navigator.pop(sheetContext);
                        },
                        child: Text(
                          previewCount == 1
                              ? 'Show 1 product'
                              : 'Show $previewCount products',
                        ),
                      ),
                    ),
                  ],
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
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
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
