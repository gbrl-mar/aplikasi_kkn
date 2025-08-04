// lib/mainApp/importDataScreen.dart

import 'package:flutter/material.dart';
import 'package:aplikasi_kkn/database/csv_helper.dart'; // Import CsvHelper

class ImportDataScreen extends StatefulWidget {
  const ImportDataScreen({super.key});

  @override
  State<ImportDataScreen> createState() => _ImportDataScreenState();
}

class _ImportDataScreenState extends State<ImportDataScreen> {
  final CsvHelper _csvHelper = CsvHelper(); // Inisialisasi CsvHelper

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Impor Data CSV'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Penting:',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Proses impor data akan MENGHAPUS SEMUA DATA Kartu Keluarga dan Anggota Keluarga yang ADA SAAT INI di aplikasi Anda dan menggantinya dengan data dari file CSV yang Anda pilih.',
              style: TextStyle(fontSize: 16, color: Colors.red),
            ),
            const SizedBox(height: 24),
            Center(
              child: ElevatedButton.icon(
                onPressed: () async {
                  await _csvHelper.importDataFromCsv(context);
                  // Setelah impor, mungkin Anda ingin kembali ke halaman sebelumnya
                  // atau refresh data di halaman utama
                  // Navigator.pop(context); 
                },
                icon: const Icon(Icons.upload_file),
                label: const Text('Pilih File CSV untuk Impor'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Catatan:',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pastikan Anda memilih dua file CSV: satu untuk data Kartu Keluarga dan satu lagi untuk data Anggota Keluarga. Urutan pemilihan file akan diminta secara berurutan.',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            const Text(
              'Format header kolom di file CSV harus sesuai dengan struktur database aplikasi ini.',
              style: TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}