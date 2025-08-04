import 'dart:io'; // Untuk menampilkan File gambar
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../model/kartu_keluarga.dart';
import '../model/anggota_keluarga.dart';
import 'inputData.dart'; // Untuk tombol edit yang mengarah ke InputDataScreen

class DetailKkScreen extends StatefulWidget {
  final KartuKeluarga kartuKeluarga;

  const DetailKkScreen({Key? key, required this.kartuKeluarga}) : super(key: key);

  @override
  State<DetailKkScreen> createState() => _DetailKkScreenState();
}

class _DetailKkScreenState extends State<DetailKkScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<AnggotaKeluarga> _listAnggotaKeluarga = [];
  bool _isLoadingAnggota = true;

  @override
  void initState() {
    super.initState();
    _loadAnggotaKeluarga();
  }

  Future<void> _loadAnggotaKeluarga() async {
    setState(() {
      _isLoadingAnggota = true;
    });
    try {
      final data = await _dbHelper.getAnggotaKeluargaByNoKK(widget.kartuKeluarga.noKK);
      setState(() {
        _listAnggotaKeluarga = data;
        _isLoadingAnggota = false;
      });
    } catch (e) {
      print('Error loading Anggota Keluarga: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data anggota: ${e.toString()}')),
      );
      setState(() {
        _isLoadingAnggota = false;
      });
    }
  }
  
  // Fungsi untuk refresh data KK jika ada perubahan dari halaman edit
  void _refreshData() {
    // Pada DetailKkScreen, kita hanya perlu memuat ulang anggota keluarga
    _loadAnggotaKeluarga();
    // Jika data KK utama (seperti nama kepala keluarga atau alamat) berubah,
    // kita perlu mekanisme untuk memperbarui widget.kartuKeluarga juga.
    // Untuk saat ini, kita anggap data KK utama sudah diperbarui saat navigasi kembali.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kartu Keluarga'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Kartu Keluarga',
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InputDataScreen(kartuKeluargaToEdit: widget.kartuKeluarga),
                ),
              );
              // Jika data berhasil diupdate di InputDataScreen
              if (result == true) {
                // Untuk memastikan perubahan pada widget.kartuKeluarga direfleksikan
                // Kita perlu me-refresh objek kk dari DB atau passing balik data terbaru.
                // Sederhananya, pop detail screen dan biarkan ShowDataScreen refresh
                // Atau, Anda bisa membuat callback di InputDataScreen
                Navigator.pop(context, true); // Kembali ke ShowDataScreen dan minta refresh
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Informasi Utama KK ---
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              margin: const EdgeInsets.only(bottom: 16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Utama Kartu Keluarga',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Divider(height: 20, thickness: 1),
                    _buildInfoRow('Nomor KK:', widget.kartuKeluarga.noKK),
                    _buildInfoRow('Kepala Keluarga:', widget.kartuKeluarga.namaKepalaKeluarga),
                    _buildInfoRow('Alamat:', '${widget.kartuKeluarga.alamat}, RT ${widget.kartuKeluarga.rt}/RW ${widget.kartuKeluarga.rw}'),
                    _buildInfoRow('Desa/Kelurahan:', widget.kartuKeluarga.desaKelurahan),
                    _buildInfoRow('Kecamatan:', widget.kartuKeluarga.kecamatan),
                    _buildInfoRow('Kabupaten/Kota:', widget.kartuKeluarga.kabupatenKota),
                    _buildInfoRow('Provinsi:', widget.kartuKeluarga.provinsi),
                    _buildInfoRow('Kode Pos:', widget.kartuKeluarga.kodePos),
                  ],
                ),
              ),
            ),

            // --- Gambar KK (jika ada) ---
            if (widget.kartuKeluarga.pathGambarKK != null && File(widget.kartuKeluarga.pathGambarKK!).existsSync())
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                margin: const EdgeInsets.only(bottom: 16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gambar Kartu Keluarga',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const Divider(height: 20, thickness: 1),
                      Center(
                        child: Image.file(
                          File(widget.kartuKeluarga.pathGambarKK!),
                          height: 250, // Sesuaikan tinggi sesuai kebutuhan
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                margin: const EdgeInsets.only(bottom: 16.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gambar Kartu Keluarga',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const Divider(height: 20, thickness: 1),
                      const Center(
                        child: Text('Tidak ada gambar KK yang tersedia.'),
                      ),
                    ],
                  ),
                ),
              ),


            // --- Daftar Anggota Keluarga ---
            Text(
              'Daftar Anggota Keluarga',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _isLoadingAnggota
                ? const Center(child: CircularProgressIndicator())
                : _listAnggotaKeluarga.isEmpty
                    ? const Center(
                        child: Text('Tidak ada anggota keluarga terdaftar untuk KK ini.'),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _listAnggotaKeluarga.length,
                        itemBuilder: (context, index) {
                          final anggota = _listAnggotaKeluarga[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8.0),
                            elevation: 2,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    anggota.namaLengkap,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  const Divider(height: 10, thickness: 0.5),
                                  _buildInfoRow('NIK:', anggota.nik),
                                  _buildInfoRow('Jenis Kelamin:', anggota.jenisKelamin),
                                  _buildInfoRow('Tempat, Tanggal Lahir:', '${anggota.tempatLahir}, ${anggota.tanggalLahir}'),
                                  _buildInfoRow('Agama:', anggota.agama),
                                  _buildInfoRow('Pendidikan:', anggota.pendidikan),
                                  _buildInfoRow('Jenis Pekerjaan:', anggota.jenisPekerjaan),
                                  _buildInfoRow('Status Perkawinan:', anggota.statusPerkawinan),
                                  if (anggota.tanggalPerkawinan != null && anggota.statusPerkawinan == 'Kawin')
                                    _buildInfoRow('Tanggal Perkawinan:', anggota.tanggalPerkawinan!),
                                  _buildInfoRow('Status Hubungan:', anggota.statusHubunganDalamKeluarga),
                                  _buildInfoRow('Kewarganegaraan:', anggota.kewarganegaraan),
                                  _buildInfoRow('Nama Ayah:', anggota.namaAyah),
                                  _buildInfoRow('Nama Ibu:', anggota.namaIbu),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }

  // Widget helper untuk menampilkan baris informasi
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150, // Sesuaikan lebar label
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}