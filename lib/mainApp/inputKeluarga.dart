import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../model/laporan_keluarga.dart'; // DIUBAH: Menggunakan model LaporanKeluarga

class InputPerkembanganKeluargaScreen extends StatefulWidget {
  final LaporanKeluarga? laporanToEdit; // DIUBAH: Tipe data LaporanKeluarga
  const InputPerkembanganKeluargaScreen({super.key, this.laporanToEdit});

  @override
  State<InputPerkembanganKeluargaScreen> createState() =>
      _InputPerkembanganKeluargaScreenState();
}

class _InputPerkembanganKeluargaScreenState
    extends State<InputPerkembanganKeluargaScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // DIUBAH: Controller disesuaikan untuk LaporanKeluarga
  String? _selectedBulan;
  int? _selectedTahun;
  final TextEditingController _awalLakiController = TextEditingController();
  final TextEditingController _awalPerempuanController = TextEditingController();
  final TextEditingController _awalJumlahController = TextEditingController();
  final TextEditingController _pemekaranLakiController = TextEditingController(); // DIUBAH: Dari lahir ke pemekaran
  final TextEditingController _pemekaranPerempuanController = TextEditingController(); // DIUBAH: Dari lahir ke pemekaran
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
    if (widget.laporanToEdit != null) {
      _fillFormForEdit();
    } else {
      _awalLakiController.text = '0';
      _awalPerempuanController.text = '0';
    }
    // Tambahkan listener untuk otomatis menghitung total
    _awalLakiController.addListener(_calculateAll);
    _awalPerempuanController.addListener(_calculateAll);
    _pemekaranLakiController.addListener(_calculateAll);
    _pemekaranPerempuanController.addListener(_calculateAll);
    _datangLakiController.addListener(_calculateAll);
    _datangPerempuanController.addListener(_calculateAll);
    _pindahLakiController.addListener(_calculateAll);
    _pindahPerempuanController.addListener(_calculateAll);
    _matiLakiController.addListener(_calculateAll);
    _matiPerempuanController.addListener(_calculateAll);

    // Hitung inisial
    _calculateAll();
  }

  @override
  void dispose() {
    // DIUBAH: Dispose controllers yang relevan
    _awalLakiController.dispose();
    _awalPerempuanController.dispose();
    _awalJumlahController.dispose();
    _pemekaranLakiController.dispose();
    _pemekaranPerempuanController.dispose();
    _datangLakiController.dispose();
    _datangPerempuanController.dispose();
    _pindahLakiController.dispose();
    _pindahPerempuanController.dispose();
    _matiLakiController.dispose();
    _matiPerempuanController.dispose();
    _akhirLakiController.dispose();
    _akhirPerempuanController.dispose();
    _akhirJumlahController.dispose();
    super.dispose();
  }

  void _calculateAll() {
    // Kalkulasi Jumlah Awal
    int awalLaki = int.tryParse(_awalLakiController.text) ?? 0;
    int awalPerempuan = int.tryParse(_awalPerempuanController.text) ?? 0;
    _awalJumlahController.text = (awalLaki + awalPerempuan).toString();

    // Kalkulasi Akhir Bulan
    int pemekaranLaki = int.tryParse(_pemekaranLakiController.text) ?? 0;
    int pemekaranPerempuan = int.tryParse(_pemekaranPerempuanController.text) ?? 0;
    int datangLaki = int.tryParse(_datangLakiController.text) ?? 0;
    int datangPerempuan = int.tryParse(_datangPerempuanController.text) ?? 0;
    int pindahLaki = int.tryParse(_pindahLakiController.text) ?? 0;
    int pindahPerempuan = int.tryParse(_pindahPerempuanController.text) ?? 0;
    int matiLaki = int.tryParse(_matiLakiController.text) ?? 0;
    int matiPerempuan = int.tryParse(_matiPerempuanController.text) ?? 0;

    // DIUBAH: Rumus disesuaikan untuk pemekaran
    int akhirLaki = awalLaki + datangLaki + pemekaranLaki - pindahLaki - matiLaki;
    int akhirPerempuan = awalPerempuan + datangPerempuan + pemekaranPerempuan - pindahPerempuan - matiPerempuan;
    
    _akhirLakiController.text = akhirLaki.toString();
    _akhirPerempuanController.text = akhirPerempuan.toString();
    _akhirJumlahController.text = (akhirLaki + akhirPerempuan).toString();
    if(mounted) setState(() {}); // re-render jumlah di widget
  }

  void _fillFormForEdit() {
    final laporan = widget.laporanToEdit!;
    _selectedBulan = laporan.bulan;
    _selectedTahun = laporan.tahun;
    _awalLakiController.text = laporan.awalBulanLaki.toString();
    _awalPerempuanController.text = laporan.awalBulanPerempuan.toString();
    // DIUBAH: Mengisi data pemekaran
    _pemekaranLakiController.text = laporan.pemekaranLaki.toString();
    _pemekaranPerempuanController.text = laporan.pemekaranPerempuan.toString();
    _datangLakiController.text = laporan.datangLaki.toString();
    _datangPerempuanController.text = laporan.datangPerempuan.toString();
    _pindahLakiController.text = laporan.pindahLaki.toString();
    _pindahPerempuanController.text = laporan.pindahPerempuan.toString();
    _matiLakiController.text = laporan.matiLaki.toString();
    _matiPerempuanController.text = laporan.matiPerempuan.toString();
    _calculateAll(); // Hitung ulang semua jumlah setelah mengisi form
  }

  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      // DIUBAH: Membuat objek LaporanKeluarga
      // Perhatikan bahwa kita tidak menyimpan ...Jumlah dan akhirBulan...
      // karena itu dihitung oleh getter di model, sesuai desain sebelumnya.
      final LaporanKeluarga laporan = LaporanKeluarga(
        id: widget.laporanToEdit?.id,
        bulan: _selectedBulan!,
        tahun: _selectedTahun!,
        awalBulanLaki: int.parse(_awalLakiController.text),
        awalBulanPerempuan: int.parse(_awalPerempuanController.text),
        datangLaki: int.tryParse(_datangLakiController.text) ?? 0,
        datangPerempuan: int.tryParse(_datangPerempuanController.text) ?? 0,
        pindahLaki: int.tryParse(_pindahLakiController.text) ?? 0,
        pindahPerempuan: int.tryParse(_pindahPerempuanController.text) ?? 0,
        matiLaki: int.tryParse(_matiLakiController.text) ?? 0,
        matiPerempuan: int.tryParse(_matiPerempuanController.text) ?? 0,
        pemekaranLaki: int.tryParse(_pemekaranLakiController.text) ?? 0,
        pemekaranPerempuan: int.tryParse(_pemekaranPerempuanController.text) ?? 0,
      );

      try {
        if (widget.laporanToEdit == null) {
          // DIUBAH: Cek laporan keluarga yang sudah ada
          final existingLaporan = await _dbHelper.getLaporanKeluargaByBulanTahun(laporan.bulan, laporan.tahun);
          if (existingLaporan != null) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Laporan untuk bulan dan tahun ini sudah ada.')),
              );
            }
            setState(() => _isLoading = false);
            return;
          }
          await _dbHelper.insertLaporanKeluarga(laporan); // DIUBAH
        } else {
          await _dbHelper.updateLaporanKeluarga(laporan); // DIUBAH
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Laporan perkembangan keluarga berhasil disimpan!')),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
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

  Widget _buildInputFormField(TextEditingController controller, String label, {bool isEnabled = true}) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      enabled: isEnabled,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Wajib diisi';
        if (int.tryParse(value) == null) return 'Harus angka';
        return null;
      },
      onChanged: (value) => _calculateAll(),
    );
  }

  Widget _buildKategoriInput(String subtitle, TextEditingController lakiController, TextEditingController perempuanController) {
    int jumlah = (int.tryParse(lakiController.text) ?? 0) + (int.tryParse(perempuanController.text) ?? 0);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(flex: 2, child: Text(subtitle, style: const TextStyle(fontWeight: FontWeight.bold))),
            Expanded(flex: 3, child: _buildInputFormField(lakiController, 'Laki-Laki')),
            const SizedBox(width: 8),
            Expanded(flex: 3, child: _buildInputFormField(perempuanController, 'Perempuan')),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: TextEditingController(text: jumlah.toString()),
                decoration: const InputDecoration(labelText: 'Jumlah', border: OutlineInputBorder()),
                enabled: false,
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
        title: Text(widget.laporanToEdit == null ? 'Input Perkembangan Keluarga' : 'Edit Perkembangan Keluarga'),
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
                    Text('Periode Laporan', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedBulan,
                            decoration: const InputDecoration(labelText: 'Bulan', border: OutlineInputBorder()),
                            items: _listBulan.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                            onChanged: (value) => setState(() => _selectedBulan = value),
                            validator: (value) => value == null ? 'Pilih Bulan' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _selectedTahun,
                            decoration: const InputDecoration(labelText: 'Tahun', border: OutlineInputBorder()),
                            items: _listTahun.map((e) => DropdownMenuItem(value: e, child: Text(e.toString()))).toList(),
                            onChanged: (value) => setState(() => _selectedTahun = value),
                            validator: (value) => value == null ? 'Pilih Tahun' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Keluarga Awal Bulan', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildInputFormField(_awalLakiController, 'L')),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInputFormField(_awalPerempuanController, 'P')),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInputFormField(_awalJumlahController, 'Jumlah', isEnabled: false)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('Perubahan Keluarga', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    // DIUBAH: 'Lahir' menjadi 'Pemekaran Keluarga'
                    _buildKategoriInput('Pemekaran Keluarga', _pemekaranLakiController, _pemekaranPerempuanController),
                    _buildKategoriInput('Datang', _datangLakiController, _datangPerempuanController),
                    _buildKategoriInput('Pindah', _pindahLakiController, _pindahPerempuanController),
                    _buildKategoriInput('Mati', _matiLakiController, _matiPerempuanController),
                    const SizedBox(height: 24),
                    Text('Keluarga Akhir Bulan', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                     Row(
                      children: [
                        Expanded(child: _buildInputFormField(_akhirLakiController, 'L', isEnabled: false)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInputFormField(_akhirPerempuanController, 'P', isEnabled: false)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildInputFormField(_akhirJumlahController, 'Jumlah', isEnabled: false)),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Center(
                      child: ElevatedButton(
                        onPressed: _saveData,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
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