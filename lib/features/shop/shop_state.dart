import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../catalog/data/catalog_repository.dart';
import '../catalog/data/mock_catalog_repository.dart';
import '../catalog/domain/models.dart';

/// Repository provider — swap MockCatalogRepository for a Supabase
/// implementation here; no screen changes needed.
final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => const MockCatalogRepository(),
);

final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchCategories(),
);

final productsProvider = FutureProvider<List<Product>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchProducts(),
);

final bannersProvider = FutureProvider<List<BannerItem>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchBanners(),
);

final couponsProvider = FutureProvider<List<Coupon>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchCoupons(),
);

class ShopState {
  const ShopState({
    this.department = Department.men,
    this.cart = const [],
    this.wishlist = const {},
    this.orders = const [],
    this.user,
    this.location = 'Firozpur, Punjab',
    this.recentlyViewed = const [],
    this.appliedCoupon,
    this.addresses = const [],
    this.notificationsOn = true,
    this.cartPulse = 0,
  });

  final Department department;
  final List<CartItem> cart;
  final Set<String> wishlist;
  final List<ShopOrder> orders;
  final ShopUser? user;
  final String location;
  final List<String> recentlyViewed;
  final Coupon? appliedCoupon;
  final List<SavedAddress> addresses;
  final bool notificationsOn;

  /// Incremented on every add-to-cart so the badge can bounce.
  final int cartPulse;

  int get cartCount => cart.fold(0, (sum, item) => sum + item.quantity);

  ShopState copyWith({
    Department? department,
    List<CartItem>? cart,
    Set<String>? wishlist,
    List<ShopOrder>? orders,
    ShopUser? user,
    bool clearUser = false,
    String? location,
    List<String>? recentlyViewed,
    Coupon? appliedCoupon,
    bool clearCoupon = false,
    List<SavedAddress>? addresses,
    bool? notificationsOn,
    int? cartPulse,
  }) => ShopState(
    department: department ?? this.department,
    cart: cart ?? this.cart,
    wishlist: wishlist ?? this.wishlist,
    orders: orders ?? this.orders,
    user: clearUser ? null : (user ?? this.user),
    location: location ?? this.location,
    recentlyViewed: recentlyViewed ?? this.recentlyViewed,
    appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
    addresses: addresses ?? this.addresses,
    notificationsOn: notificationsOn ?? this.notificationsOn,
    cartPulse: cartPulse ?? this.cartPulse,
  );
}

class ShopNotifier extends Notifier<ShopState> {
  // Persistence (audit P0-8): cart/wishlist/location survive refresh.
  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        'shop13_cart',
        jsonEncode([
          for (final c in state.cart)
            {
              'id': c.productId,
              'size': c.size,
              'colour': c.colourName,
              'qty': c.quantity,
            },
        ]),
      );
      await prefs.setStringList('shop13_wishlist', state.wishlist.toList());
      await prefs.setString('shop13_location', state.location);
    } catch (_) {
      // Persistence is best-effort in demo mode.
    }
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString('shop13_cart');
      final cart = <CartItem>[];
      if (cartJson != null) {
        for (final raw in jsonDecode(cartJson) as List) {
          final m = raw as Map<String, dynamic>;
          cart.add(
            CartItem(
              productId: m['id'] as String,
              size: m['size'] as String,
              colourName: m['colour'] as String,
              quantity: m['qty'] as int,
            ),
          );
        }
      }
      state = state.copyWith(
        cart: cart.isEmpty ? state.cart : cart,
        wishlist: (prefs.getStringList('shop13_wishlist') ?? []).toSet(),
        location: prefs.getString('shop13_location') ?? state.location,
      );
    } catch (_) {}
  }

  @override
  ShopState build() {
    Future.microtask(_restore);
    return ShopState(
      orders: [_sampleOrder()],
      addresses: const [
        SavedAddress(
          id: 'addr-home',
          label: 'Home (sample)',
          name: 'Demo Customer',
          phone: '98765 43210',
          line: 'House 13, Mall Road',
          city: 'Firozpur',
          pinCode: '152002',
        ),
      ],
    );
  }

  void setDepartment(Department department) =>
      state = state.copyWith(department: department);

  void setLocation(String location) {
    state = state.copyWith(location: location);
    _save();
  }

  void signIn(ShopUser user) => state = state.copyWith(user: user);

  void signOut() => state = state.copyWith(clearUser: true, wishlist: const {});

  void setNotifications(bool on) => state = state.copyWith(notificationsOn: on);

  void addToCart(
    Product product, {
    String? size,
    String? colourName,
    int quantity = 1,
  }) {
    final item = CartItem(
      productId: product.id,
      size: size ?? product.sizes.first,
      colourName: colourName ?? product.colours.first.name,
      quantity: quantity,
    );
    final cart = [...state.cart];
    final index = cart.indexWhere((c) => c.key == item.key);
    // Stock cap (audit P0-11): never let the bag exceed stock.
    final cap = product.stock < 1 ? 1 : product.stock;
    if (index >= 0) {
      final next = cart[index].quantity + quantity;
      cart[index] = cart[index].copyWith(quantity: next > cap ? cap : next);
    } else {
      cart.add(item.copyWith(quantity: quantity > cap ? cap : quantity));
    }
    state = state.copyWith(cart: cart, cartPulse: state.cartPulse + 1);
    _save();
  }

  void updateQuantity(String key, int quantity) {
    final cart = <CartItem>[];
    for (final item in state.cart) {
      if (item.key == key) {
        if (quantity > 0) cart.add(item.copyWith(quantity: quantity));
      } else {
        cart.add(item);
      }
    }
    state = state.copyWith(cart: cart);
  }

  void removeFromCart(String key) => state = state.copyWith(
    cart: state.cart.where((c) => c.key != key).toList(),
  );

  bool toggleWishlist(String productId) {
    final wishlist = {...state.wishlist};
    final added = !wishlist.contains(productId);
    if (added) {
      wishlist.add(productId);
    } else {
      wishlist.remove(productId);
    }
    state = state.copyWith(wishlist: wishlist);
    _save();
    return added;
  }

  void markViewed(String productId) {
    final recent = [
      productId,
      ...state.recentlyViewed.where((id) => id != productId),
    ];
    state = state.copyWith(recentlyViewed: recent.take(8).toList());
  }

  void applyCoupon(Coupon? coupon) => state = coupon == null
      ? state.copyWith(clearCoupon: true)
      : state.copyWith(appliedCoupon: coupon);

  void addAddress(SavedAddress address) =>
      state = state.copyWith(addresses: [...state.addresses, address]);

  void placeOrder(ShopOrder order) => state = state.copyWith(
    orders: [order, ...state.orders],
    cart: const [],
    clearCoupon: true,
  );

  void updateOrderStatus(String orderId, OrderStatus status) {
    state = state.copyWith(
      orders: [
        for (final order in state.orders)
          if (order.id == orderId) order.copyWith(status: status) else order,
      ],
    );
  }

  ShopOrder _sampleOrder() => ShopOrder(
    id: 'order-sample',
    number: 'S13-1001',
    lines: const [
      OrderLine(
        productId: 'w2',
        name: 'Embroidered Festive Kurti',
        imageAsset: 'assets/images/women-kurti.jpg',
        size: 'M',
        colourName: 'Terracotta',
        quantity: 1,
        unitPricePaise: 159900,
      ),
    ],
    subtotalPaise: 159900,
    deliveryPaise: 0,
    discountPaise: 0,
    totalPaise: 159900,
    status: OrderStatus.shipped,
    placedAt: DateTime.now().subtract(const Duration(days: 2)),
    customerName: 'Demo Customer',
    phone: '98765 43210',
    addressLine: 'House 13, Mall Road, Firozpur — 152002',
    paymentMethod: 'Cash on Delivery',
  );
}

