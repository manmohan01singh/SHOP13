import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';

import '../catalog/data/catalog_repository.dart';
import '../catalog/data/mock_catalog_repository.dart';
import '../catalog/domain/models.dart';

/// Repository provider — swap MockCatalogRepository for a Supabase
/// implementation here; no screen changes needed.
final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => const MockCatalogRepository(),
);

// Seed fetches from the repository. These are private: the public
// catalogue providers below derive from admin state once seeded, so an
// admin edit (price, archive, new banner/coupon/category) is what the
// storefront reads — one source of truth (audit P0-9). Before seeding
// completes they await the seed, preserving loading/error states.
final _seedCategoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchCategories(),
);

final _seedProductsProvider = FutureProvider<List<Product>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchProducts(),
);

final _seedBannersProvider = FutureProvider<List<BannerItem>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchBanners(),
);

final _seedCouponsProvider = FutureProvider<List<Coupon>>(
  (ref) => ref.watch(catalogRepositoryProvider).fetchCoupons(),
);

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final admin = ref.watch(adminProvider);
  if (admin.categoriesSeeded) return admin.categories;
  return ref.watch(_seedCategoriesProvider.future);
});

final productsProvider = FutureProvider<List<Product>>((ref) async {
  final admin = ref.watch(adminProvider);
  if (admin.productsSeeded) return admin.products;
  return ref.watch(_seedProductsProvider.future);
});

final bannersProvider = FutureProvider<List<BannerItem>>((ref) async {
  final admin = ref.watch(adminProvider);
  if (admin.bannersSeeded) return admin.banners;
  return ref.watch(_seedBannersProvider.future);
});

