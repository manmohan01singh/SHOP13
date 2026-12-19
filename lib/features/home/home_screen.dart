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
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShopLogo(fontSize: 21),
              const SizedBox(height: 4),
              InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: () => _pickLocation(context, ref),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: AppColors.terracotta,
                    ),
                    const SizedBox(width: 3),
                    Flexible(
                      child: Text(
                        'Deliver to ${shop.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5C534C),
                        ),
                      ),
                    ),
                    const Icon(Icons.keyboard_arrow_down, size: 17),
                  ],
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Offers',
          onPressed: () => _showOffers(context),
          icon: const Icon(Icons.notifications_none_outlined, size: 26),
        ),
        CartIconButton(
          count: shop.cartCount,
          pulse: shop.cartPulse,
          onTap: () => context.go('/cart'),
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
    return Pressable(
      semanticLabel: 'Search products',
      onTap: () => context.push('/shop/${department.name}/all?focusSearch=1'),
      child: GlassPanel(
        radius: AppRadius.pill,
        blur: 16,
        opacity: 0.72,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: SizedBox(
          height: 54,
          child: Row(
            children: [
              const Icon(Icons.search, color: AppColors.warmGrey),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search hoodies, kurtis, jackets…',
                  style: TextStyle(color: AppColors.warmGrey, fontSize: 15),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.peach,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.tune,
                  size: 18,
                  color: AppColors.terracottaDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DepartmentSelector extends StatelessWidget {
  const _DepartmentSelector({required this.selected, required this.onChanged});
  final Department selected;
  final ValueChanged<Department> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (final department in Department.values)
            Expanded(
              child: Pressable(
                onTap: () => onChanged(department),
                child: AnimatedContainer(
                  duration: AppMotion.normal,
                  curve: AppMotion.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    gradient: selected == department
                        ? AppGradients.primary
                        : null,
                    color: selected == department ? null : Colors.transparent,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    boxShadow: selected == department
                        ? AppGlow.terracotta
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    department.label.toUpperCase(),
                    style: TextStyle(
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: selected == department
                          ? AppColors.white
                          : AppColors.warmGrey,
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
            if (banner != null)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                child: _PromoBanner(banner: banner),
              ),
            SectionHeader(
              title: 'Shop by category',
              subtitle: '${department.label} collection',
              actionLabel: 'View all',
              onAction: () => context.push('/shop/${department.name}/all'),
            ),
            _CategoryRail(department: department, categories: categories),
            SectionHeader(
              title: 'New arrivals',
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
            const SizedBox(height: AppSpacing.xl),
            const _TrustStrip(),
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
          height: wide ? 340 : 268,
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
                      AppColors.charcoal.withValues(alpha: 0.68),
                      const Color(0xFFB85A35).withValues(alpha: 0.28),
                      AppColors.charcoal.withValues(alpha: 0.02),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(wide ? 30 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.softOrange,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        '${banner.department.label.toUpperCase()} COLLECTION',
                        style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w800,
                          color: AppColors.charcoal,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      banner.title,
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            color: AppColors.white,
                            fontSize: wide ? 46 : 30,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      banner.subtitle,
                      style: const TextStyle(
                        color: AppColors.peach,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Shop Now',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 17),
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
}

class _CategoryRail extends StatelessWidget {
  const _CategoryRail({required this.department, required this.categories});
  final Department department;
  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 118,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final category = categories[index];
          return FadeSlideIn(
            index: index,
            child: Pressable(
              semanticLabel: category.name,
              onTap: () =>
                  context.push('/shop/${department.name}/${category.slug}'),
              child: SizedBox(
                width: 82,
                child: Column(
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      padding: const EdgeInsets.all(2.4),
                      decoration: BoxDecoration(
                        gradient: AppGradients.sunset,
                        borderRadius: BorderRadius.circular(AppRadius.lg + 2),
                        boxShadow: AppGlow.soft,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        child: ShopImage(source: category.imageAsset),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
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
      (Icons.verified_outlined, 'Quality checked', 'Every piece inspected'),
      (Icons.local_shipping_outlined, 'Fast local delivery', 'Free above ₹999'),
      (Icons.assignment_return_outlined, 'Easy returns', '7-day exchange'),
      (Icons.payments_outlined, 'Cash on Delivery', 'Pay at your door'),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 900 ? 4 : 2;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisExtent: 96,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) => Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(items[index].$1, color: AppColors.terracotta, size: 27),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          items[index].$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          items[index].$3,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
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
