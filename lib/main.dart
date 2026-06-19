import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';
import 'core/config/app_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.load();
  // Web needs runtime fetching unless fonts are bundled as assets.
  GoogleFonts.config.allowRuntimeFetching = kIsWeb;
  runApp(const YouvAiApp());
}
