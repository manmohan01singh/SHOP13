import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/aurora.dart';
import '../../core/widgets/clothing_icons.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/fly_to_cart.dart';
import '../../core/widgets/product_card.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final collapsed = _scroll.offset > 110;
      if (collapsed != _collapsed) {
        setState(() => _collapsed = collapsed);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(shopProvider);
    final productsAsync = ref.watch(productsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final bannersAsync = ref.watch(bannersProvider);
    final desktop = MediaQuery.sizeOf(context).width >= 900;

    // Soft gradient background (static decoration, no custom paint —
    // that caused black tiles on the owner's phone). Header has no
    // bar/card like the reference; on scroll it collapses away and
    // only small round buttons float at the top.
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE9D2), Color(0xFFFFF3E6), Color(0xFFFFF8F1)],
          stops: [0.0, 0.35, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: AppMotion.normal,
                curve: AppMotion.easeOut,
                height: desktop || _collapsed ? 0 : 104,
                clipBehavior: Clip.hardEdge,
                decoration: const BoxDecoration(),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                  child: _MobileHeader(shop: shop),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: AppColors.terracotta,
                  onRefresh: () async {
                    ref.invalidate(productsProvider);
                    ref.invalidate(categoriesProvider);
                    ref.invalidate(bannersProvider);
                    await ref.read(productsProvider.future);
                  },
                  child: CustomScrollView(
                    controller: _scroll,
                    physics: const AlwaysScrollableScrollPhysics(),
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
                              _SearchBar(department: shop.department),
                              const SizedBox(height: AppSpacing.md),
                              _DepartmentSelector(
                                selected: shop.department,
                                onChanged: (d) => ref
                                    .read(shopProvider.notifier)
                                    .setDepartment(d),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: AnimatedSwitcher(
                          duration: AppMotion.normal,
                          switchInCurve: AppMotion.easeOut,
                          switchOutCurve: AppMotion.easeInOut,
                          child: KeyedSubtree(
                            key: ValueKey(shop.department),
                            child: _DepartmentContent(
                              department: shop.department,
                              productsAsync: productsAsync,
                              categoriesAsync: categoriesAsync,
                              bannersAsync: bannersAsync,
                              recentlyViewed: shop.recentlyViewed,
                            ),
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: AppSpacing.xxl),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          // Floating round buttons appear when the header collapses.
          if (!desktop)
            Positioned(
              top: 10,
              left: 14,
              right: 14,
              child: AnimatedSlide(
                duration: AppMotion.normal,
                curve: AppMotion.easeOut,
                offset: _collapsed ? Offset.zero : const Offset(0, -1.6),
                child: AnimatedOpacity(
                  duration: AppMotion.normal,
                  opacity: _collapsed ? 1 : 0,
                  child: IgnorePointer(
                    ignoring: !_collapsed,
                    child: Row(
                      children: [
                        _RoundButton(
                          icon: Icons.menu,
                          onTap: () => context.go('/profile'),
                        ),
                        const Spacer(),
                        _RoundButton(
                          icon: Icons.notifications_none_outlined,
                          dot: true,
                          onTap: () => _MobileHeader.showOffers(context),
                        ),
                        const SizedBox(width: 10),
                        _RoundButton(
                          icon: Icons.shopping_bag_outlined,
                          badge: shop.cartCount,
                          onTap: () => context.go('/cart'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Small floating round button shown after scrolling.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.onTap,
    this.dot = false,
    this.badge = 0,
  });
  final IconData icon;
  final VoidCallback onTap;
  final bool dot;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2A8A5A3B),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 23, color: AppColors.charcoal),
            if (dot)
              Positioned(
                right: 11,
                top: 10,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.terracotta,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            if (badge > 0)
              Positioned(
                right: 4,
                top: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: AppColors.terracotta,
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
  const _MobileHeader({required this.shop});
  final ShopState shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Menu',
              onPressed: () => context.go('/profile'),
              icon: const Icon(Icons.menu, size: 27),
            ),
            const Expanded(
              child: Center(child: ShopLogo(fontSize: 24, showTagline: true)),
            ),
            Stack(
              children: [
                IconButton(
                  tooltip: 'Offers',
                  onPressed: () => _MobileHeader.showOffers(context),
                  icon: const Icon(Icons.notifications_none_outlined, size: 27),
                ),
                Positioned(
                  right: 10,
                  top: 9,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: AppColors.terracotta,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            CartIconButton(
              count: shop.cartCount,
              pulse: shop.cartPulse,
              onTap: () => context.go('/cart'),
            ),
          ],
        ),
        const SizedBox(height: 2),
        InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () => _pickLocation(context, ref),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  size: 17,
                  color: AppColors.terracotta,
                ),
                const SizedBox(width: 5),
                const Text(
                  'Deliver to',
                  style: TextStyle(fontSize: 13.5, color: Color(0xFF5C534C)),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color: AppColors.terracotta,
                ),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    shop.location,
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

  void _pickLocation(BuildContext context, WidgetRef ref) {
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
                    color: AppColors.terracotta,
                  ),
                  title: Text(city),
                  trailing: shop.location == city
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
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Offers for you',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              const _OfferTile(
                code: 'WELCOME10',
                text: '10% off up to ₹300 on orders above ₹999',
              ),
              const _OfferTile(
                code: 'FESTIVE15',
                text: '15% off up to ₹600 on orders above ₹1,999',
              ),
              const _OfferTile(
                code: 'FREE DELIVERY',
                text: 'On all orders above ₹999',
              ),
            ],
          ),
        ),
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
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_offer_outlined, color: AppColors.terracotta),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(code, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(text, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.department});
  final Department department;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Pressable(
            semanticLabel: 'Search products',
            onTap: () =>
                context.push('/shop/${department.name}/all?focusSearch=1'),
            child: Container(
              height: 54,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: AppColors.charcoal, size: 24),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Search for clothes, makeup, accessories...',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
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
        const SizedBox(width: 10),
        Pressable(
          semanticLabel: 'Filters',
          onTap: () => context.push('/shop/${department.name}/all'),
          child: Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.card,
            ),
            child: const Icon(Icons.tune, color: AppColors.charcoal),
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

  static const _icons = {
    Department.men: 'men',
    Department.women: 'women',
    Department.kids: 'kids',
  };

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final department in Department.values) ...[
          Expanded(
            child: Pressable(
              onTap: () => onChanged(department),
              child: _GradientPill(
                selected: selected == department,
                iconKind: _icons[department]!,
                label: department.label,
                clay: department == Department.kids,
              ),
            ),
          ),
          if (department != Department.values.last) const SizedBox(width: 10),
        ],
      ],
    );
  }
}

