import 'package:flutter/material.dart';
import '../data/models/product_model.dart';
import '../data/services/firestore_service.dart';

class ProductProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();

  // Kullanıcı ID'si; Auth provider'dan set edilir
  String? _currentUserId;

  List<ProductModel> _products = [];
  List<ProductModel> _searchResults = [];
  List<ProductModel> _favourites = [];
  Set<String> _favouriteIds = {};
  ProductModel? _selectedProduct;

  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;

  String _selectedCategoryId = '';
  String _sortBy = 'newest';
  double? _minPrice;
  double? _maxPrice;
  
  String? _userCity;
  String? _userDistrict;

  List<ProductModel> get products => _products;
  List<ProductModel> get searchResults => _searchResults;
  List<ProductModel> get favourites => _favourites;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get error => _error;
  String get selectedCategoryId => _selectedCategoryId;
  String get sortBy => _sortBy;

  void setCurrentUser(String? userId) {
    _currentUserId = userId;
    if (userId != null) {
      _loadFavouriteIds();
    } else {
      _favouriteIds = {};
      _favourites = [];
    }
  }

  Future<void> loadProducts() async {
    if (_isLoading) return;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final raw = await _service.getProducts(
        categoryId: _selectedCategoryId.isEmpty ? null : _selectedCategoryId,
        sortBy: _sortBy,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
      );
      // Favori durumunu etiketle
      var loadedProducts = raw.map((p) => p.copyWith(isFavourite: _favouriteIds.contains(p.id))).toList();

      // Konum bazlı sıralama (En Yakın)
      if (_userCity != null) {
        loadedProducts.sort((a, b) {
          // Eğer her ikisi de aynı semtteyse
          bool aSameDistrict = a.city == _userCity && a.district == _userDistrict;
          bool bSameDistrict = b.city == _userCity && b.district == _userDistrict;
          if (aSameDistrict && !bSameDistrict) return -1;
          if (!aSameDistrict && bSameDistrict) return 1;

          // Eğer her ikisi de aynı ildeyse ama farklı semt
          bool aSameCity = a.city == _userCity;
          bool bSameCity = b.city == _userCity;
          if (aSameCity && !bSameCity) return -1;
          if (!aSameCity && bSameCity) return 1;

          // Eşitse tarihe göre sıralı kalsın
          return b.createdAt.compareTo(a.createdAt);
        });
      }

      _products = loadedProducts;
    } catch (e) {
      _error = 'İlanlar yüklenemedi: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setUserLocation(String city, String district) {
    _userCity = city;
    _userDistrict = district;
    loadProducts(); // Konum değiştiğinde listeyi tekrar yükle ve sırala
  }

  Future<void> searchProducts(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      final raw = await _service.getProducts(query: query);
      _searchResults = raw.map((p) => p.copyWith(isFavourite: _favouriteIds.contains(p.id))).toList();
    } catch (_) {
      _searchResults = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  Future<void> loadProductDetail(String id) async {
    _selectedProduct = null;
    _isLoading = true;
    notifyListeners();

    try {
      final p = await _service.getProductById(id);
      if (p != null) {
        _selectedProduct = p.copyWith(isFavourite: _favouriteIds.contains(p.id));
        // Görüntülenme artır
        _service.incrementViewCount(id);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    loadProducts();
  }

  void setSortBy(String sort) {
    _sortBy = sort;
    loadProducts();
  }

  void setFilters({double? minPrice, double? maxPrice}) {
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    loadProducts();
  }

  void clearFilters() {
    _minPrice = null;
    _maxPrice = null;
    _selectedCategoryId = '';
    _sortBy = 'newest';
    loadProducts();
  }

  // ─── Favourites ─────────────────────────────────────────────────────────────

  Future<void> _loadFavouriteIds() async {
    if (_currentUserId == null) return;
    _favouriteIds = await _service.getFavouriteIds(_currentUserId!);
    // Ürün listelerindeki favori durumlarını güncelle
    _products = _products.map((p) => p.copyWith(isFavourite: _favouriteIds.contains(p.id))).toList();
    notifyListeners();
  }

  Future<void> toggleFavourite(String productId) async {
    if (_currentUserId == null) return;

    final isFav = _favouriteIds.contains(productId);
    if (isFav) {
      _favouriteIds.remove(productId);
      await _service.removeFavourite(_currentUserId!, productId);
    } else {
      _favouriteIds.add(productId);
      await _service.addFavourite(_currentUserId!, productId);
    }

    // Tüm listelerde güncelle
    _updateFavouriteState(productId, !isFav);
    notifyListeners();

    // Favoriler listesini yenile
    await loadFavourites();
  }

  void _updateFavouriteState(String productId, bool isFav) {
    _products = _products.map((p) => p.id == productId ? p.copyWith(isFavourite: isFav) : p).toList();
    _searchResults = _searchResults.map((p) => p.id == productId ? p.copyWith(isFavourite: isFav) : p).toList();
    if (_selectedProduct?.id == productId) {
      _selectedProduct = _selectedProduct!.copyWith(isFavourite: isFav);
    }
  }

  Future<void> loadFavourites() async {
    if (_currentUserId == null) {
      _favourites = [];
      notifyListeners();
      return;
    }
    _favourites = await _service.getFavouriteProducts(_currentUserId!);
    notifyListeners();
  }

  /// Tüm favorileri Firestore'dan ve yerel listeden siler
  Future<void> clearAllFavourites() async {
    if (_currentUserId == null) return;
    final ids = List<String>.from(_favouriteIds);
    for (final id in ids) {
      await _service.removeFavourite(_currentUserId!, id);
      _favouriteIds.remove(id);
    }
    _favourites = [];
    // Ürün listelerindeki favori bayraklarını sıfırla
    _products = _products.map((p) => p.copyWith(isFavourite: false)).toList();
    _searchResults = _searchResults.map((p) => p.copyWith(isFavourite: false)).toList();
    if (_selectedProduct != null) {
      _selectedProduct = _selectedProduct!.copyWith(isFavourite: false);
    }
    notifyListeners();
  }

  /// Belirli bir kullanıcının ilanlarını yükler (profil sayfası için)
  Future<void> loadProductsByUser(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final raw = await _service.getUserListings(userId);
      _products = raw
          .map((p) => p.copyWith(isFavourite: _favouriteIds.contains(p.id)))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
