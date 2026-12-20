import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import 'package:material_ui/material_ui.dart';

import '../../features/catalog/domain/models.dart';
import '../../features/shop/shop_state.dart';
import '../theme/app_theme.dart';
import 'logo_data.dart';
import 'common.dart';
import 'fly_to_cart.dart';

/// Responsive shell: bottom navigation on phones, premium top header with
/// department navigation on tablet/desktop. Content is width-capped.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.index, required this.child});

  /// 0 Home, 1 Categories, 2 Wishlist, 3 Orders, 4 Profile
  final int index;
  final Widget child;

  static const _routes = ['/home', '/shop', '/wishlist', '/orders', '/profile'];

  @override
  Widget build(BuildContext context) {
    // No shop watch here (audit P0-4): cart/wishlist changes must not
    // rebuild the shell (and through it, the page). Header/app-bar
    // select only the slices they render.
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 900;

    // Back handling: system/browser back from a tab (or the bag)
    // returns Home instead of exiting to Welcome/closing the app.
    // Home itself keeps the default exit behaviour.
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && index != 0) context.go('/home');
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: AppColors.white,
        body: Column(
          children: [
            if (desktop) _DesktopHeader(index: index),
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
        bottomNavigationBar: desktop ? null : _MobileNav(index: index),
      ),
    );
  }
}

/// Stitched clothing-label nav (owner choice, Option C, exact mockup):
/// white fabric bar, dashed stitch inner border, stitch dividers
/// between tabs, selected tab is a black sewn-on patch whose white
/// stitch ring follows the patch edge, clear of icon and label.
/// Outline icons throughout, as in the mockup. Painted dashes only —
/// no blur, no per-frame cost.
class _MobileNav extends ConsumerWidget {
  const _MobileNav({required this.index});
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.grid_view_outlined, 'Categories'),
      (Icons.favorite_border, 'Wishlist'),
      (Icons.inventory_2_outlined, 'Orders'),
      (Icons.person_outline, 'Profile'),
    ];
    // Bag badge only: cart changes rebuild just this nav (P0-4).
    final cartCount = ref.watch(shopProvider.select((s) => s.cartCount));
    return SafeArea(
      top: false,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(6, 0, 6, 10),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFD8D8D8)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2A111111),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: CustomPaint(
              // Fabric texture under, stitch inner border over (mockup).
              painter: const _FabricTexturePainter(),
              foregroundPainter: const _StitchPainter(
                color: Color(0xFFB5B5B5),
                radius: 24,
                inset: 7,
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Row(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      if (i > 0)
                        const SizedBox(
                          height: 48,
                          child: CustomPaint(
                            size: Size(1, 48),
                            painter: _StitchDividerPainter(),
                          ),
                        ),
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () => i == 1
                              ? showShopMenu(context)
                              : context.go(AppShell._routes[i]),
                          child: Container(
                            decoration: index == i
                                ? BoxDecoration(
                                    // Exact mockup: black sewn patch.
                                    color: AppColors.charcoal,
                                    borderRadius: BorderRadius.circular(22),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x33111111),
                                        blurRadius: 8,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  )
                                : null,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // White stitch ring on the PATCH edge,
                                // inset clear of icon/label. Positioned
                                // fill so it sizes to the patch, never
                                // to the text (the old oval bug).
                                if (index == i)
                                  const Positioned.fill(
                                    child: CustomPaint(
                                      foregroundPainter: _StitchPainter(
                                        color: Color(0xFFE8E8E8),
                                        radius: 17,
                                        inset: 5,
                                      ),
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 7,
                                    horizontal: 5,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        items[i].$1,
                                        size: 20,
                                        color: index == i
                                            ? AppColors.white
                                            : AppColors.charcoal,
                                      ),
                                      const SizedBox(height: 4),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          items[i].$2,
                                          maxLines: 1,
                                          softWrap: false,
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w500,
                                            color: index == i
                                                ? AppColors.white
                                                : AppColors.charcoal,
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
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (cartCount > 0)
            Positioned(
              top: -8,
              right: 14,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => context.go('/cart'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.charcoal,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.white, width: 1.5),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.shopping_bag_outlined,
                        size: 13,
                        color: AppColors.white,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '$cartCount',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Subtle woven fabric texture: faint horizontal/vertical threads.
class _FabricTexturePainter extends CustomPainter {
  const _FabricTexturePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final clip = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(30)),
      );
    canvas.save();
    canvas.clipPath(clip);
    // Fine grain speckle (deterministic), like the mockup's leather
    // label — not a regular grid.
    final grain = Paint()..color = const Color(0x0A111111);
    var seed = 7;
    for (var i = 0; i < 900; i++) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final x = (seed % 1000) / 1000 * size.width;
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      final y = (seed % 1000) / 1000 * size.height;
      canvas.drawCircle(Offset(x, y), 0.7, grain);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FabricTexturePainter old) => false;
}

/// Dashed stitch line inset inside a rounded rect (the inner border).
class _StitchPainter extends CustomPainter {
  const _StitchPainter({
    required this.color,
    required this.radius,
    required this.inset,
  });
  final Color color;
  final double radius;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final ix = inset;
    final rect = Rect.fromLTWH(
      ix,
      inset,
      size.width - ix * 2,
      size.height - inset * 2,
    );
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(_StitchPainter old) =>
      old.color != color || old.radius != radius || old.inset != inset;
}

/// Vertical dashed stitch divider between tabs.
class _StitchDividerPainter extends CustomPainter {
  const _StitchDividerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCFCFCF)
      ..strokeWidth = 1.1;
    var y = 2.0;
    while (y < size.height - 4) {
      canvas.drawLine(Offset(0.5, y), Offset(0.5, y + 6), paint);
      y += 11;
    }
  }

  @override
  bool shouldRepaint(_StitchDividerPainter old) => false;
}

