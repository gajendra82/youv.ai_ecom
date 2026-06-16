class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://demo.youv.ai/erp/api';
  static const String baseurl2 = 'https://demo.youv.ai/api';
  // static const String baseUrl = 'https://0b71-2401-4900-1c97-53dc-2a59-f23d-debe-4843.ngrok-free.app/api';

  // Auth
  static const String register = '/app/register';
  static const String login = '/app/login';
  static const String sendOtp = '/app/login/send-otp';
  static const String logout = '/app/logout';  // this api is also reuse for otp verification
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

  // Services & Packages  →  GET baseUrl/servicesPackages/{doctorId}/{patientId}
  static const String servicePackages = '/servicesPackages';

  // ── Appointment APIs ──────────────────────────────────────────────────────

  // Base for aesthetic/clinic APIs (different domain path than erp/api)
  static const String astheticBaseUrl = 'https://demo.youv.ai';

  // Doctor/Therapist staff  →  GET astheticBaseUrl/api/v3/establishments/users/{doctorId}/staff/rolewise
  static const String staffRolewise = '/v3/establishments/users';

  // Available slots  →  GET astheticBaseUrl/api/v3/getAvaliableSlotsByRooms/{estId}/{doctorId}/{roomId}/{date}
  static const String availableSlots = '/v3/getAvaliableSlotsByRooms';

  // Create appointment  →  POST baseurl2/appointment/createnew
  static const String createAppointment = '/appointment/createnew';
}
