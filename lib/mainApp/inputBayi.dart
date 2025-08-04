import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../model/dataBayibalita.dart';

class InputBayiScreen extends StatefulWidget {
  final DataBayiBalita? bayiBalitaToEdit;

  const InputBayiScreen({super.key, this.bayiBalitaToEdit});

  @override
  State<InputBayiScreen> createState() => _InputBayiScreenState();
}

class _InputBayiScreenState extends State<InputBayiScreen> {
  final _formKey = GlobalKey<FormState>();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  final TextEditingController _namaBayiController = TextEditingController();
  final TextEditingController _nikBayiController = TextEditingController();
  final TextEditingController _namaAyahController = TextEditingController();
  final TextEditingController _namaIbuController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _bbController = TextEditingController();
  final TextEditingController _pbController = TextEditingController();
  final TextEditingController _lkController = TextEditingController();
  final TextEditingController _keteranganController = TextEditingController();

  DateTime? _selectedTanggalLahir;
  String? _selectedJenisKelamin;
  final List<String> _jenisKelaminOptions = ['Laki-laki', 'Perempuan'];

  // Variabel baru untuk input umur
  final TextEditingController _umurAngkaController = TextEditingController();
  String? _umurSatuan; // bulan, tahun
  final List<String> _umurSatuanOptions = ['Bulan', 'Tahun'];

