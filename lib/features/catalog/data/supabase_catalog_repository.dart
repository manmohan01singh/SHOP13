import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/models.dart';
import 'catalog_repository.dart';

/// Supabase-backed catalogue. Used only when SUPABASE_URL and
/// SUPABASE_PUBLISHABLE_KEY are provided (see docs/backend-setup.md).
/// Row Level Security limits anon reads to active catalogue rows.
/// NOTE: written against supabase/migrations schema; not yet verified
/// against a live project.
class SupabaseCatalogRepository implements CatalogRepository {
  SupabaseCatalogRepository(this._client);
  final SupabaseClient _client;

  String _imageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    // Drive thumbnail endpoint fails CORS on web; lh3 serves the
    // same file with CORS headers.
    final drive = RegExp(r'drive\.google\.com/thumbnail\?id=([^&]+)')
        .firstMatch(path);
    if (drive != null) {
      return 'https://lh3.googleusercontent.com/d/${drive.group(1)}=w2400';
    }
    if (path.startsWith('http')) return path;
    return _client.storage.from('product-images').getPublicUrl(path);
  }

  // Drive catalog: front/back photos of one set share a name and are
  // uploaded under drive/<set>/... in the product-images bucket.
  // Primary (front) first, then sort_order (back next). Seed
  // placeholder paths (products/...) stay ignored until replaced.
  List<String> _remoteImages(List<Map<String, dynamic>> images) {
    final sorted = [...images]
      ..sort((a, b) {
        final ap = a['is_primary'] == true ? 0 : 1;
        final bp = b['is_primary'] == true ? 0 : 1;
        if (ap != bp) return ap - bp;
        return ((a['sort_order'] as num?) ?? 0).compareTo(
          (b['sort_order'] as num?) ?? 0,
        );
      });
    return [
      for (final image in sorted)
        if ((image['storage_path'] as String? ?? '').startsWith('http') ||
            (image['storage_path'] as String? ?? '').startsWith('drive/'))
          _imageUrl(image['storage_path'] as String?),
    ];
  }

  @override
  Future<List<Category>> fetchCategories() async {
    final rows = await _client
        .from('categories')
        .select(
          'id, name, slug, image_path, parent_id, is_active, departments(slug)',
        )
        .eq('is_active', true)
        .order('sort_order');
    return [
      for (final row in rows)
        Category(
          id: row['id'] as String,
          department: Department.fromSlug(
            (row['departments'] as Map?)?['slug'] as String? ?? 'men',
          ),
          name: row['name'] as String,
          slug: row['slug'] as String,
          imageAsset: _categoryImage(row['slug'] as String? ?? ''),
          parentId: row['parent_id'] as String?,
          isActive: row['is_active'] as bool? ?? true,
        ),
    ];
  }

  @override
  Future<List<Product>> fetchProducts() async {
    final rows = await _client
        .from('products')
        .select(
          'id, slug, category_id, brand, name, description, base_price, '
          'compare_at_price, rating_avg, rating_count, sku, is_featured, '
          'is_active, created_at, '
          'departments(slug), product_images(storage_path, is_primary, sort_order), '
          'product_variants(size, colour_name, colour_hex, is_active)',
        )
        .eq('is_active', true)
        .order('created_at', ascending: false);
    return [for (final row in rows) _productFromRow(row)];
  }

  String _categoryImage(String slug) {
    const map = {
      'jackets': 'assets/images/men-jacket-v2.jpg',
      'hoodies': 'assets/images/men-hoodie-v2.jpg',
      'shirts': 'assets/images/men-shirt-v2.jpg',
      't-shirts': 'assets/images/men-tshirt-v2.jpg',
      'jeans': 'assets/images/men-jeans-v2.jpg',
      'trousers': 'assets/images/men-jeans-v2.jpg',
      // Real Drive lower front photo for the Lowers tile.
      'lowers': 'https://lh3.googleusercontent.com/d/1QwIfPYMQE0S2cUb-bxv2mUJyx3m6rWrB=w2400',
      'sweatshirts': 'assets/images/men-hoodie-v2.jpg',
      'traditional': 'assets/images/men-kurta-v2.jpg',
      'kurtis': 'assets/images/women-kurti-v2.jpg',
      'suits': 'assets/images/women-kurti-v2.jpg',
      'dresses': 'assets/images/women-dress-v2.jpg',
      'tops': 'assets/images/women-hoodie-v2.jpg',
      'sarees': 'assets/images/women-saree-v2.jpg',
      'accessories': 'assets/images/women-handbag-v2.jpg',
      'boys': 'assets/images/kids-tshirt-v2.jpg',
      'girls': 'assets/images/women-dress-v2.jpg',
      'sets': 'assets/images/kids-set-v2.jpg',
      'seasonal': 'assets/images/kids-hoodie-v2.jpg',
    };
    final exact = map[slug];
    if (exact != null) return exact;
    // Unknown Kids slugs must never fall back to a grey/men photo.
    if (slug.contains('kids') ||
        slug.contains('girls') ||
        slug.contains('boys')) {
      if (slug.contains('dress') || slug.contains('frock')) {
        return 'assets/images/kids-tshirt-v2.jpg';
      }
      if (slug.contains('set') || slug.contains('co-ord')) {
        return 'assets/images/kids-set-v2.jpg';
      }
      return 'assets/images/kids-hoodie-v2.jpg';
    }
    return 'assets/images/men-hoodie-v2.jpg';
  }

  String _localImage(String slug) {
    const map = {
      'men-oversized-hoodie': 'assets/images/men-hoodie-v2.jpg',
      'men-basic-hoodie': 'assets/images/men-hoodie-v2.jpg',
      'men-street-jacket': 'assets/images/men-jacket-v2.jpg',
      'men-denim-shirt': 'assets/images/men-shirt-v2.jpg',
      'men-casual-t-shirt': 'assets/images/men-tshirt-v2.jpg',
      'men-slim-stretch-jeans': 'assets/images/men-jeans-v2.jpg',
      'women-winter-jacket': 'assets/images/women-jacket-v2.jpg',
      'women-premium-kurti': 'assets/images/women-kurti-v2.jpg',
      'women-casual-dress': 'assets/images/women-dress-v2.jpg',
      'women-traditional-suit-set': 'assets/images/women-kurti-v2.jpg',
      'women-banarasi-silk-saree': 'assets/images/women-saree-v2.jpg',
      'kids-hoodie': 'assets/images/kids-hoodie-v2.jpg',
      'kids-winter-jacket': 'assets/images/kids-hoodie-v2.jpg',
      'kids-casual-set': 'assets/images/kids-set-v2.jpg',
      'kids-checked-shirt': 'assets/images/kids-tshirt-v2.jpg',
      'kids-girls-party-frock': 'assets/images/kids-tshirt-v2.jpg',
    };
    final exact = map[slug];
    if (exact != null) return exact;
    // Unknown Kids slugs must never fall back to a grey/men photo.
    if (slug.contains('kids') ||
        slug.contains('girls') ||
        slug.contains('boys')) {
      if (slug.contains('dress') || slug.contains('frock')) {
        return 'assets/images/kids-tshirt-v2.jpg';
      }
      if (slug.contains('set') || slug.contains('co-ord')) {
        return 'assets/images/kids-set-v2.jpg';
      }
      return 'assets/images/kids-hoodie-v2.jpg';
    }
    return 'assets/images/men-hoodie-v2.jpg';
  }

  Product _productFromRow(Map<String, dynamic> row) {
    final images =
        ((row['product_images'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
          ..sort(
            (a, b) => ((a['sort_order'] as num?) ?? 0).compareTo(
              (b['sort_order'] as num?) ?? 0,
            ),
          );
    final variants = ((row['product_variants'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .where((v) => v['is_active'] != false)
        .toList();
    final sizes = <String>{
      for (final v in variants)
        if (v['size'] != null) v['size'] as String,
    }.toList();
    final colours = <String, ProductColour>{};
    var stock = 20;
    for (final v in variants) {
      final name = v['colour_name'] as String? ?? 'Default';
      final hex =
          int.tryParse(
            (v['colour_hex'] as String? ?? '#D9774E').replaceAll('#', 'FF'),
            radix: 16,
          ) ??
          0xFFD9774E;
      colours[name] = ProductColour(name, hex);
      final inventory = v['inventory'];
      if (inventory is Map) {
        stock += (inventory['quantity'] as num?)?.toInt() ?? 0;
      }
    }
    int paise(Object? value) =>
        (((value as num?)?.toDouble() ?? 0) * 100).round();

    return Product(
      id: row['id'] as String,
      department: Department.fromSlug(
        (row['departments'] as Map?)?['slug'] as String? ?? 'men',
      ),
      categoryId: row['category_id'] as String,
      brand: row['brand'] as String? ?? 'Manjit Collections',
      name: row['name'] as String,
      description: row['description'] as String? ?? '',
      pricePaise: paise(row['base_price']),
      compareAtPaise: row['compare_at_price'] == null
          ? null
          : paise(row['compare_at_price']),
      rating: (row['rating_avg'] as num?)?.toDouble() ?? 0,
      ratingCount: (row['rating_count'] as num?)?.toInt() ?? 0,
      // Seed storage_path values are placeholders (files not uploaded yet),
      // so only real http(s) image URLs are used; otherwise the bundled
      // garment photo for the slug is shown instead of a broken image.
      imageAsset:
          _remoteImages(images).firstOrNull ??
          _localImage(row['slug'] as String? ?? ''),
      galleryAssets: _remoteImages(images).isEmpty
          ? [_localImage(row['slug'] as String? ?? '')]
          : _remoteImages(images),
      sizes: sizes.isEmpty ? const ['Standard'] : sizes,
      colours: colours.isEmpty
          ? const [ProductColour('Default', 0xFFD9774E)]
          : colours.values.toList(),
      stock: stock,
      sku: row['sku'] as String? ?? '',
      isFeatured: row['is_featured'] as bool? ?? false,
      isNew:
          DateTime.tryParse(row['created_at'] as String? ?? '')
              ?.isAfter(DateTime.now().subtract(const Duration(days: 30))) ??
          false,
      isTrending: ((row['rating_count'] as num?)?.toInt() ?? 0) >= 150,
      isBestSeller:
          ((row['rating_avg'] as num?)?.toDouble() ?? 0) >= 4.7 &&
          ((row['rating_count'] as num?)?.toInt() ?? 0) >= 100,
      isActive: row['is_active'] as bool? ?? true,
    );
  }

  @override
  Future<List<BannerItem>> fetchBanners() async {
    final rows = await _client
        .from('banners')
        .select(
          'id, title, subtitle, image_path, departments(slug), categories(slug)',
        )
        .eq('is_active', true)
        .order('sort_order');
    return [
      for (final row in rows)
        BannerItem(
          id: row['id'] as String,
          department: Department.fromSlug(
            (row['departments'] as Map?)?['slug'] as String? ?? 'men',
          ),
          title: row['title'] as String,
          subtitle: row['subtitle'] as String? ?? '',
          imageAsset: 'assets/images/banner-men-v2.jpg',
          categorySlug:
              (row['categories'] as Map?)?['slug'] as String? ?? 'all',
        ),
    ];
  }

  @override
  Future<List<Coupon>> fetchCoupons() async {
    // Coupons are validated server-side in place_order(); the client only
    // needs display hints, so an empty list is safe until a public
    // "active offers" view is exposed.
    return const [];
  }
}