class _DesktopHeader extends ConsumerWidget {
  const _DesktopHeader({required this.index});
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (selectedDepartment, cartCount, cartPulse) = ref.watch(
      shopProvider.select((s) => (s.department, s.cartCount, s.cartPulse)),
    );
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
                          color: selectedDepartment == department && index == 1
                              ? AppColors.terracottaDark
                              : AppColors.charcoal,
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                IconButton(
                  onPressed: () => context.go(
                    '/shop/${selectedDepartment.name}/all?focusSearch=1',
                  ),
                  icon: const Icon(Icons.search, semanticLabel: 'Search'),
                ),
                IconButton(
                  onPressed: () => context.go('/wishlist'),
                  icon: const Icon(
                    Icons.favorite_border,
                    semanticLabel: 'Wishlist',
                  ),
                ),
                CartIconButton(
                  count: cartCount,
                  pulse: cartPulse,
                  onTap: () => context.go('/cart'),
                ),
                IconButton(
                  onPressed: () => context.go('/profile'),
                  icon: const Icon(
                    Icons.person_outline,
                    semanticLabel: 'Profile',
                  ),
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
  // Decode once: base64Decode in build re-decoded on every rebuild.
  static final _logoBytes = base64Decode(manjitLogoBase64);
  @override
  Widget build(BuildContext context) {
    final img = Image.memory(
      _logoBytes,
      height: fontSize * 2.5,
      fit: BoxFit.contain,
      cacheWidth: 640,
      filterQuality: FilterQuality.medium,
    );
    return Semantics(
      label: 'Manjit Collections',
      child: light
          ? ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Colors.white,
                BlendMode.srcIn,
              ),
              child: img,
            )
          : img,
    );
  }
}

class ShopAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const ShopAppBar({
    super.key,
    required this.title,
    this.showCart = true,
    this.backRoute,
  });
  final String title;
  final bool showCart;

  /// Explicit back destination (e.g. Checkout -> Cart). Needed when
  /// the screen was reached with go(), which replaces the stack, so
  /// canPop() is false and the old fallback went Home (retest FAIL).
  final String? backRoute;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (cartCount, cartPulse) = ref.watch(
      shopProvider.select((s) => (s.cartCount, s.cartPulse)),
    );
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, semanticLabel: 'Back'),
        onPressed: () {
          if (backRoute != null) {
            context.go(backRoute!);
          } else if (context.canPop()) {
            context.pop();
          } else {
            context.go('/home');
          }
        },
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      actions: [
        if (showCart)
          CartIconButton(
            count: cartCount,
            pulse: cartPulse,
            flyTarget: true,
            onTap: () => context.go('/cart'),
          ),
        const SizedBox(width: 6),
      ],
    );
  }
}

