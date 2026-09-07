import 'package:permission_handler/permission_handler.dart';

class AgoraPermissions {
  AgoraPermissions._();

  /// Requests camera + mic. Returns true when both are granted.
  static Future<bool> requestCameraAndMic() async {
    final statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();

    final camera = statuses[Permission.camera];
    final mic = statuses[Permission.microphone];
    return (camera?.isGranted ?? false) && (mic?.isGranted ?? false);
  }
}
