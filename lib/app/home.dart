import 'package:flutter/material.dart';
import 'package:aplikasi_kkn/mainApp/inputData.dart';
import 'package:aplikasi_kkn/mainApp/showData.dart';
import 'package:aplikasi_kkn/mainApp/input_ibu_hamil.dart';
import 'package:aplikasi_kkn/mainApp/list_ibu_hamil.dart';
import 'package:aplikasi_kkn/mainApp/inputBayi.dart';
import 'package:aplikasi_kkn/mainApp/listBayi.dart';
import 'package:aplikasi_kkn/mainApp/input_kematian_warga.dart';
import 'package:aplikasi_kkn/mainApp/list_kematian_warga.dart';
import 'package:aplikasi_kkn/mainApp/inputPerkembanganPenduduk.dart';
import 'package:aplikasi_kkn/mainApp/perkembangan_view.dart';
import 'package:aplikasi_kkn/mainApp/inputKeluarga.dart';
import 'package:aplikasi_kkn/mainApp/listKeluargaView.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF8F9FA),
            Color(0xFFE9ECEF),
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              
              // Header Section dengan design yang lebih menarik
              Container(
                padding: const EdgeInsets.all(24.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4285F4).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.home_outlined,
                            color: Color(0xFF4285F4),
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Selamat Datang',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Aplikasi Pencatatan Kependudukan',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Menu Grid dengan proporsi yang lebih baik
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12.0,
                crossAxisSpacing: 12.0,
                childAspectRatio: 0.85, // Lebih tinggi dari lebar untuk proporsi yang baik
                children: [
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.group_outlined,
                    title: 'Data KK',
                    color: const Color(0xFF4285F4),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ShowDataScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.person_add_outlined,
                    title: 'Input KK',
                    color: const Color(0xFF34A853),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InputDataScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.pregnant_woman_outlined,
                    title: 'Daftar Ibu Hamil',
                    color: const Color(0xFFEA4335),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ListIbuHamilScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.person_add_alt_outlined,
                    title: 'Input Ibu Hamil',
                    color: const Color(0xFFFF6D01),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InputIbuHamilScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.baby_changing_station_outlined,
                    title: 'Input Bayi',
                    color: const Color(0xFF9C27B0),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InputBayiScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.child_care_outlined,
                    title: 'Data Bayi',
                    color: const Color(0xFF00BCD4),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ListBayiScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.person_remove_outlined,
                    title: 'Input Kematian',
                    color: const Color(0xFF607D8B),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InputKematianWargaScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.info_outline,
                    title: 'Data Kematian',
                    color: const Color(0xFF795548),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ListKematianWargaScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.trending_up_outlined,
                    title: 'Input Perkembangan',
                    color: const Color(0xFF8BC34A),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InputPerkembanganPendudukScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.analytics_outlined,
                    title: 'Perkembangan Penduduk',
                    color: const Color(0xFFFFEB3B),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const PerkembanganView()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.family_restroom_outlined,
                    title: 'Input Keluarga',
                    color: const Color(0xFF3F51B5),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const InputPerkembanganKeluargaScreen()),
                      );
                    },
                  ),
                  _buildEnhancedMenuItem(
                    context,
                    icon: Icons.assessment_outlined,
                    title: 'Data Keluarga',
                    color: const Color(0xFFE91E63),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const LaporanKeluargaView()),
                      );
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon container dengan background warna
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 28,
                      color: color,
                    ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Title dengan text wrapping yang baik
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[800],
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSimpleSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: Colors.grey[800],
        duration: const Duration(seconds: 2),
      ),
    );
  }
}