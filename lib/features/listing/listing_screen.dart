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
  String _query = '';
  _Sort _sort = _Sort.featured;
  RangeValues _priceRange = const RangeValues(0, 5000);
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
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilters =>
      _sizes.length +
      _colours.length +
      (_inStockOnly ? 1 : 0) +
      (_discountOnly ? 1 : 0) +
      ((_priceRange.start > 0 || _priceRange.end < 5000) ? 1 : 0);

  List<Product> _apply(
    List<Product> products,
    Category? category,
    Map<String, String> categoryNames,
  ) {
    final searching = _query.trim().isNotEmpty;
    final scores = <String, int>{};
    var result = products.where((p) {
      if (p.department != widget.department || !p.isActive) return false;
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
      if (rupees < _priceRange.start || rupees > _priceRange.end) return false;
      if (_sizes.isNotEmpty && !p.sizes.any(_sizes.contains)) return false;
      if (_colours.isNotEmpty &&
          !p.colours.any((c) => _colours.contains(c.name))) {
        return false;
      }
      if (_inStockOnly && !p.inStock) return false;
      if (_discountOnly && p.discountPercent == 0) return false;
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

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(productsProvider);
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final departmentCategories = categories
        .where((c) => c.department == widget.department && c.isActive)
        .toList();
    final category = widget.categorySlug == 'all'
        ? null
        : departmentCategories
              .where((c) => c.slug == widget.categorySlug)
              .firstOrNull;
    final title = category == null
        ? '${widget.department.label} Collection'
        : '${widget.department.label} ${category.name}';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/home'),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            Text(
              'SHOP13 · ${widget.department.label}',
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
          child: productsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => EmptyState(
              icon: Icons.cloud_off_outlined,
              title: 'Could not load products',
              message: 'Please check your connection and try again.',
              actionLabel: 'Retry',
              onAction: () => ref.invalidate(productsProvider),
            ),
            data: (allProducts) {
              final products = _apply(allProducts, category, {
                for (final c in categories) c.id: c.name,
              });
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
                        AppSpacing.page,
                        AppSpacing.sm,
                        AppSpacing.page,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _searchController,
                            autofocus: widget.focusSearch,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            decoration: InputDecoration(
                              hintText: 'Search in ${widget.department.label}…',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.clear),
                                      onPressed: () => setState(() {
                                        _query = '';
                                        _searchController.clear();
                                      }),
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
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            height: 42,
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
                                  color: Color(0xFF5C534C),
                                ),
                              ),
                              const Spacer(),
                              OutlinedButton.icon(
                                onPressed: () => _showFilters(allProducts),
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
                              PopupMenuButton<_Sort>(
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
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.pill,
                                    ),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.swap_vert, size: 18),
                                      const SizedBox(width: 6),
                                      Text(
                                        _sort.label,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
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
                        message:
                            'Try a different search or clear some filters.',
                        actionLabel: 'Clear filters',
                        onAction: () => setState(() {
                          _query = '';
                          _searchController.clear();
                          _sizes.clear();
                          _colours.clear();
                          _inStockOnly = false;
                          _discountOnly = false;
                          _priceRange = const RangeValues(0, 5000);
                        }),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.page,
                        0,
                        AppSpacing.page,
                        AppSpacing.xxl,
                      ),
                      sliver: SliverGrid.builder(
                        itemCount: products.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.62,
                        ),
                        itemBuilder: (context, index) =>
                            ProductCard(product: products[index]),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _showFilters(List<Product> allProducts) {
    final departmentProducts = allProducts
        .where((p) => p.department == widget.department)
        .toList();
    final sizes = <String>{
      for (final p in departmentProducts) ...p.sizes,
    }.toList()..sort();
    final colours = <String>{
      for (final p in departmentProducts) ...p.colours.map((c) => c.name),
    }.toList()..sort();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Filters',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _sizes.clear();
                            _colours.clear();
                            _inStockOnly = false;
                            _discountOnly = false;
                            _priceRange = const RangeValues(0, 5000);
                          });
                          setSheetState(() {});
                        },
                        child: const Text('Clear all'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Price: ₹${_priceRange.start.round()} – ₹${_priceRange.end.round()}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 5000,
                    divisions: 50,
                    activeColor: AppColors.terracotta,
                    labels: RangeLabels(
                      '₹${_priceRange.start.round()}',
                      '₹${_priceRange.end.round()}',
                    ),
                    onChanged: (values) {
                      setState(() => _priceRange = values);
                      setSheetState(() {});
                    },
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
                          selected: _sizes.contains(size),
                          onSelected: (selected) {
                            setState(
                              () => selected
                                  ? _sizes.add(size)
                                  : _sizes.remove(size),
                            );
                            setSheetState(() {});
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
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
                          label: Text(colour),
                          selected: _colours.contains(colour),
                          onSelected: (selected) {
                            setState(
                              () => selected
                                  ? _colours.add(colour)
                                  : _colours.remove(colour),
                            );
                            setSheetState(() {});
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('In stock only'),
                    value: _inStockOnly,
                    activeThumbColor: AppColors.terracotta,
                    onChanged: (value) {
                      setState(() => _inStockOnly = value);
                      setSheetState(() {});
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('On discount only'),
                    value: _discountOnly,
                    activeThumbColor: AppColors.terracotta,
                    onChanged: (value) {
                      setState(() => _discountOnly = value);
                      setSheetState(() {});
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Show products'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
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
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected ? AppColors.white : AppColors.charcoal,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
