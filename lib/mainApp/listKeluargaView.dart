import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../model/laporan_keluarga.dart';
import 'inputKeluarga.dart';

class LaporanKeluargaView extends StatefulWidget {
  const LaporanKeluargaView({super.key});

  @override
  State<LaporanKeluargaView> createState() => _LaporanKeluargaViewState();
}

class _LaporanKeluargaViewState extends State<LaporanKeluargaView> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<LaporanKeluarga> _listLaporanKeluarga = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLaporanKeluarga();
  }

  // Mengambil data dari database
  Future<void> _loadLaporanKeluarga() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await _dbHelper.getLaporanKeluarga();
      // Mengurutkan data: tahun terbaru, lalu bulan terbaru
      data.sort((a, b) {
        final dateA = DateTime(a.tahun, _bulanKeAngka(a.bulan));
        final dateB = DateTime(b.tahun, _bulanKeAngka(b.bulan));
        return dateB.compareTo(dateA);
      });
      setState(() {
        _listLaporanKeluarga = data;
        _isLoading = false;
      });
    } catch (e) {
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

  // Fungsi helper untuk sorting berdasarkan bulan
  int _bulanKeAngka(String bulan) {
    const bulanMap = {
      'Januari': 1, 'Februari': 2, 'Maret': 3, 'April': 4, 'Mei': 5, 'Juni': 6,
      'Juli': 7, 'Agustus': 8, 'September': 9, 'Oktober': 10, 'November': 11, 'Desember': 12
    };
    return bulanMap[bulan] ?? 0;
  }

  // Menghapus laporan
  void _deleteLaporan(int id) async {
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
        await _dbHelper.deleteLaporanKeluarga(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan berhasil dihapus!')),
          );
        }
        _loadLaporanKeluarga(); // Muat ulang data setelah penghapusan
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus laporan: ${e.toString()}')),
          );
        }
      }
    }
  }

  // Navigasi ke halaman input/edit
  void _navigateToInput({LaporanKeluarga? laporan}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InputPerkembanganKeluargaScreen(laporanToEdit: laporan),
      ),
    );
    if (result == true) {
      _loadLaporanKeluarga(); // Muat ulang jika ada perubahan
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Perkembangan Keluarga'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadLaporanKeluarga,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _listLaporanKeluarga.isEmpty
              ? const Center(
                  child: Text(
                    'Belum ada laporan. Tekan tombol + untuk menambah data.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: _listLaporanKeluarga.length,
                  itemBuilder: (context, index) {
                    final laporan = _listLaporanKeluarga[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      child: InkWell(
                        onTap: () => _navigateToInput(laporan: laporan),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Laporan Bulan ${laporan.bulan} ${laporan.tahun}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const Divider(height: 16),
                              Text('Keluarga Awal Bulan: ${laporan.awalBulanJumlah} L&P'),
                              Text('Keluarga Akhir Bulan: ${laporan.akhirBulanJumlah} L&P'),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.bottomRight,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit_note, color: Colors.blue, size: 28),
                                      tooltip: 'Edit Laporan',
                                      onPressed: () => _navigateToInput(laporan: laporan),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_forever, color: Colors.red, size: 28),
                                      tooltip: 'Hapus Laporan',
                                      onPressed: () => _deleteLaporan(laporan.id!),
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
        onPressed: () => _navigateToInput(),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        tooltip: 'Tambah Laporan Baru',
        child: const Icon(Icons.add),
      ),
    );
  }
}