import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../model/kematian_warga.dart';
import 'input_kematian_warga.dart';

class ListKematianWargaScreen extends StatefulWidget {
  const ListKematianWargaScreen({super.key});

  @override
  State<ListKematianWargaScreen> createState() => _ListKematianWargaScreenState();
}

class _ListKematianWargaScreenState extends State<ListKematianWargaScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<KematianWarga> _listKematianWarga = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadKematianWarga();
  }

  Future<void> _loadKematianWarga() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _dbHelper.getKematianWarga();
      setState(() {
        _listKematianWarga = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading Kematian Warga: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data kematian: ${e.toString()}')),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _deleteKematianWarga(int id) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: const Text('Apakah Anda yakin ingin menghapus data kematian ini?'),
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
        await _dbHelper.deleteKematianWarga(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data kematian berhasil dihapus!')),
          );
        }
        _loadKematianWarga();
      } catch (e) {
        print('Error deleting Kematian Warga: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus data kematian: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Kematian Warga'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadKematianWarga,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _listKematianWarga.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada data kematian warga. Silakan tambahkan data baru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: _listKematianWarga.length,
                  itemBuilder: (context, index) {
                    final kematian = _listKematianWarga[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: InkWell(
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InputKematianWargaScreen(kematianToEdit: kematian),
                            ),
                          );
                          if (result == true) {
                            _loadKematianWarga();
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nama: ${kematian.namaWarga}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text('NIK: ${kematian.nikWarga}'),
                              Text('Tgl. Meninggal: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(kematian.tanggalKematian))}'),
                              Text('Penyebab: ${kematian.penyebabKematian}'),
                              Text('Tempat: ${kematian.tempatKematian}'),
                              Text('Umur: ${kematian.umurSaatMeninggal} tahun'),
                              Text('Status Pemakaman: ${kematian.statusPemakaman}'),
                              if (kematian.tanggalPemakaman != null && kematian.tanggalPemakaman!.isNotEmpty)
                                Text('Tgl. Pemakaman: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(kematian.tanggalPemakaman!))}'),
                              if (kematian.lokasiPemakaman != null && kematian.lokasiPemakaman!.isNotEmpty)
                                Text('Lokasi Makam: ${kematian.lokasiPemakaman}'),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      tooltip: 'Edit Data Kematian',
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => InputKematianWargaScreen(kematianToEdit: kematian),
                                          ),
                                        );
                                        if (result == true) {
                                          _loadKematianWarga();
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Hapus Data Kematian',
                                      onPressed: () => _deleteKematianWarga(kematian.id!),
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
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const InputKematianWargaScreen()),
          );
          if (result == true) {
            _loadKematianWarga();
          }
        },
        backgroundColor: Theme.of(context).colorScheme.secondary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        tooltip: 'Tambah Data Kematian Baru',
      ),
    );
  }
}