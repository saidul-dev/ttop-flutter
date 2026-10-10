import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/local_address/models/local_address_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalAddressController extends ChangeNotifier {
  static const String _storageKey = 'local_saved_addresses';
  static const String _selectedKey = 'selected_local_address_id';

  final SharedPreferences _prefs;

  final List<LocalAddressModel> _addresses = [];
  String? _selectedAddressId;

  LocalAddressController({required SharedPreferences sharedPreferences})
      : _prefs = sharedPreferences {
    _loadFromDisk();
  }

  // ────────────────────── Getters ──────────────────────

  List<LocalAddressModel> get addresses => List.unmodifiable(_addresses);

  int get count => _addresses.length;

  bool get isEmpty => _addresses.isEmpty;

  bool get isNotEmpty => _addresses.isNotEmpty;

  String? get selectedAddressId => _selectedAddressId;

  /// Returns the currently selected address, or default address, or the first address in the list.
  LocalAddressModel? get selectedAddress {
    if (_addresses.isEmpty) return null;
    if (_selectedAddressId != null) {
      final found = _addresses.where((a) => a.id == _selectedAddressId).firstOrNull;
      if (found != null) return found;
    }
    final defaultAddr = _addresses.where((a) => a.isDefault).firstOrNull;
    return defaultAddr ?? _addresses.first;
  }

  // ────────────────────── Actions ──────────────────────

  /// Select an address for checkout/order placement.
  void selectAddress(LocalAddressModel address) {
    _selectedAddressId = address.id;
    _prefs.setString(_selectedKey, address.id);
    notifyListeners();
  }

  /// Select address by ID.
  void selectAddressById(String id) {
    if (_addresses.any((a) => a.id == id)) {
      _selectedAddressId = id;
      _prefs.setString(_selectedKey, id);
      notifyListeners();
    }
  }

  /// Add a new address. If marked as default or if it's the first address, it becomes default and selected.
  void addAddress(LocalAddressModel address) {
    bool shouldBeDefault = address.isDefault || _addresses.isEmpty;

    if (shouldBeDefault) {
      // Clear default flag on existing addresses
      for (int i = 0; i < _addresses.length; i++) {
        if (_addresses[i].isDefault) {
          _addresses[i] = _addresses[i].copyWith(isDefault: false);
        }
      }
    }

    final newAddr = address.copyWith(isDefault: shouldBeDefault);
    _addresses.add(newAddr);
    _selectedAddressId = newAddr.id;

    _persist();
    notifyListeners();
  }

  /// Update an existing address.
  void updateAddress(LocalAddressModel updated) {
    final index = _addresses.indexWhere((a) => a.id == updated.id);
    if (index != -1) {
      if (updated.isDefault) {
        for (int i = 0; i < _addresses.length; i++) {
          if (i != index && _addresses[i].isDefault) {
            _addresses[i] = _addresses[i].copyWith(isDefault: false);
          }
        }
      }
      _addresses[index] = updated;
      _persist();
      notifyListeners();
    }
  }

  /// Remove an address.
  void removeAddress(String id) {
    final index = _addresses.indexWhere((a) => a.id == id);
    if (index != -1) {
      final removedWasSelected = _selectedAddressId == id;
      final removedWasDefault = _addresses[index].isDefault;

      _addresses.removeAt(index);

      if (_addresses.isNotEmpty) {
        if (removedWasDefault) {
          _addresses[0] = _addresses[0].copyWith(isDefault: true);
        }
        if (removedWasSelected || _selectedAddressId == null) {
          _selectedAddressId = _addresses.first.id;
        }
      } else {
        _selectedAddressId = null;
      }

      _persist();
      notifyListeners();
    }
  }

  /// Set an address as default.
  void setDefaultAddress(String id) {
    for (int i = 0; i < _addresses.length; i++) {
      final isTarget = _addresses[i].id == id;
      _addresses[i] = _addresses[i].copyWith(isDefault: isTarget);
    }
    _selectedAddressId = id;
    _persist();
    notifyListeners();
  }

  // ────────────────────── Persistence ──────────────────────

  void _loadFromDisk() {
    _selectedAddressId = _prefs.getString(_selectedKey);
    final raw = _prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = LocalAddressModel.decodeList(raw);
        _addresses.clear();
        _addresses.addAll(decoded);
      } catch (_) {
        _prefs.remove(_storageKey);
      }
    }
  }

  void _persist() {
    _prefs.setString(
      _storageKey,
      LocalAddressModel.encodeList(_addresses),
    );
    if (_selectedAddressId != null) {
      _prefs.setString(_selectedKey, _selectedAddressId!);
    } else {
      _prefs.remove(_selectedKey);
    }
  }
}
