import 'package:flutter/foundation.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/models/dealer_models.dart';
import 'package:flutter_sixvalley_ecommerce/features/dealer/domain/repositories/dealer_repository.dart';

/// The partner panel's shared state: the summary that decides which menus a merchant dealer, dealer or shop sees.
/// Screens call [repository] for their own data and call [refreshSummary] after something changes counts.
class DealerController extends ChangeNotifier {
  final DealerRepository repository;

  DealerController({required this.repository});

  DealerSummary? _summary;
  DealerSummary? get summary => _summary;

  bool _loading = false;
  bool get loading => _loading;

  String? _error;
  String? get error => _error;

  Future<void> refreshSummary() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _summary = await repository.summary();
    } on DealerApiException catch (e) {
      _error = e.message;
    }
    _loading = false;
    notifyListeners();
  }

  /// On logout or when another account signs in.
  void clear() {
    _summary = null;
    _error = null;
    notifyListeners();
  }
}