final shopProvider = NotifierProvider<ShopNotifier, ShopState>(
  ShopNotifier.new,
);

/// Admin catalogue state (mock mode): a mutable copy the dashboard manages.
/// In production these writes go to Supabase behind admin RLS policies.
class AdminState {
  const AdminState({
    required this.products,
    required this.categories,
    required this.coupons,
    required this.banners,
  });
  final List<Product> products;
  final List<Category> categories;
  final List<Coupon> coupons;
  final List<BannerItem> banners;

  AdminState copyWith({
    List<Product>? products,
    List<Category>? categories,
    List<Coupon>? coupons,
    List<BannerItem>? banners,
  }) => AdminState(
    products: products ?? this.products,
    categories: categories ?? this.categories,
    coupons: coupons ?? this.coupons,
    banners: banners ?? this.banners,
  );
}

class AdminNotifier extends Notifier<AdminState> {
  @override
  AdminState build() {
    // Seeded lazily from the catalogue futures once they resolve; until then
    // empty lists render skeleton/empty states in the dashboard.
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final categories =
        ref.watch(categoriesProvider).value ?? const <Category>[];
    final coupons = ref.watch(couponsProvider).value ?? const <Coupon>[];
    final banners = ref.watch(bannersProvider).value ?? const <BannerItem>[];
    return AdminState(
      products: [...products],
      categories: [...categories],
      coupons: [...coupons],
      banners: [...banners],
    );
  }

  void upsertProduct(Product product) {
    final products = [...state.products];
    final index = products.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      products[index] = product;
    } else {
      products.insert(0, product);
    }
    state = state.copyWith(products: products);
  }

  void archiveProduct(String id) => state = state.copyWith(
    products: [
      for (final p in state.products)
        if (p.id == id) p.copyWith(isActive: false) else p,
    ],
  );

  void toggleCategory(String id) => state = state.copyWith(
    categories: [
      for (final c in state.categories)
        if (c.id == id) c.copyWith(isActive: !c.isActive) else c,
    ],
  );

  void addCategory(Category category) =>
      state = state.copyWith(categories: [...state.categories, category]);

  void addCoupon(Coupon coupon) =>
      state = state.copyWith(coupons: [...state.coupons, coupon]);

  void addBanner(BannerItem banner) =>
      state = state.copyWith(banners: [...state.banners, banner]);
}

final adminProvider = NotifierProvider<AdminNotifier, AdminState>(
  AdminNotifier.new,
);

/// Cart money helpers shared by cart + checkout.
({int subtotal, int discount, int delivery, int total}) cartTotals(
  List<CartItem> cart,
  List<Product> products,
  Coupon? coupon, {
  bool express = false,
}) {
  final byId = {for (final p in products) p.id: p};
  var subtotal = 0;
  for (final item in cart) {
    final product = byId[item.productId];
    if (product != null) subtotal += product.pricePaise * item.quantity;
  }
  final discount = coupon?.discountFor(subtotal) ?? 0;
  final delivery = cart.isEmpty
      ? 0
      : express
      ? 14900
      : (subtotal - discount >= 99900
            ? 0
            : 4900); // matches store_settings seed (₹49, free ≥ ₹999)
  return (
    subtotal: subtotal,
    discount: discount,
    delivery: delivery,
    total: subtotal - discount + delivery,
  );
}
