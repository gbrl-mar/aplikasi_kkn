// lib/laporan/laporanKematian.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../database/database_helper.dart';
import '../model/kematian_warga.dart';
import '../model/kartu_keluarga.dart'; // Untuk mendapatkan Desa/Kelurahan dan RT

class LaporanKematianScreen extends StatefulWidget {
  const LaporanKematianScreen({super.key});

  @override
  State<LaporanKematianScreen> createState() => _LaporanKematianScreenState();
}

class _LaporanKematianScreenState extends State<LaporanKematianScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  String? _selectedRt;
  final List<String> _listRtOptions = ['Semua RT', '1', '2', '3', '4'];

  bool _isLoading = false;

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _generatePdfAndPrint() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      if (_selectedRt == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pilih RT yang ingin diekspor.')),
          );
        }
        setState(() {
          _isLoading = false;
        });
        return;
      }

      String rtUntukJudul = _selectedRt == 'Semua RT' ? 'Semua RT' : _selectedRt!;
      String dusun = "KAYUBIMO"; 
      String kelurahan = "KEMADANG"; 

      List<Map<String, dynamic>> listKematianForReport; 
      
      try {
        String? rtFilter = _selectedRt == 'Semua RT' ? null : _selectedRt;
        
        // Ambil data menggunakan method JOIN yang sudah dibuat
        listKematianForReport = await _dbHelper.getKematianWargaForReport(rt: rtFilter);

        if (listKematianForReport.isNotEmpty) {
          // Ambil kelurahan dari data pertama jika ada
          kelurahan = listKematianForReport.first[KartuKeluarga.colDesaKelurahan] ?? "Tidak Diketahui";
        }

      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memuat data kematian warga untuk laporan: ${e.toString()}')),
          );
        }
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape.copyWith(
            marginTop: 24,
            marginBottom: 24,
            marginLeft: 24,
            marginRight: 24,
          ),
          header: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'LAPORAN DATA KEMATIAN WARGA KELURAHAN ${kelurahan.toUpperCase()}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
                  textAlign: pw.TextAlign.center,
                ),
                pw.Text(
                  'DUSUN $dusun RT ${rtUntukJudul.toUpperCase()}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 12),
                pw.Divider(height: 1, thickness: 1),
                pw.SizedBox(height: 8),
              ],
            );
          },
          build: (pw.Context context) {
            final headers = [
              'No.', 'NIK', 'Nama Warga', 'No. KK', 'RT', 'Desa/Kel.', 
              'Tgl. Kematian', 'Tempat Kematian', 'Penyebab', 'Umur',
              'Status Pemakaman', 'Tgl. Pemakaman', 'Lokasi Pemakaman'
            ];
            
            final data = listKematianForReport.asMap().entries.map((entry) {
              int idx = entry.key;
              Map<String, dynamic> kematianMap = entry.value; 
              
              // Parsing tanggal dari format yyyy-MM-dd
              DateTime? tanggalKematian = DateTime.tryParse(kematianMap[KematianWarga.colTanggalKematian] as String);
              DateTime? tanggalPemakaman;
              String? tanggalPemakamanString = kematianMap[KematianWarga.colTanggalPemakaman] as String?;
              if (tanggalPemakamanString != null && tanggalPemakamanString.isNotEmpty) {
                tanggalPemakaman = DateTime.tryParse(tanggalPemakamanString);
              }

              return [
                (idx + 1).toString(),
                kematianMap[KematianWarga.colNikWarga] as String,
                kematianMap[KematianWarga.colNamaWarga] as String,
                kematianMap[KematianWarga.colNoKKWarga] as String,
                kematianMap[KartuKeluarga.colRt] as String? ?? '-', // Ambil RT dari join
                kematianMap[KartuKeluarga.colDesaKelurahan] as String? ?? '-', // Ambil Desa/Kel. dari join
                tanggalKematian != null ? DateFormat('dd-MM-yyyy').format(tanggalKematian) : '-',
                kematianMap[KematianWarga.colTempatKematian] as String,
                kematianMap[KematianWarga.colPenyebabKematian] as String,
                (kematianMap[KematianWarga.colUmurSaatMeninggal] as int).toString(),
                kematianMap[KematianWarga.colStatusPemakaman] as String,
                tanggalPemakaman != null ? DateFormat('dd-MM-yyyy').format(tanggalPemakaman) : '-',
                kematianMap[KematianWarga.colLokasiPemakaman] as String? ?? '-',
              ];
            }).toList();

            return [
              if (listKematianForReport.isEmpty)
                pw.Center(
                  child: pw.Text('Tidak ada data kematian warga untuk RT ${_selectedRt!}.', style: const pw.TextStyle(fontSize: 14)),
                )
              else
                pw.TableHelper.fromTextArray(
                  headers: headers,
                  data: data,
                  border: pw.TableBorder.all(color: PdfColors.black),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  cellAlignment: pw.Alignment.centerLeft,
                  cellPadding: const pw.EdgeInsets.all(3),
                  columnWidths: { 
                    0: const pw.FixedColumnWidth(20),  // No.
                    1: const pw.FixedColumnWidth(65),  // NIK
                    2: const pw.FixedColumnWidth(85),  // Nama Warga
                    3: const pw.FixedColumnWidth(65),  // No. KK
                    4: const pw.FixedColumnWidth(30),  // RT
                    5: const pw.FixedColumnWidth(65),  // Desa/Kel.
                    6: const pw.FixedColumnWidth(55),  // Tgl. Kematian
                    7: const pw.FixedColumnWidth(65),  // Tempat Kematian
                    8: const pw.FixedColumnWidth(65),  // Penyebab
                    9: const pw.FixedColumnWidth(30),  // Umur
                    10: const pw.FixedColumnWidth(65), // Status Pemakaman
                    11: const pw.FixedColumnWidth(55), // Tgl. Pemakaman
                    12: const pw.FixedColumnWidth(65), // Lokasi Pemakaman
                  },
                ),
            ];
          },
          footer: (pw.Context context) {
            return pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Dicetak pada: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}'),
                pw.Text('Halaman ${context.pageNumber} dari ${context.pagesCount}'),
              ],
            );
          },
        ),
      );

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
      );

      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Kematian Warga'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih RT untuk Laporan Kematian',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedRt,
                decoration: const InputDecoration(
                  labelText: 'Pilih RT',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                items: _listRtOptions.map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text('RT $value'),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedRt = newValue;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Pilih RT';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Center(
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                        onPressed: _generatePdfAndPrint,
                        icon: const Icon(Icons.print),
                        label: const Text('Cetak Laporan Kematian'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}