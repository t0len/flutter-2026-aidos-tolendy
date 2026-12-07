import 'package:dormcart/features/catalog/model/product.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> productJson() => {
  'id': 1,
  'title': 'Desk Lamp',
  'description': 'Bright',
  'category': 'home-decoration',
  'price': 12,
  'rating': 4.5,
  'stock': 3,
  'thumbnail': 'https://cdn.test/1.png',
  'dimensions': {'width': 10, 'height': 20.5, 'depth': 5},
  'reviews': [
    {
      'rating': 5,
      'comment': 'Great',
      'reviewerName': 'Dana',
      'reviewerEmail': 'dana@test.com',
      'date': '2026-05-23T08:56:21.618Z',
    },
  ],
};

void main() {
  test(
    'fromJson parses nested dimensions and reviews; brand may be absent',
    () {
      final p = Product.fromJson(productJson());

      expect(p.price, 12.0);
      expect(p.brand, isNull);
      expect(p.dimensions.height, 20.5);
      expect(p.dimensions.volumeLitres, closeTo(1.025, 0.001));
      expect(p.reviews.single.reviewerEmail, 'dana@test.com');
    },
  );

  test('toJson round-trips', () {
    final p = Product.fromJson(productJson());
    final again = Product.fromJson(p.toJson());
    expect(again.toJson(), p.toJson());
  });

  test('a wrong type names the field', () {
    final json = productJson()..['price'] = '12';
    expect(
      () => Product.fromJson(json),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('price'),
        ),
      ),
    );
  });
}
