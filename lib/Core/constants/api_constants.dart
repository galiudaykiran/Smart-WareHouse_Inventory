class ApiConstants {
  // Replace with your Spring Boot server IP
  static const String baseUrl = "http://192.168.0.104:8080";

  // static const String baseUrl = "http://localhost:8080";

  // Authentication APIs
  static const String login = "/auth/login";
  static const String register = "/auth/register";
  static const String forgotPassword = "/auth/forgot-password";
  static const String changePassword = "/auth/change-password";

  // Category APIs
  static const String categories = "/api/categories";

  // Product APIs
  static const String products = "/api/products";
  static const String productsFilter = "/api/products/filter";
  static const String productsSearch = "/api/products/search";
  static const String productsLowStock = "/api/products/low-stock";

  // Supplier APIs
  static const String suppliers = "/api/suppliers";

  // Inventory APIs
  static const String inventory = "/api/inventory";
  static const String inventoryAddStock = "/api/inventory/add-stock";
  static const String inventoryRemoveStock = "/api/inventory/remove-stock";
  static const String inventoryTransfer = "/api/inventory/transfer";
  static const String inventoryAdjustment = "/api/inventory/adjustment";
  static const String inventoryLowStock = "/api/inventory/low-stock";
  static const String inventoryOutOfStock = "/api/inventory/out-of-stock";
  static const String inventoryHistory = "/api/inventory/history";

  // Purchase Orders APIs
  static const String purchaseOrders = "/purchase-orders";

  // Sales Orders APIs
  static const String salesOrders = "/sales-orders";

  // User APIs
  static const String users = "/users";
}