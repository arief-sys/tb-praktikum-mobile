import 'dart:ui';
import 'package:flutter/material.dart';
import 'admin_dashboard_screen.dart';
import 'admin_orders_screen.dart';
import '../customer/profile_screen.dart';

/// Layout Utama untuk panel Admin yang mengelola navigasi bawah (bottom navigation).
class AdminMainLayout extends StatefulWidget {
  const AdminMainLayout({super.key});

  @override
  State<AdminMainLayout> createState() => _AdminMainLayoutState();
}

class _AdminMainLayoutState extends State<AdminMainLayout> {
  // Indeks tab navigasi bawah yang sedang aktif
  int _currentIndex = 0;

  // Daftar halaman/layar yang ditampilkan pada layout admin
  final List<Widget> _screens = [
    const AdminDashboardScreen(),
    const AdminOrdersScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBody: true, // Memungkinkan konten di scroll di belakang navigasi bawah
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        bottom: true,
        child: Container(
          height: 76,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E293B).withOpacity(0.85)
                      : Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.black.withOpacity(0.06),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      index: 0,
                      label: 'Dashboard',
                      icon: Icons.dashboard_rounded,
                      activeIcon: Icons.dashboard_rounded,
                    ),
                    _buildNavItem(
                      index: 1,
                      label: 'Pesanan',
                      icon: Icons.receipt_long_rounded,
                      activeIcon: Icons.receipt_long_rounded,
                    ),
                    _buildNavItem(
                      index: 2,
                      label: 'Profil',
                      icon: Icons.person_rounded,
                      activeIcon: Icons.person_rounded,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Membuat tombol item navigasi bawah dengan animasi visual bubble effect.
  Widget _buildNavItem({
    required int index,
    required String label,
    required IconData icon,
    required IconData activeIcon,
  }) {
    final isSelected = _currentIndex == index;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final activeColor = isDark ? theme.colorScheme.primary : theme.primaryColor;
    final inactiveColor = isDark ? Colors.grey[500]! : Colors.grey[600]!;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Bubble Background + Icon Stack
              Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    width: isSelected ? 48 : 0,
                    height: isSelected ? 38 : 0,
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  
                  // Icon
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Icon(
                      isSelected ? activeIcon : icon,
                      size: isSelected ? 24 : 22,
                      color: isSelected ? activeColor : inactiveColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              
              // Text label / tiny dot indicator
              AnimatedCrossFade(
                firstChild: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: activeColor,
                  ),
                ),
                secondChild: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isSelected ? activeColor : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
                crossFadeState: isSelected ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                duration: const Duration(milliseconds: 200),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
