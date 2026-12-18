import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';

/// Asks Google Play whether a newer version of the app is published and, if so,
/// offers it in a dialog; "আপডেট করুন" runs Play's in-app update (downloads and
/// restarts into the new version) without leaving the app.
///
/// Works only for installs that came from Google Play; debug builds and
/// sideloaded APKs get no answer from Play, so nothing is shown for them.
class AppUpdateHelper {
  static const String _playStoreUrl = 'https://play.google.com/store/apps/details?id=com.ttop.bd';
  static bool _checkedThisSession = false;

  static Future<void> checkForUpdate(BuildContext context) async {
    if (!Platform.isAndroid || kDebugMode || _checkedThisSession) return;
    _checkedThisSession = true;

    final AppUpdateInfo info;
    try {
      info = await InAppUpdate.checkForUpdate();
    } catch (e) {
      debugPrint('In-app update check failed (ignored): $e');
      return;
    }

    // Play already downloaded an update in the background: just install it.
    if (info.installStatus == InstallStatus.downloaded) {
      await _safely(InAppUpdate.completeFlexibleUpdate);
      return;
    }
    // An immediate update was started earlier and interrupted: resume it.
    if (info.updateAvailability == UpdateAvailability.developerTriggeredUpdateInProgress) {
      await _safely(InAppUpdate.performImmediateUpdate);
      return;
    }
    if (info.updateAvailability != UpdateAvailability.updateAvailable) return;
    if (!context.mounted) return;

    final bool? update = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(Icons.system_update, size: 40, color: Theme.of(dialogContext).primaryColor),
        title: const Text('নতুন আপডেট এসেছে', textAlign: TextAlign.center),
        content: const Text(
          'অ্যাপের নতুন ভার্সন পাওয়া যাচ্ছে। নতুন ফিচার ও সমস্যার সমাধান পেতে এখনই আপডেট করুন।',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('পরে')),
          ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('আপডেট করুন')),
        ],
      ),
    );
    if (update != true) return;

    if (info.immediateUpdateAllowed) {
      final result = await _safely(InAppUpdate.performImmediateUpdate);
      if (result == AppUpdateResult.success || result == AppUpdateResult.userDeniedUpdate) return;
    }
    // Play could not run the update inside the app: open the store page instead.
    await launchUrl(Uri.parse(_playStoreUrl), mode: LaunchMode.externalApplication);
  }

  static Future<T?> _safely<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      debugPrint('In-app update failed (ignored): $e');
      return null;
    }
  }
}