/// Bluorng-style menu: full-height grey sheet, search entry on top,
/// Men/Women/Kids accordions opening white category chips, and clear
/// Wishlist/Bag/Orders/Profile links (Bluorng hides those; we don't).
/// Plain scrim, no backdrop blur (FPS rule).
void showShopMenu(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.peach,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _ShopMenuSheet(),
  );
}

class _ShopMenuSheet extends ConsumerWidget {
  const _ShopMenuSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final (cartCount, wishlistCount) = ref.watch(
      shopProvider.select((s) => (s.cartCount, s.wishlist.length)),
    );
    final height = MediaQuery.sizeOf(context).height * 0.92;
    void go(String route) {
      Navigator.pop(context);
      context.go(route);
    }

    return SafeArea(
      child: SizedBox(
        height: height,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            4,
            AppSpacing.page,
            AppSpacing.bottomNavClearance,
          ),
          children: [
            Row(
              children: [
                const ShopLogo(),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, semanticLabel: 'Close menu'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Pressable(
              semanticLabel: 'Search products',
              onTap: () => go('/shop/men/all?focusSearch=1'),
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: AppColors.warmGrey),
                    SizedBox(width: 10),
                    Text(
                      'Search shirts, kurtas, tees…',
                      style: TextStyle(color: AppColors.warmGrey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            categoriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.charcoal),
                ),
              ),
              error: (_, _) => LoadErrorState(
                message: 'Categories could not be loaded.',
                onRetry: () => ref.invalidate(categoriesProvider),
              ),
              data: (categories) => Column(
                children: [
                  for (final department in Department.values)
                    _DepartmentAccordion(
                      department: department,
                      categories: categories
                          .where(
                            (c) => c.department == department && c.isActive,
                          )
                          .toList(),
                      initiallyExpanded: department == Department.men,
                      onCategory: (category) {
                        ref
                            .read(shopProvider.notifier)
                            .setDepartment(department);
                        go('/shop/${department.name}/${category.slug}');
                      },
                      onViewAll: () {
                        ref
                            .read(shopProvider.notifier)
                            .setDepartment(department);
                        go('/shop/${department.name}/all');
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            _MenuLink(
              icon: Icons.favorite_border,
              label: 'Wishlist',
              trailing: wishlistCount > 0 ? '$wishlistCount' : null,
              onTap: () => go('/wishlist'),
            ),
            _MenuLink(
              icon: Icons.shopping_bag_outlined,
              label: 'Bag',
              trailing: cartCount > 0 ? '$cartCount' : null,
              onTap: () => go('/cart'),
            ),
            _MenuLink(
              icon: Icons.inventory_2_outlined,
              label: 'Orders',
              onTap: () => go('/orders'),
            ),
            _MenuLink(
              icon: Icons.person_outline,
              label: 'Profile',
              onTap: () => go('/profile'),
            ),
            const SizedBox(height: AppSpacing.xl),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Follow Manjit Collections',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (icon, name) in const [
                  (Icons.camera_alt_outlined, 'Instagram'),
                  (Icons.facebook, 'Facebook'),
                  (Icons.play_circle_outline, 'YouTube'),
                  (Icons.chat_bubble_outline, 'WhatsApp'),
                ])
                  ActionChip(
                    avatar: Icon(icon, size: 18, color: AppColors.charcoal),
                    label: Text(name),
                    backgroundColor: AppColors.white,
                    side: const BorderSide(color: AppColors.border),
                    onPressed: () => showShopToast(
                      context,
                      'Manjit Collections on $name — coming soon',
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              '© 2026 Manjit Collections',
              style: TextStyle(color: AppColors.warmGrey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _DepartmentAccordion extends StatelessWidget {
  const _DepartmentAccordion({
    required this.department,
    required this.categories,
    required this.initiallyExpanded,
    required this.onCategory,
    required this.onViewAll,
  });

  final Department department;
  final List<Category> categories;
  final bool initiallyExpanded;
  final ValueChanged<Category> onCategory;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        title: Text(
          department.label,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: const Text('View all'),
                  backgroundColor: AppColors.charcoal,
                  labelStyle: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  side: BorderSide.none,
                  onPressed: onViewAll,
                ),
                for (final category in categories)
                  ActionChip(
                    label: Text(category.name),
                    backgroundColor: AppColors.peach,
                    side: const BorderSide(color: AppColors.border),
                    onPressed: () => onCategory(category),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuLink extends StatelessWidget {
  const _MenuLink({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      minTileHeight: 52,
      leading: Icon(icon, color: AppColors.charcoal),
      title: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      trailing: trailing == null
          ? const Icon(Icons.chevron_right, color: AppColors.warmGrey)
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.charcoal,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                trailing!,
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
      onTap: onTap,
    );
  }
}

/// Rod loading (owner): garments join one by one hanging on a rod.
/// Painted shapes only — light, no image/video weight. Loops while
/// a store surface is loading.
class RodLoadingAnimation extends StatefulWidget {
  const RodLoadingAnimation({super.key, this.height = 150});
  final double height;

  @override
  State<RodLoadingAnimation> createState() => _RodLoadingState();
}

class _RodLoadingState extends State<RodLoadingAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) => CustomPaint(
        size: Size(300, widget.height),
        painter: _RodPainter(progress: _c.value),
      ),
    );
  }
}

class _RodPainter extends CustomPainter {
  const _RodPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rodY = 26.0;
    final rod = Paint()
      ..color = const Color(0xFF111111)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(14, rodY), Offset(size.width - 14, rodY), rod);
    canvas.drawCircle(Offset(14, rodY), 4, rod);
    canvas.drawCircle(Offset(size.width - 14, rodY), 4, rod);

    const shades = [
      Color(0xFF111111),
      Color(0xFF6B6B6B),
      Color(0xFFD9D9D9),
      Color(0xFF3A3A3A),
      Color(0xFFB5B5B5),
    ];
    for (var i = 0; i < 5; i++) {
      // Each garment drops in one by one, then all sway gently.
      final start = i * 0.13;
      final t = ((progress - start) / 0.3).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final ease = 1 - (1 - t) * (1 - t);
      final x = 48.0 + i * 51;
      final drop = (1 - ease) * -34;
      final sway = (progress > 0.75)
          ? (progress - 0.75) * 4 * (i.isEven ? 1.6 : -1.6)
          : 0.0;
      final cx = x + sway;
      final top = rodY + drop;
      final paint = Paint()..color = shades[i].withValues(alpha: ease);
      final line = Paint()
        ..color = const Color(0xFF111111).withValues(alpha: ease)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      // Hanger hook + triangle.
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx, top - 4), width: 12, height: 12),
        3.4,
        2.6,
        false,
        line,
      );
      final hanger = Path()
        ..moveTo(cx, top + 2)
        ..lineTo(cx - 17, top + 16)
        ..lineTo(cx + 17, top + 16)
        ..close();
      canvas.drawPath(hanger, line);
      // Garment body: shoulders, sleeves, hem.
      final body = Path()
        ..moveTo(cx - 17, top + 16)
        ..lineTo(cx - 23, top + 38)
        ..lineTo(cx - 15, top + 42)
        ..lineTo(cx - 15, top + 92)
        ..lineTo(cx + 15, top + 92)
        ..lineTo(cx + 15, top + 42)
        ..lineTo(cx + 23, top + 38)
        ..lineTo(cx + 17, top + 16)
        ..quadraticBezierTo(cx, top + 24, cx - 17, top + 16)
        ..close();
      canvas.drawPath(body, paint);
    }
  }

  @override
  bool shouldRepaint(_RodPainter old) => old.progress != progress;
}