final couponsProvider = FutureProvider<List<Coupon>>((ref) async {
  final admin = ref.watch(adminProvider);
  if (admin.couponsSeeded) return admin.coupons;
  return ref.watch(_seedCouponsProvider.future);
});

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
  /// Set on sign-out so a late persistence restore cannot resurrect the
  /// previous account's bag/wishlist (audit P0-21).
  final bool _sessionCleared = false;

  // Persistence (audit P0-8): cart/wishlist/location survive refresh.
  // Saves are serialized: rapid mutations (add, qty, remove) used to
  // race, and an older write landing last resurrected removed items.
  Future<void> _saveChain = Future.value();

  Future<void> _save() {
    final snapshot = state;
    _saveChain = _saveChain.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          'shop13_cart',
          jsonEncode([
            for (final c in snapshot.cart)
              {
                'id': c.productId,
                'size': c.size,
                'colour': c.colourName,
                'qty': c.quantity,
              },
          ]),
        );
        await prefs.setStringList(
          'shop13_wishlist',
          snapshot.wishlist.toList(),
        );
        // Orders/addresses/profile persist too — user data must
        // never vanish on refresh (owner order 21 Dec 2026).
        await prefs.setString(
          'shop13_orders',
          jsonEncode([
            for (final o in snapshot.orders)
              {
                'id': o.id,
                'number': o.number,
                'lines': [
                  for (final l in o.lines)
                    {
                      'productId': l.productId,
                      'name': l.name,
                      'imageAsset': l.imageAsset,
                      'size': l.size,
                      'colourName': l.colourName,
                      'quantity': l.quantity,
                      'unitPricePaise': l.unitPricePaise,
                    },
                ],
                'subtotalPaise': o.subtotalPaise,
                'deliveryPaise': o.deliveryPaise,
                'discountPaise': o.discountPaise,
                'totalPaise': o.totalPaise,
                'status': o.status.name,
                'placedAt': o.placedAt.toIso8601String(),
                'customerName': o.customerName,
                'phone': o.phone,
                'addressLine': o.addressLine,
                'paymentMethod': o.paymentMethod,
              },
          ]),
        );
        await prefs.setString(
          'shop13_addresses',
          jsonEncode([
            for (final a in snapshot.addresses)
              {
                'id': a.id,
                'label': a.label,
                'name': a.name,
                'phone': a.phone,
                'line': a.line,
                'city': a.city,
                'pinCode': a.pinCode,
              },
          ]),
        );
        if (snapshot.user != null) {
          await prefs.setString(
            'shop13_user',
            jsonEncode({
              'name': snapshot.user!.name,
              'phone': snapshot.user!.phone,
              'email': snapshot.user!.email,
            }),
          );
        }
        await prefs.setString('shop13_location', snapshot.location);
        await prefs.setString('shop13_department', snapshot.department.name);
      } catch (_) {
        // Persistence is best-effort in demo mode.
      }
    });
    return _saveChain;
  }

  /// Corruption guard: every persisted value is validated on its own,
  /// so one bad entry (old schema, truncated write, hand-edited
  /// storage) drops only itself — never the whole bag/wishlist, and
  /// never crashes restore. Quantities clamp, duplicates merge,
  /// sizes cap so a corrupt payload cannot bloat state.
  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    // Storage v2: clear seeded/demo bag+wishlist from older builds
    // once, so a fresh guest never inherits 14 seeded items.
    if (prefs.getInt('shop13_storage_version') != 2) {
      await prefs.remove('shop13_cart');
      await prefs.remove('shop13_wishlist');
      await prefs.setInt('shop13_storage_version', 2);
    }
    final cart = <CartItem>[];
    try {
      final cartJson = prefs.getString('shop13_cart');
      if (cartJson != null && cartJson.length <= 100000) {
        final decoded = jsonDecode(cartJson);
        if (decoded is List) {
          final byKey = <String, CartItem>{};
          for (final raw in decoded.take(50)) {
            if (raw is! Map) continue;
            final id = raw['id'];
            final size = raw['size'];
            final colour = raw['colour'];
            final qty = raw['qty'];
            if (id is! String || id.isEmpty || id.length > 64) continue;
            if (size is! String || size.isEmpty || size.length > 16) {
              continue;
            }
            if (colour is! String || colour.isEmpty || colour.length > 40) {
              continue;
            }
            final quantity = qty is num ? qty.toInt().clamp(1, 99) : 1;
            final item = CartItem(
              productId: id,
              size: size,
              colourName: colour,
              quantity: quantity,
            );
            final existing = byKey[item.key];
            byKey[item.key] = existing == null
                ? item
                : existing.copyWith(
                    quantity: (existing.quantity + quantity).clamp(1, 99),
                  );
          }
          cart.addAll(byKey.values);
        }
      }
    } catch (_) {
      // Corrupt cart JSON: start with an empty bag, keep the rest.
    }
    if (_sessionCleared) return;
    Set<String> wishlist;
    try {
      wishlist = (prefs.getStringList('shop13_wishlist') ?? [])
          .where((id) => id.isNotEmpty && id.length <= 64)
          .take(200)
          .toSet();
    } catch (_) {
      wishlist = state.wishlist;
    }
    String location;
    try {
      final saved = prefs.getString('shop13_location');
      location = (saved != null && saved.isNotEmpty && saved.length <= 80)
          ? saved
          : state.location;
    } catch (_) {
      location = state.location;
    }
    // Restore orders/addresses/profile; old S13- order numbers
    // display as MC- (data itself untouched otherwise).
    var orders = <ShopOrder>[];
    try {
      final raw = prefs.getString('shop13_orders');
      if (raw != null) {
        for (final o in (jsonDecode(raw) as List).take(100)) {
          if (o is! Map) continue;
          orders.add(
            ShopOrder(
              id: '${o['id']}',
              number: '${o['number']}'.replaceFirst('S13-', 'MC-'),
              lines: [
                for (final l in (o['lines'] as List? ?? []))
                  if (l is Map)
                    OrderLine(
                      productId: '${l['productId']}',
                      name: '${l['name']}',
                      imageAsset: '${l['imageAsset']}',
                      size: '${l['size']}',
                      colourName: '${l['colourName']}',
                      quantity: (l['quantity'] as num? ?? 1).toInt(),
                      unitPricePaise: (l['unitPricePaise'] as num? ?? 0)
                          .toInt(),
                    ),
              ],
              subtotalPaise: (o['subtotalPaise'] as num? ?? 0).toInt(),
              deliveryPaise: (o['deliveryPaise'] as num? ?? 0).toInt(),
              discountPaise: (o['discountPaise'] as num? ?? 0).toInt(),
              totalPaise: (o['totalPaise'] as num? ?? 0).toInt(),
              status: OrderStatus.values.firstWhere(
                (v) => v.name == o['status'],
                orElse: () => OrderStatus.placed,
              ),
              placedAt: DateTime.tryParse('${o['placedAt']}') ?? DateTime.now(),
              customerName: '${o['customerName']}',
              phone: '${o['phone']}',
              addressLine: '${o['addressLine']}',
              paymentMethod: '${o['paymentMethod']}',
            ),
          );
        }
      }
    } catch (_) {}
    var addresses = <SavedAddress>[];
    try {
      final raw = prefs.getString('shop13_addresses');
      if (raw != null) {
        for (final a in (jsonDecode(raw) as List).take(20)) {
          if (a is! Map) continue;
          addresses.add(
            SavedAddress(
              id: '${a['id']}',
              label: '${a['label']}',
              name: '${a['name']}',
              phone: '${a['phone']}',
              line: '${a['line']}',
              city: '${a['city']}',
              pinCode: '${a['pinCode']}',
            ),
          );
        }
      }
    } catch (_) {}
    ShopUser? user;
    try {
      final raw = prefs.getString('shop13_user');
      if (raw != null) {
        final u = jsonDecode(raw) as Map;
        user = ShopUser(
          name: '${u['name']}',
          phone: '${u['phone']}',
          email: u['email'] as String?,
        );
      }
    } catch (_) {}
    // Drive catalog is Men-only right now: always open on Men,
    // never restore a saved Women/Kids department.
    const department = Department.men;
    // Do not clobber anything the user did while restore was in
    // flight: only fill slices that are still at their defaults.
    state = state.copyWith(
      cart: state.cart.isEmpty ? cart : state.cart,
      wishlist: state.wishlist.isEmpty ? wishlist : state.wishlist,
      location: location,
      department: department,
      orders: state.orders.isEmpty ? orders : state.orders,
      addresses: state.addresses.isEmpty ? addresses : state.addresses,
      user: state.user ?? user,
    );
  }

  @override
  ShopState build() {
    Future.microtask(_restore);
    // Guest starts truly empty: no sample order/address/bag/wishlist.
    return const ShopState();
  }

  void setDepartment(Department department) {
    state = state.copyWith(department: department);
    _save();
  }

  void setLocation(String location) {
    state = state.copyWith(location: location);
    _save();
  }

  void signIn(ShopUser user) {
    state = state.copyWith(user: user);
    _save();
  }

  /// Clears every account-scoped slice (audit P0-21): bag, wishlist,
  /// orders (including the sample), addresses, coupon and recently
  /// viewed — then persists the empty bag/wishlist so a refresh cannot
  /// bring them back. Device preferences (location, notifications,
  /// department) intentionally stay.
  void signOut() {
    // User data safe: sign-out never deletes cart/wishlist/orders/
    // addresses (owner order 21 Dec 2026).
    state = state.copyWith(clearUser: true, clearCoupon: true);
  }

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
    _save();
  }

  void removeFromCart(String key) {
    state = state.copyWith(
      cart: state.cart.where((c) => c.key != key).toList(),
    );
    _save();
  }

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

  void addAddress(SavedAddress address) {
    state = state.copyWith(addresses: [...state.addresses, address]);
    _save();
  }

  void placeOrder(ShopOrder order) {
    state = state.copyWith(
      orders: [order, ...state.orders],
      cart: const [],
      clearCoupon: true,
    );
    // Persist the emptied bag, or a refresh resurrects ordered items.
    _save();
  }

  void updateOrderStatus(String orderId, OrderStatus status) {
    state = state.copyWith(
      orders: [
        for (final order in state.orders)
          if (order.id == orderId) order.copyWith(status: status) else order,
      ],
    );
    _save();
  }
}

