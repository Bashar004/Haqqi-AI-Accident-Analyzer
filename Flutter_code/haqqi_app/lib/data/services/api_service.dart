import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; // Required for kIsWeb
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart'; // Required for XFile
import '../../core/constants/api_constants.dart';
import '../models/accident.dart';
// ✅ IMPORT THIS: Make sure you have this model created
import '../models/authentication_response.dart'; 

class ApiService {
  final Dio _dio;
  final _storage = const FlutterSecureStorage();

  // 1. HELPER: Determine the correct Base URL based on the platform
  static String _getPlatformBaseUrl() {
    if (kIsWeb) {
      return 'http://127.0.0.1:8081'; // Web (Localhost)
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8081'; // Android Emulator
    } else {
      return 'http://127.0.0.1:8081'; // iOS / Desktop
    }
  }

  ApiService()
      : _dio = Dio(BaseOptions(
          baseUrl: _getPlatformBaseUrl(),
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        )) {
    
    // 2. AUTH INTERCEPTOR: Automatically adds the Token to headers
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (DioException e, handler) {
        if (e.response?.statusCode == 401) {
          debugPrint("⚠️ Token expired or invalid.");
        }
        return handler.next(e);
      },
    ));

    // Logging (Debug Mode Only)
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true, 
        responseBody: true, 
        error: true
      ));
    }
  }

  // ✅ 3. HELPER: Convert XFile to MultipartFile (Fixes Web Crash)
  Future<MultipartFile> _convertImage(XFile file, String filename) async {
    if (kIsWeb) {
      // WEB: Read bytes directly (dart:io is not supported on web)
      final bytes = await file.readAsBytes();
      return MultipartFile.fromBytes(bytes, filename: filename);
    } else {
      // MOBILE: Read from path
      return await MultipartFile.fromFile(file.path, filename: filename);
    }
  }

  // ==========================================
  // ✅ NEW: Authentication Methods (MISSING)
  // ==========================================

  /// Login Method
  Future<AuthenticationResponse> authenticate(String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/v1/auth/login', // Ensure this matches your Backend Controller
        data: {
          'email': email,
          'password': password
        },
      );
      return AuthenticationResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Register Method
  Future<AuthenticationResponse> register({
    required String firstname,
    required String lastname,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/api/v1/auth/register', // Ensure this matches your Backend Controller
        data: {
          'firstname': firstname,
          'lastname': lastname,
          'email': email,
          'password': password,
        },
      );
      return AuthenticationResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==========================================
  // End Authentication Methods
  // ==========================================

  /// Send Accident Report
  Future<AccidentReport> reportAccident({
    required double latitude,
    required double longitude,
    String? reporterName,
    String? reporterPhone,
    String? reporterEmail,
    required XFile sceneImage,      
    required XFile carAPlateImage,  
    required XFile carADamageImage, 
    required XFile carBPlateImage,  
    required XFile carBDamageImage, 
    void Function(int sent, int total)? onSendProgress,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'userLatitude': latitude,
        'userLongitude': longitude,
        if (reporterName != null && reporterName.isNotEmpty)
          'reporterName': reporterName,
        if (reporterPhone != null && reporterPhone.isNotEmpty)
          'reporterPhone': reporterPhone,
        if (reporterEmail != null && reporterEmail.isNotEmpty)
          'reporterEmail': reporterEmail,
        
        // ✅ Use helper to safely convert images for Web & Mobile
        'sceneImage': await _convertImage(sceneImage, 'scene.jpg'),
        'carAPlateImage': await _convertImage(carAPlateImage, 'plate_a.jpg'),
        'carADamageImage': await _convertImage(carADamageImage, 'damage_a.jpg'),
        'carBPlateImage': await _convertImage(carBPlateImage, 'plate_b.jpg'),
        'carBDamageImage': await _convertImage(carBDamageImage, 'damage_b.jpg'),
      });

      final response = await _dio.post(
        ApiConstants.reportAccident,
        data: formData,
        onSendProgress: onSendProgress,
      );

      return AccidentReport.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get Accident History
  Future<List<AccidentSummary>> getAccidentHistory() async {
    try {
      final response = await _dio.get(ApiConstants.getHistory);
      final List<dynamic> data = response.data;
      return data.map((json) => AccidentSummary.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get Accident Detail
  Future<AccidentDetail> getAccidentDetail(int id) async {
    try {
      final response = await _dio.get(ApiConstants.getAccidentDetails(id));
      return AccidentDetail.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle Errors
  String _handleError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return 'انتهت مهلة الاتصال. يرجى المحاولة مرة أخرى.';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'لا يوجد اتصال بالإنترنت (تأكد من تشغيل الخادم)';
    } else if (error.response != null) {
      if (error.response!.statusCode == 403) {
        return 'غير مصرح لك بالوصول (403). الرجاء تسجيل الدخول مجدداً.';
      }
      final data = error.response!.data;
      if (data is Map && data.containsKey('message')) {
        return data['message'];
      }
      // If error is just a string
      if (data is String) return data;
      
      return 'حدث خطأ: ${error.response?.statusCode}';
    }
    return 'حدث خطأ غير متوقع';
  }
}