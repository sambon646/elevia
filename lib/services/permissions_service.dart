import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionsService {
  /// Demander les permissions pour Daily.co
  static Future<bool> requestVideoCallPermissions() async {
    try {
      final statuses = await [
        Permission.camera,
        Permission.microphone,
      ].request();

      final allGranted = statuses.values.every((status) {
        return status.isGranted || status.isDenied;
      });

      return allGranted;
    } catch (e) {
      debugPrint('Erreur lors de la demande de permissions: $e');
      return false;
    }
  }

  /// Vérifier si les permissions sont déjà accordées
  static Future<bool> checkVideoCallPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status;
      final micStatus = await Permission.microphone.status;

      return cameraStatus.isGranted && micStatus.isGranted;
    } catch (e) {
      debugPrint('Erreur lors de la vérification des permissions: $e');
      return false;
    }
  }

  /// Ouvrir la page des paramètres d'application
  static Future<void> openAppSettings() async {
    await openAppSettings();
  }
}
