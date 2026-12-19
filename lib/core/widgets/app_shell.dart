import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/models.dart';
import '../../features/shop/shop_state.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';
import 'common.dart';
import 'fly_to_cart.dart';

/// Responsive shell: bottom navigation on phones, premium top header with
/// department navigation on tablet/desktop. Content is width-capped.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.index, required this.child});

  /// 0 Home, 1 Categories, 2 Wishlist, 3 Orders, 4 Profile
  final int index;
  final Widget child;

  static const _routes = ['/home', '/shop', '/wishlist', '/orders', '/profile'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 900;
    final shop = ref.watch(shopProvider);

    return Scaffold(
      body: Column(
        children: [
          if (desktop) _DesktopHeader(index: index, shop: shop),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: desktop
          ? null
          : _MobileNav(index: index, cartCount: shop.cartCount),
    );
  }
}

class _MobileNav extends StatelessWidget {
  const _MobileNav({required this.index, required this.cartCount});
  final int index;
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, Icons.home, 'Home'),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Categories'),
      (Icons.favorite_border, Icons.favorite, 'Wishlist'),
      (Icons.inventory_2_outlined, Icons.inventory_2, 'Orders'),
      (Icons.person_outline, Icons.person, 'Profile'),
    ];
    // Floating rounded bar like the reference. Solid white — no backdrop
    // blur over scrolling content (that was the sticky-scroll cause).
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F8A5A3B),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  onTap: () => context.go(AppShell._routes[i]),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        index == i ? items[i].$2 : items[i].$1,
                        size: 26,
                        color: index == i
                            ? AppColors.terracotta
                            : AppColors.charcoal,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        items[i].$3,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: index == i
                              ? FontWeight.w800
                              : FontWeight.w500,
                          color: index == i
                              ? AppColors.terracotta
                              : AppColors.charcoal,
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

class _DesktopHeader extends ConsumerWidget {
  const _DesktopHeader({required this.index, required this.shop});
  final int index;
  final ShopState shop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cream,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: 14,
            ),
            child: Row(
              children: [
                Pressable(
                  onTap: () => context.go('/home'),
                  child: const ShopLogo(),
                ),
                const SizedBox(width: 36),
                for (final department in Department.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: TextButton(
                      onPressed: () {
                        ref
                            .read(shopProvider.notifier)
                            .setDepartment(department);
                        context.go('/shop/${department.name}/all');
                      },
                      child: Text(
                        department.label.toUpperCase(),
                        style: TextStyle(
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: shop.department == department && index == 1
                              ? AppColors.terracottaDark
                              : AppColors.charcoal,
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                IconButton(
                  tooltip: 'Search',
                  onPressed: () =>
                      context.go('/shop/${shop.department.name}/all'),
                  icon: const Icon(Icons.search),
                ),
                IconButton(
                  tooltip: 'Wishlist',
                  onPressed: () => context.go('/wishlist'),
                  icon: const Icon(Icons.favorite_border),
                ),
                CartIconButton(
                  count: shop.cartCount,
                  pulse: shop.cartPulse,
                  onTap: () => context.go('/cart'),
                ),
                IconButton(
                  tooltip: 'Profile',
                  onPressed: () => context.go('/profile'),
                  icon: const Icon(Icons.person_outline),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ShopLogo extends StatelessWidget {
  const ShopLogo({
    super.key,
    this.light = false,
    this.fontSize = 24,
    this.showTagline = false,
  });
  final bool light;
  final double fontSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final name = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.eco, size: fontSize * 1.05, color: AppColors.terracotta),
        const SizedBox(width: 5),
        Text(
          AppConfig.storeName,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.6,
            color: light ? AppColors.white : AppColors.charcoal,
          ),
        ),
      ],
    );
    if (!showTagline) return name;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        name,
        Text(
          'Fashion Store',
          style: TextStyle(
            fontSize: fontSize * 0.52,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.4,
            color: light ? AppColors.peach : const Color(0xFF5C534C),
          ),
        ),
      ],
    );
  }
}

class ShopAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const ShopAppBar({super.key, required this.title, this.showCart = true});
  final String title;
  final bool showCart;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopProvider);
    return AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      actions: [
        if (showCart)
          CartIconButton(
            count: shop.cartCount,
            pulse: shop.cartPulse,
            onTap: () => context.go('/cart'),
          ),
        const SizedBox(width: 6),
      ],
    );
  }
}
