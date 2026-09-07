import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application configuration loaded from environment variables.
///
/// Only public values belong here (e.g. Razorpay Key ID, Agora App ID).
/// Never load or store secrets (Razorpay Secret / Agora App Certificate) in the app.
class AppConfig {
  AppConfig._();

  static const _razorpayKeyId = 'RAZORPAY_KEY_ID';
  static const _agoraAppId = 'AGORA_APP_ID';
  static const _agoraTempToken = 'AGORA_TEMP_TOKEN';
  static const _agoraChannel = 'AGORA_CHANNEL';

  /// Razorpay public Key ID (test or live).
  static String get razorpayKeyId => dotenv.env[_razorpayKeyId]?.trim() ?? '';

  static bool get hasRazorpayKey => razorpayKeyId.isNotEmpty;

  /// Agora App ID (public). Required for video consultation.
  static String get agoraAppId => dotenv.env[_agoraAppId]?.trim() ?? '';

  static bool get hasAgoraAppId => agoraAppId.isNotEmpty;

  /// Optional temp token for testing (empty string = token-less testing mode).
  static String get agoraTempToken => dotenv.env[_agoraTempToken]?.trim() ?? '';

  /// Default channel name used when booking does not provide one.
  static String get agoraDefaultChannel =>
      dotenv.env[_agoraChannel]?.trim().isNotEmpty == true
          ? dotenv.env[_agoraChannel]!.trim()
          : 'youv_video_consult';

  /// Load `.env` from assets. Safe to call if file is missing.
  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // `.env` is optional in local dev; CI/production should provide it.
    }
  }
}
