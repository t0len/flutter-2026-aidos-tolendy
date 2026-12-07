import '../model/catalog_result.dart';
import '../model/product.dart';

abstract interface class CatalogRepository {
  static const pageSize = 20;

  Future<CatalogResult> fetchPage({required String query, required int skip});

  Future<Product> getById(int id);
}
