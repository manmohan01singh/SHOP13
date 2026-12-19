import '../domain/models.dart';

/// Catalogue data source. The UI only ever talks to this interface, so the
/// mock implementation can be swapped for Supabase without touching screens.
abstract interface class CatalogRepository {
  Future<List<Category>> fetchCategories();
  Future<List<Product>> fetchProducts();
  Future<List<BannerItem>> fetchBanners();
  Future<List<Coupon>> fetchCoupons();
}
