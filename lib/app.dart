import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_shell.dart';
import 'core/widgets/common.dart';
import 'features/admin/admin_screen.dart';
import 'features/auth/auth_screen.dart';
import 'features/cart/cart_screen.dart';
import 'features/catalog/domain/models.dart';
import 'features/checkout/checkout_screen.dart';
import 'features/home/home_screen.dart';
import 'features/listing/listing_screen.dart';
import 'features/onboarding/welcome_screen.dart';
import 'features/orders/orders_screen.dart';
import 'features/product/product_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/shop/shop_state.dart';
import 'features/wishlist/wishlist_screen.dart';

/// One router for the whole app. Every screen is URL-addressable so web
/// refresh/deep links work; product and checkout use a soft fade-rise
/// transition instead of the platform default.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    // No initialLocation: a shared/refreshed deep link
    // (/product/<id>, /shop/kids/sets) must open that page, not
    // bounce to Welcome.
    errorBuilder: (context, state) => Scaffold(
      body: EmptyState(
        icon: Icons.explore_off_outlined,
        title: 'Page not found',
        message: 'The page you are looking for does not exist.',
        actionLabel: 'Go to store',
        onAction: () => context.go('/home'),
      ),
    ),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/auth', builder: (_, _) => const AuthScreen()),
      GoRoute(
        path: '/home',
        builder: (_, _) => const AppShell(index: 0, child: HomeScreen()),
      ),
      GoRoute(
        path: '/shop',
        redirect: (_, _) {
          final department = ref.read(shopProvider).department;
          return '/shop/${department.name}/all';
        },
      ),
      GoRoute(
        path: '/shop/:department/:category',
        // Route guard: an unknown department slug in a shared/typed
        // link lands on a real collection, not a silent Men swap.
        redirect: (_, state) =>
            Department.tryFromSlug(state.pathParameters['department']) == null
            ? '/shop/men/all'
            : null,
        builder: (_, state) {
          final department = Department.fromSlug(
            state.pathParameters['department'] ?? 'men',
          );
          return AppShell(
            index: 1,
            child: ListingScreen(
              department: department,
              categorySlug: state.pathParameters['category'] ?? 'all',
              focusSearch: state.uri.queryParameters['focusSearch'] == '1',
              dealsOnly: state.uri.queryParameters['deals'] == '1',
            ),
          );
        },
      ),
      GoRoute(
        path: '/product/:id',
        redirect: (_, state) =>
            (state.pathParameters['id'] ?? '').isEmpty ? '/home' : null,
        pageBuilder: (_, state) => _fadePage(
          state,
          ProductScreen(productId: state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/wishlist',
        builder: (_, _) => const AppShell(index: 2, child: WishlistScreen()),
      ),
      GoRoute(
        path: '/cart',
        builder: (_, _) => const AppShell(index: -1, child: CartScreen()),
      ),
      GoRoute(
        path: '/checkout',
        pageBuilder: (_, state) => _fadePage(state, const CheckoutScreen()),
      ),
      GoRoute(
        path: '/orders',
        builder: (_, _) => const AppShell(index: 3, child: OrdersScreen()),
      ),
      GoRoute(
        path: '/orders/:id',
        redirect: (_, state) =>
            (state.pathParameters['id'] ?? '').isEmpty ? '/orders' : null,
        builder: (_, state) => AppShell(
          index: 3,
          child: OrderDetailScreen(
            orderId: state.pathParameters['id'] ?? '',
            justPlaced: state.uri.queryParameters['placed'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (_, _) => const AppShell(index: 4, child: ProfileScreen()),
      ),
      GoRoute(
        path: '/admin',
        // Audit P0-9: demo mode is explicitly labelled sample admin; a live
        // (Supabase) build requires a signed-in account. There is no admin
        // role field yet (see shop_state/models proposal) — Supabase RLS
        // must remain the real boundary, this guard only stops guests.
        redirect: (_, _) {
          if (AppConfig.mockMode) return null;
          return ref.read(shopProvider).user == null ? '/auth' : null;
        },
        builder: (_, _) => const AdminScreen(),
      ),
    ],
  );
});

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppMotion.normal,
    transitionsBuilder: (context, animation, _, child) {
      if (reducedMotion(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.easeOut,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.035),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class Shop13App extends ConsumerWidget {
  const Shop13App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: AppConfig.storeName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: router,
    );
  }
}
