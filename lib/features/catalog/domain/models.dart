/// Domain models for SHOP13. Money is always integer paise in the app
/// (numeric(12,2) in PostgreSQL) — never floating point.
enum Department {
  men('Men'),
  women('Women'),
  kids('Kids');

  const Department(this.label);
  final String label;

  static Department fromSlug(String slug) => Department.values.firstWhere(
    (d) => d.name == slug,
    orElse: () => Department.men,
  );
}

class Category {
  const Category({
    required this.id,
    required this.department,
    required this.name,
    required this.slug,
    required this.imageAsset,
    this.parentId,
    this.isActive = true,
  });

  final String id;
  final Department department;
  final String name;
  final String slug;
  final String imageAsset;
  final String? parentId;
  final bool isActive;

  Category copyWith({bool? isActive, String? name}) => Category(
    id: id,
    department: department,
    name: name ?? this.name,
    slug: slug,
    imageAsset: imageAsset,
    parentId: parentId,
    isActive: isActive ?? this.isActive,
  );
}

class ProductColour {
  const ProductColour(this.name, this.hex);
  final String name;
  final int hex;
}

class Product {
  const Product({
    required this.id,
    required this.department,
    required this.categoryId,
    required this.brand,
    required this.name,
    required this.description,
    required this.pricePaise,
    this.compareAtPaise,
    required this.rating,
    required this.ratingCount,
    required this.imageAsset,
    this.galleryAssets = const [],
    required this.sizes,
    required this.colours,
    required this.stock,
    required this.sku,
    this.isFeatured = false,
    this.isNew = false,
    this.isTrending = false,
    this.isBestSeller = false,
    this.isActive = true,
  });

  final String id;
  final Department department;
  final String categoryId;
  final String brand;
  final String name;
  final String description;
  final int pricePaise;
  final int? compareAtPaise;
  final double rating;
  final int ratingCount;
  final String imageAsset;
  final List<String> galleryAssets;
  final List<String> sizes;
  final List<ProductColour> colours;
  final int stock;
  final String sku;
  final bool isFeatured;
  final bool isNew;
  final bool isTrending;
  final bool isBestSeller;
  final bool isActive;

  bool get inStock => stock > 0;
  bool get lowStock => stock > 0 && stock <= 5;
  int get discountPercent {
    final compare = compareAtPaise;
    if (compare == null || compare <= pricePaise) return 0;
    return ((compare - pricePaise) * 100 / compare).round();
  }

  List<String> get allImages =>
      galleryAssets.isEmpty ? [imageAsset] : galleryAssets;

  Product copyWith({
    String? name,
    int? pricePaise,
    int? stock,
    bool? isActive,
    Department? department,
    String? categoryId,
  }) => Product(
    id: id,
    department: department ?? this.department,
    categoryId: categoryId ?? this.categoryId,
    brand: brand,
    name: name ?? this.name,
    description: description,
    pricePaise: pricePaise ?? this.pricePaise,
    compareAtPaise: compareAtPaise,
    rating: rating,
    ratingCount: ratingCount,
    imageAsset: imageAsset,
    galleryAssets: galleryAssets,
    sizes: sizes,
    colours: colours,
    stock: stock ?? this.stock,
    sku: sku,
    isFeatured: isFeatured,
    isNew: isNew,
    isTrending: isTrending,
    isBestSeller: isBestSeller,
    isActive: isActive ?? this.isActive,
  );
}

class BannerItem {
  const BannerItem({
    required this.id,
    required this.department,
    required this.title,
    required this.subtitle,
    required this.imageAsset,
    required this.categorySlug,
  });
  final String id;
  final Department department;
  final String title;
  final String subtitle;
  final String imageAsset;
  final String categorySlug;
}

class Coupon {
  const Coupon({
    required this.code,
    required this.description,
    required this.percentOff,
    required this.maxDiscountPaise,
    required this.minSubtotalPaise,
  });
  final String code;
  final String description;
  final int percentOff;
  final int maxDiscountPaise;
  final int minSubtotalPaise;

  int discountFor(int subtotalPaise) {
    if (subtotalPaise < minSubtotalPaise) return 0;
    final raw = subtotalPaise * percentOff ~/ 100;
    return raw > maxDiscountPaise ? maxDiscountPaise : raw;
  }
}

class CartItem {
  const CartItem({
    required this.productId,
    required this.size,
    required this.colourName,
    required this.quantity,
  });
  final String productId;
  final String size;
  final String colourName;
  final int quantity;

  String get key => '$productId|$size|$colourName';

  CartItem copyWith({int? quantity}) => CartItem(
    productId: productId,
    size: size,
    colourName: colourName,
    quantity: quantity ?? this.quantity,
  );
}

enum OrderStatus {
  placed('Order Placed'),
  confirmed('Confirmed'),
  packing('Packing'),
  readyToShip('Ready to Ship'),
  shipped('Shipped'),
  outForDelivery('Out for Delivery'),
  delivered('Delivered');

  const OrderStatus(this.label);
  final String label;
}

class OrderLine {
  const OrderLine({
    required this.productId,
    required this.name,
    required this.imageAsset,
    required this.size,
    required this.colourName,
    required this.quantity,
    required this.unitPricePaise,
  });
  final String productId;
  final String name;
  final String imageAsset;
  final String size;
  final String colourName;
  final int quantity;
  final int unitPricePaise;
  int get totalPaise => unitPricePaise * quantity;
}

class ShopOrder {
  const ShopOrder({
    required this.id,
    required this.number,
    required this.lines,
    required this.subtotalPaise,
    required this.deliveryPaise,
    required this.discountPaise,
    required this.totalPaise,
    required this.status,
    required this.placedAt,
    required this.customerName,
    required this.phone,
    required this.addressLine,
    required this.paymentMethod,
  });

  final String id;
  final String number;
  final List<OrderLine> lines;
  final int subtotalPaise;
  final int deliveryPaise;
  final int discountPaise;
  final int totalPaise;
  final OrderStatus status;
  final DateTime placedAt;
  final String customerName;
  final String phone;
  final String addressLine;
  final String paymentMethod;

  ShopOrder copyWith({OrderStatus? status}) => ShopOrder(
    id: id,
    number: number,
    lines: lines,
    subtotalPaise: subtotalPaise,
    deliveryPaise: deliveryPaise,
    discountPaise: discountPaise,
    totalPaise: totalPaise,
    status: status ?? this.status,
    placedAt: placedAt,
    customerName: customerName,
    phone: phone,
    addressLine: addressLine,
    paymentMethod: paymentMethod,
  );
}

class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.name,
    required this.phone,
    required this.line,
    required this.city,
    required this.pinCode,
  });
  final String id;
  final String label;
  final String name;
  final String phone;
  final String line;
  final String city;
  final String pinCode;
  String get summary => '$line, $city — $pinCode';
}

class ShopUser {
  const ShopUser({required this.name, required this.phone, this.email});
  final String name;
  final String phone;
  final String? email;
}

/// Indian-format rupee string from paise, e.g. 129900 -> ₹1,299
String formatRupees(int paise) {
  final rupees = paise ~/ 100;
  final s = rupees.toString();
  if (s.length <= 3) return '₹$s';
  final last3 = s.substring(s.length - 3);
  var rest = s.substring(0, s.length - 3);
  final parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '₹${parts.join(',')},$last3';
}
