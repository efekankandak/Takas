class AppConstants {
  // App Info
  static const String appName = 'Takaş';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUser = 'user_data';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyOnboardingDone = 'onboarding_done';

  // API
  static const String baseUrl = 'http://10.0.2.2:5000/api';
  static const int connectionTimeout = 15000;
  static const int receiveTimeout = 15000;

  // Product
  static const int maxPhotos = 5;
  static const List<String> conditions = ['Sıfır', 'Az Kullanılmış', 'İyi', 'Kabul Edilebilir'];

  // Categories
  static const List<Map<String, dynamic>> categories = [
    {'id': 1, 'name': 'Elektronik', 'icon': '📱'},
    {'id': 2, 'name': 'Giyim', 'icon': '👗'},
    {'id': 3, 'name': 'Mobilya', 'icon': '🛋️'},
    {'id': 4, 'name': 'Araç', 'icon': '🚗'},
    {'id': 5, 'name': 'Kitap', 'icon': '📚'},
    {'id': 6, 'name': 'Spor', 'icon': '⚽'},
    {'id': 7, 'name': 'Ev & Yaşam', 'icon': '🏠'},
    {'id': 8, 'name': 'Oyun', 'icon': '🎮'},
    {'id': 9, 'name': 'Müzik', 'icon': '🎸'},
    {'id': 10, 'name': 'Diğer', 'icon': '📦'},
  ];
}
