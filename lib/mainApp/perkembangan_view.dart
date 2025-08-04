import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../model/laporan_penduduk.dart';
import 'inputPerkembanganPenduduk.dart';

class PerkembanganView extends StatefulWidget {
  const PerkembanganView({super.key});

  @override
  State<PerkembanganView> createState() => _PerkembanganViewState();
}

class _PerkembanganViewState extends State<PerkembanganView> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<LaporanPenduduk> _listLaporanPenduduk = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLaporanPenduduk();
  }

  Future<void> _loadLaporanPenduduk() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _dbHelper.getLaporanPenduduk();
      setState(() {
        _listLaporanPenduduk = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading Laporan Penduduk: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat laporan: ${e.toString()}')),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _deleteLaporanPenduduk(int id) async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: const Text('Apakah Anda yakin ingin menghapus laporan ini?'),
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
        await _dbHelper.deleteLaporanPenduduk(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan berhasil dihapus!')),
          );
        }
        _loadLaporanPenduduk(); // Muat ulang data setelah penghapusan
      } catch (e) {
        print('Error deleting laporan: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus laporan: ${e.toString()}')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Perkembangan Penduduk'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLaporanPenduduk,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _listLaporanPenduduk.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada laporan. Silakan tambahkan laporan baru.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: _listLaporanPenduduk.length,
                  itemBuilder: (context, index) {
                    final laporan = _listLaporanPenduduk[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: InkWell(
                        onTap: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InputPerkembanganPendudukScreen(laporanToEdit: laporan),
                            ),
                          );
                          if (result == true) {
                            _loadLaporanPenduduk();
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Laporan Bulan ${laporan.bulan} ${laporan.tahun}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text('Penduduk Awal Bulan: ${laporan.awalBulanJumlah}'),
                              Text('Penduduk Akhir Bulan: ${laporan.akhirBulanJumlah}'),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit, color: Colors.blue),
                                      tooltip: 'Edit Laporan',
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => InputPerkembanganPendudukScreen(laporanToEdit: laporan),
                                          ),
                                        );
                                        if (result == true) {
                                          _loadLaporanPenduduk();
                                        }
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Hapus Laporan',
                                      onPressed: () => _deleteLaporanPenduduk(laporan.id!),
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
            MaterialPageRoute(builder: (context) => const InputPerkembanganPendudukScreen()),
          );
          if (result == true) {
            _loadLaporanPenduduk();
          }
        },
        backgroundColor: Theme.of(context).colorScheme.secondary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        tooltip: 'Tambah Laporan Baru',
      ),
    );
  }
}