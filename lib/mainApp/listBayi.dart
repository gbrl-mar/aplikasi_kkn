import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Untuk memformat tanggal
import '../database/database_helper.dart';
import '../model/dataBayibalita.dart';
import 'inputBayi.dart';

class ListBayiScreen extends StatefulWidget {
  const ListBayiScreen({super.key});

  @override
  State<ListBayiScreen> createState() => _ListBayiScreenState();
}

class _ListBayiScreenState extends State<ListBayiScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<DataBayiBalita> _listBayiBalita = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDataBayiBalita();
  }

  Future<void> _loadDataBayiBalita() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _dbHelper.getDataBayiBalita();
      setState(() {
        _listBayiBalita = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading data Bayi/Balita: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat data: ${e.toString()}')),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _deleteDataBayiBalita(int id) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: const Text('Apakah Anda yakin ingin menghapus data bayi/balita ini?'),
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
        await _dbHelper.deleteDataBayiBalita(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data bayi/balita berhasil dihapus!')),
          );
        }
        _loadDataBayiBalita(); // Muat ulang data setelah penghapusan
      } catch (e) {
        print('Error deleting data Bayi/Balita: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus data: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Bayi/Balita'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDataBayiBalita,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _listBayiBalita.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada data bayi/balita. Silakan tambahkan data baru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: _listBayiBalita.length,
                  itemBuilder: (context, index) {
                    final bayiBalita = _listBayiBalita[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: InkWell(
                        onTap: () async {
                          // Navigasi ke halaman detail atau edit
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InputBayiScreen(bayiBalitaToEdit: bayiBalita),
                            ),
                          );
                          if (result == true) {
                            _loadDataBayiBalita(); // Muat ulang data jika ada perubahan
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nama: ${bayiBalita.namaBayi}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text('NIK: ${bayiBalita.nikBayi}'),
                              Text('Tgl Lahir: ${DateFormat('dd-MM-yyyy').format(DateTime.parse(bayiBalita.tanggalLahir))}'),
                              Text('Umur: ${bayiBalita.umur} tahun'),
                              Text('BB/PB/LK: ${bayiBalita.bb}kg / ${bayiBalita.pb}cm / ${bayiBalita.lk}cm'),
                              if (bayiBalita.keterangan != null && bayiBalita.keterangan!.isNotEmpty)
                                Text('Keterangan: ${bayiBalita.keterangan}'),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      tooltip: 'Edit Data',
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => InputBayiScreen(bayiBalitaToEdit: bayiBalita),
                                          ),
                                        );
                                        if (result == true) {
                                          _loadDataBayiBalita(); // Muat ulang data jika ada perubahan
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Hapus Data',
                                      onPressed: () => _deleteDataBayiBalita(bayiBalita.id!),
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
            MaterialPageRoute(builder: (context) => const InputBayiScreen()),
          );
          if (result == true) {
            _loadDataBayiBalita();
          }
        },
        backgroundColor: Theme.of(context).colorScheme.secondary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        tooltip: 'Tambah Data Bayi/Balita Baru',
      ),
    );
  }
}