import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'main_layout.dart';

/// Halaman Sukses Transaksi (Checkout Success) yang menampilkan struk tiket belanja fisik unik.
class SuccessScreen extends StatelessWidget {
  final String orderId;                      // ID transaksi pesanan (UUID) yang berhasil dibuat

  const SuccessScreen({super.key, required this.orderId});

  /// Mengambil 8 karakter pertama ID transaksi untuk tampilan struk
  String get shortId {
    if (orderId.length >= 8) {
      return orderId.substring(0, 8).toUpperCase();
    }
    return orderId.toUpperCase();
  }

  /// Fungsi untuk menyalin ID pesanan (UUID penuh) ke papan klip (clipboard) perangkat pengguna.
  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: orderId));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 10),
            Text('Kode Transaksi berhasil disalin!', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? [const Color(0xFF0F172A), const Color(0xFF1E293B)]
                : [const Color(0xFFF8FAFC), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Grafik Animasi Ceklis Bersinar (Multi-layered Check Rings)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Lingkaran luar glowing berbayang
                    Container(
                      width: 140,
                      height: 140,
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.08),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.12),
                            blurRadius: 40,
                            spreadRadius: 5,
                          )
                        ],
                      ),
                    ),
                    // Ring lingkaran garis putus-putus
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.green.withOpacity(0.25),
                          width: 2,
                          style: BorderStyle.solid,
                        ),
                      ),
                    ),
                    // Pusat ikon centang hijau bulat
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                
                // Judul & Sub-judul Sukses
                const Text(
                  'Pembayaran Berhasil!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Pesanan Anda telah diterima oleh sistem BinaMart dan akan segera diproses oleh kurir kami.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[500],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 36),

                // 2. Desain Tiket Belanja Fisik Unik (Ticket Stub Card)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Tubuh Kartu Utama Tiket
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.25 : 0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          )
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'KODE TRANSAKSI',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: Colors.grey[400],
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          // Tampilan ID Transaksi + Tombol Salin Cepat
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isDark 
                                  ? Colors.black.withOpacity(0.2) 
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.receipt_rounded, color: theme.primaryColor, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    orderId,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                      letterSpacing: 0.5,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Tombol aksi salin kode
                                GestureDetector(
                                  onTap: () => _copyToClipboard(context),
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: theme.primaryColor.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.copy_rounded,
                                      color: theme.primaryColor,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Pemisah Garis Putus-Putus Kustom (Dashed Line)
                          CustomPaint(
                            size: const Size(double.infinity, 1),
                            painter: DashedLinePainter(
                              color: isDark 
                                  ? Colors.grey.withOpacity(0.25) 
                                  : Colors.grey.withOpacity(0.3),
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Informasi Waktu Belanja Struk
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Metode Pembayaran',
                                style: TextStyle(color: Colors.grey[500], fontSize: 12),
                              ),
                              const Text(
                                'Saldo / Tunai',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Status Verifikasi',
                                style: TextStyle(color: Colors.grey[500], fontSize: 12),
                              ),
                              const Text(
                                'Terverifikasi Otomatis',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    
                    // Lubang Tiket Kiri (Cutout Left)
                    Positioned(
                      left: -9,
                      top: 106,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    
                    // Lubang Tiket Kanan (Cutout Right)
                    Positioned(
                      right: -9,
                      top: 106,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 48),

                // 3. Tombol Navigasi Utama ke Riwayat Pesanan
                ElevatedButton(
                  onPressed: () {
                    // Masuk ke halaman utama (MainLayout) tab ke-2 (Riwayat Pesanan) dan hapus history stack
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const MainLayout(initialTab: 2)),
                      (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                    shadowColor: theme.primaryColor.withOpacity(0.2),
                  ),
                  child: const Text(
                    'Lihat Riwayat Pesanan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                const SizedBox(height: 12),

                // Tombol Navigasi Sekunder (Kembali ke Beranda)
                OutlinedButton(
                  onPressed: () {
                    // Kembali ke halaman utama (MainLayout) dan hapus seluruh history stack
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const MainLayout(initialTab: 0)),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.primaryColor,
                    side: BorderSide(color: theme.primaryColor, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Kembali ke Beranda',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Gambar garis putus-putus pembatas tiket kustom struk belanja.
class DashedLinePainter extends CustomPainter {
  final Color color;

  DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const dashSpace = 4.0;
    double startX = 0;

    // Menggambar baris garis putus-putus secara horisontal di sepanjang lebar kartu
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
