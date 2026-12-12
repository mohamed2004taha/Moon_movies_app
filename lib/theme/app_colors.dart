import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const Color background = Color(0xFF212131);
  static const Color primarySurface = Color(0xFF292B3D);
  static const Color elevatedSurface = Color(0xFF303247);
  static const Color primary = Color(0xFF0B4BC7);
  static const Color cyan = Color(0xFF02B4D3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color secondaryText = Color(0xFFA9ADBF);
  static const Color mutedText = Color(0xFF777E96);
  static const Color border = Color(0xFF414358);
  static const Color error = Color(0xFFE85D68);
  static const Color success = Color(0xFF35B88B);

  static const LinearGradient brandGradient = LinearGradient(
    colors: [primary, cyan],
  );
}
