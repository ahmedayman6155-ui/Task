import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WishlistProvider extends ChangeNotifier {
  Set<int> _ids = {};
  bool _inited = false;

  WishlistProvider() {
    _load();
  }

  Set<int> get ids => _ids;

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    final list = sp.getStringList('wishlist_ids') ?? [];
    _ids = list.map((e) => int.tryParse(e)).whereType<int>().toSet();
    _inited = true;
    notifyListeners();
  }

  Future<void> toggle(int id) async {
    // optimistic UI
    if (_ids.contains(id)) {
      _ids.remove(id);
    } else {
      _ids.add(id);
    }
    notifyListeners();

    final sp = await SharedPreferences.getInstance();
    await sp.setStringList('wishlist_ids', _ids.map((e) => e.toString()).toList());
  }

  bool isSaved(int id) => _ids.contains(id);
}