final shopProvider = NotifierProvider<ShopNotifier, ShopState>(
  ShopNotifier.new,
);

/// Admin catalogue state: the single source of truth for the storefront
/// once seeded from the repository (audit P0-9). In production these
/// writes go to Supabase behind admin RLS policies; locally they are
/// what products/categories/banners/coupons providers return.
class AdminState {
  const AdminState({
    required this.products,
    required this.categories,
    required this.coupons,
    required this.banners,
    this.productsSeeded = false,
    this.categoriesSeeded = false,
    this.couponsSeeded = false,
    this.bannersSeeded = false,
  });
  final List<Product> products;
  final List<Category> categories;
  final List<Coupon> coupons;
  final List<BannerItem> banners;

  /// Per-collection: true once the repository seed has been adopted.
  /// Until then the public providers await the seed (loading/error),
  /// and admin mutations are merged with the seed when it lands.
  final bool productsSeeded;
  final bool categoriesSeeded;
  final bool couponsSeeded;
  final bool bannersSeeded;

  AdminState copyWith({
    List<Product>? products,
    List<Category>? categories,
    List<Coupon>? coupons,
    List<BannerItem>? banners,
    bool? productsSeeded,
    bool? categoriesSeeded,
    bool? couponsSeeded,
    bool? bannersSeeded,
  }) => AdminState(
    products: products ?? this.products,
    categories: categories ?? this.categories,
    coupons: coupons ?? this.coupons,
    banners: banners ?? this.banners,
    productsSeeded: productsSeeded ?? this.productsSeeded,
    categoriesSeeded: categoriesSeeded ?? this.categoriesSeeded,
    couponsSeeded: couponsSeeded ?? this.couponsSeeded,
    bannersSeeded: bannersSeeded ?? this.bannersSeeded,
  );
}

