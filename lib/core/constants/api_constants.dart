class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://demo.youv.ai/erp/api';
  // static const String baseUrl = 'https://0b71-2401-4900-1c97-53dc-2a59-f23d-debe-4843.ngrok-free.app/api';

  // Auth
  static const String register = '/app/register';
  static const String login = '/app/login';
  static const String sendOtp = '/app/login/send-otp';
  static const String logout = '/app/logout';
  static const String profile = '/app/profile';

  // Products
  static const String products = '/app/products';

  // Cart
  static const String cartView = '/app/cart';
  static const String cartAdd = '/app/cart/add';
  static const String cartUpdate = '/app/cart/update';
  static const String cartRemove = '/app/cart/remove';
  static const String cartClear = '/app/cart/clear';

  // Checkout
  static const String checkout = '/app/checkout';
}
