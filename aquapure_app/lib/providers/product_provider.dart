import 'dart:async';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:flutter/foundation.dart';
import '../repositories/product_repository.dart';

class ProductProvider extends ChangeNotifier {
  final ProductRepository _repo;

  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  String _selectedCategoryId = 'all';
  String _searchQuery = '';
  String _sortBy = 'newest';
  bool _isLoading = true;
  String? _error;

  StreamSubscription<List<ProductModel>>? _prodSub;
  StreamSubscription<List<CategoryModel>>? _catSub;

  ProductProvider(this._repo) {
    _subscribe();
  }

  List<ProductModel> get allProducts => _products;
  List<ProductModel> get featuredProducts =>
      _products.where((p) => p.isFeatured).toList();
  List<CategoryModel> get categories => _categories;
  String get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<ProductModel> get filteredProducts {
    final q = _searchQuery.trim().toLowerCase();
    final list = _products.where((p) {
      final matchesCat =
          _selectedCategoryId == 'all' || p.categoryId == _selectedCategoryId;
      final matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.categoryName.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    switch (_sortBy) {
      case 'price_low':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      default:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return list;
  }

  void _subscribe() {
    _prodSub = _repo.watchProducts().listen(
      (items) {
        _products = items;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );

    _catSub = _repo.watchCategories().listen((cats) {
      _categories = cats;
      notifyListeners();
    });
  }

  void selectCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    notifyListeners();
  }

  ProductModel? getById(String id) {
    for (final p in _products) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  void dispose() {
    _prodSub?.cancel();
    _catSub?.cancel();
    super.dispose();
  }
}
