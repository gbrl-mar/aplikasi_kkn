import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../database/database_helper.dart';
import '../model/anggota_keluarga.dart'; 
import '../model/kartu_keluarga.dart';    

class LaporanPendudukPerRtScreen extends StatefulWidget {
  const LaporanPendudukPerRtScreen({super.key});

  @override
  State<LaporanPendudukPerRtScreen> createState() => _LaporanPendudukPerRtScreenState();
}

class _LaporanPendudukPerRtScreenState extends State<LaporanPendudukPerRtScreen> {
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

      List<Map<String, dynamic>> listAnggotaForReport; 
      
      try {
        String? rtFilter = _selectedRt == 'Semua RT' ? null : _selectedRt;
        
        listAnggotaForReport = await _dbHelper.getAnggotaPendudukForReport(rt: rtFilter);

        if (listAnggotaForReport.isNotEmpty) {
          kelurahan = listAnggotaForReport.first[KartuKeluarga.colDesaKelurahan] ?? "Tidak Diketahui";
        }

      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memuat data penduduk untuk laporan: ${e.toString()}')),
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
                  'DAFTAR PENDUDUK DUSUN KAYUBIMO RT ${rtUntukJudul.toUpperCase()}',
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'KELURAHAN $kelurahan',
                  style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.normal),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 12),
                pw.Divider(height: 1, thickness: 1.5),
                pw.SizedBox(height: 10),
              ],
            );
          },
          build: (pw.Context context) {
            // Header tabel yang lebih ringkas
            final headers = [
              'No.', 'NIK', 'Nama Lengkap', 'No. KK', 'Pendidikan',
              'Pekerjaan', 'Tgl. Lahir', 'Umur', 'Hub. Keluarga', 'Nama Ayah', 'Nama Ibu'
            ];
            
            final data = listAnggotaForReport.asMap().entries.map((entry) {
              int idx = entry.key;
              Map<String, dynamic> anggotaMap = entry.value; 
              
              int umur = 0;
              String tglLahirFormatted = '-';
              try {
                String? tglLahirString = anggotaMap[AnggotaKeluarga.colTanggalLahir] as String?;
                if (tglLahirString != null && tglLahirString.isNotEmpty) {
                  DateTime tglLahir = DateTime.parse(tglLahirString);
                  DateTime now = DateTime.now();
                  umur = now.year - tglLahir.year;
                  if (now.month < tglLahir.month || (now.month == tglLahir.month && now.day < tglLahir.day)) {
                    umur--;
                  }
                  tglLahirFormatted = DateFormat('dd/MM/yy').format(tglLahir);
                }
              } catch (e) {
                print('Error calculating age for ${anggotaMap[AnggotaKeluarga.colNamaLengkap]}: $e');
              }

              // Fungsi untuk memotong teks jika terlalu panjang
              String truncateText(String text, int maxLength) {
                if (text.length <= maxLength) return text;
                return '${text.substring(0, maxLength - 3)}...';
              }

              return [
                (idx + 1).toString(),
                truncateText(anggotaMap[AnggotaKeluarga.colNik] as String? ?? '-', 16),
                truncateText(anggotaMap[AnggotaKeluarga.colNamaLengkap] as String? ?? '-', 20),
                truncateText(anggotaMap[AnggotaKeluarga.colNoKK] as String? ?? '-', 16),
                truncateText(anggotaMap[AnggotaKeluarga.colPendidikan] as String? ?? '-', 12),
                truncateText(anggotaMap[AnggotaKeluarga.colJenisPekerjaan] as String? ?? '-', 15),
                tglLahirFormatted,
                umur.toString(),
                truncateText(anggotaMap[AnggotaKeluarga.colStatusHubunganDalamKeluarga] as String? ?? '-', 12),
                truncateText(anggotaMap[AnggotaKeluarga.colNamaAyah] as String? ?? '-', 15),
                truncateText(anggotaMap[AnggotaKeluarga.colNamaIbu] as String? ?? '-', 15),
              ];
            }).toList();

            return [
              if (listAnggotaForReport.isEmpty)
                pw.Center(
                  child: pw.Text(
                    'Tidak ada data penduduk untuk RT ${_selectedRt!}.', 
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
                    fontSize: 9
                  ),
                  cellStyle: const pw.TextStyle(fontSize: 8),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  cellAlignment: pw.Alignment.centerLeft,
                  cellPadding: const pw.EdgeInsets.all(4),
                  // Menggunakan persentase lebar halaman untuk proporsi yang lebih baik
                  columnWidths: { 
                    0: const pw.FlexColumnWidth(0.8),   // No. (8%)
                    1: const pw.FlexColumnWidth(2.0),   // NIK (20%)
                    2: const pw.FlexColumnWidth(2.5),   // Nama (25%)
                    3: const pw.FlexColumnWidth(2.0),   // No. KK (20%)
                    4: const pw.FlexColumnWidth(1.5),   // Pendidikan (15%)
                    5: const pw.FlexColumnWidth(1.8),   // Pekerjaan (18%)
                    6: const pw.FlexColumnWidth(1.2),   // Tgl Lahir (12%)
                    7: const pw.FlexColumnWidth(0.8),   // Umur (8%)
                    8: const pw.FlexColumnWidth(1.5),   // Hub. Keluarga (15%)
                    9: const pw.FlexColumnWidth(1.8),   // Nama Ayah (18%)
                    10: const pw.FlexColumnWidth(1.8),  // Nama Ibu (18%)
                  },
                  // Mengatur tinggi baris agar konsisten
                  cellHeight: 20,
                ),
              
              // Menambahkan summary di akhir
              pw.SizedBox(height: 20),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Total Penduduk: ${listAnggotaForReport.length} orang',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
                  ),
                  pw.Text(
                    'RT: ${rtUntukJudul}',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
                  ),
                ],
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
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                  pw.Text(
                    'Halaman ${context.pageNumber} dari ${context.pagesCount}',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),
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
        title: const Text('Laporan Penduduk per RT'),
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
                'Pilih RT untuk Laporan',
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
                        label: const Text('Cetak Laporan RT'),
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