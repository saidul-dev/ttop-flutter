import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_cart/models/local_cart_item.dart';

/// A ChangeNotifier that manages a fully offline local cart backed by SharedPreferences.
///
/// Cart items are keyed by productId. Adding an item that already exists
/// increments its quantity; removing decrements it (or deletes at zero).
class LocalCartController extends ChangeNotifier {
  static const String _storageKey = 'local_cart_items';

  final SharedPreferences _prefs;

  /// Internal map of productId → cart item for O(1) lookups.
  final Map<int, LocalCartItem> _items = {};

  LocalCartController({required SharedPreferences sharedPreferences})
      : _prefs = sharedPreferences {
    _loadFromDisk();
  }

  // ────────────────────── Getters ──────────────────────

  List<LocalCartItem> get items => _items.values.toList();

  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  bool get isEmpty => _items.isEmpty;

  int getQuantity(int productId) => _items[productId]?.quantity ?? 0;

  // ────────────────────── Mutations ──────────────────────

  /// Adds one unit of a product. Creates a new entry if it doesn't exist.
  void addItem({
    required int productId,
    required String name,
    required String imageUrl,
    required double unitPrice,
  }) {
    if (_items.containsKey(productId)) {
      _items[productId]!.quantity++;
    } else {
      _items[productId] = LocalCartItem(
        productId: productId,
        name: name,
        imageUrl: imageUrl,
        unitPrice: unitPrice,
      );
    }
    _persist();
    notifyListeners();
  }

  /// Decreases quantity by one. Removes the item when it reaches zero.
  void decreaseItem(int productId) {
    final item = _items[productId];
    if (item == null) return;

    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _items.remove(productId);
    }
    _persist();
    notifyListeners();
  }

  /// Removes the item entirely regardless of current quantity.
  void removeItem(int productId) {
    _items.remove(productId);
    _persist();
    notifyListeners();
  }

  /// Empties the entire cart.
  void clearCart() {
    _items.clear();
    _persist();
    notifyListeners();
  }

  // ────────────────────── Persistence ──────────────────────

  void _loadFromDisk() {
    final raw = _prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = LocalCartItem.decodeList(raw);
        for (final item in decoded) {
          _items[item.productId] = item;
        }
      } catch (_) {
        // Corrupted data – start fresh.
        _prefs.remove(_storageKey);
      }
    }
  }

  void _persist() {
    _prefs.setString(
      _storageKey,
      LocalCartItem.encodeList(_items.values.toList()),
    );
  }
}
