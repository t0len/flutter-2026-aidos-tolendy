import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/json_field.dart';
import '../../../core/storage/file_cache.dart';
import '../model/catalog_result.dart';
import '../model/product.dart';
import '../model/product_page.dart';
import 'catalog_repository.dart';

class HttpCatalogRepository implements CatalogRepository {
  HttpCatalogRepository(this._client, this._cache);

  static const _cacheKey = 'catalog_first_page';

  final ApiClient _client;
  final FileCache _cache;

  @override
  Future<CatalogResult> fetchPage({
    required String query,
    required int skip,
  }) async {
    final isFirstPlainPage = query.isEmpty && skip == 0;
    try {
      final body = await _client.get(
        query.isEmpty ? '/products' : '/products/search',
        query: {
          if (query.isNotEmpty) 'q': query,
          'limit': '${CatalogRepository.pageSize}',
          'skip': '$skip',
        },
      );
      final page = parseResponse(
        'products',
        () => ProductPage.fromJson(readObject(body, 'products')),
      );
      if (isFirstPlainPage) await _cache.write(_cacheKey, page.toJson());
      return CatalogResult(page);
    } on NoConnectionException {
      if (!isFirstPlainPage) rethrow;
      final cached = await _cache.read(_cacheKey);
      if (cached == null) rethrow;
      final page = parseResponse(
        'products cache',
        () => ProductPage.fromJson(readObject(cached.data, 'products cache')),
      );
      return CatalogResult(page, fromCache: true, savedAt: cached.savedAt);
    }
  }

  @override
  Future<Product> getById(int id) async {
    final body = await _client.get('/products/$id');
    return parseResponse(
      'products/$id',
      () => Product.fromJson(readObject(body, 'products/$id')),
    );
  }
}
