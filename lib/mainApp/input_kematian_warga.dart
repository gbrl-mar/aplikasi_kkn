import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../model/kematian_warga.dart';
import '../model/anggota_keluarga.dart'; // Untuk mencari NIK

class InputKematianWargaScreen extends StatefulWidget {
  final KematianWarga? kematianToEdit;

  const InputKematianWargaScreen({super.key, this.kematianToEdit});

  @override
  State<InputKematianWargaScreen> createState() => _InputKematianWargaScreenState();
}

class _InputKematianWargaScreenState extends State<InputKematianWargaScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  final TextEditingController _nikWargaController = TextEditingController();
  final TextEditingController _namaWargaController = TextEditingController();
  final TextEditingController _tempatKematianController = TextEditingController();
  final TextEditingController _penyebabKematianController = TextEditingController();
  final TextEditingController _umurSaatMeninggalController = TextEditingController();
  final TextEditingController _lokasiPemakamanController = TextEditingController();

  DateTime? _selectedTanggalKematian;
  DateTime? _selectedTanggalPemakaman;
  String? _selectedStatusPemakaman;
  final List<String> _statusPemakamanOptions = ['Sudah Dimakamkan', 'Belum Dimakamkan'];

  @override
  void initState() {
    super.initState();
    if (widget.kematianToEdit != null) {
      _fillFormForEdit();
    }
  }

  @override
  void dispose() {
    _nikWargaController.dispose();
    _namaWargaController.dispose();
    _tempatKematianController.dispose();
    _penyebabKematianController.dispose();
    _umurSaatMeninggalController.dispose();
    _lokasiPemakamanController.dispose();
    super.dispose();
  }

  void _fillFormForEdit() {
    final kematian = widget.kematianToEdit!;
    _nikWargaController.text = kematian.nikWarga;
    _namaWargaController.text = kematian.namaWarga;
    _selectedTanggalKematian = DateTime.tryParse(kematian.tanggalKematian);
    _tempatKematianController.text = kematian.tempatKematian;
    _penyebabKematianController.text = kematian.penyebabKematian;
    _umurSaatMeninggalController.text = kematian.umurSaatMeninggal.toString();
    _selectedStatusPemakaman = kematian.statusPemakaman;
    _selectedTanggalPemakaman = DateTime.tryParse(kematian.tanggalPemakaman ?? '');
    _lokasiPemakamanController.text = kematian.lokasiPemakaman ?? '';
  }

  Future<void> _pickDate(BuildContext context, {required Function(DateTime) onSelected, DateTime? initialDate, DateTime? firstDate, DateTime? lastDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: firstDate ?? DateTime(1900),
      lastDate: lastDate ?? DateTime.now(),
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  Future<void> _searchNikAndFillData() async {
    if (_nikWargaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan NIK Warga terlebih dahulu.')),
      );
      return;
    }

    final AnggotaKeluarga? anggota = await _dbHelper.getAnggotaKeluargaByNik(_nikWargaController.text);

    if (anggota != null) {
      setState(() {
        _namaWargaController.text = anggota.namaLengkap;
        // Hitung umur saat ini dari tanggal lahir (asumsi meninggal hari ini)
        final today = DateTime.now();
        final birthDate = DateTime.tryParse(anggota.tanggalLahir);
        if (birthDate != null) {
          int age = today.year - birthDate.year;
          if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
            age--;
          }
          _umurSaatMeninggalController.text = age.toString();
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data Warga ditemukan dan diisi.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIK Warga tidak ditemukan di data Anggota Keluarga. Harap isi manual.')),
      );
      setState(() {
        _namaWargaController.clear();
        _umurSaatMeninggalController.clear();
      });
    }
  }

  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedTanggalKematian == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tanggal Kematian harus diisi.')),
        );
        return;
      }
      if (_selectedStatusPemakaman == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status Pemakaman harus diisi.')),
        );
        return;
      }
      if (_selectedStatusPemakaman == 'Sudah Dimakamkan' && _selectedTanggalPemakaman == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tanggal Pemakaman harus diisi jika status sudah dimakamkan.')),
        );
        return;
      }
      if (_selectedStatusPemakaman == 'Sudah Dimakamkan' && _lokasiPemakamanController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lokasi Pemakaman harus diisi jika status sudah dimakamkan.')),
        );
        return;
      }

      final AnggotaKeluarga? anggota = await _dbHelper.getAnggotaKeluargaByNik(_nikWargaController.text);
      if (anggota == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('NIK Warga tidak ditemukan di data Anggota Keluarga. Mohon periksa kembali.')),
        );
        return;
      }

      final KematianWarga kematian = KematianWarga(
        id: widget.kematianToEdit?.id,
        nikWarga: _nikWargaController.text,
        noKkWarga: anggota.noKK,
        namaWarga: _namaWargaController.text,
        tanggalKematian: DateFormat('yyyy-MM-dd').format(_selectedTanggalKematian!),
        tempatKematian: _tempatKematianController.text,
        penyebabKematian: _penyebabKematianController.text,
        umurSaatMeninggal: int.parse(_umurSaatMeninggalController.text),
        statusPemakaman: _selectedStatusPemakaman!,
        tanggalPemakaman: _selectedTanggalPemakaman != null ? DateFormat('yyyy-MM-dd').format(_selectedTanggalPemakaman!) : null,
        lokasiPemakaman: _lokasiPemakamanController.text.isNotEmpty ? _lokasiPemakamanController.text : null,
      );

      try {
        if (widget.kematianToEdit == null) {
          await _dbHelper.insertKematianWarga(kematian);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data Kematian Warga berhasil disimpan!')),
          );
        } else {
          await _dbHelper.updateKematianWarga(kematian);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data Kematian Warga berhasil diperbarui!')),
          );
        }
        Navigator.pop(context, true);
      } catch (e) {
        print('Error saving Kematian Warga data: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan data Kematian Warga: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.kematianToEdit == null ? 'Input Data Kematian Warga' : 'Edit Data Kematian Warga'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data Warga Meninggal',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nikWargaController,
                      decoration: const InputDecoration(
                        labelText: 'NIK Warga',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.credit_card),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'NIK Warga tidak boleh kosong';
                        if (value.length != 16) return 'NIK harus 16 digit';
                        return null;
                      },
                      enabled: widget.kematianToEdit == null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _searchNikAndFillData,
                    child: const Text('Cari NIK'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaWargaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Warga',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Nama Warga tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text(_selectedTanggalKematian == null
                    ? 'Pilih Tanggal Kematian'
                    : 'Tanggal Kematian: ${DateFormat('dd-MM-yyyy').format(_selectedTanggalKematian!)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(context,
                  onSelected: (date) {
                    setState(() {
                      _selectedTanggalKematian = date;
                    });
                  },
                  lastDate: DateTime.now(), // Kematian tidak bisa di masa depan
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tempatKematianController,
                decoration: const InputDecoration(
                  labelText: 'Tempat Kematian',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Tempat Kematian tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _penyebabKematianController,
                decoration: const InputDecoration(
                  labelText: 'Penyebab Kematian',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.sick),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Penyebab Kematian tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _umurSaatMeninggalController,
                decoration: const InputDecoration(
                  labelText: 'Umur Saat Meninggal (tahun)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.hourglass_empty),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Umur tidak boleh kosong';
                  if (int.tryParse(value) == null) return 'Umur harus angka';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Data Pemakaman (Opsional)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedStatusPemakaman,
                decoration: const InputDecoration(
                  labelText: 'Status Pemakaman',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.gavel),
                ),
                items: _statusPemakamanOptions.map((String val) {
                  return DropdownMenuItem<String>(
                    value: val,
                    child: Text(val),
                  );
                }).toList(),
                onChanged: (String? val) {
                  setState(() {
                    _selectedStatusPemakaman = val;
                    if (val != 'Sudah Dimakamkan') {
                      _selectedTanggalPemakaman = null;
                      _lokasiPemakamanController.clear();
                    }
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Status Pemakaman tidak boleh kosong';
                  return null;
                },
              ),
              if (_selectedStatusPemakaman == 'Sudah Dimakamkan') ...[
                const SizedBox(height: 12),
                ListTile(
                  title: Text(_selectedTanggalPemakaman == null
                      ? 'Pilih Tanggal Pemakaman'
                      : 'Tanggal Pemakaman: ${DateFormat('dd-MM-yyyy').format(_selectedTanggalPemakaman!)}'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _pickDate(context,
                    onSelected: (date) {
                      setState(() {
                        _selectedTanggalPemakaman = date;
                      });
                    },
                    lastDate: DateTime.now(),
                    initialDate: _selectedTanggalPemakaman ?? _selectedTanggalKematian, // Default ke tanggal kematian
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lokasiPemakamanController,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi Pemakaman',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.place),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Lokasi Pemakaman tidak boleh kosong';
                    return null;
                  },
                ),
              ],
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
                    widget.kematianToEdit == null ? 'Simpan Data Kematian' : 'Update Data Kematian',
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