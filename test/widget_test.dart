import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shop13/app.dart';
import 'package:shop13/features/catalog/data/seed_data.dart';
import 'package:shop13/features/catalog/domain/models.dart';
import 'package:shop13/features/catalog/domain/search.dart';
import 'package:shop13/features/shop/shop_state.dart';

void main() {
  test('money formatting uses Indian grouping', () {
    expect(formatRupees(79900), '₹799');
    expect(formatRupees(129900), '₹1,299');
    expect(formatRupees(12345600), '₹1,23,456');
  });

  test('departments keep same-named categories separate', () {
    final menJackets = seedCategories
        .where((c) => c.department == Department.men && c.slug == 'jackets')
        .single;
    final womenJackets = seedCategories
        .where((c) => c.department == Department.women && c.slug == 'jackets')
        .single;
    expect(menJackets.id, isNot(womenJackets.id));

    final menProducts = seedProducts
        .where((p) => p.categoryId == menJackets.id)
        .toList();
    expect(menProducts, isNotEmpty);
    expect(menProducts.every((p) => p.department == Department.men), isTrue);
  });

  test('seed catalogue covers all departments with stock and prices', () {
    for (final department in Department.values) {
      final products = seedProducts
          .where((p) => p.department == department)
          .toList();
      expect(
        products.length,
        greaterThanOrEqualTo(5),
        reason: department.label,
      );
      expect(products.every((p) => p.pricePaise > 0), isTrue);
      expect(products.every((p) => p.sizes.isNotEmpty), isTrue);
      expect(products.every((p) => p.colours.isNotEmpty), isTrue);
    }
  });

  test('cart totals apply coupon cap and free delivery threshold', () {
    final product = seedProducts.first; // ₹1,499 hoodie
    final cart = [
      CartItem(
        productId: product.id,
        size: 'M',
        colourName: 'Cream',
        quantity: 2,
      ),
    ];
    final coupon = seedCoupons.firstWhere((c) => c.code == 'WELCOME10');
    final totals = cartTotals(cart, seedProducts, coupon);
    expect(totals.subtotal, 299800);
    expect(totals.discount, 29980); // 10% under the ₹300 cap
    expect(totals.delivery, 0); // above ₹999 after discount
    expect(totals.total, totals.subtotal - totals.discount);
  });

  testWidgets('welcome screen renders with Get Started', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: Shop13App()));
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.textContaining('Live in'), findsOneWidget);
  });

  testWidgets('guest can reach home and see departments', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: Shop13App()));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.tap(find.text('Browse the store first'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.text('Men'), findsWidgets);
    expect(find.text('Women'), findsWidgets);
    expect(find.text('Kids'), findsWidgets);
  });
  test('fuzzy search finds shirts from partial and typo queries', () {
    final men = seedProducts.where((p) => p.department == Department.men);
    int score(String q, Product p) => productSearchScore(p, q);
    // Single letter prefix: "s" must return results, not "No matches".
    expect(men.where((p) => score('s', p) > 0), isNotEmpty);
    // Partial word and typo.
    expect(men.where((p) => score('shir', p) > 0), isNotEmpty);
    expect(men.where((p) => score('shrt', p) > 0), isNotEmpty);
    expect(men.where((p) => score('hodie', p) > 0), isNotEmpty);
    // Synonym: tee finds the t-shirt.
    expect(
      men.where((p) => score('tee', p) > 0).map((p) => p.name),
      contains(contains('Tee')),
    );
    // Nonsense still returns nothing.
    expect(men.where((p) => score('xyzqq', p) > 0), isEmpty);
  });
}
