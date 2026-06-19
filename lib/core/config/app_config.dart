import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application configuration loaded from environment variables.
///
/// Only public values belong here (e.g. Razorpay Key ID).
/// Never load or store the Razorpay Secret in the Flutter app.
class AppConfig {
  AppConfig._();

  static const _razorpayKeyId = 'RAZORPAY_KEY_ID';

  /// Razorpay public Key ID (test or live).
  static String get razorpayKeyId => dotenv.env[_razorpayKeyId]?.trim() ?? '';

  static bool get hasRazorpayKey => razorpayKeyId.isNotEmpty;

  /// Load `.env` from assets. Safe to call if file is missing.
  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // `.env` is optional in local dev; CI/production should provide it.
    }
  }
}
