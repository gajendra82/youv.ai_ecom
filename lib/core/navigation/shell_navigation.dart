/// Lightweight bridge so nested pages can switch HomeShell tabs
/// without importing the shell widget (avoids circular imports).
class ShellNavigation {
  ShellNavigation._();

  static void Function(int index)? switchTab;

  static const int shopTabIndex = 1;
  static const int cartTabIndex = 2;

  static void goToShop() => switchTab?.call(shopTabIndex);

  static void goToCart() => switchTab?.call(cartTabIndex);
}
