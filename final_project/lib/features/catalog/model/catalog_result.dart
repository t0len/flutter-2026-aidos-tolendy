import 'product_page.dart';

class CatalogResult {
  const CatalogResult(this.page, {this.fromCache = false, this.savedAt});

  final ProductPage page;
  final bool fromCache;
  final DateTime? savedAt;
}
