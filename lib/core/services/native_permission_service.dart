import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class NativePermissionService {
  /// Directly prompts native Android OS system permission dialogs for Location & Notifications
  static Future<void> requestAppPermissions() async {
    try {
      final statuses = await [
        Permission.locationWhenInUse,
        Permission.notification,
      ].request();
      
      debugPrint('Native System Permissions Statuses: $statuses');
    } catch (e) {
      debugPrint('Error requesting native permissions: $e');
    }
  }
}
