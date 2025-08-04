import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Pastikan Anda menambahkan ini di pubspec.yaml: dependencies: intl: ^0.18.1
import '../database/database_helper.dart';
import '../model/ibu_hamil.dart';
import '../model/anggota_keluarga.dart'; // Untuk mencari NIK anggota keluarga

class InputIbuHamilScreen extends StatefulWidget {
  final IbuHamil? ibuHamilToEdit;

  const InputIbuHamilScreen({super.key, this.ibuHamilToEdit});

  @override
  State<InputIbuHamilScreen> createState() => _InputIbuHamilScreenState();
}

class _InputIbuHamilScreenState extends State<InputIbuHamilScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Controllers untuk input fields
  final TextEditingController _nikIbuController = TextEditingController();
  final TextEditingController _namaIbuController = TextEditingController();
  final TextEditingController _umurIbuController = TextEditingController();
  final TextEditingController _pendidikanIbuController = TextEditingController();
  final TextEditingController _noHpIbuController = TextEditingController();
  final TextEditingController _noJknIbuController = TextEditingController();
  final TextEditingController _namaSuamiController = TextEditingController();
  final TextEditingController _umurSuamiController = TextEditingController();
  final TextEditingController _hamilKeController = TextEditingController();
  final TextEditingController _faktorResikoController = TextEditingController();

  DateTime? _selectedHpht; // Hari Pertama Haid Terakhir
  DateTime? _selectedHpl;   // Hari Perkiraan Lahir
  
  // Untuk Dropdown Status Kehamilan
  String? _selectedStatusKehamilan;
  final List<String> _statusKehamilanOptions = [
    'Trimester 1', 'Trimester 2', 'Trimester 3', 'Melahirkan', 'Selesai'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.ibuHamilToEdit != null) {
      _fillFormForEdit();
    }
  }

  void _fillFormForEdit() {
    final ibuHamil = widget.ibuHamilToEdit!;
    _nikIbuController.text = ibuHamil.nikIbu;
    _namaIbuController.text = ibuHamil.namaIbu;
    _umurIbuController.text = ibuHamil.umurIbu.toString();
    _pendidikanIbuController.text = ibuHamil.pendidikanIbu;
    _noHpIbuController.text = ibuHamil.noHpIbu ?? '';
    _noJknIbuController.text = ibuHamil.noJknIbu ?? '';
    _namaSuamiController.text = ibuHamil.namaSuami;
    _hamilKeController.text = ibuHamil.hamilKe.toString();
    _faktorResikoController.text = ibuHamil.faktorResiko ?? '';

    _selectedHpht = DateTime.tryParse(ibuHamil.hpht);
    _selectedHpl = DateTime.tryParse(ibuHamil.hpl);
    _selectedStatusKehamilan = ibuHamil.statusKehamilan;
  }

  Future<void> _pickDate(BuildContext context, {required Function(DateTime) onSelected, DateTime? initialDate, DateTime? firstDate, DateTime? lastDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: firstDate ?? DateTime(1900),
      lastDate: lastDate ?? DateTime.now().add(const Duration(days: 365 * 2)), // 2 tahun ke depan
    );
    if (picked != null) {
      onSelected(picked);
    }
  }

  Future<void> _searchNikAndFillData() async {
    if (_nikIbuController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan NIK Ibu terlebih dahulu.')),
      );
      return;
    }

    final AnggotaKeluarga? anggota = await _dbHelper.getAnggotaKeluargaByNik(_nikIbuController.text);

    if (anggota != null) {
      setState(() {
        _namaIbuController.text = anggota.namaLengkap;
        // Hitung umur dari tanggal lahir
        final today = DateTime.now();
        final birthDate = DateTime.tryParse(anggota.tanggalLahir);
        if (birthDate != null) {
          int age = today.year - birthDate.year;
          if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
            age--;
          }
          _umurIbuController.text = age.toString();
        }
        _pendidikanIbuController.text = anggota.pendidikan; // Ambil dari anggota
        _noHpIbuController.text = ''; // Kosongkan, karena tidak ada di AnggotaKeluarga
        _noJknIbuController.text = ''; // Kosongkan
        _namaSuamiController.text = ''; // Kosongkan, mungkin perlu input manual atau logika lain
        _umurSuamiController.text = ''; // Kosongkan
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data Ibu berhasil ditemukan dan diisi.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NIK Ibu tidak ditemukan di data Anggota Keluarga. Harap isi manual.')),
      );
      // Kosongkan nama ibu jika NIK tidak ditemukan
      setState(() {
        _namaIbuController.clear();
        _umurIbuController.clear();
        _pendidikanIbuController.clear();
        // no_hp_ibu dan no_jkn_ibu tetap, karena input manual
        _namaSuamiController.clear();
        _umurSuamiController.clear();
      });
    }
  }

  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        // Logika untuk menghitung HPL dari HPHT
        if (_selectedHpht != null && _selectedHpl == null) {
          // Rule Naegele: HPHT + 7 hari - 3 bulan + 1 tahun
          _selectedHpl = DateTime(_selectedHpht!.year + 1, _selectedHpht!.month - 3, _selectedHpht!.day + 7);
          // Jika bulan negatif (e.g., HPHT Januari), sesuaikan tahun
          if (_selectedHpl!.month <= 0) {
            _selectedHpl = DateTime(_selectedHpht!.year, _selectedHpht!.month + 9, _selectedHpht!.day + 7);
          }
        }
        // Pastikan _selectedHpl terisi jika HPHT ada tapi HPL belum dihitung/diisi manual.
        // Jika HPHT tidak ada, HPL harus diisi manual atau divalidasi.
      });

      if (_selectedHpht == null) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hari Pertama Haid Terakhir (HPHT) harus diisi.')),
        );
        return;
      }
      if (_selectedHpl == null) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Hari Perkiraan Lahir (HPL) harus diisi atau HPHT tidak valid.')),
        );
        return;
      }
      if (_selectedStatusKehamilan == null) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status Kehamilan harus diisi.')),
        );
        return;
      }

      // Pastikan NIK Ibu ada di Anggota Keluarga
      final AnggotaKeluarga? anggota = await _dbHelper.getAnggotaKeluargaByNik(_nikIbuController.text);
      if (anggota == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('NIK Ibu tidak ditemukan di data Anggota Keluarga. Mohon periksa kembali.')),
        );
        return;
      }

      final IbuHamil ibuHamil = IbuHamil(
        id: widget.ibuHamilToEdit?.id, // ID hanya ada jika edit
        nikIbu: _nikIbuController.text,
        noKkIbu: anggota.noKK, // Ambil no_kk dari AnggotaKeluarga
        namaIbu: _namaIbuController.text,
        umurIbu: int.parse(_umurIbuController.text),
        pendidikanIbu: _pendidikanIbuController.text,
        noHpIbu: _noHpIbuController.text.isNotEmpty ? _noHpIbuController.text : null,
        noJknIbu: _noJknIbuController.text.isNotEmpty ? _noJknIbuController.text : null,
        namaSuami: _namaSuamiController.text,
        umurSuami: int.parse(_umurSuamiController.text),
        hamilKe: int.parse(_hamilKeController.text),
        hpht: DateFormat('yyyy-MM-dd').format(_selectedHpht!),
        hpl: DateFormat('yyyy-MM-dd').format(_selectedHpl!),
        tbCm: double.parse(_tbCmController.text),
        lilaCm: double.parse(_lilaCmController.text),
        faktorResiko: _faktorResikoController.text.isNotEmpty ? _faktorResikoController.text : null,
        statusKehamilan: _selectedStatusKehamilan!,
        tanggalUpdateStatus: DateFormat('yyyy-MM-dd').format(DateTime.now()), // Update tanggal status
      );

      try {
        if (widget.ibuHamilToEdit == null) {
          await _dbHelper.insertIbuHamil(ibuHamil);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data Ibu Hamil berhasil disimpan!')),
          );
        } else {
          await _dbHelper.updateIbuHamil(ibuHamil);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data Ibu Hamil berhasil diperbarui!')),
          );
        }
        Navigator.pop(context, true); // Kembali ke halaman sebelumnya
      } catch (e) {
        print('Error saving Ibu Hamil data: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan data Ibu Hamil: ${e.toString()}')),
        );
      }
    }
  }

  final TextEditingController _tbCmController = TextEditingController();
  final TextEditingController _lilaCmController = TextEditingController();

  @override
  void dispose() {
    _nikIbuController.dispose();
    _namaIbuController.dispose();
    _umurIbuController.dispose();
    _pendidikanIbuController.dispose();
    _noHpIbuController.dispose();
    _noJknIbuController.dispose();
    _namaSuamiController.dispose();
    _umurSuamiController.dispose();
    _hamilKeController.dispose();
    _faktorResikoController.dispose();
    _tbCmController.dispose();
    _lilaCmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.ibuHamilToEdit == null ? 'Input Data Ibu Hamil' : 'Edit Data Ibu Hamil'),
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
                'Data Ibu Hamil',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nikIbuController,
                      decoration: const InputDecoration(
                        labelText: 'NIK Ibu',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.credit_card),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'NIK Ibu tidak boleh kosong';
                        if (value.length != 16) return 'NIK harus 16 digit';
                        return null;
                      },
                      enabled: widget.ibuHamilToEdit == null, // NIK tidak bisa diubah saat edit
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
                controller: _namaIbuController,
                decoration: const InputDecoration(
                  labelText: 'Nama Ibu',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Nama Ibu tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _umurIbuController,
                decoration: const InputDecoration(
                  labelText: 'Umur Ibu (tahun)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Umur Ibu tidak boleh kosong';
                  if (int.tryParse(value) == null) return 'Umur harus angka';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pendidikanIbuController,
                decoration: const InputDecoration(
                  labelText: 'Pendidikan Ibu',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Pendidikan Ibu tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noHpIbuController,
                decoration: const InputDecoration(
                  labelText: 'No. HP Ibu (Opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noJknIbuController,
                decoration: const InputDecoration(
                  labelText: 'No. JKN/BPJS Ibu (Opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medical_services),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              Text(
                'Data Suami',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaSuamiController,
                decoration: const InputDecoration(
                  labelText: 'Nama Suami',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Nama Suami tidak boleh kosong';
                  return null;
                },
                
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _umurSuamiController,
                decoration: const InputDecoration(
                  labelText: 'Umur Suami',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.people),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Umur Suami tidak boleh kosong';
                  return null;
                },
                
              ),
              
              
              const SizedBox(height: 24),
              Text(
                'Detail Kehamilan',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _hamilKeController,
                decoration: const InputDecoration(
                  labelText: 'Hamil Ke-',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Hamil Ke- tidak boleh kosong';
                  if (int.tryParse(value) == null) return 'Hamil Ke- harus angka';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text(_selectedHpht == null
                    ? 'Hari Pertama Haid Terakhir (HPHT)'
                    : 'HPHT: ${DateFormat('dd-MM-yyyy').format(_selectedHpht!)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(context,
                  onSelected: (date) {
                    setState(() {
                      _selectedHpht = date;
                      // Hitung HPL secara otomatis jika HPHT dipilih
                      // Rule Naegele: HPHT + 7 hari - 3 bulan + 1 tahun
                      _selectedHpl = DateTime(date.year + 1, date.month - 3, date.day + 7);
                      // Sesuaikan tahun jika bulan menjadi negatif (e.g., HPHT Jan-Mar)
                      if (_selectedHpl!.month <= 0) {
                          _selectedHpl = DateTime(date.year, date.month + 9, date.day + 7);
                      }
                    });
                  },
                  lastDate: DateTime.now(), // HPHT tidak boleh lebih dari hari ini
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text(_selectedHpl == null
                    ? 'Hari Perkiraan Lahir (HPL)'
                    : 'HPL: ${DateFormat('dd-MM-yyyy').format(_selectedHpl!)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(context,
                  onSelected: (date) {
                    setState(() {
                      _selectedHpl = date;
                    });
                  },
                  initialDate: _selectedHpl ?? (_selectedHpht != null ? DateTime(_selectedHpht!.year + 1, _selectedHpht!.month - 3, _selectedHpht!.day + 7) : DateTime.now()),
                  firstDate: DateTime.now().subtract(const Duration(days: 365)), // Tidak terlalu jauh ke belakang
                  lastDate: DateTime.now().add(const Duration(days: 365 * 2)), // 2 tahun ke depan
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _tbCmController,
                decoration: const InputDecoration(
                  labelText: 'Tinggi Badan (cm)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.height),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Tinggi Badan tidak boleh kosong';
                  if (double.tryParse(value) == null) return 'Tinggi Badan harus angka';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _lilaCmController,
                decoration: const InputDecoration(
                  labelText: 'LILA (cm)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.accessibility),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'LILA tidak boleh kosong';
                  if (double.tryParse(value) == null) return 'LILA harus angka';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _faktorResikoController,
                decoration: const InputDecoration(
                  labelText: 'Faktor Resiko (Opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.warning),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedStatusKehamilan,
                decoration: const InputDecoration(
                  labelText: 'Status Kehamilan',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.local_hospital),
                ),
                items: _statusKehamilanOptions.map((String val) {
                  return DropdownMenuItem<String>(
                    value: val,
                    child: Text(val),
                  );
                }).toList(),
                onChanged: (String? val) {
                  setState(() {
                    _selectedStatusKehamilan = val;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Status Kehamilan tidak boleh kosong';
                  return null;
                },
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
                    widget.ibuHamilToEdit == null ? 'Simpan Data Ibu Hamil' : 'Update Data Ibu Hamil',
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