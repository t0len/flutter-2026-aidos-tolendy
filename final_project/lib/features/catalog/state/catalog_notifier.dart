import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/api/api_exception.dart';
import '../data/catalog_repository.dart';
import '../model/product.dart';

class CatalogNotifier extends ChangeNotifier {
  CatalogNotifier(
    this._repository, {
    this.onUnauthorized,
    this.debounce = const Duration(milliseconds: 400),
  });

  final CatalogRepository _repository;
  final VoidCallback? onUnauthorized;
  final Duration debounce;

  List<Product> _items = const [];
  bool _loading = false;
  bool _loadingMore = false;
  bool _hasMore = false;
  bool _loaded = false;
  ApiException? _error;
  bool _stale = false;
  DateTime? _savedAt;
  String _query = '';
  int _generation = 0;
  Timer? _debounceTimer;

  List<Product> get items => _items;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  bool get hasMore => _hasMore;
  bool get loaded => _loaded;
  ApiException? get error => _error;
  bool get stale => _stale;
  DateTime? get savedAt => _savedAt;
  String get query => _query;

  Future<void> load() async {
    final generation = ++_generation;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await _repository.fetchPage(query: _query, skip: 0);
      if (generation != _generation) return; // an older query answered late
      _items = result.page.items;
      _hasMore = result.page.hasMore && !result.fromCache;
      _stale = result.fromCache;
      _savedAt = result.savedAt;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _handle(e);
    }
    _loading = false;
    _loaded = true;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    final generation = _generation;
    _loadingMore = true;
    notifyListeners();
    try {
      final result = await _repository.fetchPage(
        query: _query,
        skip: _items.length,
      );
      if (generation != _generation) return;
      _items = [..._items, ...result.page.items];
      _hasMore = result.page.hasMore;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _handle(e);
    } finally {
      if (generation == _generation) {
        _loadingMore = false;
        notifyListeners();
      }
    }
  }

  void search(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      final query = text.trim();
      if (query == _query) return;
      _query = query;
      load();
    });
  }

  void clear() {
    _generation++;
    _items = const [];
    _query = '';
    _loaded = false;
    _error = null;
    _stale = false;
    notifyListeners();
  }

  void _handle(ApiException e) {
    if (e is UnauthorizedException) onUnauthorized?.call();
    _error = e;
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
