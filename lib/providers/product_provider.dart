import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  List<Product> products = [];
  bool loading = false;
  String error = '';
  String? category;
  String searchTerm = '';
  Timer? _debounce;

  Future<void> loadInitial() async {
    loading = true;
    error = '';
    notifyListeners();
    try {
      products = await _api.fetchProducts();
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadInitial();
  }

  void setCategory(String? c) {
    category = c;
    _applyFilters();
  }

  void setSearch(String term) {
    searchTerm = term;
    // debounce
    _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: 600), () {
      _applyFilters();
    });
  }

  Future<void> _applyFilters() async {
    loading = true;
    notifyListeners();
    try {
      List<Product> loaded;
      if (category != null && category!.isNotEmpty) {
        loaded = await _api.fetchProductsByCategory(category!);
      } else {
        loaded = await _api.fetchProducts();
      }
      if (searchTerm.isNotEmpty) {
        loaded = loaded.where((p) => p.title.toLowerCase().contains(searchTerm.toLowerCase())).toList();
      }
      products = loaded;
      error = '';
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}