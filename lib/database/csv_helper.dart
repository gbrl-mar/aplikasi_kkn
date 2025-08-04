// lib/utils/csv_helper.dart

import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../database/database_helper.dart';
import '../model/kartu_keluarga.dart';
import '../model/anggota_keluarga.dart';

class CsvHelper {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Helper method untuk konversi nilai KartuKeluarga dari CSV
  dynamic _convertKartuKeluargaValue(String key, dynamic value) {
    if (value == null || value.toString().isEmpty) {
      if (key == KartuKeluarga.colPathGambarKK) return null;
      // Untuk RT/RW/KodePos yang kita sepakati String, cukup string kosong
      return ''; 
    }
    // Jika ada kolom int/double di KartuKeluarga yang perlu dikonversi, tambahkan di sini
    // if (key == KartuKeluarga.colKodePos) return int.tryParse(value.toString()) ?? 0;
    return value.toString();
  }

  // Helper method untuk konversi nilai AnggotaKeluarga dari CSV
  dynamic _convertAnggotaKeluargaValue(String key, dynamic value) {
    if (value == null || value.toString().isEmpty) {
      if (key == AnggotaKeluarga.colTanggalPerkawinan) return null;
      // Jika ada kolom int/double di AnggotaKeluarga yang perlu dikonversi, tambahkan di sini
      // Contoh:
      // if (key == AnggotaKeluarga.colUmur) return int.tryParse(value.toString()) ?? 0;
      return '';
    }
    return value.toString();
  }

  Future<void> exportDataToCsv(BuildContext context) async {
    try {
      List<KartuKeluarga> allKk = await _dbHelper.getKartuKeluarga();
      List<AnggotaKeluarga> allAnggota = [];
      for (var kk in allKk) {
        allAnggota.addAll(await _dbHelper.getAnggotaKeluargaByNoKK(kk.noKK));
      }

      List<List<dynamic>> kkCsvData = [
        KartuKeluarga.values, 
      ];
      for (var kk in allKk) {
        kkCsvData.add(kk.toMap().values.toList());
      }

      List<List<dynamic>> anggotaCsvData = [
        AnggotaKeluarga.values, 
      ];
      for (var anggota in allAnggota) {
        anggotaCsvData.add(anggota.toMap().values.toList());
      }

      final Directory appDocumentsDir = await getApplicationDocumentsDirectory();
      
      String kkFilePath = '${appDocumentsDir.path}/kartu_keluarga_export_${DateTime.now().millisecondsSinceEpoch}.csv';
      File kkFile = File(kkFilePath);
      String kkCsvString = const ListToCsvConverter().convert(kkCsvData);
      await kkFile.writeAsString(kkCsvString);

      String anggotaFilePath = '${appDocumentsDir.path}/anggota_keluarga_export_${DateTime.now().millisecondsSinceEpoch}.csv';
      File anggotaFile = File(anggotaFilePath);
      String anggotaCsvString = const ListToCsvConverter().convert(anggotaCsvData);
      await anggotaFile.writeAsString(anggotaCsvString);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data berhasil diekspor. File disimpan di direktori internal aplikasi.')),
      );

      await showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Ekspor Berhasil'),
          content: const Text('File CSV berhasil dibuat. Apakah Anda ingin membagikan file tersebut?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tidak'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await Share.shareXFiles([
                  XFile(kkFilePath, name: 'kartu_keluarga_export.csv'),
                  XFile(anggotaFilePath, name: 'anggota_keluarga_export.csv'),
                ], text: 'Data Kartu Keluarga dan Anggota Keluarga');
              },
              child: const Text('Bagikan File'),
            ),
          ],
        ),
      );
    } catch (e) {
      print('Error exporting data: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengekspor data: ${e.toString()}')),
      );
    }
  }

  Future<void> importDataFromCsv(BuildContext context) async {
    

    try {
      FilePickerResult? kkResult = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
      );

      if (kkResult == null || kkResult.files.single.path == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak ada file Kartu Keluarga CSV yang dipilih.')),
        );
        return;
      }
      File kkFile = File(kkResult.files.single.path!);
      String kkCsvString = await kkFile.readAsString();
      // PERBAIKAN DI SINI: Hapus csvSettings
      List<List<dynamic>> kkRows = const CsvToListConverter().convert(kkCsvString);

      if (kkRows.isEmpty || kkRows.first.length != KartuKeluarga.values.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Format file Kartu Keluarga CSV tidak valid (jumlah kolom atau header salah).')),
        );
        return;
      }

      FilePickerResult? anggotaResult = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
      );

      if (anggotaResult == null || anggotaResult.files.single.path == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak ada file Anggota Keluarga CSV yang dipilih.')),
        );
        return;
      }
      File anggotaFile = File(anggotaResult.files.single.path!);
      String anggotaCsvString = await anggotaFile.readAsString();
      // PERBAIKAN DI SINI: Hapus csvSettings
      List<List<dynamic>> anggotaRows = const CsvToListConverter().convert(anggotaCsvString);

      if (anggotaRows.isEmpty || anggotaRows.first.length != AnggotaKeluarga.values.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Format file Anggota Keluarga CSV tidak valid (jumlah kolom atau header salah).')),
        );
        return;
      }

      bool? confirmClear = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Konfirmasi Impor Data'),
          content: const Text('Apakah Anda yakin ingin mengimpor data? Ini akan MENGHAPUS SEMUA DATA KK dan Anggota Keluarga yang ADA SAAT INI dan menggantinya dengan data dari file CSV.\n\nPastikan header file CSV sama persis dengan yang diekspor sebelumnya.'),
          actions: <Widget>[
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: const Text('Batal')),
            ElevatedButton(onPressed: () => Navigator.of(dialogContext).pop(true), style: ElevatedButton.styleFrom(backgroundColor: Colors.red), child: const Text('Impor & Hapus Lama', style: TextStyle(color: Colors.white))),
          ],
        ),
      );

      if (confirmClear != true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impor data dibatalkan.')),
        );
        return;
      }

      await _dbHelper.database.then((db) => db.delete(KartuKeluarga.tableName));
      await _dbHelper.database.then((db) => db.delete(AnggotaKeluarga.tableName));
      
      // Loop mulai dari indeks 1 untuk melewati baris header
      for (int i = 1; i < kkRows.length; i++) {
        Map<String, dynamic> rowMap = {};
        for (int j = 0; j < KartuKeluarga.values.length; j++) {
          String key = KartuKeluarga.values[j];
          dynamic rawValue = kkRows[i][j];
          rowMap[key] = _convertKartuKeluargaValue(key, rawValue);
        }
        await _dbHelper.insertKartuKeluarga(KartuKeluarga.fromMap(rowMap));
      }

      for (int i = 1; i < anggotaRows.length; i++) {
        Map<String, dynamic> rowMap = {};
        for (int j = 0; j < AnggotaKeluarga.values.length; j++) {
          String key = AnggotaKeluarga.values[j];
          dynamic rawValue = anggotaRows[i][j];
          rowMap[key] = _convertAnggotaKeluargaValue(key, rawValue);
        }
        await _dbHelper.insertAnggotaKeluarga(AnggotaKeluarga.fromMap(rowMap));
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil diimpor dari CSV.')),
      );
    } catch (e) {
      print('Error importing data: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengimpor data: ${e.toString()}')),
      );
    }
  }
}