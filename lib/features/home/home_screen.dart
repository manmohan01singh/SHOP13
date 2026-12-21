import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/clothing_icons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/fly_to_cart.dart';
import '../../core/widgets/product_card.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

/// Men/Women white/grey, black primary. Kids-only exception
/// (owner, 20 Dec night): soft pastel, premium not tacky.
Color deptBackground(Department d) => switch (d) {
  Department.men => const Color(0xFFFFFFFF),
  Department.women => const Color(0xFFFFFFFF),
  Department.kids => const Color(0xFFFFF7ED),
};

Color deptSurface(Department d) => switch (d) {
  Department.men => const Color(0xFFF1F1F1),
  Department.women => const Color(0xFFF1F1F1),
  Department.kids => const Color(0xFFE3F0FF),
};

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();
  // Collapse state lives in a notifier (audit P0-5): scrolling past the
  // threshold rebuilds only the header overlay + floating buttons,
  // never the whole HomeScreen / product rails.
  final _collapsed = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    // Precache add-to-bag bags early: precaching at tap time meant
    // the bag decoded after the animation, so it never showed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final asset in const [
        'assets/images/manjit-bag-a.png',
        'assets/images/manjit-bag-b.png',
      ]) {
        precacheImage(AssetImage(asset), context);
      }
    });
    _scroll.addListener(() {
      // Hysteresis so the header never flickers at the threshold.
      final offset = _scroll.offset;
      final collapsed = _collapsed.value ? offset > 16 : offset > 36;
      if (collapsed != _collapsed.value) _collapsed.value = collapsed;
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _collapsed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // select() (audit P0-4): cart/wishlist/location changes must not
    // rebuild Home. Header/floating buttons select their own slices.
    final department = ref.watch(shopProvider.select((s) => s.department));
    final productsAsync = ref.watch(productsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final bannersAsync = ref.watch(bannersProvider);
    final desktop = MediaQuery.sizeOf(context).width >= 900;

    // Soft gradient background (static decoration, no custom paint —
    // that caused black tiles on the owner's phone). Header is an
    // OVERLAY (audit P0-5): it slides/fades with transform+opacity
    // above the scroll viewport; its height never animates, so the
    // scroll area never relayouts during scroll. A fixed 112px spacer (matches overlay)
    // sliver reserves its space at the top of the list.
    // ASOS-flat: solid white page, no gradient (the old grey gradient
    // seamed against the header overlay and muddied white cards).
    // Kids magic: whole page colour washes in smoothly when Kids
    // is selected (and back to white for Men/Women).
    return AnimatedContainer(
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
      decoration: BoxDecoration(color: deptBackground(department)),
      child: Stack(
        children: [
          Positioned.fill(
            child: RefreshIndicator(
              color: AppColors.charcoal,
              onRefresh: () async {
                ref.invalidate(productsProvider);
                ref.invalidate(categoriesProvider);
                ref.invalidate(bannersProvider);
                await ref.read(productsProvider.future);
              },
              child: CustomScrollView(
                controller: _scroll,
                // Smaller cache window: fewer off-screen sections built.
                scrollCacheExtent: const ScrollCacheExtent.pixels(320),
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  if (!desktop)
                    const SliverToBoxAdapter(child: SizedBox(height: 124)),
                  const SliverToBoxAdapter(child: _AnnouncementStrip()),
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
                          _SearchBar(department: department),
                          const SizedBox(height: 12),
                          _DepartmentSelector(
                            selected: department,
                            onChanged: (d) => ref
                                .read(shopProvider.notifier)
                                .setDepartment(d),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // One sliver per section (audit P0-1): sections below
                  // the cache window are not built until scrolled near.
                  ..._departmentSlivers(
                    context,
                    department: department,
                    productsAsync: productsAsync,
                    categoriesAsync: categoriesAsync,
                    bannersAsync: bannersAsync,
                    onRetry: () {
                      ref.invalidate(productsProvider);
                      ref.invalidate(categoriesProvider);
                      ref.invalidate(bannersProvider);
                    },
                  ),
                  const _RecentlyViewedSliver(),
                  const SliverToBoxAdapter(child: _HomeFooter()),
                  const SliverToBoxAdapter(child: SizedBox(height: 150)),
                ],
              ),
            ),
          ),
          if (!desktop)
            Positioned(
              // Full-bleed: the old 8px inset made a white rectangle
              // slide over the search bar while scrolling (owner).
              top: 0,
              left: 0,
              right: 0,
              height: 124,
              child: ValueListenableBuilder<bool>(
                valueListenable: _collapsed,
                builder: (context, collapsed, _) => IgnorePointer(
                  ignoring: collapsed,
                  child: AnimatedSlide(
                    duration: AppMotion.normal,
                    curve: AppMotion.easeOut,
                    offset: collapsed ? const Offset(0, -1.05) : Offset.zero,
                    child: AnimatedOpacity(
                      duration: AppMotion.normal,
                      opacity: collapsed ? 0 : 1,
                      child: RepaintBoundary(
                        child: DecoratedBox(
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            border: Border(
                              bottom: BorderSide(color: AppColors.border),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                            child: const _MobileHeader(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Floating round buttons appear when the header collapses.
          if (!desktop)
            Positioned(
              top: 10,
              left: 14,
              right: 14,
              child: ValueListenableBuilder<bool>(
                valueListenable: _collapsed,
                builder: (context, collapsed, _) =>
                    _FloatingButtons(collapsed: collapsed),
              ),
            ),
        ],
      ),
    );
  }
}

/// Floating menu/offers/bag buttons shown after scrolling. Selects only
/// cartCount (audit P0-4) so bag changes rebuild just this row.
class _FloatingButtons extends ConsumerWidget {
  const _FloatingButtons({required this.collapsed});
  final bool collapsed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(shopProvider.select((s) => s.cartCount));
    return AnimatedSlide(
      duration: AppMotion.normal,
      curve: AppMotion.easeOut,
      offset: collapsed ? Offset.zero : const Offset(0, -1.6),
      child: AnimatedOpacity(
        duration: AppMotion.normal,
        opacity: collapsed ? 1 : 0,
        child: IgnorePointer(
          ignoring: !collapsed,
          // Owner: no header bar on scroll, only floating buttons.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            child: Row(
              children: [
                // Honest chrome (audit P1-7): this goes to Profile, so
                // it shows a profile icon, not a hamburger with no drawer.
                _RoundButton(
                  icon: Icons.person_outline,
                  onTap: () => context.go('/profile'),
                ),
                const Spacer(),
                // Offers, not notifications: tag icon, no fake red dot.
                _RoundButton(
                  icon: Icons.local_offer_outlined,
                  onTap: () => _MobileHeader.showOffers(context),
                ),
                const SizedBox(width: 10),
                _RoundButton(
                  icon: Icons.shopping_bag_outlined,
                  badge: cartCount,
                  onTap: () => context.go('/cart'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Small floating round button shown after scrolling.
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap, this.badge = 0});
  final IconData icon;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26111111),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 23, color: AppColors.charcoal),
            if (badge > 0)
              Positioned(
                right: 4,
                top: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.charcoal,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$badge',
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MobileHeader extends ConsumerWidget {
  const _MobileHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Only location + bag badge (audit P0-4).
    final (location, cartCount, cartPulse) = ref.watch(
      shopProvider.select((s) => (s.location, s.cartCount, s.cartPulse)),
    );
    return Column(
      children: [
        // Logo optically centred: Stack centres it on the screen, not
        // in the leftover space between 1 left + 2 right icons.
        Stack(
          alignment: Alignment.center,
          children: [
            const ShopLogo(fontSize: 28, showTagline: true),
            Row(
              children: [
                IconButton(
                  tooltip: 'Profile',
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  onPressed: () => context.go('/profile'),
                  icon: const Icon(Icons.person_outline, size: 26),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Offers',
                  constraints: const BoxConstraints(
                    minWidth: 44,
                    minHeight: 44,
                  ),
                  onPressed: () => _MobileHeader.showOffers(context),
                  icon: const Icon(Icons.local_offer_outlined, size: 27),
                ),
                CartIconButton(
                  count: cartCount,
                  pulse: cartPulse,
                  flyTarget: true,
                  onTap: () => context.go('/cart'),
                ),
              ],
            ),
          ],
        ),
        InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () => _pickLocation(context, ref, location),
          child: Container(
            // 44dp touch target (audit P1-3; was ~25dp tall).
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 18,
                  color: AppColors.charcoal,
                ),
                const SizedBox(width: 4),
                const Text(
                  'Deliver to',
                  style: TextStyle(fontSize: 13.5, color: AppColors.warmGrey),
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _pickLocation(BuildContext context, WidgetRef ref, String location) {
    const cities = [
      'Firozpur, Punjab',
      'Ludhiana, Punjab',
      'Bathinda, Punjab',
      'Amritsar, Punjab',
      'Chandigarh',
      'Delhi',
    ];
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Delivery location',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              for (final city in cities)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.charcoal,
                  ),
                  title: Text(city),
                  trailing: location == city
                      ? const Icon(Icons.check_circle, color: AppColors.success)
                      : null,
                  onTap: () {
                    ref.read(shopProvider.notifier).setLocation(city);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  static void showOffers(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      // Live coupons (night plan P1-9): a coupon the admin creates must
      // appear here, not only the two seed codes hard-coded before.
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final coupons = ref.watch(couponsProvider).value ?? const [];
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Offers for you',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (coupons.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Text(
                          'No coupon codes right now. Check back soon.',
                          style: TextStyle(color: AppColors.warmGrey),
                        ),
                      ),
                    for (final coupon in coupons)
                      _OfferTile(code: coupon.code, text: coupon.description),
                    const _OfferTile(
                      code: 'FREE DELIVERY',
                      text: 'On all orders above ₹999',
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

class _OfferTile extends StatelessWidget {
  const _OfferTile({required this.code, required this.text});
  final String code;
  final String text;

  @override
  Widget build(BuildContext context) {
    // Tappable (audit P1-7): coupon codes copy to clipboard; the
    // free-delivery tile explains it applies automatically.
    final isCode = code.contains(RegExp(r'\d'));
    return Pressable(
      semanticLabel: isCode ? 'Copy coupon code $code' : code,
      onTap: () async {
        if (isCode) {
          await Clipboard.setData(ClipboardData(text: code));
          if (context.mounted) {
            showShopToast(context, 'Code $code copied');
          }
        } else {
          showShopToast(
            context,
            'Free delivery applies automatically above ₹999',
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_offer_outlined, color: AppColors.charcoal),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    code,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  Text(text, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            if (isCode)
              const Icon(
                Icons.copy_outlined,
                size: 18,
                color: AppColors.warmGrey,
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.department});
  final Department department;

  @override
  Widget build(BuildContext context) {
    // Department-scoped search says so (audit P1-7): placeholder names
    // this department's goods, no "makeup" in Men/Kids, no truncation.
    final hint = switch (department) {
      Department.men => 'Search shirts, jeans…',
      Department.women => 'Search kurtis, sarees…',
      Department.kids => 'Search dresses, sets, age 6-7Y…',
    };
    return Row(
      children: [
        Expanded(
          child: Pressable(
            semanticLabel: 'Search in ${department.label}',
            onTap: () =>
                context.push('/shop/${department.name}/all?focusSearch=1'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeInOutCubic,
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: deptSurface(department),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppColors.charcoal, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.warmGrey,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Honest icon (audit P1-7): this opens the full listing
        // (filters live there); a tune icon promised filters open
        // immediately, which they don't.
        Pressable(
          semanticLabel: 'Browse all ${department.label}',
          onTap: () => context.push('/shop/${department.name}/all'),
          child: Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.charcoal,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: const Icon(Icons.grid_view_rounded, color: AppColors.white),
          ),
        ),
      ],
    );
  }
}

class _DepartmentSelector extends StatelessWidget {
  const _DepartmentSelector({required this.selected, required this.onChanged});
  final Department selected;
  final ValueChanged<Department> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final department in Department.values) ...[
          Expanded(
            child: Builder(
              builder: (pillContext) => Pressable(
                onTap: () {
                  // Circular magic: colour wave expands from the
                  // tapped pill in every direction.
                  final box = pillContext.findRenderObject() as RenderBox?;
                  // Magic wave only for Kids (owner).
                  if (department == Department.kids &&
                      box != null &&
                      box.hasSize) {
                    _colourWave(
                      pillContext,
                      box.localToGlobal(box.size.center(Offset.zero)),
                      true,
                    );
                  }
                  onChanged(department);
                },
                child: _DepartmentPill(
                  selected: selected == department,
                  label: department.label,
                  department: department,
                ),
              ),
            ),
          ),
          if (department != Department.values.last) const SizedBox(width: 10),
        ],
      ],
    );
  }
}

/// Department pill: flat ASOS-style, text only. (The old icons were
/// person avatars, not garments, and clay/gradient texture fought the
/// white/grey/black direction.)
class _DepartmentPill extends StatelessWidget {
  const _DepartmentPill({
    required this.selected,
    required this.label,
    required this.department,
  });
  final bool selected;
  final String label;
  final Department department;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.normal,
      curve: AppMotion.easeOut,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected
            ? (department == Department.kids
                  ? const Color(0xFF7FB3E8)
                  : AppColors.charcoal)
            : deptSurface(department),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: selected ? AppColors.white : AppColors.charcoal,
        ),
      ),
    );
  }
}

/// Home sections as separate slivers (audit P0-1). Widget objects for
/// every section are cheap to create; the viewport only builds the
/// slivers inside its cache window, so rails below the fold cost
/// nothing on first frame and recycle on scroll.
List<Widget> _departmentSlivers(
  BuildContext context, {
  required Department department,
  required AsyncValue<List<Product>> productsAsync,
  required AsyncValue<List<Category>> categoriesAsync,
  required AsyncValue<List<BannerItem>> bannersAsync,
  required VoidCallback onRetry,
}) {
  return productsAsync.when(
    loading: () => const [SliverToBoxAdapter(child: _HomeSkeleton())],
    error: (error, _) => [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              const EmptyState(
                icon: Icons.cloud_off_outlined,
                title: 'Could not load the store',
                message: 'Check your connection and try again.',
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onRetry,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.charcoal,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size(140, 48),
                ),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    ],
    data: (allProducts) {
      // Hidden categories take their products off home too (P1-7).
      final hiddenCategoryIds = {
        for (final c in categoriesAsync.value ?? const <Category>[])
          if (!c.isActive) c.id,
      };
      final products = allProducts
          .where(
            (p) =>
                p.department == department &&
                p.isActive &&
                !hiddenCategoryIds.contains(p.categoryId),
          )
          .toList();
      final categories =
          (categoriesAsync.value ?? const <Category>[])
              .where(
                (c) =>
                    c.department == department &&
                    c.isActive &&
                    products.any((p) => p.categoryId == c.id),
              )
              .toList()
            // Owner order: Shirts, Jackets, Lowers, Jeans.
            ..sort((a, b) {
              const order = {
                'shirts': 0,
                'jackets': 1,
                'lowers': 2,
                'jeans': 3,
              };
              return (order[a.slug] ?? 9).compareTo(order[b.slug] ?? 9);
            });
      final banner = (bannersAsync.value ?? const <BannerItem>[])
          .where((b) => b.department == department)
          .firstOrNull;

      // Each product appears in ONE rail only (audit P0-2): first
      // matching rail wins, so home renders ~8 cards, not 19-21.
      final used = <String>{};
      List<Product> pick(bool Function(Product) test) {
        final out = <Product>[];
        for (final p in products) {
          if (test(p) && used.add(p.id)) out.add(p);
        }
        return out;
      }

      final newArrivals = pick((p) => p.isNew || p.isFeatured);
      final trending = pick((p) => p.isTrending);
      final bestSellers = pick((p) => p.isBestSeller);
      final deals = pick((p) => p.discountPercent > 0)
        ..sort((a, b) => b.discountPercent.compareTo(a.discountPercent));

      Widget rail(
        String key,
        String title,
        String? subtitle,
        List<Product> items,
        String heroSuffix,
        String route,
      ) => SliverToBoxAdapter(
        key: ValueKey('home-$key-${department.name}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HomeSectionHeader(
              title: title,
              subtitle: subtitle,
              onViewAll: () => context.push(route),
            ),
            ProductRail(products: items, heroSuffix: heroSuffix),
          ],
        ),
      );

      return [
        if (categories.isNotEmpty)
          SliverToBoxAdapter(
            key: ValueKey('home-categories-${department.name}'),
            child: _BentoCategoryGrid(
              department: department,
              categories: categories,
              products: products,
            ),
          ),
        if (banner != null)
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        if (banner != null)
          SliverToBoxAdapter(
            key: ValueKey('home-banner-${department.name}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: _PromoBanner(banner: banner),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverToBoxAdapter(child: _TrustStrip(department: department)),
        SliverToBoxAdapter(
          key: ValueKey('home-occasion-${department.name}'),
          child: _OccasionStrip(department: department),
        ),
        if (newArrivals.isNotEmpty)
          rail(
            'new',
            'New Arrivals',
            null,
            newArrivals,
            '-new',
            '/shop/${department.name}/all',
          ),
        if (trending.isNotEmpty)
          rail(
            'trending',
            'Trending now',
            'Loved by shoppers this week',
            trending,
            '-trend',
            '/shop/${department.name}/all',
          ),
        if (bestSellers.isNotEmpty)
          rail(
            'best',
            'Best sellers',
            null,
            bestSellers,
            '-best',
            '/shop/${department.name}/all',
          ),
        if (deals.isNotEmpty)
          rail(
            'deals',
            'Deals worth grabbing',
            'Biggest discounts in ${department.label}',
            deals,
            '-deals',
            '/shop/${department.name}/all?deals=1',
          ),
      ];
    },
  );
}

/// Recently-viewed rail in its own sliver + consumer (audit P0-4):
/// markViewed on a card tap rebuilds only this sliver, not all Home.
class _RecentlyViewedSliver extends ConsumerWidget {
  const _RecentlyViewedSliver();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recentlyViewed = ref.watch(
      shopProvider.select((s) => s.recentlyViewed),
    );
    if (recentlyViewed.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    final allProducts = ref.watch(productsProvider).value ?? const <Product>[];
    final recent = [
      for (final id in recentlyViewed) ...allProducts.where((p) => p.id == id),
    ];
    if (recent.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverToBoxAdapter(
      key: const ValueKey('home-recent'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _HomeSectionHeader(title: 'Recently viewed'),
          ProductRail(products: recent, heroSuffix: '-recent'),
        ],
      ),
    );
  }
}

/// Occasion shopping cards so the home feels full and useful.
class _OccasionStrip extends StatelessWidget {
  const _OccasionStrip({required this.department});
  final Department department;

  @override
  Widget build(BuildContext context) {
    final items = switch (department) {
      Department.men => const [
        ('Winter Layers', 'jackets', Color(0xFF6B6B6B)),
        ('Festive Kurtas', 'traditional', Color(0xFF222222)),
        ('Everyday Tees', 't-shirts', Color(0xFF8A8A8A)),
        ('Denim Days', 'jeans', Color(0xFF000000)),
      ],
      Department.women => const [
        ('Festive Edit', 'kurtis', Color(0xFF222222)),
        ('Saree Stories', 'sarees', Color(0xFF6B6B6B)),
        ('Hoodie Days', 'hoodies', Color(0xFF8A8A8A)),
        ('Dress Up', 'dresses', Color(0xFF000000)),
      ],
      Department.kids => const [
        ('Cosy Hoodies', 'hoodies', Color(0xFF6B6B6B)),
        ('Play Sets', 'sets', Color(0xFF222222)),
        ('Festive Dresses', 'dresses', Color(0xFF8A8A8A)),
        ('All Kids', 'all', Color(0xFF000000)),
      ],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HomeSectionHeader(
          title: 'Shop by occasion',
          onViewAll: () => context.push('/shop/${department.name}/all'),
        ),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            scrollCacheExtent: const ScrollCacheExtent.pixels(180),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return Pressable(
                onTap: () =>
                    context.push('/shop/${department.name}/${item.$2}'),
                child: Container(
                  width: 156,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: const Color(0xFFE7E7E7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ClothingIcon(kind: item.$2, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        item.$1,
                        style: const TextStyle(
                          color: AppColors.charcoal,
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.banner});
  final BannerItem banner;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Pressable(
      semanticLabel: banner.title,
      onTap: () => context.push(
        '/shop/${banner.department.name}/${banner.categorySlug}',
      ),
      child: Container(
        height: wide ? 340 : 236,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ShopImage(
              // Rack hero: apniyan shirts + jackets (owner order).
              source: banner.department == Department.men
                  ? 'https://tuczrxaxrnmqfxsvfhuw.supabase.co/storage/v1/object/public/product-images/hero/rack.jpg'
                  : banner.imageAsset,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.white.withValues(alpha: 0.94),
                    AppColors.white.withValues(alpha: 0.78),
                    AppColors.white.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(wide ? 30 : 20),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      banner.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: AppColors.charcoal,
                        fontSize: wide ? 48 : 30,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      banner.subtitle,
                      style: const TextStyle(
                        color: AppColors.warmGrey,
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.charcoal,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Shop Now',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.white,
                            ),
                          ),
                          SizedBox(width: 7),
                          Icon(
                            Icons.arrow_forward,
                            size: 17,
                            color: AppColors.white,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bento category grid (Bluorng-inspired, Manjit style): one large
/// garment tile, two stacked, three across the bottom. Static layout,
/// no marquee/blur — scroll cost is six images, same as the old rail.
class _BentoCategoryGrid extends StatelessWidget {
  const _BentoCategoryGrid({
    required this.department,
    required this.categories,
    required this.products,
  });
  final Department department;
  final List<Category> categories;
  final List<Product> products;

  // Category's own garment photo (v2 set); product photo as fallback.
  String? _imageFor(Category c) => c.imageAsset.isNotEmpty
      ? c.imageAsset
      : products.where((p) => p.categoryId == c.id).firstOrNull?.imageAsset;

  @override
  Widget build(BuildContext context) {
    final shown = categories.take(5).toList();
    Widget tile(int index, double height) {
      if (index > shown.length) return SizedBox(height: height);
      final isMore = index == shown.length;
      final category = isMore ? null : shown[index];
      final image = category == null ? null : _imageFor(category);
      return Pressable(
        semanticLabel: isMore ? 'More categories' : category!.name,
        onTap: () => context.push(
          isMore
              ? '/shop/${department.name}/all'
              : '/shop/${department.name}/${category!.slug}',
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
          height: height,
          decoration: BoxDecoration(
            color: deptSurface(department),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: const Color(0xFFE7E7E7)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: image != null
                    ? ShopImage(source: image)
                    : Center(
                        child: ClothingIcon(
                          kind: isMore ? 'more' : category!.slug,
                          size: 44,
                        ),
                      ),
              ),
              Container(
                height: 38,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                color: AppColors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isMore
                            ? 'More'
                            : '${category!.name} · ${products.where((p) => p.categoryId == category.id).length}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ),
                    const Icon(Icons.arrow_forward, size: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HomeSectionHeader(
          title: 'Shop by category',
          onViewAll: () => context.push('/shop/${department.name}/all'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: tile(0, 292)),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        tile(1, 140),
                        const SizedBox(height: 12),
                        tile(2, 140),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: tile(3, 104)),
                  const SizedBox(width: 12),
                  Expanded(child: tile(4, 104)),
                  const SizedBox(width: 12),
                  Expanded(child: tile(5, 104)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrustStrip extends StatelessWidget {
  const _TrustStrip({required this.department});
  final Department department;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.local_shipping_outlined, 'Free ship\n₹999+'),
      (Icons.assignment_return_outlined, 'Quality\nChecked'),
      (Icons.payments_outlined, 'Cash on\nDelivery'),
      // Help uses a painted '?' badge below, NOT an icon-font glyph:
      // the glyph exists in the subset font and renders in local
      // builds, so the phone-blank was a stale cached subset font
      // mismatching new JS codepoints. A painted badge cannot blank.
      (null, 'Help\nSupport'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: deptSurface(department),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: InkWell(
                  // Help Support opens the help sheet (retest2 FAIL:
                  // it looked tappable but did nothing).
                  onTap: item.$1 == null ? () => _showHelpSheet(context) : null,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Column(
                    children: [
                      if (item.$1 != null)
                        Icon(item.$1, color: AppColors.charcoal, size: 22)
                      else
                        const _HelpBadge(),
                      const SizedBox(height: 5),
                      Text(
                        item.$2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11.5,
                          height: 1.25,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

void _showHelpSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          0,
          AppSpacing.page,
          AppSpacing.page,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Help & support',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            for (final (icon, title, text) in const [
              (
                Icons.local_shipping_outlined,
                'Delivery',
                'Demo checkout only right now. Planned: standard delivery '
                    'in 2–4 days, free above ₹999, express at checkout.',
              ),
              (
                Icons.assignment_return_outlined,
                'Returns & exchange',
                'Planned at launch: 7-day exchange for size or colour. '
                    'Not a live policy yet.',
              ),
              (
                Icons.straighten_outlined,
                'Sizing',
                'Between sizes? Size up for hoodies and jackets. Kids '
                    'sizes are by age (4-5Y to 10-11Y).',
              ),
              (
                Icons.payments_outlined,
                'Payments',
                'Demo checkout: Cash on Delivery sample orders only. '
                    'UPI/cards arrive with the payment gateway.',
              ),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: AppColors.charcoal, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            text,
                            style: const TextStyle(
                              color: AppColors.warmGrey,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    // Mirrors the real home layout (category tiles -> banner -> trust
    // strip -> product rail) so loading doesn't jump when data lands.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        20,
        AppSpacing.page,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: SizedBox(
              width: 160,
              child: LinearProgressIndicator(minHeight: 2),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Loading your store…',
              style: TextStyle(
                color: AppColors.warmGrey,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SkeletonBox(height: 24, width: 180),
          const SizedBox(height: 16),
          const SkeletonBox(height: 408, radius: AppRadius.md),
          const SizedBox(height: 20),
          const SkeletonBox(height: 236, radius: AppRadius.lg),
          const SizedBox(height: 16),
          const SkeletonBox(height: 72, radius: AppRadius.md),
          const SizedBox(height: 32),
          const SkeletonBox(height: 24, width: 160),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 0; i < 2; i++) ...[
                const Expanded(
                  child: SkeletonBox(height: 348, radius: AppRadius.md),
                ),
                if (i < 1) const SizedBox(width: 14),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Painted help badge: black ring + '?' text. No icon-font glyph, so
/// it renders even when a phone serves a stale cached icon subset.
class _HelpBadge extends StatelessWidget {
  const _HelpBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.charcoal, width: 2),
      ),
      child: const Text(
        '?',
        style: TextStyle(
          fontSize: 13,
          height: 1,
          fontWeight: FontWeight.w800,
          color: AppColors.charcoal,
        ),
      ),
    );
  }
}

/// Static announcement strip (no marquee — FPS rule). Black pill bar
/// under the header with the store's real promises only.
class _AnnouncementStrip extends StatelessWidget {
  const _AnnouncementStrip();

  @override
  Widget build(BuildContext context) {
    // Full-bleed static black strip (no marquee — FPS rule).
    return Container(
      height: 38,
      width: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      color: AppColors.charcoal,
      child: const Text(
        'Free delivery above ₹999  •  Cash on Delivery',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: AppColors.white,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

/// Section header: bold title left, "View all" pill right
/// (Bluorng-style, white/grey/black).
class _HomeSectionHeader extends StatelessWidget {
  const _HomeSectionHeader({
    required this.title,
    this.subtitle,
    this.onViewAll,
  });
  final String title;
  final String? subtitle;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        28,
        AppSpacing.page,
        14,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: AppColors.charcoal,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.warmGrey,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onViewAll != null)
            Pressable(
              semanticLabel: 'View all $title',
              onTap: onViewAll!,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: const Color(0xFFC9C9C9)),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View all',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      size: 15,
                      color: AppColors.charcoal,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Home footer above the rotating bag: newsletter pill, link groups,
/// social pills. Links go to real in-app routes; social/newsletter
/// say honestly that they are coming soon / saved for launch.
class _HomeFooter extends StatefulWidget {
  const _HomeFooter();

  @override
  State<_HomeFooter> createState() => _HomeFooterState();
}

class _HomeFooterState extends State<_HomeFooter> {
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _join() {
    final value = _email.text.trim();
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    if (!valid) {
      showShopToast(context, 'Enter a valid email address');
      return;
    }
    _email.clear();
    showShopToast(context, 'Saved — launch offers will come to your inbox');
  }

  @override
  Widget build(BuildContext context) {
    Widget link(String label, String route) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        semanticLabel: label,
        onTap: () => context.go(route),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: AppColors.charcoal,
          ),
        ),
      ),
    );
    Widget group(String title, List<Widget> links) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 12),
          ...links,
        ],
      ),
    );
    Widget social(String initials, String name) => Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Pressable(
        semanticLabel: 'Manjit Collections on $name',
        onTap: () =>
            showShopToast(context, 'Manjit Collections on $name — coming soon'),
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
          ),
          child: Text(
            initials,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.charcoal,
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        36,
        AppSpacing.page,
        0,
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: deptSurface(Department.men),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Get offers first',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'New drops and sale alerts, no spam.',
              style: TextStyle(fontSize: 13, color: AppColors.warmGrey),
            ),
            const SizedBox(height: 14),
            Container(
              height: 52,
              padding: const EdgeInsets.fromLTRB(18, 4, 4, 4),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _join(),
                      decoration: const InputDecoration(
                        hintText: 'Your email address',
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                  FilledButton(
                    onPressed: _join,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.charcoal,
                      foregroundColor: AppColors.white,
                      minimumSize: const Size(76, 44),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Join',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                group('SHOP', [
                  link('Men', '/shop/men/all'),
                  link('Women', '/shop/women/all'),
                  link('Kids', '/shop/kids/all'),
                  link('All products', '/shop'),
                ]),
                group('HELP', [
                  link('My orders', '/orders'),
                  link('Wishlist', '/wishlist'),
                  link('My bag', '/cart'),
                  link('Profile', '/profile'),
                ]),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                social('IG', 'Instagram'),
                social('FB', 'Facebook'),
                social('YT', 'YouTube'),
                social('WA', 'WhatsApp'),
              ],
            ),
            const SizedBox(height: 28),
            const Center(child: ShopLogo(fontSize: 32, showTagline: true)),
            const SizedBox(height: 8),
            const Center(
              child: Text(
                '© Manjit Collections',
                style: TextStyle(color: AppColors.warmGrey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mesmerizing circular colour wave from the department pill:
/// pastel for Kids, white wash back for Men/Women.
void _colourWave(BuildContext context, Offset center, bool kids) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) =>
        _ColourWave(center: center, kids: kids, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _ColourWave extends StatefulWidget {
  const _ColourWave({
    required this.center,
    required this.kids,
    required this.onDone,
  });
  final Offset center;
  final bool kids;
  final VoidCallback onDone;

  @override
  State<_ColourWave> createState() => _ColourWaveState();
}

class _ColourWaveState extends State<_ColourWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward().whenComplete(widget.onDone);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxR = size.longestSide * 1.2;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeInOutCubic.transform(_c.value);
          final fade = _c.value < 0.7
              ? 1.0
              : 1 - ((_c.value - 0.7) / 0.3).clamp(0.0, 1.0);
          return CustomPaint(
            size: size,
            painter: _WavePainter(
              center: widget.center,
              radius: maxR * t,
              kids: widget.kids,
              alpha: 0.55 * fade,
            ),
          );
        },
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({
    required this.center,
    required this.radius,
    required this.kids,
    required this.alpha,
  });
  final Offset center;
  final double radius;
  final bool kids;
  final double alpha;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = kids
        ? [
            const Color(0xFFBFE0FF),
            const Color(0xFFFFE3EC),
            const Color(0xFFFFF3C9),
          ]
        : [
            const Color(0xFFFFFFFF),
            const Color(0xFFF1F1F1),
            const Color(0xFFFFFFFF),
          ];
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [for (final c in colors) c.withValues(alpha: alpha)],
        stops: const [0, 0.65, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
    // Bright leading edge so the wavefront reads as it travels.
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = (kids ? const Color(0xFF7FB3E8) : AppColors.charcoal)
            .withValues(alpha: alpha * 0.9),
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.radius != radius || old.alpha != alpha;
}
