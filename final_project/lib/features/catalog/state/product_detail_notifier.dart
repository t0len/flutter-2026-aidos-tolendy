import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/catalog_repository.dart';
import '../model/product.dart';

class ProductDetailNotifier extends ChangeNotifier {
  ProductDetailNotifier(this._repository, Product initial) : _product = initial;

  final CatalogRepository _repository;
  Product _product;
  bool _loading = false;
  ApiException? _error;
  bool _disposed = false;

  Product get product => _product;
  bool get loading => _loading;
  ApiException? get error => _error;

  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _product = await _repository.getById(_product.id);
    } on ApiException catch (e) {
      _error = e;
    }
    // The user may have left the screen while the request was in flight:
    // this one line keeps the console clean.
    if (_disposed) return;
    _loading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
