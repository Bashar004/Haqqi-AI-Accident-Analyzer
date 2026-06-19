import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Use 10.0.2.2 for Android Emulator. Use 'localhost' for iOS Simulator.
  final String baseUrl = "http://10.0.2.2:8081/api/v1/auth"; 
  final _storage = const FlutterSecureStorage();

  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // 1. Save Token Securely
        await _storage.write(key: 'token', value: data['token']);
        
        // 2. Save User Name for Home Page
        final prefs = await SharedPreferences.getInstance();
        // The backend sends 'firstname' in the response based on our User entity
        // If your backend auth response structure is different, adjust 'firstname' key below
        await prefs.setString('userName', data['firstname'] ?? 'User'); 
        
        return true;
      }
      return false;
    } catch (e) {
      print("Login Error: $e");
      return false;
    }
  }

  Future<bool> register(String firstname, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'firstname': firstname,
          'lastname': '', // Optional
          'email': email,
          'password': password
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Register Error: $e");
      return false;
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'token');
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
  
  Future<String?> getToken() async {
    return await _storage.read(key: 'token');
  }
}