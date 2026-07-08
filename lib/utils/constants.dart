import 'package:flutter/material.dart';

/// Kelas yang menampung konstanta global untuk aplikasi,
/// seperti URL dasar API, key penyimpanan lokal (SharedPreferences),
/// dan warna palet tema desain (terang & gelap) serta warna status transaksi.
class AppConstants {
  // URL dasar server API backend
  static const String baseUrl = 'https://api-tb-f2wk.onrender.com/api';
  
  // Storage Keys (Kunci Penyimpanan SharedPreferences)
  static const String keyToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyUserRole = 'user_role';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserAvatar = 'user_avatar';
  static const String keyDarkMode = 'is_dark_mode';

  // Design Theme Colors (Warna Tema Desain)
  
  // Light Palette (Palet Tema Terang)
  static const Color primaryColor = Color(0xFF1E3A8A); // Deep Slate Blue (Biru Slate Gelap)
  static const Color secondaryColor = Color(0xFFD97706); // Golden Amber (Kuning Amber)
  static const Color accentColor = Color(0xFF0D9488); // Teal (Hijau Toska)
  static const Color backgroundColor = Color(0xFFF8FAFC); // Very light grey/blue (Abu/Biru Sangat Terang)
  static const Color surfaceColor = Colors.white; // Warna permukaan (Kartu, Dialog)
  static const Color textPrimaryColor = Color(0xFF0F172A); // Slate 900 (Teks Utama)
  static const Color textSecondaryColor = Color(0xFF64748B); // Slate 500 (Teks Sekunder)
  
  // Dark Palette (Palet Tema Gelap)
  static const Color darkPrimaryColor = Color(0xFF3B82F6); // Bright Blue (Biru Terang)
  static const Color darkSecondaryColor = Color(0xFFF59E0B); // Amber (Oranye/Kuning)
  static const Color darkBackgroundColor = Color(0xFF0F172A); // Slate 900 (Latar Belakang Gelap)
  static const Color darkSurfaceColor = Color(0xFF1E293B); // Slate 800 (Permukaan Gelap)
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Teks Utama Gelap
  static const Color darkTextSecondary = Color(0xFF94A3B8); // Slate 400 (Teks Sekunder Gelap)

  // Status Colors (Warna Status Transaksi / Pesanan)
  static const Color statusPending = Color(0xFFF59E0B); // Amber (Menunggu pembayaran/konfirmasi)
  static const Color statusProcessing = Color(0xFF3B82F6); // Blue (Sedang diproses)
  static const Color statusShipped = Color(0xFF8B5CF6); // Purple (Sedang dikirim)
  static const Color statusDelivered = Color(0xFF10B981); // Green (Diterima / Selesai)
  static const Color statusCancelled = Color(0xFFEF4444); // Red (Dibatalkan)
}
