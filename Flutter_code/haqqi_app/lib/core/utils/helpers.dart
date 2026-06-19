import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Helpers {
  // Date Formatting
  static String formatDate(DateTime date) {
    final formatter = DateFormat('dd/MM/yyyy', 'ar');
    return formatter.format(date);
  }

  static String formatDateTime(DateTime date) {
    final formatter = DateFormat('dd/MM/yyyy - HH:mm', 'ar');
    return formatter.format(date);
  }

  static String formatTime(DateTime date) {
    final formatter = DateFormat('HH:mm', 'ar');
    return formatter.format(date);
  }

  // Coordinate Formatting
  static String formatCoordinate(double value, {int decimals = 4}) {
    return value.toStringAsFixed(decimals);
  }

  // Email Validation
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}',
    );
    return emailRegex.hasMatch(email);
  }

  // Jordanian Phone Validation
  static bool isValidJordanianPhone(String phone) {
    final phoneRegex = RegExp(r'^(07[789]\d{7})');
    return phoneRegex.hasMatch(phone.replaceAll(RegExp(r'[\s-]'), ''));
  }

  // Calculate Distance (Haversine)
  static double calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // km
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);

    final a = (sin(dLat / 2) * sin(dLat / 2)) +
        (cos(_degreesToRadians(lat1)) *
            cos(_degreesToRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2));

    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * pi / 180;
  }

  // File Size Formatting
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return 'bytes B';
    if (bytes < 1024 * 1024) {
      return ' KB';
    }
    return ' MB';
  }

  // Severity Color
  static Color getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'طفيف':
        return const Color(0xFF4CAF50);
      case 'متوسط':
        return const Color(0xFFFFA726);
      case 'بليغ':
      case 'بليغ جداً':
      case 'كلي':
        return const Color(0xFFEF5350);
      default:
        return Colors.grey;
    }
  }
}
