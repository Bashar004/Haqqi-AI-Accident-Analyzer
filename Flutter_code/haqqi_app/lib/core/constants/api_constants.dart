class ApiConstants {
  // Base URL
  static const String baseUrl = 'http://10.0.2.2:8081'; // Android Emulator
  // static const String baseUrl = 'http://localhost:8081'; // iOS Simulator
  // static const String baseUrl = 'http://192.168.1.100:8081'; // Real Device
  
  // Endpoints
  static const String reportAccident = '/api/v1/accidents';
  static const String getHistory = '/api/v1/history';
  static String getAccidentDetails(int id) => '/api/v1/history/$id';
  static String getImage(String filename) => '/api/v1/images/$filename';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 60);
  static const Duration receiveTimeout = Duration(seconds: 60);
  
  // Max file size (10MB)
  static const int maxFileSize = 10 * 1024 * 1024;
}
