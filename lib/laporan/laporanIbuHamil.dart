import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:aplikasi_kkn/database/database_helper.dart'; // Sesuaikan path jika berbeda
import 'package:aplikasi_kkn/model/ibu_hamil.dart'; // Sesuaikan path jika berbeda

class LaporanIbuHamilScreen extends StatefulWidget {
  const LaporanIbuHamilScreen({super.key});

  @override
  State<LaporanIbuHamilScreen> createState() => _LaporanIbuHamilScreenState();
}

class _LaporanIbuHamilScreenState extends State<LaporanIbuHamilScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _dusunController = TextEditingController();
  final TextEditingController _desaController = TextEditingController();
  final TextEditingController _namaKaderController = TextEditingController();
  final TextEditingController _noHpController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  bool _isLoading = false;

  @override
  void dispose() {
    _dusunController.dispose();
    _desaController.dispose();
    _namaKaderController.dispose();
    _noHpController.dispose();
    super.dispose();
  }

  Future<void> _generatePdfAndPrint() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // 1. Ambil semua data Ibu Hamil dari database
      List<IbuHamil> listIbuHamil;
      try {
        listIbuHamil = await _dbHelper.getIbuHamil();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memuat data Ibu Hamil untuk laporan: ${e.toString()}')),
          );
        }
        setState(() {
          _isLoading = false;
        });
        return;
      }

      final pdf = pw.Document();

      // 2. Buat halaman laporan
      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape.copyWith(
            marginTop: 20,
            marginBottom: 20,
            marginLeft: 15,
            marginRight: 15,
          ),
          header: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  'DATA IBU HAMIL UPT PUSKESMAS TANJUNGSARI',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 8),
                pw.Divider(height: 1, thickness: 1.5),
                pw.SizedBox(height: 10),
                
                // Info header dalam format yang lebih kompak
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                  ),
                  child: pw.Column(
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Dusun: ${_dusunController.text}', 
                                 style: const pw.TextStyle(fontSize: 10)),
                          pw.Text('Desa: ${_desaController.text}', 
                                 style: const pw.TextStyle(fontSize: 10)),
                        ],
                      ),
                      pw.SizedBox(height: 4),
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Text('Kader: ${_namaKaderController.text}', 
                                 style: const pw.TextStyle(fontSize: 10)),
                          pw.Text('No. HP: ${_noHpController.text}', 
                                 style: const pw.TextStyle(fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 12),
              ],
            );
          },
          build: (pw.Context context) {
            final headers = [
              'No.', 'Nama Ibu', 'Umur', 'NIK', 'Nama Suami', 'Umur\nSuami', 
              'Pendidikan', 'Hamil\nKe-', 'HPHT', 'HPL', 'TB\n(cm)', 
              'LILA\n(cm)', 'Faktor Resiko', 'No. HP'
            ];
            
            // Fungsi untuk memotong teks jika terlalu panjang
            String truncateText(String text, int maxLength) {
              if (text.length <= maxLength) return text;
              return '${text.substring(0, maxLength - 3)}...';
            }

            // Fungsi untuk format tanggal yang lebih ringkas
            String formatTanggal(String dateString) {
              try {
                DateTime date = DateTime.parse(dateString);
                return DateFormat('dd/MM/yy').format(date);
              } catch (e) {
                return '-';
              }
            }
            
            // Siapkan data untuk tabel
            final data = listIbuHamil.asMap().entries.map((entry) {
              int idx = entry.key;
              IbuHamil ibuHamil = entry.value;
              return [
                (idx + 1).toString(),
                truncateText(ibuHamil.namaIbu ?? '-', 15),
                ibuHamil.umurIbu ?? '-',
                truncateText(ibuHamil.nikIbu ?? '-', 16),
                truncateText(ibuHamil.namaSuami ?? '-', 15),
                ibuHamil.umurSuami ?? '-',
                truncateText(ibuHamil.pendidikanIbu ?? '-', 10),
                ibuHamil.hamilKe?.toString() ?? '-',
                formatTanggal(ibuHamil.hpht ?? ''),
                formatTanggal(ibuHamil.hpl ?? ''),
                ibuHamil.tbCm ?? '-',
                ibuHamil.lilaCm ?? '-',
                truncateText(ibuHamil.faktorResiko ?? '-', 20),
                truncateText(ibuHamil.noHpIbu ?? '-', 12)
              ];
            }).toList();

            return [
              if (listIbuHamil.isEmpty)
                pw.Center(
                  child: pw.Text(
                    'Tidak ada data Ibu Hamil untuk dicetak.', 
                    style: const pw.TextStyle(fontSize: 14)
                  ),
                )
              else
                pw.TableHelper.fromTextArray(
                  headers: headers,
                  data: data,
                  border: pw.TableBorder.all(color: PdfColors.black, width: 0.5),
                  headerStyle: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold, 
                    fontSize: 8
                  ),
                  cellStyle: const pw.TextStyle(fontSize: 7),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  cellAlignment: pw.Alignment.centerLeft,
                  cellPadding: const pw.EdgeInsets.all(3),
                  // Menggunakan FlexColumnWidth untuk proporsi yang lebih baik
                  columnWidths: { 
                    0: const pw.FlexColumnWidth(0.6),   // No. (6%)
                    1: const pw.FlexColumnWidth(2.0),   // Nama Ibu (20%)
                    2: const pw.FlexColumnWidth(0.8),   // Umur (8%)
                    3: const pw.FlexColumnWidth(2.2),   // NIK (22%)
                    4: const pw.FlexColumnWidth(2.0),   // Nama Suami (20%)
                    5: const pw.FlexColumnWidth(0.8),   // Umur Suami (8%)
                    6: const pw.FlexColumnWidth(1.2),   // Pendidikan (12%)
                    7: const pw.FlexColumnWidth(0.8),   // Hamil Ke- (8%)
                    8: const pw.FlexColumnWidth(1.0),   // HPHT (10%)
                    9: const pw.FlexColumnWidth(1.0),   // HPL (10%)
                    10: const pw.FlexColumnWidth(0.8),  // TB (8%)
                    11: const pw.FlexColumnWidth(0.8),  // LILA (8%)
                    12: const pw.FlexColumnWidth(2.2),  // Faktor Resiko (22%)
                    13: const pw.FlexColumnWidth(1.2),  // No HP (12%)
                  },
                  // Mengatur tinggi baris agar konsisten
                  cellHeight: 18,
                ),
              
              // Menambahkan summary di akhir
              pw.SizedBox(height: 20),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Total Ibu Hamil: ${listIbuHamil.length} orang',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
                        ),
                        pw.Text(
                          'Tanggal Cetak: ${DateFormat('dd/MM/yyyy').format(DateTime.now())}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 20),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.end,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.center,
                          children: [
                            pw.Text(
                              'Mengetahui,',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                            pw.Text(
                              'Kader Posyandu',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                            pw.SizedBox(height: 40),
                            pw.Text(
                              _namaKaderController.text,
                              style: pw.TextStyle(
                                fontSize: 10, 
                                fontWeight: pw.FontWeight.bold,
                                decoration: pw.TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ];
          },
          footer: (pw.Context context) {
            return pw.Container(
              margin: const pw.EdgeInsets.only(top: 10),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Dicetak pada: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                  pw.Text(
                    'Halaman ${context.pageNumber} dari ${context.pagesCount}',
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ],
              ),
            );
          },
        ),
      );

      // 3. Tampilkan pratinjau PDF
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
        title: const Text('Cetak Laporan Ibu Hamil'),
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
                'Data Laporan',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dusunController,
                decoration: const InputDecoration(
                  labelText: 'Dusun',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Dusun tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _desaController,
                decoration: const InputDecoration(
                  labelText: 'Desa',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.map),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Desa tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaKaderController,
                decoration: const InputDecoration(
                  labelText: 'Nama Kader',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Nama Kader tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noHpController,
                decoration: const InputDecoration(
                  labelText: 'Nomor HP',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Nomor HP tidak boleh kosong';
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
                        label: const Text('Cetak Laporan'),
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