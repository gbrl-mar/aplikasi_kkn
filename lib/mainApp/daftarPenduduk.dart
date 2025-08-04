import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../model/anggota_keluarga.dart';
import '../mainApp/detailKK.dart'; // Untuk navigasi ke detail KK jika perlu

class DaftarPendudukPerRtScreen extends StatefulWidget {
  const DaftarPendudukPerRtScreen({super.key});

  @override
  State<DaftarPendudukPerRtScreen> createState() => _DaftarPendudukPerRtScreenState();
}

class _DaftarPendudukPerRtScreenState extends State<DaftarPendudukPerRtScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<AnggotaKeluarga> _listAnggota = [];
  bool _isLoading = true;

  String? _selectedRtFilter;
  final List<String> _listRtOptions = ['Semua RT', '1', '2', '3', '4']; // Pilihan RT
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedRtFilter = _listRtOptions.first; // Default: Semua RT
    _loadAnggotaPenduduk();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAnggotaPenduduk() async {
    setState(() {
      _isLoading = true;
    });
    try {
      String? rtToSearch = _selectedRtFilter == 'Semua RT' ? null : _selectedRtFilter;
      String? namaToSearch = _searchController.text.isNotEmpty ? _searchController.text : null;

      final data = await _dbHelper.getAnggotaKeluargaByRtAndNama(
        rt: rtToSearch,
        namaLengkap: namaToSearch,
      );
      setState(() {
        _listAnggota = data;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading anggota penduduk: $e');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Penduduk per RT'),
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnggotaPenduduk,
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedRtFilter,
                  decoration: const InputDecoration(
                    labelText: 'Filter RT',
                    border: OutlineInputBorder(),
                  ),
                  items: _listRtOptions.map((String rt) {
                    return DropdownMenuItem<String>(
                      value: rt,
                      child: Text('RT $rt'),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedRtFilter = newValue;
                    });
                    _loadAnggotaPenduduk(); // Muat ulang data saat filter RT berubah
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Cari Nama Penduduk',
                    hintText: 'Masukkan nama...',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _loadAnggotaPenduduk(); // Bersihkan pencarian
                            },
                          )
                        : null,
                  ),
                  onFieldSubmitted: (value) {
                    _loadAnggotaPenduduk(); // Muat ulang data saat pencarian disubmit
                  },
                  onChanged: (value) {
                    // Opsional: muat ulang saat teks berubah (real-time search)
                    // Hati-hati dengan performa jika data sangat banyak
                    // if (value.isEmpty || value.length > 2) { // Minimal 3 karakter untuk memicu pencarian
                    //   _loadAnggotaPenduduk();
                    // }
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _listAnggota.isEmpty
                    ? Center(
                        child: Text(
                          _selectedRtFilter != 'Semua RT' || _searchController.text.isNotEmpty
                              ? 'Tidak ditemukan penduduk untuk filter ini.'
                              : 'Belum ada data penduduk.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        itemCount: _listAnggota.length,
                        itemBuilder: (context, index) {
                          final anggota = _listAnggota[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8.0),
                            elevation: 3,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            child: InkWell(
                              onTap: () {
                                // TODO: Navigasi ke Detail KK dari anggota ini, atau detail anggota
                                // Untuk sekarang, kita bisa menavigasi ke DetailKkScreen
                                // dengan mencari KartuKeluarga berdasarkan noKK anggota.
                                // Ini memerlukan fetch data KK tambahan
                                _navigateToDetailKK(anggota.noKK);
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      anggota.namaLengkap,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                    const SizedBox(height: 4),
                                    Text('NIK: ${anggota.nik}'),
                                    Text('Hubungan: ${anggota.statusHubunganDalamKeluarga}'),
                                    Text('Alamat KK: ${anggota.noKK}'), // Menampilkan KK terkait
                                    // Anda bisa menambahkan info lain seperti alamat dari KK jika diperlukan (perlu join query atau fetch KK terpisah)
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  // Fungsi pembantu untuk navigasi ke DetailKkScreen
  Future<void> _navigateToDetailKK(String noKK) async {
    final kk = await _dbHelper.getKartuKeluargaByNoKK(noKK);
    if (kk != null) {
      if(mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => DetailKkScreen(kartuKeluarga: kk)),
        );
      }
    } else {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Detail Kartu Keluarga tidak ditemukan.')),
        );
      }
    }
  }
}