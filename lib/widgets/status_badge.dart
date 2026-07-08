import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Widget untuk menampilkan label/lencana status transaksi atau pesanan.
/// Menampilkan warna latar belakang dan teks yang dinamis sesuai status transaksi.
class StatusBadge extends StatelessWidget {
  /// Status transaksi dalam bahasa Inggris (misal: pending, processing, shipped, dll).
  final String status;

  const StatusBadge({super.key, required this.status});

  /// Mengambil warna representasi untuk masing-masing status dari AppConstants.
  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppConstants.statusPending;
      case 'processing':
        return AppConstants.statusProcessing;
      case 'shipped':
        return AppConstants.statusShipped;
      case 'delivered':
        return AppConstants.statusDelivered;
      case 'cancelled':
        return AppConstants.statusCancelled;
      default:
        return Colors.grey;
    }
  }

  /// Menerjemahkan status pesanan berbahasa Inggris ke teks bahasa Indonesia yang lebih mudah dimengerti.
  String _getStatusText() {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'processing':
        return 'Diproses';
      case 'shipped':
        return 'Dikirim';
      case 'delivered':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12), // Latar belakang transparan tipis
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        _getStatusText(),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
