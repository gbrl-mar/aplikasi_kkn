import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Pastikan Anda menambahkan ini di pubspec.yaml: dependencies: intl: ^0.18.1
import '../database/database_helper.dart';
import '../model/ibu_hamil.dart';
import 'input_ibu_hamil.dart'; // Untuk navigasi ke halaman edit

class ListIbuHamilScreen extends StatefulWidget {
  const ListIbuHamilScreen({super.key});

  @override
  State<ListIbuHamilScreen> createState() => _ListIbuHamilScreenState();
}

class _ListIbuHamilScreenState extends State<ListIbuHamilScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<IbuHamil> _listIbuHamil = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadIbuHamil();
  }

  Future<void> _loadIbuHamil() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _dbHelper.getIbuHamil();
      setState(() {
        _listIbuHamil = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading Ibu Hamil: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memuat data Ibu Hamil: ${e.toString()}')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _deleteIbuHamil(int id) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: const Text('Apakah Anda yakin ingin menghapus data Ibu Hamil ini?'),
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
        await _dbHelper.deleteIbuHamil(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data Ibu Hamil berhasil dihapus!')),
        );
        _loadIbuHamil(); // Muat ulang data setelah penghapusan
      } catch (e) {
        print('Error deleting Ibu Hamil: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus data Ibu Hamil: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Ibu Hamil'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadIbuHamil,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _listIbuHamil.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada data Ibu Hamil. Silakan tambahkan data baru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: _listIbuHamil.length,
                  itemBuilder: (context, index) {
                    final ibuHamil = _listIbuHamil[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: InkWell(
                        onTap: () {
                          // TODO: Bisa navigasi ke halaman detail Ibu Hamil jika diperlukan
                          // Untuk saat ini, langsung edit.
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nama Ibu: ${ibuHamil.namaIbu}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text('NIK Ibu: ${ibuHamil.nikIbu}'),
                              Text('KK: ${ibuHamil.noKkIbu}'),
                              Text('HPHT: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(ibuHamil.hpht))}'),
                              Text('HPL: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(ibuHamil.hpl))}'),
                              Text('Hamil Ke-: ${ibuHamil.hamilKe}, Umur Ibu: ${ibuHamil.umurIbu} th'),
                              Text('Status: ${ibuHamil.statusKehamilan}'),
                              if (ibuHamil.faktorResiko != null && ibuHamil.faktorResiko!.isNotEmpty)
                                Text('Faktor Resiko: ${ibuHamil.faktorResiko}'),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      tooltip: 'Edit Data Ibu Hamil',
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => InputIbuHamilScreen(ibuHamilToEdit: ibuHamil),
                                          ),
                                        );
                                        if (result == true) {
                                          _loadIbuHamil(); // Muat ulang data jika ada perubahan
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Hapus Data Ibu Hamil',
                                      onPressed: () => _deleteIbuHamil(ibuHamil.id!),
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
            MaterialPageRoute(builder: (context) => const InputIbuHamilScreen()),
          );
          if (result == true) {
            _loadIbuHamil();
          }
        },
        backgroundColor: Theme.of(context).colorScheme.secondary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        tooltip: 'Tambah Data Ibu Hamil Baru',
      ),
    );
  }
}