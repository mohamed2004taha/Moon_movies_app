abstract final class AppSpacing {
  static const double extraSmall = 4;
  static const double small = 8;
  static const double medium = 12;
  static const double large = 16;
  static const double extraLarge = 24;
  static const double section = 28;
  static const double pageMargin = 16;
}

abstract final class AppRadii {
  static const double small = 8;
  static const double standard = 12;
  static const double medium = 14;
  static const double large = 16;
  static const double extraLarge = 20;
}

abstract final class AppMotion {
  static const Duration stateChange = Duration(milliseconds: 180);
  static const Duration surfaceEnter = Duration(milliseconds: 280);
  static const Duration heroTransition = Duration(milliseconds: 320);
}
