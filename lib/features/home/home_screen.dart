import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/aurora.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/fly_to_cart.dart';
import '../../core/widgets/product_card.dart';
import '../catalog/domain/models.dart';
import '../shop/shop_state.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopProvider);
    final productsAsync = ref.watch(productsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final bannersAsync = ref.watch(bannersProvider);
    final desktop = MediaQuery.sizeOf(context).width >= 900;

    return RefreshIndicator(
      color: AppColors.terracotta,
      onRefresh: () async {
        ref.invalidate(productsProvider);
        ref.invalidate(categoriesProvider);
        ref.invalidate(bannersProvider);
        await ref.read(productsProvider.future);
      },
      child: AuroraBackground(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!desktop) _MobileHeader(shop: shop),
                    const SizedBox(height: AppSpacing.md),
                    _SearchBar(department: shop.department),
                    const SizedBox(height: AppSpacing.lg),
                    _DepartmentSelector(
                      selected: shop.department,
                      onChanged: (d) =>
                          ref.read(shopProvider.notifier).setDepartment(d),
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
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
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
                  onPressed: () => _showOffers(context),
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

  void _showOffers(BuildContext context) {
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
    Department.men: Icons.man_outlined,
    Department.women: Icons.woman_outlined,
    Department.kids: Icons.child_care_outlined,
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
                icon: _icons[department]!,
                label: department.label,
              ),
            ),
          ),
          if (department != Department.values.last) const SizedBox(width: 10),
        ],
      ],
    );
  }
}

/// 3D gradient pill with a soft petal print in the corner.
/// Selected: orange gradient, glossy top highlight, deep soft shadow.
/// Unselected: cream gradient with a peach petal watermark.
class _GradientPill extends StatelessWidget {
  const _GradientPill({
    required this.selected,
    required this.icon,
    required this.label,
  });
  final bool selected;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: AppMotion.normal,
      curve: AppMotion.easeOut,
      height: 52,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: selected
              ? const [Color(0xFFFFC08A), Color(0xFFF28C4B), Color(0xFFDE6A2E)]
              : const [Color(0xFFFFFFFF), Color(0xFFFFF3E6), Color(0xFFFBE3CC)],
          stops: const [0.0, 0.55, 1.0],
        ),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(
          color: selected ? const Color(0xFFFFD9B0) : const Color(0xFFF3DFC9),
          width: 1.2,
        ),
        boxShadow: selected
            ? const [
                BoxShadow(
                  color: Color(0x59DE6A2E),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
                BoxShadow(
                  color: Color(0x33FFFFFF),
                  blurRadius: 6,
                  offset: Offset(0, -2),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x1A8A5A3B),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Petal print, tucked into the right corner.
          Positioned(
            right: -6,
            top: -8,
            child: CustomPaint(
              size: const Size(52, 52),
              painter: _PetalPrintPainter(
                color: selected
                    ? Colors.white.withValues(alpha: 0.28)
                    : AppColors.softOrange.withValues(alpha: 0.35),
              ),
            ),
          ),
          // Glossy 3D highlight along the top.
          Positioned(
            left: 10,
            right: 10,
            top: 3,
            height: 16,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: selected ? 0.45 : 0.8),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
          ),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: selected ? AppColors.white : AppColors.charcoal,
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15.5,
                    color: selected ? AppColors.white : AppColors.charcoal,
                    shadows: selected
                        ? const [
                            Shadow(
                              color: Color(0x40000000),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Three overlapping petals, like a small floral print.
class _PetalPrintPainter extends CustomPainter {
  const _PetalPrintPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final center = Offset(size.width * 0.62, size.height * 0.42);
    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * 2.1);
      final petal = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(9, -7, 20, -2)
        ..quadraticBezierTo(9, 6, 0, 0)
        ..close();
      canvas.drawPath(petal, paint);
      canvas.restore();
    }
    canvas.drawCircle(center, 3.2, paint);
  }

  @override
  bool shouldRepaint(_PetalPrintPainter old) => old.color != color;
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

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({required this.banner});
  final BannerItem banner;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return ShineSweep(
      child: Pressable(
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
      ),
    );
  }
}

class _CategoryRail extends StatelessWidget {
  const _CategoryRail({required this.department, required this.categories});
  final Department department;
  final List<Category> categories;

  static IconData _iconFor(String slug) => switch (slug) {
    'jackets' => Icons.checkroom_outlined,
    'hoodies' => Icons.dry_cleaning_outlined,
    't-shirts' => Icons.checkroom_outlined,
    'shirts' => Icons.iron_outlined,
    'jeans' || 'trousers' => Icons.straighten_outlined,
    'kurtis' || 'suits' || 'dresses' || 'sarees' => Icons.spa_outlined,
    'makeup' || 'beauty' => Icons.face_retouching_natural_outlined,
    'accessories' => Icons.diamond_outlined,
    'sets' => Icons.grid_view_outlined,
    'seasonal' => Icons.ac_unit_outlined,
    'traditional' => Icons.temple_hindu_outlined,
    'boys' => Icons.boy_outlined,
    'girls' => Icons.girl_outlined,
    'sweatshirts' => Icons.dry_cleaning_outlined,
    'tops' => Icons.checkroom_outlined,
    _ => Icons.category_outlined,
  };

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
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFFFFFF),
                      Color(0xFFFFF3E6),
                      Color(0xFFFBE7D2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: const Color(0xFFF3DFC9)),
                  boxShadow: AppShadows.card,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    Positioned(
                      right: -8,
                      top: -10,
                      child: CustomPaint(
                        size: const Size(44, 44),
                        painter: _PetalPrintPainter(
                          color: AppColors.softOrange.withValues(alpha: 0.30),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isMore
                              ? Icons.grid_view_rounded
                              : _iconFor(category!.slug),
                          size: 34,
                          color: AppColors.terracottaDark,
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
