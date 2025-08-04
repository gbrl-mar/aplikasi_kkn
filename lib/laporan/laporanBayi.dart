import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../database/database_helper.dart';
import '../model/dataBayibalita.dart'; 

class LaporanBayiScreen extends StatefulWidget {
  const LaporanBayiScreen({super.key});

  @override
  State<LaporanBayiScreen> createState() => _LaporanBayiScreenState();
}

class _LaporanBayiScreenState extends State<LaporanBayiScreen> {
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

      // 1. Ambil semua data Bayi/Balita dari database
      List<DataBayiBalita> listBayiBalita;
      try {
        listBayiBalita = await _dbHelper.getDataBayiBalita();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memuat data Bayi/Balita untuk laporan: ${e.toString()}')),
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
          pageFormat: PdfPageFormat.a4.copyWith(
            marginTop: 24,
            marginBottom: 24,
            marginLeft: 24,
            marginRight: 24,
          ),
          header: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'DATA BAYI DAN BALITA UPT PUSKESMAS TANJUNGSARI',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18),
                ),
                pw.Divider(height: 12, thickness: 1),
                pw.SizedBox(height: 8),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Dusun: ${_dusunController.text}'),
                    pw.Text('Desa: ${_desaController.text}'),
                  ],
                ),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Nama Kader: ${_namaKaderController.text}'),
                    pw.Text('No. HP: ${_noHpController.text}'),
                  ],
                ),
                pw.SizedBox(height: 12),
              ],
            );
          },
          build: (pw.Context context) {
            final headers = [
              'No.', 'Nama Bayi', 'NIK Bayi', 'Jenis Kelamin', 'Tgl. Lahir', 'BB/PB/LK', 'Nama Ayah', 'Nama Ibu', 'Keterangan'
            ];
            
            // Siapkan data untuk tabel
            final data = listBayiBalita.asMap().entries.map((entry) {
              int idx = entry.key;
              DataBayiBalita bayiBalita = entry.value;
              return [
                (idx + 1).toString(),
                bayiBalita.namaBayi,
                bayiBalita.nikBayi,
                DateFormat('dd-MM-yyyy').format(DateTime.parse(bayiBalita.tanggalLahir)),
                bayiBalita.jenisKelamin,
                '${bayiBalita.bb}kg / ${bayiBalita.pb}cm / ${bayiBalita.lk}cm',
                bayiBalita.namaAyah,
                bayiBalita.namaIbu,
                bayiBalita.keterangan ?? '-',
              ];
            }).toList();

            return [
              if (listBayiBalita.isEmpty)
                pw.Center(
                  child: pw.Text('Tidak ada data Bayi/Balita untuk dicetak.', style: const pw.TextStyle(fontSize: 14)),
                )
              else
                pw.TableHelper.fromTextArray(
                  headers: headers,
                  data: data,
                  border: pw.TableBorder.all(color: PdfColors.black),
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  cellAlignment: pw.Alignment.centerLeft,
                  cellPadding: const pw.EdgeInsets.all(5),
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
        title: const Text('Cetak Laporan Bayi/Balita'),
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