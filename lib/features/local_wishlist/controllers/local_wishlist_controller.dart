import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_wishlist/models/local_wishlist_item.dart';

/// A ChangeNotifier managing local offline wishlist backed by SharedPreferences.
class LocalWishlistController extends ChangeNotifier {
  static const String _storageKey = 'local_wishlist_items';

  final SharedPreferences _prefs;

  /// Internal map of productId → wishlist item for O(1) lookups.
  final Map<int, LocalWishlistItem> _items = {};

  LocalWishlistController({required SharedPreferences sharedPreferences})
      : _prefs = sharedPreferences {
    _loadFromDisk();
  }

  // ────────────────────── Getters ──────────────────────

  List<LocalWishlistItem> get items => _items.values.toList();

  int get count => _items.length;

  bool get isEmpty => _items.isEmpty;

  bool isWishlisted(int? productId) {
    if (productId == null) return false;
    return _items.containsKey(productId);
  }

  // ────────────────────── Mutations ──────────────────────

  /// Toggles the wishlist state for an item. Returns true if added, false if removed.
  bool toggleWishlist(LocalWishlistItem item) {
    final bool exists = _items.containsKey(item.productId);
    if (exists) {
      _items.remove(item.productId);
    } else {
      _items[item.productId] = item;
    }
    _persist();
    notifyListeners();
    return !exists;
  }

  /// Adds item to wishlist if not already present.
  void addWishlist(LocalWishlistItem item) {
    if (!_items.containsKey(item.productId)) {
      _items[item.productId] = item;
      _persist();
      notifyListeners();
    }
  }

  /// Removes item from wishlist.
  void removeWishlist(int productId) {
    if (_items.containsKey(productId)) {
      _items.remove(productId);
      _persist();
      notifyListeners();
    }
  }

  /// Clears all wishlist items.
  void clearWishlist() {
    _items.clear();
    _persist();
    notifyListeners();
  }

  // ────────────────────── Persistence ──────────────────────

  void _loadFromDisk() {
    final raw = _prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = LocalWishlistItem.decodeList(raw);
        for (final item in decoded) {
          _items[item.productId] = item;
        }
      } catch (_) {
        _prefs.remove(_storageKey);
      }
    }
  }

  void _persist() {
    _prefs.setString(
      _storageKey,
      LocalWishlistItem.encodeList(_items.values.toList()),
    );
  }
}
