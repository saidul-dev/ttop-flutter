import 'package:flutter/foundation.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';

/// A notice from admin panel → Notice; the server sends only the ones turned on.
class AppNotice {
  final int id;
  final String title;
  final String details;
  final DateTime? updatedAt;

  AppNotice({required this.id, required this.title, required this.details, this.updatedAt});

  factory AppNotice.fromJson(Map<String, dynamic> j) => AppNotice(
        id: j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
        title: '${j['title'] ?? ''}'.trim(),
        details: '${j['details'] ?? ''}'.trim(),
        updatedAt: DateTime.tryParse('${j['updated_at'] ?? ''}')?.toLocal(),
      );
}

/// The home page's notices (GET /api/app-notices).
class NoticeController extends ChangeNotifier {
  final DioClient dioClient;

  NoticeController({required this.dioClient});

  List<AppNotice> _notices = [];
  List<AppNotice> get notices => _notices;

  Future<void> getNotices() async {
    try {
      final response = await dioClient.get(AppConstants.appNoticesUri);
      final data = response.data is Map ? response.data['data'] : null;
      if (data is! List) return;
      _notices = data
          .whereType<Map>()
          .map((e) => AppNotice.fromJson(Map<String, dynamic>.from(e)))
          .where((n) => n.title.isNotEmpty)
          .toList();
      notifyListeners();
    } catch (e) {
      // No notice is better than an error on the home page; keep what was shown.
      debugPrint('Notices failed to load (ignored): $e');
    }
  }
}
