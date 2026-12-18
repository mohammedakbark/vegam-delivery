/// Route paths, in one place (no string literals scattered in widgets).
abstract final class AdminRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String shops = '/shops';
  static const String newShop = '/shops/new';
  static String shop(String id) => '/shops/$id';
  static String editShop(String id) => '/shops/$id/edit';
}

abstract final class ShopRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String register = '/register';
  static const String status = '/status';
  static const String home = '/home';
  static const String products = '/products';
  static const String profile = '/profile';
  static const String newProduct = '/products/new';
  static String editProduct(String id) => '/products/$id/edit';
}