  // Kita akan menggunakan _umurController untuk menyimpan umur dalam bulan
  final TextEditingController _umurController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.bayiBalitaToEdit != null) {
      _fillFormForEdit();
    }
  }

  void _fillFormForEdit() {
    final bayiBalita = widget.bayiBalitaToEdit!;
    _namaBayiController.text = bayiBalita.namaBayi;
    _nikBayiController.text = bayiBalita.nikBayi;
    _selectedTanggalLahir = DateTime.tryParse(bayiBalita.tanggalLahir);
    _selectedJenisKelamin = bayiBalita.jenisKelamin;
    // Perbaikan: mengisi field umur dari model yang sudah ada
    // Asumsi: umur di database disimpan sebagai jumlah bulan
    _umurController.text = bayiBalita.umur.toString(); 

    _namaAyahController.text = bayiBalita.namaAyah;
    _namaIbuController.text = bayiBalita.namaIbu;
    _alamatController.text = bayiBalita.alamat;
    _bbController.text = bayiBalita.bb.toString();
    _pbController.text = bayiBalita.pb.toString();
    _lkController.text = bayiBalita.lk.toString();
    _keteranganController.text = bayiBalita.keterangan ?? '';
  }

  Future<void> _pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedTanggalLahir ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedTanggalLahir) {
      setState(() {
        _selectedTanggalLahir = picked;
        _hitungUmur();
      });
    }
  }
  
  // Fungsi untuk menghitung umur
  void _hitungUmur() {
    if (_selectedTanggalLahir == null) return;
    
    final today = DateTime.now();
    final difference = today.difference(_selectedTanggalLahir!);
    final months = (difference.inDays / 30).round();
    final years = (difference.inDays / 365).round();

    // Tampilkan umur dalam format yang paling sesuai
    if (years > 0) {
      _umurAngkaController.text = years.toString();
      _umurSatuan = 'Tahun';
    } else {
      _umurAngkaController.text = months.toString();
      _umurSatuan = 'Bulan';
    }

    _umurController.text = months.toString(); // Simpan umur dalam bulan di controller tersembunyi
  }

  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedTanggalLahir == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tanggal Lahir harus diisi.')),
        );
        return;
      }
      if (_selectedJenisKelamin == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Jenis Kelamin harus diisi.')),
        );
        return;
      }
      
      // Jika pengguna memasukkan umur secara manual, kita validasi dan konversi ke bulan
      int umurDalamBulan;
      if (_umurAngkaController.text.isNotEmpty && _umurSatuan != null) {
        int angkaUmur = int.tryParse(_umurAngkaController.text) ?? 0;
        if (_umurSatuan == 'Tahun') {
          umurDalamBulan = angkaUmur * 12;
        } else {
          umurDalamBulan = angkaUmur;
        }
      } else {
        // Jika tidak diinput, hitung dari tanggal lahir
        final today = DateTime.now();
        final difference = today.difference(_selectedTanggalLahir!);
        umurDalamBulan = (difference.inDays / 30).round();
      }

      final DataBayiBalita bayiBalita = DataBayiBalita(
        id: widget.bayiBalitaToEdit?.id,
        namaBayi: _namaBayiController.text,
        nikBayi: _nikBayiController.text,
        tanggalLahir: DateFormat('yyyy-MM-dd').format(_selectedTanggalLahir!),
        jenisKelamin: _selectedJenisKelamin!,
        umur: umurDalamBulan, // Simpan umur dalam bulan (INTEGER)
        namaAyah: _namaAyahController.text,
        namaIbu: _namaIbuController.text,
        alamat: _alamatController.text,
        bb: double.parse(_bbController.text),
        pb: double.parse(_pbController.text),
        lk: double.parse(_lkController.text),
        keterangan: _keteranganController.text.isNotEmpty ? _keteranganController.text : null,
      );

      try {
        if (widget.bayiBalitaToEdit == null) {
          await _dbHelper.insertDataBayiBalita(bayiBalita);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data Bayi/Balita berhasil disimpan!')),
          );
        } else {
          await _dbHelper.updateDataBayiBalita(bayiBalita);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data Bayi/Balita berhasil diperbarui!')),
          );
        }
        Navigator.pop(context, true);
      } catch (e) {
        print('Error saving data Bayi/Balita: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan data Bayi/Balita: ${e.toString()}')),
        );
      }
    }
  }

  @override
  void dispose() {
    _namaBayiController.dispose();
    _nikBayiController.dispose();
    _umurController.dispose();
    _umurAngkaController.dispose(); // Dispose controller umur baru
    _namaAyahController.dispose();
    _namaIbuController.dispose();
    _alamatController.dispose();
    _bbController.dispose();
    _pbController.dispose();
    _lkController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.bayiBalitaToEdit == null ? 'Input Data Bayi/Balita' : 'Edit Data Bayi/Balita'),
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
                'Data Bayi/Balita',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _namaBayiController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap Bayi/Balita',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.child_care),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Nama tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nikBayiController,
                decoration: const InputDecoration(
                  labelText: 'NIK Bayi/Balita',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.credit_card),
                ),
                keyboardType: TextInputType.number,
                enabled: widget.bayiBalitaToEdit == null,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'NIK tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text(_selectedTanggalLahir == null
                    ? 'Pilih Tanggal Lahir'
                    : 'Tanggal Lahir: ${DateFormat('dd-MM-yyyy').format(_selectedTanggalLahir!)}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(context),
              ),
              const SizedBox(height: 12),
              // PERBAIKAN: Mengganti input umur
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _umurAngkaController,
                      decoration: const InputDecoration(
                        labelText: 'Umur',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_month),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Umur tidak boleh kosong';
                        if (int.tryParse(value) == null) return 'Umur harus angka';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _umurSatuan,
                      decoration: const InputDecoration(
                        labelText: 'Satuan',
                        border: OutlineInputBorder(),
                      ),
                      items: _umurSatuanOptions.map((String val) {
                        return DropdownMenuItem<String>(
                          value: val,
                          child: Text(val),
                        );
                      }).toList(),
                      onChanged: (String? val) {
                        setState(() {
                          _umurSatuan = val;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Pilih satuan';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              // END of Perbaikan
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedJenisKelamin,
                decoration: const InputDecoration(
                  labelText: 'Jenis Kelamin',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.male),
                ),
                items: _jenisKelaminOptions.map((String val) {
                  return DropdownMenuItem<String>(
                    value: val,
                    child: Text(val),
                  );
                }).toList(),
                onChanged: (String? val) {
                  setState(() {
                    _selectedJenisKelamin = val;
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Jenis Kelamin tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _namaAyahController,
                decoration: const InputDecoration(
                  labelText: 'Nama Ayah',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Nama Ayah tidak boleh kosong';
                  return null;
                },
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
                controller: _alamatController,
                decoration: const InputDecoration(
                  labelText: 'Alamat',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Alamat tidak boleh kosong';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text(
                'Data Medis',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bbController,
                decoration: const InputDecoration(
                  labelText: 'Berat Badan (kg)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.monitor_weight),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Berat Badan tidak boleh kosong';
                  if (double.tryParse(value) == null) return 'Berat Badan harus angka';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _pbController,
                decoration: const InputDecoration(
                  labelText: 'Panjang Badan (cm)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.straighten),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Panjang Badan tidak boleh kosong';
                  if (double.tryParse(value) == null) return 'Panjang Badan harus angka';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _lkController,
                decoration: const InputDecoration(
                  labelText: 'Lingkar Kepala (cm)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.circle_outlined),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Lingkar Kepala tidak boleh kosong';
                  if (double.tryParse(value) == null) return 'Lingkar Kepala harus angka';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _keteranganController,
                decoration: const InputDecoration(
                  labelText: 'Keterangan (Opsional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes),
                ),
                maxLines: 3,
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
                    widget.bayiBalitaToEdit == null ? 'Simpan Data' : 'Update Data',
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