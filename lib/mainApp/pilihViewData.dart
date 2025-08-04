import 'package:flutter/material.dart';
import 'package:aplikasi_kkn/mainApp/listBayi.dart';
import 'package:aplikasi_kkn/mainApp/list_ibu_hamil.dart';
import 'package:aplikasi_kkn/mainApp/showData.dart';
import 'package:aplikasi_kkn/mainApp/listKeluargaView.dart';
import 'package:aplikasi_kkn/mainApp/perkembangan_view.dart';

class Pilihviewdata extends StatelessWidget {
  const Pilihviewdata({super.key});

  @override
  Widget build(BuildContext context) {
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
              'Pilih Data yang ingin dilihat',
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
              itemCount: 5, // Ubah menjadi 3 karena ada 3 menu
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return _buildListMenuItem(
                  context,
                  icon: _getIconForIndex(index),
                  title: _getTitleForIndex(index),
                  subtitle: _getSubtitleForIndex(index),
                  onTap: () {
                    _navigateToScreen(context, index);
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

  IconData _getIconForIndex(int index) {
    switch (index) {
      case 0:
        return Icons.group_outlined;
      case 1:
        return Icons.pregnant_woman_outlined;
      case 2:
        return Icons.child_care_outlined;
      case 3:
        return Icons.family_restroom_outlined;
      case 4:
        return Icons.people_outline;
      default:
        return Icons.info_outline;
    }
  }

  String _getTitleForIndex(int index) {
    switch (index) {
      case 0:
        return 'Data Kepala Keluarga';
      case 1:
        return 'Data Ibu Hamil';
      case 2:
        return 'Data Bayi/Balita';
      case 3:
        return 'Data Keluarga';
      case 4:
        return 'Data Perkembangan Penduduk';
  
      default:
        return 'Data Lainnya';
    }
  }

  String _getSubtitleForIndex(int index) {
    switch (index) {
      case 0:
        return 'Daftar kepala keluarga dan anggota keluarga';
      case 1:
        return 'Daftar ibu hamil di wilayah ini';
      case 2:
        return 'Daftar bayi dan balita di wilayah ini';
      case 3:
        return 'Data Keluarga di wilayah ini';
      case 4:
        return 'Data perkembangan penduduk di wilayah ini';
      default:
        return 'Informasi lainnya';  
    }
  }

  void _navigateToScreen(BuildContext context, int index) {
    switch (index) {
      case 0:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ShowDataScreen()),
        );
        break;
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ListIbuHamilScreen()),
        );
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ListBayiScreen()),
        );
        break;
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LaporanKeluargaView()), // Ganti dengan halaman lain jika ada
        );
        break;
      case 4:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const  PerkembanganView()),
        );
        break;
    }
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