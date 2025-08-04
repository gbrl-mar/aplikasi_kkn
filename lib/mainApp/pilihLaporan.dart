import 'package:flutter/material.dart';
import 'package:aplikasi_kkn/laporan/laporanIbuHamil.dart';
import 'package:aplikasi_kkn/laporan/laporanBayi.dart';  // Sesuaikan path jika berbeda
import 'package:aplikasi_kkn/laporan/laporanGabungan.dart'; // Ditambahkan: import untuk laporan gabungan
import 'package:aplikasi_kkn/laporan/laporanPenduduk.dart';
import 'package:aplikasi_kkn/laporan/laporanKematian.dart';

class Pilihlaporan extends StatelessWidget {
  const Pilihlaporan({super.key});

  @override
  Widget build(BuildContext context) {
    // Membuat daftar menu untuk kode yang lebih bersih
    final List<Map<String, dynamic>> menuItems = [
      {
        'icon': Icons.pregnant_woman_outlined,
        'title': 'Laporan Ibu Hamil',
        'subtitle': 'Data dan statistik ibu hamil',
        'destination': const LaporanIbuHamilScreen(),
      },
      {
        'icon': Icons.child_care_outlined,
        'title': 'Laporan Bayi/Balita',
        'subtitle': 'Data dan statistik bayi/balita',
        'destination': const LaporanBayiScreen(), // Pastikan nama screen ini benar
      },
      {
        'icon': Icons.article_outlined,
        'title': 'Laporan Perkembangan Penduduk',
        'subtitle': 'Laporan penduduk & keluarga bulanan',
        'destination': const LaporanGabunganScreen(),
      },
      {
        'icon': Icons.family_restroom_outlined,
        'title': 'Laporan Penduduk',
        'subtitle': 'Laporan penduduk per RT',
        'destination': const LaporanPendudukPerRtScreen(),
      },
      {
        'icon': Icons.person_remove_outlined,
        'title': 'Laporan Kematian',
        'subtitle': 'Laporan Kematian Penduduk',
        'destination': const LaporanKematianScreen(),
      },
    ];

    return Container(
      color: const Color(0xFFF8F9FA),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            // Header Section
            Text(
              'Pilih Laporan',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w300,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 40),
            
            // Menu ListView
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: menuItems.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final item = menuItems[index];
                return _buildListMenuItem(
                  context,
                  icon: item['icon'],
                  title: item['title'],
                  subtitle: item['subtitle'],
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => item['destination']),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildListMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                size: 24,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }
}