class AdminNotifier extends Notifier<AdminState> {
  /// Survives build() reruns (seed resolving/invalidating) so admin
  /// edits are never wiped by a catalogue refresh.
  AdminState? _current;

  @override
  AdminState build() {
    var next =
        _current ??
        const AdminState(
          products: [],
          categories: [],
          coupons: [],
          banners: [],
        );
    final seedProducts = ref.watch(_seedProductsProvider).value;
    if (!next.productsSeeded && seedProducts != null) {
      next = next.copyWith(
        products: _merge(next.products, seedProducts, (p) => p.id),
        productsSeeded: true,
      );
    }
    final seedCategories = ref.watch(_seedCategoriesProvider).value;
    if (!next.categoriesSeeded && seedCategories != null) {
      next = next.copyWith(
        categories: _merge(next.categories, seedCategories, (c) => c.id),
        categoriesSeeded: true,
      );
    }
    final seedCoupons = ref.watch(_seedCouponsProvider).value;
    if (!next.couponsSeeded && seedCoupons != null) {
      next = next.copyWith(
        coupons: _merge(next.coupons, seedCoupons, (c) => c.code),
        couponsSeeded: true,
      );
    }
    final seedBanners = ref.watch(_seedBannersProvider).value;
    if (!next.bannersSeeded && seedBanners != null) {
      next = next.copyWith(
        banners: _merge(next.banners, seedBanners, (b) => b.id),
        bannersSeeded: true,
      );
    }
    _current = next;
    return next;
  }

  /// Admin items added before the seed landed stay first; seed items
  /// with the same key are not duplicated.
  List<T> _merge<T>(List<T> admin, List<T> seed, String Function(T) key) {
    final adminKeys = admin.map(key).toSet();
    return [...admin, ...seed.where((item) => !adminKeys.contains(key(item)))];
  }

