import 'package:flutter/material.dart';

class AppConstants {
  static const String baseUrl = 'https://api-tb-f2wk.onrender.com/api';
  
  // Storage Keys
  static const String keyToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserRole = 'user_role';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserAvatar = 'user_avatar';
  static const String keyDarkMode = 'is_dark_mode';

  // Design Theme Colors
  // Light Palette
  static const Color primaryColor = Color(0xFF1E3A8A); // Deep Slate Blue
  static const Color secondaryColor = Color(0xFFD97706); // Golden Amber
  static const Color accentColor = Color(0xFF0D9488); // Teal
  static const Color backgroundColor = Color(0xFFF8FAFC); // Very light grey/blue
  static const Color surfaceColor = Colors.white;
  static const Color textPrimaryColor = Color(0xFF0F172A); // Slate 900
  static const Color textSecondaryColor = Color(0xFF64748B); // Slate 500
  
  // Dark Palette
  static const Color darkPrimaryColor = Color(0xFF3B82F6); // Bright Blue
  static const Color darkSecondaryColor = Color(0xFFF59E0B); // Amber
  static const Color darkBackgroundColor = Color(0xFF0F172A); // Slate 900
  static const Color darkSurfaceColor = Color(0xFF1E293B); // Slate 800
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Slate 400

  // Status Colors
  static const Color statusPending = Color(0xFFF59E0B); // Amber
  static const Color statusProcessing = Color(0xFF3B82F6); // Blue
  static const Color statusShipped = Color(0xFF8B5CF6); // Purple
  static const Color statusDelivered = Color(0xFF10B981); // Green
  static const Color statusCancelled = Color(0xFFEF4444); // Red
}
