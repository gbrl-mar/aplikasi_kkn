import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:aplikasi_kkn/database/database_helper.dart';
import 'package:aplikasi_kkn/model/laporan_penduduk.dart';
import 'package:aplikasi_kkn/model/laporan_keluarga.dart';

class LaporanGabunganScreen extends StatefulWidget {
  const LaporanGabunganScreen({super.key});

  @override
  State<LaporanGabunganScreen> createState() => _LaporanGabunganScreenState();
}

class _LaporanGabunganScreenState extends State<LaporanGabunganScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _padukuhanController = TextEditingController(text: 'KayuBimo');
  final TextEditingController _namaDukuhController = TextEditingController();
  String? _selectedBulan;
  int? _selectedTahun;
  final DatabaseHelper _dbHelper = DatabaseHelper();
  bool _isLoading = false;

  final List<String> _listBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];
  final List<int> _listTahun = List.generate(10, (index) => DateTime.now().year - index);

  @override
  void dispose() {
    _padukuhanController.dispose();
    _namaDukuhController.dispose();
    super.dispose();
  }

  Future<void> _generatePdf() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // 1. Ambil data dari database
      final laporanPenduduk = await _dbHelper.getLaporanPendudukByBulanTahun(_selectedBulan!, _selectedTahun!);
      final laporanKeluarga = await _dbHelper.getLaporanKeluargaByBulanTahun(_selectedBulan!, _selectedTahun!);

      // 2. Buat dokumen PDF
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4.landscape,
          header: (context) => _buildHeader(),
          footer: (context) => _buildFooter(context),
          build: (context) => [
            _buildReportSection(
              title: 'LAPORAN PERKEMBANGAN PENDUDUK',
              headers: ['Awal Bulan', 'Lahir', 'Datang', 'Pergi', 'Mati', 'Akhir Bulan'],
              data: _prepareData(laporanPenduduk, isPenduduk: true),
            ),
            pw.SizedBox(height: 24),
            _buildReportSection(
              title: 'LAPORAN PERKEMBANGAN KELUARGA',
              headers: ['Awal Bulan', 'Pemekaran Keluarga', 'Datang', 'Pergi', 'Mati', 'Akhir Bulan'],
              data: _prepareData(laporanKeluarga, isPenduduk: false),
            ),
            pw.SizedBox(height: 48),
            _buildSignature(),
          ],
        ),
      );

      // 3. Tampilkan pratinjau cetak
      await Printing.layoutPdf(
        onLayout: (format) async => pdf.save(),
      );

    } catch (e) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat laporan: $e')),
        );
      }
    } finally {
      if(mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Helper untuk Header PDF
  pw.Widget _buildHeader() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          'LAPORAN PERKEMBANGAN PENDUDUK DAN KELUARGA',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
        ),
        pw.Text(
          'PADUKUHAN ${_padukuhanController.text.toUpperCase()}',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
        ),
        pw.Text(
          'BULAN: ${_selectedBulan?.toUpperCase()} TAHUN: $_selectedTahun',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
        ),
        pw.SizedBox(height: 12),
        pw.Divider(thickness: 1.5),
        pw.SizedBox(height: 5),
      ],
    );
  }
  
  // Helper untuk mempersiapkan data tabel
  List<List<String>> _prepareData(dynamic laporan, {required bool isPenduduk}) {
    if (laporan == null) {
      return List.generate(3, (index) => List.generate(6, (i) => '0'));
    }

    if (isPenduduk && laporan is LaporanPenduduk) {
      return [
        ['L', laporan.awalBulanLaki.toString(), laporan.lahirLaki.toString(), laporan.datangLaki.toString(), laporan.pindahLaki.toString(), laporan.matiLaki.toString(), laporan.akhirBulanLaki.toString()],
        ['P', laporan.awalBulanPerempuan.toString(), laporan.lahirPerempuan.toString(), laporan.datangPerempuan.toString(), laporan.pindahPerempuan.toString(), laporan.matiPerempuan.toString(), laporan.akhirBulanPerempuan.toString()],
        ['JML', laporan.awalBulanJumlah.toString(), laporan.lahirJumlah.toString(), laporan.datangJumlah.toString(), laporan.pindahJumlah.toString(), laporan.matiJumlah.toString(), laporan.akhirBulanJumlah.toString()],
      ];
    } else if (!isPenduduk && laporan is LaporanKeluarga) {
      return [
        ['L', laporan.awalBulanLaki.toString(), laporan.pemekaranLaki.toString(), laporan.datangLaki.toString(), laporan.pindahLaki.toString(), laporan.matiLaki.toString(), laporan.akhirBulanLaki.toString()],
        ['P', laporan.awalBulanPerempuan.toString(), laporan.pemekaranPerempuan.toString(), laporan.datangPerempuan.toString(), laporan.pindahPerempuan.toString(), laporan.matiPerempuan.toString(), laporan.akhirBulanPerempuan.toString()],
        ['JML', laporan.awalBulanJumlah.toString(), laporan.pemekaranJumlah.toString(), laporan.datangJumlah.toString(), laporan.pindahJumlah.toString(), laporan.matiJumlah.toString(), laporan.akhirBulanJumlah.toString()],
      ];
    }
    return [];
  }

  // Helper untuk membuat satu bagian laporan (Penduduk atau Keluarga)
  pw.Widget _buildReportSection({
    required String title,
    required List<String> headers,
    required List<List<String>> data,
  }) {
    // Header Tabel yang kompleks
    final tableHeaders = pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColors.grey300),
      children: [
        pw.Container(alignment: pw.Alignment.center, padding: const pw.EdgeInsets.all(4)),
        ...headers.map((h) => pw.Container(
          alignment: pw.Alignment.center,
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(h, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)),
        )),
      ],
    );
    
    // Body Tabel
    final tableRows = data.map((row) {
      return pw.TableRow(
        children: row.map((cell) => pw.Container(
          alignment: pw.Alignment.center,
          padding: const pw.EdgeInsets.all(4),
          child: pw.Text(cell, style: const pw.TextStyle(fontSize: 9)),
        )).toList(),
      );
    }).toList();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11)),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(),
          columnWidths: {
            0: const pw.FlexColumnWidth(0.5),
            for (int i = 1; i <= headers.length; i++) i: const pw.FlexColumnWidth(1.5),
          },
          children: [
            tableHeaders,
            ...tableRows,
          ],
        ),
      ],
    );
  }
  
  // Helper untuk tanda tangan
  pw.Widget _buildSignature() {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.end,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text('Dukuh ${_padukuhanController.text}'),
            pw.SizedBox(height: 60),
            pw.Text(
              _namaDukuhController.text,
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
          ]
        )
      ]
    );
  }

  // Helper untuk Footer PDF
  pw.Widget _buildFooter(pw.Context context) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text('Dicetak pada: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}'),
        pw.Text('Halaman ${context.pageNumber} dari ${context.pagesCount}'),
      ],
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cetak Laporan Gabungan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Parameter Laporan',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                value: _selectedBulan,
                decoration: const InputDecoration(labelText: 'Bulan', border: OutlineInputBorder()),
                items: _listBulan.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (value) => setState(() => _selectedBulan = value),
                validator: (value) => value == null ? 'Pilih Bulan' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _selectedTahun,
                decoration: const InputDecoration(labelText: 'Tahun', border: OutlineInputBorder()),
                items: _listTahun.map((e) => DropdownMenuItem(value: e, child: Text(e.toString()))).toList(),
                onChanged: (value) => setState(() => _selectedTahun = value),
                validator: (value) => value == null ? 'Pilih Tahun' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _padukuhanController,
                decoration: const InputDecoration(
                  labelText: 'Nama Padukuhan',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _namaDukuhController,
                decoration: const InputDecoration(
                  labelText: 'Nama Penanggung Jawab (Dukuh)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _generatePdf,
                icon: _isLoading ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2,)) : const Icon(Icons.print),
                label: Text(_isLoading ? 'Membuat Laporan...' : 'Cetak Laporan Gabungan'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}