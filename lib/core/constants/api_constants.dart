class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://demo.youv.ai/erp/api';
  // static const String baseUrl = 'https://b1a3-2401-4900-1c21-594e-da38-708e-c7c1-32d3.ngrok-free.app/api';
  static const String baseurl2 = 'https://demo.youv.ai/api';
  /// Alias — same host as [baseurl2].
  static const String baseUrl2 = baseurl2;
  // static const String baseUrl = 'https://0b71-2401-4900-1c97-53dc-2a59-f23d-debe-4843.ngrok-free.app/api';

  // Auth
  static const String register = '/app/register';
  static const String login = '/app/login';
  static const String sendOtp = '/app/login/send-otp';
  static const String logout = '/app/logout';  // this api is also reuse for otp verification
  static const String profile = '/app/profile';

  // Products
  static const String products = '/app/products';

  // Services  →  GET baseUrl/app/services
  static const String services = '/app/services';

  // Banners  →  GET baseUrl/app/banners
  static const String banners = '/app/banners';

  // Offers  →  GET baseUrl/app/offers
  static const String offers = '/app/offers';

  // Dashboard offers  →  GET baseUrl/app/dashboard-offers
  static const String dashboardOffers = '/app/dashboard-offers';

  // Cart
  static const String cartView = '/app/cart';
  static const String cartAdd = '/app/cart/add';
  static const String cartUpdate = '/app/cart/update';
  static const String cartRemove = '/app/cart/remove';
  static const String cartClear = '/app/cart/clear';

  // Checkout
  static const String checkout = '/app/checkout';

  // Razorpay order creation (backend-only secret; client receives order_id)
  static const String razorpayCreateOrder = '/app/payments/razorpay/order';

  // Services & Packages  →  GET baseUrl/servicesPackages/{doctorId}/{patientId}
  static const String servicePackages = '/servicesPackages';

  // ── Appointment APIs ──────────────────────────────────────────────────────

  // Base for aesthetic/clinic APIs (different domain path than erp/api)
  static const String astheticBaseUrl = 'https://demo.youv.ai';

  // Doctor/Therapist staff  →  GET astheticBaseUrl/api/v3/establishments/users/{doctorId}/staff/rolewise
  static const String staffRolewise = '/v3/establishments/users';

  // Available slots  →  GET astheticBaseUrl/api/v3/getAvaliableSlotsByRooms/{estId}/{doctorId}/{roomId}/{date}
  static const String availableSlots = '/v3/getAvaliableSlotsByRooms';

  // Available slots (new) → POST astheticBaseUrl/api/v3/patient/appointments/available-slots
  static const String availableSlotsV2 =
      '/api/v3/patient/appointments/available-slots';

  // Create appointment  →  POST baseurl2/appointment/createnew
  static const String createAppointment = '/v3/patient/appointments/book';

  // Patient appointments list → GET astheticBaseUrl/api/v3/patient/appointments/{patientId}
  static const String patientAppointments = '/api/v3/patient/appointments';

  // Upcoming appointments (app) → GET baseUrl/app/appointments/upcoming
  static const String upcomingAppointments = '/app/appointments/future';

  // Video consultation token (optional backend) → GET baseUrl/app/video/agora-token
  static const String agoraToken = '/app/video/agora-token';

  // Addresses  →  GET/POST baseUrl/app/address
  static const String addresses = '/app/address';

  // Orders  →  GET baseUrl/app/orders , GET baseUrl/app/orders/{id}
  static const String orders = '/app/orders';

  // Recent incomplete orders  →  GET baseUrl/app/orders/recent?limit=10
  static const String ordersRecent = '/app/orders/recent';

  // Transactions  →  GET baseUrl/app/transactions
  static const String transactions = '/app/transactions';

  // Notifications  →  GET baseUrl/app/notifications
  static const String notifications = '/app/notifications';

  static const String loyaltyPoints = '/api/loyalty/points';
}

