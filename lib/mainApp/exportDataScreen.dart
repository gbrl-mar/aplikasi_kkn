import 'package:flutter/material.dart';
import 'package:aplikasi_kkn/database/csv_helper.dart'; // Pastikan path ini benar

class ExportDataScreen extends StatelessWidget {
  const ExportDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CsvHelper csvHelper = CsvHelper(); // Buat instance CsvHelper

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ekspor Data'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Tekan tombol di bawah untuk mengekspor semua data Kartu Keluarga dan Anggota Keluarga ke file CSV.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () async {
                  await csvHelper.exportDataToCsv(context);
                },
                icon: const Icon(Icons.upload_file),
                label: const Text('Ekspor Data ke CSV'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  textStyle: const TextStyle(fontSize: 18),
                  backgroundColor: Colors.blue, // Warna tombol
                  foregroundColor: Colors.white, // Warna teks dan ikon
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'File akan disimpan di folder "Downloads" perangkat Anda.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}