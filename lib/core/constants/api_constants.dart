class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://metamorphosis.youv.ai/erp/api';

  // Auth
  static const String register = '/app/register';
  static const String login = '/app/login';
  static const String logout = '/app/logout';
  static const String profile = '/app/profile';

  // Products
  static const String products = '/app/products';

  // Cart
  static const String cartView = '/app/cart';
  static const String cartAdd = '/app/cart/add';
  static const String cartClear = '/app/cart/clear';

  // Checkout
  static const String checkout = '/app/checkout';
}