  void _set(AdminState next) {
    _current = next;
    state = next;
  }

  /// Best-effort Supabase sync for admin product edits. Only runs
  /// when Supabase is configured AND an admin is signed in; RLS
  /// decides. Local state stays the storefront source either way,
  /// and a sync failure is logged, never hidden as success.
  void _syncProduct(Product product) {
    if (!AppConfig.hasSupabase) return;
    final client = Supabase.instance.client;
    if (client.auth.currentUser == null) return;
    final uuid = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    );
    if (!uuid.hasMatch(product.id)) return; // local-only new item
    client
        .from('products')
        .update({
          'name': product.name,
          'brand': product.brand,
          'description': product.description,
          'base_price': product.pricePaise / 100,
          'compare_at_price': (product.compareAtPaise ?? 0) / 100,
          'is_active': product.isActive,
          'is_featured': product.isFeatured,
        })
        .eq('id', product.id)
        .then(
          (_) {},
          onError: (Object e) =>
              debugPrint('Manjit Collections admin product sync failed: $e'),
        );
  }

  void upsertProduct(Product product) {
    _syncProduct(product);
    final products = [...state.products];
    final index = products.indexWhere((p) => p.id == product.id);
    if (index >= 0) {
      products[index] = product;
    } else {
      products.insert(0, product);
    }
    _set(state.copyWith(products: products));
  }

  void archiveProduct(String id) {
    for (final p in state.products) {
      if (p.id == id) _syncProduct(p.copyWith(isActive: false));
    }
    _set(
      state.copyWith(
        products: [
          for (final p in state.products)
            if (p.id == id) p.copyWith(isActive: false) else p,
        ],
      ),
    );
  }

  void toggleCategory(String id) => _set(
    state.copyWith(
      categories: [
        for (final c in state.categories)
          if (c.id == id) c.copyWith(isActive: !c.isActive) else c,
      ],
    ),
  );

  void setProductActive(String id, bool active) {
    for (final p in state.products) {
      if (p.id == id) _syncProduct(p.copyWith(isActive: active));
    }
    _set(
      state.copyWith(
        products: [
          for (final p in state.products)
            if (p.id == id) p.copyWith(isActive: active) else p,
        ],
      ),
    );
  }

  void addCategory(Category category) =>
      _set(state.copyWith(categories: [...state.categories, category]));

  /// Edit an existing category in place (name/department/image/active),
  /// keeping its position in the rail.
  void upsertCategory(Category category) {
    final categories = [...state.categories];
    final index = categories.indexWhere((c) => c.id == category.id);
    if (index >= 0) {
      categories[index] = category;
    } else {
      categories.add(category);
    }
    _set(state.copyWith(categories: categories));
  }

  void addCoupon(Coupon coupon) =>
      _set(state.copyWith(coupons: [...state.coupons, coupon]));

  void updateCoupon(String oldCode, Coupon coupon) => _set(
    state.copyWith(
      coupons: [
        for (final c in state.coupons)
          if (c.code == oldCode) coupon else c,
      ],
    ),
  );

  void deleteCoupon(String code) => _set(
    state.copyWith(
      coupons: state.coupons.where((c) => c.code != code).toList(),
    ),
  );

  void updateBanner(BannerItem banner) => _set(
    state.copyWith(
      banners: [
        for (final b in state.banners)
          if (b.id == banner.id) banner else b,
      ],
    ),
  );

  void deleteBanner(String id) => _set(
    state.copyWith(banners: state.banners.where((b) => b.id != id).toList()),
  );

  /// Banner priority is list order: home shows the first banner per
  /// department, so a new banner goes first and shows immediately
  /// (audit P0-9). No priority field exists on BannerItem yet.
  void addBanner(BannerItem banner) =>
      _set(state.copyWith(banners: [banner, ...state.banners]));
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