/// Department pill with a hand-drawn icon and subtle texture.
/// Kids = claymorphism (puffy, soft inner light, big soft shadow).
/// Men/Women = classy (flat, fine border, quiet shadow).
class _GradientPill extends StatelessWidget {
  const _GradientPill({
    required this.selected,
    required this.iconKind,
    required this.label,
    required this.clay,
  });
  final bool selected;
  final String iconKind;
  final String label;
  final bool clay;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? AppColors.white : AppColors.charcoal;
    return AnimatedContainer(
      duration: AppMotion.normal,
      curve: AppMotion.easeOut,
      height: 54,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: selected
              ? (clay
                    ? const [
                        Color(0xFFFFB877),
                        Color(0xFFF28C4B),
                        Color(0xFFE2703A),
                      ]
                    : const [Color(0xFFF6A15C), Color(0xFFE2703A)])
              : (clay
                    ? const [
                        Color(0xFFFFFFFF),
                        Color(0xFFFFEFE0),
                        Color(0xFFFBE0C4),
                      ]
                    : const [Color(0xFFFFFFFF), Color(0xFFFFF6EC)]),
        ),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: selected
              ? Colors.transparent
              : (clay ? const Color(0xFFF6DFC6) : AppColors.border),
          width: clay ? 1.6 : 1,
        ),
        boxShadow: clay
            ? [
                BoxShadow(
                  color: selected
                      ? const Color(0x59E2703A)
                      : const Color(0x2AF2A477),
                  blurRadius: 20,
                  offset: const Offset(0, 9),
                ),
                const BoxShadow(
                  color: Color(0xCCFFFFFF),
                  blurRadius: 8,
                  offset: Offset(-3, -3),
                ),
              ]
            : (selected
                  ? const [
                      BoxShadow(
                        color: Color(0x40E2703A),
                        blurRadius: 14,
                        offset: Offset(0, 6),
                      ),
                    ]
                  : AppShadows.card),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Fine woven texture: faint diagonal threads.
          Positioned.fill(
            child: CustomPaint(
              painter: _TexturePainter(
                color: selected
                    ? Colors.white.withValues(alpha: 0.10)
                    : AppColors.softOrange.withValues(alpha: 0.12),
              ),
            ),
          ),
          if (clay)
            Positioned(
              left: 12,
              right: 12,
              top: 4,
              height: 18,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.55),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClothingIcon(
                    kind: iconKind,
                    size: 26,
                    color: selected
                        ? AppColors.white
                        : AppColors.terracottaDark,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                      color: fg,
                    ),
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

