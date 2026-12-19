import '../domain/models.dart';
import 'catalog_repository.dart';
import 'seed_data.dart';

/// Development/mock catalogue. Clearly a demo data source: prices, stock
/// and ratings are seed values, replaced by Supabase rows in production.
class MockCatalogRepository implements CatalogRepository {
  const MockCatalogRepository();

  @override
  Future<List<Category>> fetchCategories() async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return seedCategories;
  }

  @override
  Future<List<Product>> fetchProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
    return seedProducts;
  }

  @override
  Future<List<BannerItem>> fetchBanners() async => seedBanners;

  @override
  Future<List<Coupon>> fetchCoupons() async => seedCoupons;
}
