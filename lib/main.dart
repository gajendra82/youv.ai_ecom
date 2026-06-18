import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Web needs runtime fetching unless fonts are bundled as assets.
  GoogleFonts.config.allowRuntimeFetching = kIsWeb;
  runApp(const YouvAiApp());
}
