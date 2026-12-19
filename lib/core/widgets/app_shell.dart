import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:ui';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/models.dart';
import '../../features/shop/shop_state.dart';
import '../config/app_config.dart';
import '../theme/app_theme.dart';
import 'aurora.dart';
import 'common.dart';
import 'fly_to_cart.dart';

/// Responsive shell: bottom navigation on phones, premium top header with
/// department navigation on tablet/desktop. Content is width-capped.
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.index, required this.child});

  /// 0 Home, 1 Shop, 2 Wishlist, 3 Bag, 4 Profile
  final int index;
  final Widget child;

  static const _routes = ['/home', '/shop', '/wishlist', '/cart', '/profile'];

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
      (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Shop'),
      (Icons.favorite_border, Icons.favorite, 'Wishlist'),
      (Icons.shopping_bag_outlined, Icons.shopping_bag, 'Bag'),
      (Icons.person_outline, Icons.person, 'Profile'),
    ];
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.78),
            border: const Border(top: BorderSide(color: AppColors.border)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        onTap: () => context.go(AppShell._routes[i]),
                        child: AnimatedContainer(
                          duration: AppMotion.normal,
                          curve: AppMotion.easeOut,
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          decoration: BoxDecoration(
                            gradient: index == i ? AppGradients.sunset : null,
                            color: index == i ? null : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            boxShadow: index == i ? AppGlow.soft : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    index == i ? items[i].$2 : items[i].$1,
                                    size: 24,
                                    color: index == i
                                        ? AppColors.terracottaDark
                                        : AppColors.warmGrey,
                                  ),
                                  if (i == 3 && cartCount > 0)
                                    Positioned(
                                      right: -9,
                                      top: -6,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 1,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.terracotta,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.pill,
                                          ),
                                        ),
                                        child: Text(
                                          '$cartCount',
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
                              const SizedBox(height: 3),
                              Text(
                                items[i].$3,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: index == i
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: index == i
                                      ? AppColors.charcoal
                                      : AppColors.warmGrey,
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
  const ShopLogo({super.key, this.light = false, this.fontSize = 24});
  final bool light;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: fontSize * 1.25,
          height: fontSize * 1.25,
          decoration: BoxDecoration(
            color: AppColors.terracotta,
            borderRadius: BorderRadius.circular(fontSize * 0.36),
          ),
          alignment: Alignment.center,
          child: Text(
            '13',
            style: TextStyle(
              color: AppColors.white,
              fontSize: fontSize * 0.62,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 9),
        Text(
          AppConfig.storeName,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.2,
            color: light ? AppColors.white : AppColors.charcoal,
          ),
        ),
      ],
    );
  }
}

/// Simple app bar for standalone screens (product, checkout, orders…).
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
