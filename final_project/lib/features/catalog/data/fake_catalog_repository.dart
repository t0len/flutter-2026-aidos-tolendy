import '../../../core/api/api_exception.dart';
import '../model/catalog_result.dart';
import '../model/product.dart';
import '../model/product_dimensions.dart';
import '../model/product_page.dart';
import '../model/product_review.dart';
import 'catalog_repository.dart';

class FakeCatalogRepository implements CatalogRepository {
  FakeCatalogRepository({this.delay = const Duration(milliseconds: 400)});

  static const _names = [
    'Desk Lamp',
    'Kettle',
    'Bed Sheets',
    'Pillow',
    'Laundry Basket',
    'Extension Cord',
    'Mini Fridge',
    'Shower Caddy',
    'Hangers (10)',
    'Coffee Mug',
    'Backpack Hook',
    'Door Mirror',
    'Rice Cooker',
    'Desk Organizer',
    'Towel Set',
  ];
  static const _categories = [
    'furniture',
    'kitchen-accessories',
    'home-decoration',
  ];

  static final List<Product> products = [
    for (var i = 0; i < 45; i++)
      Product(
        id: i + 1,
        title: '${_names[i % _names.length]} ${i ~/ _names.length + 1}',
        description:
            'A sturdy ${_names[i % _names.length].toLowerCase()} '
            'that fits a small dorm room.',
        category: _categories[i % _categories.length],
        price: 5 + (i * 7 % 60).toDouble(),
        rating: 3 + (i % 20) / 10,
        stock: i % 9 == 0 ? 0 : 10 + i,
        thumbnail: '',
        brand: i.isEven ? 'DormCo' : null,
        dimensions: ProductDimensions(width: 20.0 + i, height: 10, depth: 15),
        reviews: [
          ProductReview(
            rating: 4,
            comment: 'Works great in my room.',
            reviewerName: 'Dana K.',
            reviewerEmail: 'dana.k@example.com',
            date: DateTime.utc(2026, 9, 1 + i % 28),
          ),
        ],
      ),
  ];

  final Duration delay;
  ApiException? failure;
  DateTime? offlineCache;
  int requests = 0;

  @override
  Future<CatalogResult> fetchPage({
    required String query,
    required int skip,
  }) async {
    requests++;
    await Future<void>.delayed(delay);
    final error = failure;
    final cacheTime = offlineCache;
    final matches = products
        .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
    final items = matches.skip(skip).take(CatalogRepository.pageSize).toList();
    final page = ProductPage(items: items, total: matches.length, skip: skip);
    if (error is NoConnectionException &&
        cacheTime != null &&
        skip == 0 &&
        query.isEmpty) {
      return CatalogResult(page, fromCache: true, savedAt: cacheTime);
    }
    if (error != null) throw error;
    return CatalogResult(page);
  }

  @override
  Future<Product> getById(int id) async {
    await Future<void>.delayed(delay);
    final error = failure;
    if (error != null) throw error;
    for (final p in products) {
      if (p.id == id) return p;
    }
    throw NotFoundException('/products/$id');
  }
}
