import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../models/review_model.dart';
import '../services/api_service.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  ProductModel? _selectedProduct;
  List<ReviewModel> _productReviews = [];
  
  bool _isLoadingProducts = false;
  bool _isLoadingMore = false;
  bool _isLoadingCategories = false;
  bool _isLoadingDetail = false;
  bool _isSubmittingReview = false;

  int _currentPage = 1;
  int _totalPages = 1;
  bool _hasMore = true;

  String _searchQuery = '';
  String? _selectedCategoryId;
  String _selectedSort = 'newest';

  List<ProductModel> get products => _products;
  List<CategoryModel> get categories => _categories;
  ProductModel? get selectedProduct => _selectedProduct;
  List<ReviewModel> get productReviews => _productReviews;
  
  bool get isLoadingProducts => _isLoadingProducts;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingCategories => _isLoadingCategories;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isSubmittingReview => _isSubmittingReview;
  bool get hasMore => _hasMore;

  String get searchQuery => _searchQuery;
  String? get selectedCategoryId => _selectedCategoryId;
  String get selectedSort => _selectedSort;

  Future<void> fetchCategories() async {
    _isLoadingCategories = true;
    notifyListeners();
    try {
      final response = await ApiService.instance.get('/categories');
      final List rawData = response['data'] ?? [];
      _categories = rawData.map((json) => CategoryModel.fromJson(json)).toList();
    } catch (_) {
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  void updateSearchQuery(String query) {
    _searchQuery = query;
    fetchProducts(reset: true);
  }

  void selectCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    fetchProducts(reset: true);
  }

  void selectSort(String sortOption) {
    _selectedSort = sortOption;
    fetchProducts(reset: true);
  }

  Future<void> fetchProducts({bool reset = false}) async {
    if (reset) {
      _currentPage = 1;
      _products = [];
      _hasMore = true;
      _isLoadingProducts = true;
      notifyListeners();
    } else {
      if (!_hasMore || _isLoadingMore || _isLoadingProducts) return;
      _isLoadingMore = true;
      notifyListeners();
    }

    try {
      final Map<String, String> queryParams = {
        'page': _currentPage.toString(),
        'limit': '10',
        'sort': _selectedSort,
      };
      
      if (_searchQuery.trim().isNotEmpty) {
        queryParams['search'] = _searchQuery.trim();
      }
      
      if (_selectedCategoryId != null) {
        queryParams['category_id'] = _selectedCategoryId!;
      }

      final response = await ApiService.instance.get('/products', queryParams: queryParams);
      final List rawData = response['data'] ?? [];
      final List<ProductModel> fetchedItems = rawData.map((json) => ProductModel.fromJson(json)).toList();
      
      final pagination = response['pagination'] ?? {};
      _totalPages = pagination['totalPages'] ?? 1;
      _currentPage = (pagination['page'] ?? _currentPage) + 1;
      
      if (fetchedItems.isEmpty || _currentPage > _totalPages) {
        _hasMore = false;
      }
      
      _products.addAll(fetchedItems);
    } catch (e) {
      _hasMore = false;
      rethrow;
    } finally {
      _isLoadingProducts = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> fetchProductDetail(String id) async {
    _isLoadingDetail = true;
    _selectedProduct = null;
    _productReviews = [];
    notifyListeners();

    try {
      final response = await ApiService.instance.get('/products/$id');
      _selectedProduct = ProductModel.fromJson(response['data']);
      await fetchProductReviews(id);
    } catch (e) {
      rethrow;
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> fetchProductReviews(String productId) async {
    try {
      final response = await ApiService.instance.get('/reviews/product/$productId');
      final List rawReviews = response['data'] ?? [];
      _productReviews = rawReviews.map((json) => ReviewModel.fromJson(json)).toList();
    } catch (_) {
    }
    notifyListeners();
  }

  Future<void> submitReview({
    required String productId,
    required int rating,
    required String comment,
  }) async {
    _isSubmittingReview = true;
    notifyListeners();
    try {
      final body = {
        'rating': rating,
        'comment': comment,
      };
      
      await ApiService.instance.post('/reviews/product/$productId', body: body);
      await fetchProductReviews(productId);
      
      final response = await ApiService.instance.get('/products/$productId');
      _selectedProduct = ProductModel.fromJson(response['data']);
    } catch (e) {
      rethrow;
    } finally {
      _isSubmittingReview = false;
      notifyListeners();
    }
  }

  Future<void> deleteReview(String reviewId, String productId) async {
    try {
      await ApiService.instance.delete('/reviews/$reviewId');
      await fetchProductReviews(productId);
      
      final response = await ApiService.instance.get('/products/$productId');
      _selectedProduct = ProductModel.fromJson(response['data']);
    } catch (e) {
      rethrow;
    }
  }
}
