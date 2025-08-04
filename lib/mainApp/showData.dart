import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../model/kartu_keluarga.dart';
import 'inputData.dart'; // Untuk navigasi ke halaman edit
import 'detailKK.dart'; // Halaman detail yang akan kita buat selanjutnya\
import 'package:aplikasi_kkn/main.dart';

class ShowDataScreen extends StatefulWidget {
  const ShowDataScreen({Key? key}) : super(key: key);

  @override
  State<ShowDataScreen> createState() => _ShowDataScreenState();
}

class _ShowDataScreenState extends State<ShowDataScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<KartuKeluarga> _listKartuKeluarga = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadKartuKeluarga();
  }

  // Fungsi untuk memuat semua data Kartu Keluarga dari database
  Future<void> _loadKartuKeluarga() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _dbHelper.getKartuKeluarga();
      setState(() {
        _listKartuKeluarga = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading Kartu Keluarga: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data: ${e.toString()}')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Fungsi untuk menghapus Kartu Keluarga
  void _deleteKartuKeluarga(String noKK) async {
    // Tampilkan dialog konfirmasi sebelum menghapus
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: const Text('Apakah Anda yakin ingin menghapus Kartu Keluarga ini dan semua anggotanya?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Hapus', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await _dbHelper.deleteKartuKeluarga(noKK);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kartu Keluarga berhasil dihapus!')),
        );
        _loadKartuKeluarga(); // Muat ulang data setelah penghapusan
      } catch (e) {
        print('Error deleting Kartu Keluarga: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus Kartu Keluarga: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Kartu Keluarga'),
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadKartuKeluarga,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _listKartuKeluarga.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada data Kartu Keluarga. Silakan tambahkan data baru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: _listKartuKeluarga.length,
                  itemBuilder: (context, index) {
                    final kk = _listKartuKeluarga[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: InkWell( // InkWell agar card bisa diklik
                        onTap: () async {
                          // Navigasi ke halaman detail
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DetailKkScreen(kartuKeluarga: kk),
                            ),
                          );
                          if (result == true) {
                            _loadKartuKeluarga(); // Refresh jika ada perubahan dari halaman detail
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'No. KK: ${kk.noKK}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text('Kepala Keluarga: ${kk.namaKepalaKeluarga}'),
                              Text('Alamat: ${kk.alamat}, RT ${kk.rt}/RW ${kk.rw}'),
                              Text('${kk.desaKelurahan}, ${kk.kecamatan}, ${kk.kabupatenKota}'),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      tooltip: 'Edit KK',
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => InputDataScreen(kartuKeluargaToEdit: kk),
                                          ),
                                        );
                                        if (result == true) {
                                          _loadKartuKeluarga(); // Muat ulang data jika ada perubahan
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Hapus KK',
                                      onPressed: () => _deleteKartuKeluarga(kk.noKK),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Navigasi ke halaman input data untuk menambah baru
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) =>  MainScreen()),
          );
          if (result == true) {
            _loadKartuKeluarga(); // Muat ulang data jika ada penambahan baru
          }
        },
        backgroundColor: Theme.of(context).colorScheme.secondary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        tooltip: 'Tambah Kartu Keluarga Baru',
      ),
    );
  }
}