import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  // Requesting the "All Files Access" for Android 11+
  Future<bool> requestStoragePermission() async {
    // Check current status
    var status = await Permission.manageExternalStorage.status;

    if (status.isGranted) {
      return true;
    } else {
      // Request permission - This will open a system dialog or settings page
      var result = await Permission.manageExternalStorage.request();
      return result.isGranted;
    }
  }
}
