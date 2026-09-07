/// Lightweight bridge so nested pages can switch HomeShell tabs
/// without importing the shell widget (avoids circular imports).
class ShellNavigation {
  ShellNavigation._();

  static void Function(int index)? switchTab;

  static const int shopTabIndex = 1;
  static const int cartTabIndex = 2;
  static const int videoTabIndex = 3;
  static const int appointmentsTabIndex = 4;
  static const int profileTabIndex = 5;

  static void goToShop() => switchTab?.call(shopTabIndex);

  static void goToCart() => switchTab?.call(cartTabIndex);

  static void goToVideo() => switchTab?.call(videoTabIndex);
}
