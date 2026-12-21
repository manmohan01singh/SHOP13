import 'models.dart';

/// Forgiving product search.
///
/// People type "s", "shrt", "hoodi", "kurta" — exact substring matching
/// returned "No matches" for all of those. Scoring instead:
/// exact word > word prefix > substring > subsequence > small typo,
/// with everyday synonyms (tee = t-shirt, coat = jacket, ...).
/// A product matches when every query token scores above zero.

const _synonyms = <String, List<String>>{
  'tee': ['t-shirt', 'tshirt'],
  'tshirt': ['t-shirt'],
  'coat': ['jacket'],
  'jacket': ['coat'],
  'hoodie': ['hooded', 'sweatshirt'],
  'sweatshirt': ['hoodie'],
  'pant': ['trouser', 'jeans'],
  'pants': ['trousers', 'jeans'],
  'trouser': ['pants'],
  'denim': ['jeans'],
  'ethnic': ['kurta', 'kurti', 'saree', 'suit', 'traditional'],
  'traditional': ['kurta', 'kurti', 'saree', 'suit'],
  'makeup': ['beauty', 'glow'],
  'bag': ['tote', 'handbag'],
  'handbag': ['tote'],
  'winter': ['jacket', 'coat', 'hoodie'],
  'kids': ['kid'],
  'kid': ['kids'],
  'men': ['man'],
  'women': ['woman', 'ladies'],
  'ladies': ['women'],
  'shirt': ['shirts'],
  'shirts': ['shirt'],
};

String _normalize(String value) =>
    value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();

List<String> _words(String value) =>
    _normalize(value).split(' ').where((w) => w.isNotEmpty).toList();

bool _isSubsequence(String needle, String haystack) {
  var i = 0;
  for (var j = 0; j < haystack.length && i < needle.length; j++) {
    if (needle[i] == haystack[j]) i++;
  }
  return i == needle.length;
}

/// Levenshtein distance, capped early above [max].
int _editDistance(String a, String b, int max) {
  if ((a.length - b.length).abs() > max) return max + 1;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final curr = List<int>.filled(b.length + 1, 0)..[0] = i;
    var rowMin = curr[0];
    for (var j = 1; j <= b.length; j++) {
      final cost = a[i - 1] == b[j - 1] ? 0 : 1;
      curr[j] = [
        prev[j] + 1,
        curr[j - 1] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
      if (curr[j] < rowMin) rowMin = curr[j];
    }
    if (rowMin > max) return max + 1;
    prev = curr;
  }
  return prev[b.length];
}

int _tokenScore(String token, List<String> words) {
  var best = 0;
  final variants = [token, ...?_synonyms[token]];
  for (final variant in variants) {
    for (final word in words) {
      if (word == variant) {
        best = best < 100 ? 100 : best;
      } else if (word.startsWith(variant)) {
        // "s" -> Shirt, Street, Slim; "sh" -> Shirt.
        final score = 70 + (variant.length * 4).clamp(0, 20);
        if (score > best) best = score;
      } else if (variant.length >= 3 && word.contains(variant)) {
        if (best < 55) best = 55;
      } else if (variant.length >= 3 && _isSubsequence(variant, word)) {
        // "shrt" -> shirt, "hodie" -> hoodie.
        if (best < 45) best = 45;
      } else if (variant.length >= 4 &&
          _editDistance(variant, word, 2) <= (variant.length > 6 ? 2 : 1)) {
        if (best < 40) best = 40;
      }
    }
  }
  return best;
}

/// Score for [product] against [query]; 0 means no match.
/// [categoryName] lets "jackets" find products via their category too.
int productSearchScore(Product product, String query, {String? categoryName}) {
  final tokens = _words(query);
  if (tokens.isEmpty) return 1;
  // Sizes are searchable, kids ages in plain words too: "7 years",
  // "6-7Y" and "age 7" all find a 6-7Y product.
  final sizeWords = product.sizes
      .map((size) {
        final m = RegExp(r'^(\d+)-(\d+)Y$').firstMatch(size);
        if (m == null) return size;
        final ages = [
          for (var a = int.parse(m.group(1)!); a <= int.parse(m.group(2)!); a++)
            '$a',
        ].join(' ');
        return '$size $ages years year age';
      })
      .join(' ');
  final words = _words(
    '${product.name} ${product.brand} ${product.department.label} '
    '${categoryName ?? ''} ${product.description} $sizeWords '
    '${product.colours.map((c) => c.name).join(' ')}',
  );
  var total = 0;
  for (final token in tokens) {
    final score = _tokenScore(token, words);
    if (score == 0) return 0;
    total += score;
  }
  return total;
}
