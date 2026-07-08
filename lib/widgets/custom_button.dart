import 'package:flutter/material.dart';

/// Widget tombol kustom yang responsif dan mengikuti desain sistem aplikasi.
/// Mendukung status loading (menampilkan indikator loading) dan penyesuaian gaya tombol.
class CustomButton extends StatelessWidget {
  /// Teks yang akan ditampilkan pada tombol.
  final String text;

  /// Aksi yang dijalankan saat tombol ditekan.
  final VoidCallback onPressed;

  /// Menentukan apakah tombol sedang dalam status memproses (loading).
  /// Jika true, tombol dinonaktifkan dan menampilkan CircularProgressIndicator.
  final bool isLoading;

  /// Warna latar belakang tombol. Jika null, akan menggunakan warna utama dari tema.
  final Color? color;

  /// Warna teks atau indikator loading pada tombol.
  final Color textColor;

  /// Radius sudut kelengkungan tombol. Default nilainya adalah 12.0.
  final double borderRadius;

  /// Lebar tombol. Jika null, lebar tombol akan menyesuaikan ruang maksimal (double.infinity).
  final double? width;

  /// Tinggi tombol. Default nilainya adalah 50.0.
  final double height;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.color,
    this.textColor = Colors.white,
    this.borderRadius = 12.0,
    this.width,
    this.height = 50.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        // Nonaktifkan tombol saat loading
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Theme.of(context).primaryColor,
          disabledBackgroundColor: (color ?? Theme.of(context).primaryColor).withOpacity(0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          elevation: 2,
        ),
        // Tampilkan indikator loading jika isLoading bernilai true
        child: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: textColor,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                text,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }
}
