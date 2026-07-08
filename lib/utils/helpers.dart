import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Kelas helper untuk menyediakan fungsi utilitas yang sering digunakan di seluruh aplikasi,
/// seperti pemformatan mata uang, tanggal, menampilkan snackbar, dan dialog konfirmasi.
class AppHelpers {
  /// Memformat objek numerik menjadi format mata uang Rupiah (IDR).
  /// Contoh: 150000 -> "Rp 150.000"
  static String formatRupiah(num number) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(number);
  }

  /// Memformat string tanggal ISO 8601 menjadi format bahasa Indonesia yang lebih mudah dibaca.
  /// Contoh: "2026-07-08T06:09:05Z" -> "08 Jul 2026, 06:09"
  static String formatDate(String dateTimeStr) {
    if (dateTimeStr.isEmpty) return '-';
    try {
      final dateTime = DateTime.parse(dateTimeStr).toLocal();
      final formatter = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
      return formatter.format(dateTime);
    } catch (_) {
      try {
        final dateTime = DateTime.parse(dateTimeStr).toLocal();
        final formatter = DateFormat('dd MMM yyyy, HH:mm');
        return formatter.format(dateTime);
      } catch (_) {
        return dateTimeStr;
      }
    }
  }

  /// Menampilkan SnackBar dengan gaya terapung (floating) dan sudut membulat.
  /// Memiliki skema warna berbeda untuk pesan sukses (teal) dan error (redAccent).
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
        ),
        backgroundColor: isError ? Colors.redAccent : Colors.teal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Menampilkan dialog konfirmasi dengan opsi 'Ya' (true) dan 'Batal' (false).
  /// Menerima penyesuaian teks tombol dan warna tombol konfirmasi.
  static Future<bool> showConfirmationDialog(
    BuildContext context, {
    required String title,
    required String content,
    String confirmText = 'Ya',
    String cancelText = 'Batal',
    Color? confirmColor,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText, style: TextStyle(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor ?? Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(confirmText, style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
