import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/admin_provider.dart';
import '../../utils/helpers.dart';
import '../../widgets/custom_button.dart';
import '../auth/login_screen.dart';

/// Halaman Profil Pengguna yang melayani peran Admin maupun Customer secara dinamis.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();                  // Form Key untuk validasi input data diri
  final _nameController = TextEditingController();          // Controller input Nama Lengkap
  final _phoneController = TextEditingController();         // Controller input Nomor Telepon

  @override
  void initState() {
    super.initState();
    // Menjalankan inisialisasi data setelah frame pertama selesai dirender
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.currentUser != null) {
        _nameController.text = authProvider.currentUser!.fullName;
        _phoneController.text = authProvider.currentUser!.phone;
      }
      
      // Mengambil statistik di latar belakang sesuai peran user saat ini
      if (authProvider.currentUser != null) {
        if (authProvider.currentUser!.roleName.toLowerCase() == 'admin') {
          // Mengambil rekap transaksi dan omset toko untuk admin
          final adminProvider = Provider.of<AdminProvider>(context, listen: false);
          adminProvider.fetchStats();
        } else {
          // Mengambil item keranjang belanja dan riwayat belanja untuk customer
          final cartProvider = Provider.of<CartProvider>(context, listen: false);
          cartProvider.fetchCart();
          final orderProvider = Provider.of<OrderProvider>(context, listen: false);
          orderProvider.fetchOrders(reset: true);
        }
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  /// Mengirim request pembaruan nama dan nomor telepon pengguna ke API backend.
  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    try {
      await authProvider.updateProfile(
        fullName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
      );
      if (mounted) AppHelpers.showSnackBar(context, 'Profil berhasil diperbarui!');
    } catch (e) {
      if (mounted) AppHelpers.showSnackBar(context, e.toString(), isError: true);
    }
  }

  /// Memproses konfirmasi dialog keluar (Logout) akun dari aplikasi.
  Future<void> _logout() async {
    final confirm = await AppHelpers.showConfirmationDialog(
      context,
      title: 'Keluar Akun',
      content: 'Apakah Anda yakin ingin keluar dari aplikasi?',
      confirmColor: Colors.redAccent,
    );

    if (confirm && mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();
      if (mounted) {
        // Navigasi ke halaman login dan hapus seluruh tumpukan halaman sebelumnya
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;
    final isDark = authProvider.isDarkMode;
    final theme = Theme.of(context);
    final primary = theme.primaryColor;
    final isAdmin = user?.roleName.toLowerCase() == 'admin';

    // Skema warna gradien latar belakang dinamis (Biru gelap untuk admin, warna brand utama untuk customer)
    final gradientColors = isAdmin
        ? [const Color(0xFF0F172A), const Color(0xFF1E3A8A), const Color(0xFF3B82F6)]
        : [primary, primary.withOpacity(0.85), primary.withOpacity(0.7)];

    return Scaffold(
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Desain Header & Foto Profil Melayang (Stack Gradient Banner)
                  Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // Banner Gradien Atas
                      Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: gradientColors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(40),
                            bottomRight: Radius.circular(40),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: gradientColors[1].withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            )
                          ],
                        ),
                        child: SafeArea(
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Text(
                                isAdmin ? 'PROFIL ADMIN' : 'PROFIL PENGGUNA',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      // Kartu Detail Info Pengguna Melayang
                      Positioned(
                        top: 100,
                        child: Container(
                          width: MediaQuery.of(context).size.width - 40,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                              width: 1.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              )
                            ],
                          ),
                          child: Column(
                            children: [
                              // Avatar / Foto Profil dengan Ring Bersinar
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isAdmin ? Colors.amber : primary,
                                    width: 2.5,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isAdmin ? Colors.amber : primary).withOpacity(0.2),
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    )
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 42,
                                  backgroundColor: (isAdmin ? Colors.amber : primary).withOpacity(0.1),
                                  backgroundImage: user.avatarUrl.isNotEmpty ? NetworkImage(user.avatarUrl) : null,
                                  child: user.avatarUrl.isEmpty
                                      ? Text(
                                          user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                                          style: TextStyle(
                                            color: isAdmin ? Colors.amber[700] : primary,
                                            fontSize: 28,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                user.fullName,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                user.email,
                                style: TextStyle(color: Colors.grey[500], fontSize: 13),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              
                              // Lencana Badge Status Peran (Role)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isAdmin
                                        ? [Colors.amber[600]!, Colors.orange[700]!]
                                        : [primary, primary.withOpacity(0.8)],
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: [
                                    BoxShadow(
                                      color: (isAdmin ? Colors.amber : primary).withOpacity(0.25),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    )
                                  ],
                                ),
                                child: Text(
                                  isAdmin ? 'ADMINISTRATOR' : 'CUSTOMER BINA MART',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  // Jarak Spacing untuk menyeimbangkan Stack di atas
                  const SizedBox(height: 180),

                  // 2. Ringkasan Kartu Data Kinerja (Role-Specific Performance Summary)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAdmin ? 'Ringkasan Manajemen' : 'Ringkasan Belanja',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        
                        // Menampilkan data performa secara dinamis
                        if (isAdmin)
                          Consumer<AdminProvider>(
                            builder: (context, adminProv, _) {
                              final stats = adminProv.stats;
                              return Row(
                                children: [
                                  _metricItem(
                                    title: 'Total Produk',
                                    value: stats != null ? stats.totalProducts.toString() : '-',
                                    icon: Icons.shopping_bag_rounded,
                                    color: Colors.blueAccent,
                                    isDark: isDark,
                                  ),
                                  const SizedBox(width: 12),
                                  _metricItem(
                                    title: 'Order Masuk',
                                    value: stats != null ? stats.totalOrders.toString() : '-',
                                    icon: Icons.assignment_rounded,
                                    color: Colors.orangeAccent,
                                    isDark: isDark,
                                  ),
                                  const SizedBox(width: 12),
                                  _metricItem(
                                    title: 'Total Omset',
                                    value: stats != null ? AppHelpers.formatRupiah(stats.totalRevenue) : '-',
                                    icon: Icons.monetization_on_rounded,
                                    color: const Color(0xFF10B981),
                                    isDark: isDark,
                                    isRevenue: true,
                                  ),
                                ],
                              );
                            },
                          )
                        else
                          Row(
                            children: [
                              Consumer<CartProvider>(
                                builder: (context, cartProv, _) {
                                  return _metricItem(
                                    title: 'Keranjang',
                                    value: '${cartProv.totalItems} Item',
                                    icon: Icons.shopping_cart_rounded,
                                    color: Colors.teal,
                                    isDark: isDark,
                                  );
                                },
                              ),
                              const SizedBox(width: 12),
                              Consumer<OrderProvider>(
                                builder: (context, orderProv, _) {
                                  return _metricItem(
                                    title: 'Total Pesanan',
                                    value: '${orderProv.orders.length} Transaksi',
                                    icon: Icons.local_shipping_rounded,
                                    color: Colors.indigo,
                                    isDark: isDark,
                                  );
                                },
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 3. Kartu Formulir Ubah Data Diri
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Informasi Data Diri',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E293B) : Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(isDark ? 0.1 : 0.02),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: _nameController,
                                  decoration: InputDecoration(
                                    labelText: 'Nama Lengkap',
                                    prefixIcon: const Icon(Icons.person_outline_rounded),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Nama lengkap tidak boleh kosong';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  decoration: InputDecoration(
                                    labelText: 'Nomor Telepon',
                                    prefixIcon: const Icon(Icons.phone_android_rounded),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Nomor telepon tidak boleh kosong';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 24),
                                CustomButton(
                                  text: 'Simpan Perubahan',
                                  onPressed: _updateProfile,
                                  isLoading: authProvider.isLoading,
                                  borderRadius: 16,
                                  height: 52,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // 4. Kartu Pengaturan Aplikasi (Dark Mode Switch)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Pengaturan Aplikasi',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.1 : 0.02),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Column(
                            children: [
                              SwitchListTile(
                                title: const Text('Tema Gelap', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                subtitle: const Text('Aktifkan mode malam aplikasi', style: TextStyle(fontSize: 12)),
                                secondary: Icon(Icons.dark_mode_rounded, color: primary),
                                value: isDark,
                                onChanged: (value) {
                                  authProvider.toggleTheme(value);
                                },
                                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // 5. Tombol Aksi Keluar Akun (Logout)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: InkWell(
                      onTap: _logout,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.redAccent.withOpacity(0.15),
                            width: 1,
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout_rounded, color: Colors.redAccent),
                            SizedBox(width: 10),
                            Text(
                              'Keluar dari Akun',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
    );
  }

  /// Widget pembantu untuk menggambar item kotak metrik statistik di halaman profil.
  Widget _metricItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool isDark,
    bool isRevenue = false,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: isRevenue ? 12 : 16,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.white : Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 10.5,
                color: Colors.grey[500],
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
