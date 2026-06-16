import 'package:flutter/widgets.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Prevent runtime font downloads (avoids crashes when fonts.gstatic.com is blocked/unreachable).
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const YouvAiApp());
}
