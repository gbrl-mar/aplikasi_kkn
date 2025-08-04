import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../model/laporan_penduduk.dart';

class InputPerkembanganPendudukScreen extends StatefulWidget {
  final LaporanPenduduk? laporanToEdit;
  const InputPerkembanganPendudukScreen({super.key, this.laporanToEdit});
  @override
  State<InputPerkembanganPendudukScreen> createState() => _InputPerkembanganPendudukScreenState();
}
class _InputPerkembanganPendudukScreenState extends State<InputPerkembanganPendudukScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  // Controllers untuk input fields
  String? _selectedBulan;
  int? _selectedTahun;
  final TextEditingController _awalLakiController = TextEditingController();
  final TextEditingController _awalPerempuanController = TextEditingController();
  final TextEditingController _awalJumlahController = TextEditingController();
  final TextEditingController _lahirLakiController = TextEditingController();
  final TextEditingController _lahirPerempuanController = TextEditingController();
  final TextEditingController _datangLakiController = TextEditingController();
  final TextEditingController _datangPerempuanController = TextEditingController();
  final TextEditingController _pindahLakiController = TextEditingController();
  final TextEditingController _pindahPerempuanController = TextEditingController();
  final TextEditingController _matiLakiController = TextEditingController();
  final TextEditingController _matiPerempuanController = TextEditingController();
  final TextEditingController _akhirLakiController = TextEditingController();
  final TextEditingController _akhirPerempuanController = TextEditingController();
  final TextEditingController _akhirJumlahController = TextEditingController();
  final List<String> _listBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];
  final List<int> _listTahun = List.generate(10, (index) => DateTime.now().year - index);
  bool _isLoading = false;
  @override
  void initState() {
    super.initState();
    // Di sini kita tidak lagi mengisi data awal bulan secara otomatis dari bulan sebelumnya
    if (widget.laporanToEdit != null) {
      _fillFormForEdit();
    } else {
      // Atur nilai default ke '0' saat form baru dibuat
      _awalLakiController.text = '0';
      _awalPerempuanController.text = '0';
      _awalJumlahController.text = '0';
      _akhirLakiController.text = '0';
      _akhirPerempuanController.text = '0';
      _akhirJumlahController.text = '0';
    }
    // Tambahkan listener untuk otomatis menghitung total awal bulan
    _awalLakiController.addListener(_calculateJumlahAwal);
    _awalPerempuanController.addListener(_calculateJumlahAwal);
  }
  @override
  void dispose() {
    _awalLakiController.dispose();
    _awalPerempuanController.dispose();
    _awalJumlahController.dispose();
    _lahirLakiController.dispose();
    _lahirPerempuanController.dispose();
    _datangLakiController.dispose();
    _datangPerempuanController.dispose();
    _pindahLakiController.dispose();
    _pindahPerempuanController.dispose();
    _matiLakiController.dispose();
    _matiPerempuanController.dispose();
    _akhirLakiController.dispose();
    _akhirPerempuanController.dispose();
    _akhirJumlahController.dispose();

    _awalLakiController.removeListener(_calculateJumlahAwal);
    _awalPerempuanController.removeListener(_calculateJumlahAwal);
    super.dispose();
  }
  // Fungsi baru untuk menghitung total awal bulan secara otomatis
  void _calculateJumlahAwal() {
    int awalLaki = int.tryParse(_awalLakiController.text) ?? 0;
    int awalPerempuan = int.tryParse(_awalPerempuanController.text) ?? 0;
    _awalJumlahController.text = (awalLaki + awalPerempuan).toString();
    _calculateAkhirBulan(); // Hitung ulang akhir bulan
  }

  void _fillFormForEdit() {
    final laporan = widget.laporanToEdit!;
    _selectedBulan = laporan.bulan;
    _selectedTahun = laporan.tahun;
    _awalLakiController.text = laporan.awalBulanLaki.toString();
    _awalPerempuanController.text = laporan.awalBulanPerempuan.toString();
    _awalJumlahController.text = laporan.awalBulanJumlah.toString();
    _lahirLakiController.text = laporan.lahirLaki.toString();
    _lahirPerempuanController.text = laporan.lahirPerempuan.toString();
    _datangLakiController.text = laporan.datangLaki.toString();
    _datangPerempuanController.text = laporan.datangPerempuan.toString();
    _pindahLakiController.text = laporan.pindahLaki.toString();
    _pindahPerempuanController.text = laporan.pindahPerempuan.toString();
    _matiLakiController.text = laporan.matiLaki.toString();
    _matiPerempuanController.text = laporan.matiPerempuan.toString();
    _akhirLakiController.text = laporan.akhirBulanLaki.toString();
    _akhirPerempuanController.text = laporan.akhirBulanPerempuan.toString();
    _akhirJumlahController.text = laporan.akhirBulanJumlah.toString();
  }

  void _calculateAkhirBulan() {
    try {
      int awalLaki = int.tryParse(_awalLakiController.text) ?? 0;
      int awalPerempuan = int.tryParse(_awalPerempuanController.text) ?? 0;
      int lahirLaki = int.tryParse(_lahirLakiController.text) ?? 0;
      int lahirPerempuan = int.tryParse(_lahirPerempuanController.text) ?? 0;
      int datangLaki = int.tryParse(_datangLakiController.text) ?? 0;
      int datangPerempuan = int.tryParse(_datangPerempuanController.text) ?? 0;
      int pindahLaki = int.tryParse(_pindahLakiController.text) ?? 0;
      int pindahPerempuan = int.tryParse(_pindahPerempuanController.text) ?? 0;
      int matiLaki = int.tryParse(_matiLakiController.text) ?? 0;
      int matiPerempuan = int.tryParse(_matiPerempuanController.text) ?? 0;
      int akhirLaki = awalLaki + lahirLaki + datangLaki - pindahLaki - matiLaki;
      int akhirPerempuan = awalPerempuan + lahirPerempuan + datangPerempuan - pindahPerempuan - matiPerempuan;
      _akhirLakiController.text = akhirLaki.toString();
      _akhirPerempuanController.text = akhirPerempuan.toString();
      _akhirJumlahController.text = (akhirLaki + akhirPerempuan).toString();
    } catch (e) {
      _akhirLakiController.text = '';
      _akhirPerempuanController.text = '';
      _akhirJumlahController.text = '';
    }
  }// Fungsi ini tidak lagi memuat data bulan sebelumnya
  // Sekarang hanya ada untuk tujuan validasi
  void _validateBulanTahun() {
    if (_selectedBulan != null && _selectedTahun != null) {
      // Lakukan validasi tambahan jika perlu
    }
  }
  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });
      // Hitung jumlah total secara final sebelum disimpa
      int lahirLaki = int.tryParse(_lahirLakiController.text) ?? 0;
      int lahirPerempuan = int.tryParse(_lahirPerempuanController.text) ?? 0;
      int datangLaki = int.tryParse(_datangLakiController.text) ?? 0;
      int datangPerempuan = int.tryParse(_datangPerempuanController.text) ?? 0;
      int pindahLaki = int.tryParse(_pindahLakiController.text) ?? 0;
      int pindahPerempuan = int.tryParse(_pindahPerempuanController.text) ?? 0;
      int matiLaki = int.tryParse(_matiLakiController.text) ?? 0;
      int matiPerempuan = int.tryParse(_matiPerempuanController.text) ?? 0;
    
      final LaporanPenduduk laporan = LaporanPenduduk(
        id: widget.laporanToEdit?.id,
        bulan: _selectedBulan!,
        tahun: _selectedTahun!,
        awalBulanLaki: int.parse(_awalLakiController.text),
        awalBulanPerempuan: int.parse(_awalPerempuanController.text),
        awalBulanJumlah: int.parse(_awalJumlahController.text),
        lahirLaki: lahirLaki,
        lahirPerempuan: lahirPerempuan,
        lahirJumlah: lahirLaki + lahirPerempuan,
        datangLaki: datangLaki,
        datangPerempuan: datangPerempuan,
        datangJumlah: datangLaki + datangPerempuan,
        pindahLaki: pindahLaki,
        pindahPerempuan: pindahPerempuan,
        pindahJumlah: pindahLaki + pindahPerempuan,
        matiLaki: matiLaki,
        matiPerempuan: matiPerempuan,
        matiJumlah: matiLaki + matiPerempuan,
        akhirBulanLaki: int.parse(_akhirLakiController.text),
        akhirBulanPerempuan: int.parse(_akhirPerempuanController.text),
        akhirBulanJumlah: int.parse(_akhirJumlahController.text),
      );
      try {
        if (widget.laporanToEdit == null) {
          final existingLaporan = await _dbHelper.getLaporanPendudukByBulanTahun(laporan.bulan, laporan.tahun);
          if (existingLaporan != null) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Laporan untuk bulan dan tahun ini sudah ada. Mohon edit data yang sudah ada.')),
              );
            }
            return;
          }
          await _dbHelper.insertLaporanPenduduk(laporan);
        } else {
          await _dbHelper.updateLaporanPenduduk(laporan);
        }


        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan berhasil disimpan!')),
          );
        }
        Navigator.pop(context, true);
      } catch (e) {
        print('Error saving laporan: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyimpan laporan: ${e.toString()}')),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }
  Widget _buildInputFormField(TextEditingController controller, String label, String hint, bool isEnabled, {bool isInteger = true, ValueChanged<String>? onChanged}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      keyboardType: isInteger ? TextInputType.number : const TextInputType.numberWithOptions(decimal: true),
      enabled: isEnabled,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Harus diisi';
        if (isInteger) {
          if (int.tryParse(value) == null) return 'Harus angka';
        } else {
          if (double.tryParse(value) == null) return 'Harus angka';
        }
        return null;
      },
      onChanged: onChanged ?? (value) => _calculateAkhirBulan(), // Jika onChanged tidak null, pakai yang itu
    );
  }

  Widget _buildKategoriInput(String title, String subtitle, TextEditingController lakiController, TextEditingController perempuanController, {bool isDeath = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(subtitle, style: const TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            Expanded(
              child: _buildInputFormField(lakiController, 'L', '0', true),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildInputFormField(perempuanController, 'P', '0', true),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextFormField(
                controller: TextEditingController(text: (
                    (int.tryParse(lakiController.text) ?? 0) +
                    (int.tryParse(perempuanController.text) ?? 0)
                ).toString()),
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                enabled: false, // Tidak bisa diubah
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.laporanToEdit == null ? 'Input Laporan Bulanan' : 'Edit Laporan Bulanan'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Periode Laporan',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedBulan,
                            decoration: const InputDecoration(
                              labelText: 'Bulan',
                              border: OutlineInputBorder(),
                            ),
                            items: _listBulan.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              setState(() {
                                _selectedBulan = newValue;
                              });
                              // Hapus pemanggilan _loadAwalBulanDariBulanSebelumnya() di sini
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) return 'Pilih Bulan';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedTahun,
                            decoration: const InputDecoration(
                              labelText: 'Tahun',
                              border: OutlineInputBorder(),
                            ),
                            items: _listTahun.map((int value) {
                              return DropdownMenuItem<int>(
                                value: value,
                                child: Text(value.toString()),
                              );
                            }).toList(),
                            onChanged: (int? newValue) {
                              setState(() {
                                _selectedTahun = newValue;
                              });
                              // Hapus pemanggilan _loadAwalBulanDariBulanSebelumnya() di sini
                            },
                            validator: (value) {
                              if (value == null) return 'Pilih Tahun';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Data Awal Bulan',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildInputFormField(_awalLakiController, 'L', '0', true)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInputFormField(_awalPerempuanController, 'P', '0', true)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInputFormField(_awalJumlahController, 'Jumlah', '0', false)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildKategoriInput(
                      'Perubahan Penduduk',
                      'Lahir',
                      _lahirLakiController,
                      _lahirPerempuanController,
                    ),
                    _buildKategoriInput(
                      '',
                      'Datang',
                      _datangLakiController,
                      _datangPerempuanController,
                    ),
                    _buildKategoriInput(
                      '',
                      'Pindah',
                      _pindahLakiController,
                      _pindahPerempuanController,
                    ),
                    _buildKategoriInput(
                      '',
                      'Mati',
                      _matiLakiController,
                      _matiPerempuanController,
                      isDeath: true,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Data Akhir Bulan',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildInputFormField(_akhirLakiController, 'L', '0', false)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInputFormField(_akhirPerempuanController, 'P', '0', false)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInputFormField(_akhirJumlahController, 'Jumlah', '0', false)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: ElevatedButton(
                        onPressed: _saveData,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          widget.laporanToEdit == null ? 'Simpan Laporan' : 'Update Laporan',
                          style: const TextStyle(fontSize: 18),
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