/// Subtle diagonal weave texture for buttons.
class _TexturePainter extends CustomPainter {
  const _TexturePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = -size.height; x < size.width; x += 7) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_TexturePainter old) => old.color != color;
}

class _DepartmentContent extends StatelessWidget {
  const _DepartmentContent({
    required this.department,
    required this.productsAsync,
    required this.categoriesAsync,
    required this.bannersAsync,
    required this.recentlyViewed,
  });

  final Department department;
  final AsyncValue<List<Product>> productsAsync;
  final AsyncValue<List<Category>> categoriesAsync;
  final AsyncValue<List<BannerItem>> bannersAsync;
  final List<String> recentlyViewed;

  @override
  Widget build(BuildContext context) {
    return productsAsync.when(
      loading: () => const _HomeSkeleton(),
      error: (error, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'Could not load the store',
          message: 'Check your connection and pull down to try again.',
        ),
      ),
      data: (allProducts) {
        final products = allProducts
            .where((p) => p.department == department && p.isActive)
            .toList();
        final categories = (categoriesAsync.value ?? const <Category>[])
            .where((c) => c.department == department && c.isActive)
            .toList();
        final banner = (bannersAsync.value ?? const <BannerItem>[])
            .where((b) => b.department == department)
            .firstOrNull;
        final recent = [
          for (final id in recentlyViewed)
            ...allProducts.where((p) => p.id == id),
        ];

        List<Product> pick(bool Function(Product) test) =>
            products.where(test).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.lg),
            _CategoryRail(department: department, categories: categories),
            const SizedBox(height: AppSpacing.lg),
            if (banner != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                child: _PromoBanner(banner: banner),
              ),
            const SizedBox(height: AppSpacing.lg),
            const _TrustStrip(),
            _OccasionStrip(department: department),
            SectionHeader(
              title: 'New Arrivals',
              actionLabel: 'View all',
              onAction: () => context.push('/shop/${department.name}/all'),
            ),
            ProductRail(products: pick((p) => p.isNew || p.isFeatured)),
            SectionHeader(
              title: 'Trending now',
              subtitle: 'Loved by shoppers this week',
              actionLabel: 'View all',
              onAction: () => context.push('/shop/${department.name}/all'),
            ),
            ProductRail(products: pick((p) => p.isTrending)),
            SectionHeader(
              title: 'Best sellers',
              actionLabel: 'View all',
              onAction: () => context.push('/shop/${department.name}/all'),
            ),
            ProductRail(products: pick((p) => p.isBestSeller)),
            SectionHeader(
              title: 'Deals worth grabbing',
              subtitle: 'Biggest discounts in ${department.label}',
              actionLabel: 'View all',
              onAction: () =>
                  context.push('/shop/${department.name}/all?deals=1'),
            ),
            ProductRail(
              products: [
                ...products,
              ]..sort((a, b) => b.discountPercent.compareTo(a.discountPercent)),
            ),
            if (recent.isNotEmpty) ...[
              const SectionHeader(title: 'Recently viewed'),
              ProductRail(products: recent),
            ],
          ],
        );
      },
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
        ('Winter Layers', 'jackets', Color(0xFFF2A477)),
        ('Festive Kurtas', 'traditional', Color(0xFFD9774E)),
        ('Everyday Tees', 't-shirts', Color(0xFFF8D5BE)),
        ('Denim Days', 'jeans', Color(0xFFB85A35)),
      ],
      Department.women => const [
        ('Festive Edit', 'kurtis', Color(0xFFD9774E)),
        ('Saree Stories', 'sarees', Color(0xFFF2A477)),
        ('Glow & Beauty', 'makeup', Color(0xFFF8D5BE)),
        ('Dress Up', 'dresses', Color(0xFFB85A35)),
      ],
      Department.kids => const [
        ('Winter Warmth', 'jackets', Color(0xFFF2A477)),
        ('Play Sets', 'sets', Color(0xFFD9774E)),
        ('Festive Looks', 'seasonal', Color(0xFFF8D5BE)),
        ('Daily Tees', 't-shirts', Color(0xFFB85A35)),
      ],
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Shop by occasion'),
        SizedBox(
          height: 116,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return Pressable(
                onTap: () =>
                    context.push('/shop/${department.name}/${item.$2}'),
                child: Container(
                  width: 168,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [item.$3.withValues(alpha: 0.55), item.$3],
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: AppShadows.card,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ClothingIcon(
                        kind: item.$2,
                        size: 30,
                        color: AppColors.white,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.$1,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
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
        height: wide ? 340 : 252,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: AppShadows.soft,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ShopImage(source: banner.imageAsset),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.cream.withValues(alpha: 0.94),
                    AppColors.peach.withValues(alpha: 0.55),
                    AppColors.cream.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(wide ? 30 : 22),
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
                        fontFamily: 'serif',
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w600,
                        color: AppColors.charcoal,
                        fontSize: wide ? 52 : 33,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      banner.subtitle,
                      style: const TextStyle(
                        color: Color(0xFF5C534C),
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
                        gradient: AppGradients.primary,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        boxShadow: AppGlow.terracotta,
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
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        for (var i = 0; i < 3; i++)
                          Container(
                            width: i == 0 ? 18 : 7,
                            height: 7,
                            margin: const EdgeInsets.only(right: 5),
                            decoration: BoxDecoration(
                              color: i == 0
                                  ? AppColors.terracotta
                                  : AppColors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                          ),
                      ],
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

class _CategoryRail extends StatelessWidget {
  const _CategoryRail({required this.department, required this.categories});
  final Department department;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    final shown = categories.take(5).toList();
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        itemCount: shown.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final isMore = index == shown.length;
          final category = isMore ? null : shown[index];
          return FadeSlideIn(
            index: index,
            child: Pressable(
              semanticLabel: isMore ? 'More categories' : category!.name,
              onTap: () => context.push(
                isMore
                    ? '/shop/${department.name}/all'
                    : '/shop/${department.name}/${category!.slug}',
              ),
              child: Container(
                width: 84,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClothingIcon(
                      kind: isMore ? 'more' : category!.slug,
                      size: 40,
                    ),
                    const SizedBox(height: 9),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        isMore ? 'More' : category!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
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

class _TrustStrip extends StatelessWidget {
  const _TrustStrip();

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.local_shipping_outlined, 'Free\nShipping'),
      (Icons.assignment_return_outlined, 'Easy\nReturns'),
      (Icons.verified_user_outlined, 'Secure\nPayment'),
      (Icons.headset_mic_outlined, '24/7\nSupport'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: Column(
                  children: [
                    Icon(item.$1, color: AppColors.terracotta, size: 28),
                    const SizedBox(height: 7),
                    Text(
                      item.$2,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(height: 252, radius: AppRadius.xl),
          const SizedBox(height: AppSpacing.xl),
          const SkeletonBox(height: 24, width: 180),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (var i = 0; i < 4; i++) ...[
                const Expanded(
                  child: SkeletonBox(height: 76, radius: AppRadius.lg),
                ),
                if (i < 3) const SizedBox(width: 14),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          const SkeletonBox(height: 24, width: 160),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (var i = 0; i < 2; i++) ...[
                const Expanded(
                  child: SkeletonBox(height: 300, radius: AppRadius.lg),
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
