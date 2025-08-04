import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

// Import model dan database helper Anda
import '../model/kartu_keluarga.dart';
import '../model/anggota_keluarga.dart';
import '../database/database_helper.dart';

class InputDataScreen extends StatefulWidget {
  final KartuKeluarga? kartuKeluargaToEdit; // Untuk mode edit

  const InputDataScreen({Key? key, this.kartuKeluargaToEdit}) : super(key: key);

  @override
  State<InputDataScreen> createState() => _InputDataScreenState();
}

class _InputDataScreenState extends State<InputDataScreen> {
  final _formKey = GlobalKey<FormState>(); // Key untuk validasi form
  final _dbHelper = DatabaseHelper(); // Instansi DatabaseHelper

  // TextEditingControllers untuk input Kartu Keluarga
  final TextEditingController _noKKController = TextEditingController();
  final TextEditingController _namaKepalaKeluargaController =
      TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _desaKelurahanController =
      TextEditingController();
  final TextEditingController _kecamatanController = TextEditingController();
  final TextEditingController _kabupatenKotaController =
      TextEditingController();
  final TextEditingController _provinsiController = TextEditingController();
  final TextEditingController _kodePosController = TextEditingController();

  File? _imageFile; // Untuk menyimpan gambar KK yang diambil

  // List untuk menyimpan data anggota keluarga
  List<AnggotaKeluarga> _listAnggotaKeluarga = [];

  bool _isLoading = false; // Untuk indikator loading saat menyimpan

  // --- VARIAVEL STATE BARU UNTUK DROPDOWN RT/RW ---
  String? _selectedRt;
  String? _selectedRw;
  final List<String> _listRt = ['1', '2', '3', '4'];
  final List<String> _listRw = ['9']; // Hanya satu RW

  @override
  void initState() {
    super.initState();
    if (widget.kartuKeluargaToEdit != null) {
      _fillFormForEdit();
    }
  }

  void _fillFormForEdit() async {
    final kk = widget.kartuKeluargaToEdit!;
    _noKKController.text = kk.noKK;
    _namaKepalaKeluargaController.text = kk.namaKepalaKeluarga;
    _alamatController.text = kk.alamat;
    _selectedRt = kk.rt;
    _selectedRw = kk.rw;
    _desaKelurahanController.text = kk.desaKelurahan;
    _kecamatanController.text = kk.kecamatan;
    _kabupatenKotaController.text = kk.kabupatenKota;
    _provinsiController.text = kk.provinsi;
    _kodePosController.text = kk.kodePos;

    if (kk.pathGambarKK != null && File(kk.pathGambarKK!).existsSync()) {
      setState(() {
        _imageFile = File(kk.pathGambarKK!);
      });
    }

    _listAnggotaKeluarga = await _dbHelper.getAnggotaKeluargaByNoKK(kk.noKK);
    setState(() {});
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<String?> _saveImageLocally(File image) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final String fileName = p.basename(image.path);
      final savedImage = await image.copy('${appDir.path}/$fileName');
      return savedImage.path;
    } catch (e) {
      print('Error saving image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan gambar: ${e.toString()}')),
      );
      return null;
    }
  }

  Future<void> _saveData() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      String? imagePath;
      if (_imageFile != null) {
        imagePath = await _saveImageLocally(_imageFile!);
        if (imagePath == null) {
          setState(() {
            _isLoading = false;
          });
          return;
        }
      }

      final kartuKeluarga = KartuKeluarga(
        noKK: _noKKController.text,
        namaKepalaKeluarga: _namaKepalaKeluargaController.text,
        alamat: _alamatController.text,
        rt: _selectedRt!,
        rw: _selectedRw!,
        desaKelurahan: _desaKelurahanController.text,
        kecamatan: _kecamatanController.text,
        kabupatenKota: _kabupatenKotaController.text,
        provinsi: _provinsiController.text,
        kodePos: _kodePosController.text,
        pathGambarKK: imagePath,
      );

      try {
        if (widget.kartuKeluargaToEdit == null) {
          final existingKK =
              await _dbHelper.getKartuKeluargaByNoKK(kartuKeluarga.noKK);
          if (existingKK != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Nomor KK sudah ada! Mohon gunakan nomor lain.')),
            );
            setState(() {
              _isLoading = false;
            });
            return;
          }
          await _dbHelper.insertKartuKeluarga(kartuKeluarga);
        } else {
          await _dbHelper.updateKartuKeluarga(kartuKeluarga);
        }

        for (var anggota in _listAnggotaKeluarga) {
          anggota.noKK = kartuKeluarga.noKK;
          final existingAnggota =
              await _dbHelper.getAnggotaKeluargaByNik(anggota.nik);
          if (existingAnggota == null) {
            await _dbHelper.insertAnggotaKeluarga(anggota);
          } else {
            await _dbHelper.updateAnggotaKeluarga(anggota);
          }
        }

        if (widget.kartuKeluargaToEdit != null) {
          final existingAnggotasInDb = await _dbHelper.getAnggotaKeluargaByNoKK(widget.kartuKeluargaToEdit!.noKK);
          final currentNikList = _listAnggotaKeluarga.map((a) => a.nik).toSet();

          for (var dbAnggota in existingAnggotasInDb) {
            if (!currentNikList.contains(dbAnggota.nik)) {
              await _dbHelper.deleteAnggotaKeluarga(dbAnggota.nik);
            }
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Data Kartu Keluarga berhasil disimpan!')),
        );
        Navigator.pop(context, true);
      } catch (e) {
        print('Error saving data: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Gagal menyimpan data Kartu Keluarga: ${e.toString()}')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showAnggotaKeluargaDialog(
      {AnggotaKeluarga? anggotaToEdit, int? index}) {
    final _nikController = TextEditingController(text: anggotaToEdit?.nik);
    final _namaLengkapController =
        TextEditingController(text: anggotaToEdit?.namaLengkap);
    String? _selectedJenisKelamin = anggotaToEdit?.jenisKelamin;
    final _tempatLahirController =
        TextEditingController(text: anggotaToEdit?.tempatLahir);
    DateTime? _selectedTanggalLahir = anggotaToEdit?.tanggalLahir != null
        ? DateTime.tryParse(anggotaToEdit!.tanggalLahir)
        : null;
    String? _selectedAgama = anggotaToEdit?.agama;
    String? _selectedPendidikan = anggotaToEdit?.pendidikan;
    String? _selectedJenisPekerjaan = anggotaToEdit?.jenisPekerjaan;
    String? _selectedStatusPerkawinan = anggotaToEdit?.statusPerkawinan;
    DateTime? _selectedTanggalPerkawinan =
        anggotaToEdit?.tanggalPerkawinan != null
            ? DateTime.tryParse(anggotaToEdit!.tanggalPerkawinan!)
            : null;
    String? _selectedStatusHubungan =
        anggotaToEdit?.statusHubunganDalamKeluarga;
    String? _selectedKewarganegaraan = anggotaToEdit?.kewarganegaraan;
    final _namaAyahController = TextEditingController(text: anggotaToEdit?.namaAyah);
    final _namaIbuController = TextEditingController(text: anggotaToEdit?.namaIbu);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateSB) {
            return AlertDialog(
              title: Text(anggotaToEdit == null
                  ? 'Tambah Anggota Keluarga'
                  : 'Edit Anggota Keluarga'),
              content: SingleChildScrollView(
                child: Form(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: _nikController,
                        decoration: const InputDecoration(labelText: 'NIK'),
                        keyboardType: TextInputType.number,
                        enabled: anggotaToEdit == null,
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'NIK tidak boleh kosong';
                          if (value.length != 16) return 'NIK harus 16 digit';
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _namaLengkapController,
                        decoration:
                            const InputDecoration(labelText: 'Nama Lengkap'),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Nama Lengkap tidak boleh kosong';
                          return null;
                        },
                      ),
                      DropdownButtonFormField<String>(
                        value: _selectedJenisKelamin,
                        decoration:
                            const InputDecoration(labelText: 'Jenis Kelamin'),
                        items: ['Laki-laki', 'Perempuan'].map((String val) {
                          return DropdownMenuItem<String>(
                            value: val,
                            child: Text(val),
                          );
                        }).toList(),
                        onChanged: (String? val) {
                          setStateSB(() {
                            _selectedJenisKelamin = val;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Jenis Kelamin tidak boleh kosong';
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _tempatLahirController,
                        decoration:
                            const InputDecoration(labelText: 'Tempat Lahir'),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Tempat Lahir tidak boleh kosong';
                          return null;
                        },
                      ),
                      ListTile(
                        title: Text(_selectedTanggalLahir == null
                            ? 'Pilih Tanggal Lahir'
                            : 'Tanggal Lahir: ${MaterialLocalizations.of(context).formatShortDate(_selectedTanggalLahir!)}'),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedTanggalLahir ?? DateTime.now(),
                            firstDate: DateTime(1900),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null && picked != _selectedTanggalLahir) {
                            setStateSB(() {
                              _selectedTanggalLahir = picked;
                            });
                          }
                        },
                      ),
                      DropdownButtonFormField<String>(
                        value: _selectedAgama,
                        decoration: const InputDecoration(labelText: 'Agama'),
                        items: [
                          'Islam',
                          'Kristen',
                          'Katolik',
                          'Hindu',
                          'Buddha',
                          'Konghucu',
                          'Lainnya'
                        ].map((String val) {
                          return DropdownMenuItem<String>(
                              value: val, child: Text(val));
                        }).toList(),
                        onChanged: (String? val) {
                          setStateSB(() {
                            _selectedAgama = val;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Agama tidak boleh kosong';
                          return null;
                        },
                      ),
                      DropdownButtonFormField<String>(
                        value: _selectedPendidikan,
                        decoration:
                            const InputDecoration(labelText: 'Pendidikan'),
                        items: [
                          'Tidak Sekolah',
                          'SD',
                          'SMP',
                          'SMA',
                          'Diploma I/II/III',
                          'Sarjana',
                          'Pasca Sarjana'
                        ].map((String val) {
                          return DropdownMenuItem<String>(
                              value: val, child: Text(val));
                        }).toList(),
                        onChanged: (String? val) {
                          setStateSB(() {
                            _selectedPendidikan = val;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Pendidikan tidak boleh kosong';
                          return null;
                        },
                      ),
                      DropdownButtonFormField<String>(
                        value: _selectedJenisPekerjaan,
                        decoration:
                            const InputDecoration(labelText: 'Jenis Pekerjaan'),
                        items: [
                          'PNS',
                          'Swasta',
                          'Petani',
                          'Buruh',
                          'Wiraswasta',
                          'Pelajar/Mahasiswa',
                          'Belum/Tidak Bekerja',
                          'Ibu Rumah Tangga',
                        ].map((String val) {
                          return DropdownMenuItem<String>(
                              value: val, child: Text(val));
                        }).toList(),
                        onChanged: (String? val) {
                          setStateSB(() {
                            _selectedJenisPekerjaan = val;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Jenis Pekerjaan tidak boleh kosong';
                          return null;
                        },
                      ),
                      DropdownButtonFormField<String>(
                        value: _selectedStatusPerkawinan,
                        decoration: const InputDecoration(
                            labelText: 'Status Perkawinan'),
                        items: [
                          'Belum Kawin',
                          'Kawin',
                          'Cerai Hidup',
                          'Cerai Mati'
                        ].map((String val) {
                          return DropdownMenuItem<String>(
                              value: val, child: Text(val));
                        }).toList(),
                        onChanged: (String? val) {
                          setStateSB(() {
                            _selectedStatusPerkawinan = val;
                            if (val != 'Kawin')
                              _selectedTanggalPerkawinan = null;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Status Perkawinan tidak boleh kosong';
                          return null;
                        },
                      ),
                      // BARIS YANG MENJADIKAN TANGGAL PERKAWINAN WAJIB (INI AKAN DIHAPUS/DIUBAH)
                      if (_selectedStatusPerkawinan == 'Kawin')
                        ListTile(
                          title: Text(_selectedTanggalPerkawinan == null
                              ? 'Pilih Tanggal Perkawinan (Opsional)' // Diubah labelnya
                              : 'Tanggal Perkawinan: ${MaterialLocalizations.of(context).formatShortDate(_selectedTanggalPerkawinan!)}'),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedTanggalPerkawinan ?? DateTime.now(),
                              firstDate: DateTime(1900),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null &&
                                picked != _selectedTanggalPerkawinan) {
                              setStateSB(() {
                                _selectedTanggalPerkawinan = picked;
                              });
                            }
                          },
                        ),
                      DropdownButtonFormField<String>(
                        value: _selectedStatusHubungan,
                        decoration: const InputDecoration(
                            labelText: 'Status Hubungan Dalam Keluarga'),
                        items: [
                          'Kepala Keluarga',
                          'Istri',
                          'Anak',
                          'Cucu',
                          'Mertua',
                          'Menantu',
                          'Famili Lain'
                        ].map((String val) {
                          return DropdownMenuItem<String>(
                              value: val, child: Text(val));
                        }).toList(),
                        onChanged: (String? val) {
                          setStateSB(() {
                            _selectedStatusHubungan = val;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Status Hubungan tidak boleh kosong';
                          return null;
                        },
                      ),
                      DropdownButtonFormField<String>(
                        value: _selectedKewarganegaraan,
                        decoration:
                            const InputDecoration(labelText: 'Kewarganegaraan'),
                        items: ['WNI', 'WNA'].map((String val) {
                          return DropdownMenuItem<String>(
                              value: val, child: Text(val));
                        }).toList(),
                        onChanged: (String? val) {
                          setStateSB(() {
                            _selectedKewarganegaraan = val;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Kewarganegaraan tidak boleh kosong';
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _namaAyahController,
                        decoration:
                            const InputDecoration(labelText: 'Nama Ayah'),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Nama Ayah tidak boleh kosong';
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: _namaIbuController,
                        decoration:
                            const InputDecoration(labelText: 'Nama Ibu'),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Nama Ibu tidak boleh kosong';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  child: const Text('Batal'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                ElevatedButton(
                  child: const Text('Simpan Anggota'),
                  onPressed: () {
                    // Validasi input dialog secara manual
                    bool isValid = true;
                    String errorMessage = '';

                    if (_nikController.text.isEmpty ||
                        _nikController.text.length != 16) {
                      isValid = false;
                      errorMessage =
                          'NIK harus 16 digit dan tidak boleh kosong.';
                    } else if (_namaLengkapController.text.isEmpty) {
                      isValid = false;
                      errorMessage = 'Nama Lengkap tidak boleh kosong.';
                    } else if (_selectedJenisKelamin == null) {
                      isValid = false;
                      errorMessage = 'Jenis Kelamin tidak boleh kosong.';
                    } else if (_tempatLahirController.text.isEmpty) {
                      isValid = false;
                      errorMessage = 'Tempat Lahir tidak boleh kosong.';
                    } else if (_selectedTanggalLahir == null) {
                      isValid = false;
                      errorMessage = 'Tanggal Lahir tidak boleh kosong.';
                    } else if (_selectedAgama == null) {
                      isValid = false;
                      errorMessage = 'Agama tidak boleh kosong.';
                    } else if (_selectedPendidikan == null) {
                      isValid = false;
                      errorMessage = 'Pendidikan tidak boleh kosong.';
                    } else if (_selectedJenisPekerjaan == null) {
                      isValid = false;
                      errorMessage = 'Jenis Pekerjaan tidak boleh kosong.';
                    } else if (_selectedStatusPerkawinan == null) {
                      isValid = false;
                      errorMessage = 'Status Perkawinan tidak boleh kosong.';
                    }
                    // HAPUS BLOK VALIDASI INI UNTUK MENJADIKANNYA OPSIONAL
                    /*
                    else if (_selectedStatusPerkawinan == 'Kawin' &&
                        _selectedTanggalPerkawinan == null) {
                      isValid = false;
                      errorMessage =
                          'Tanggal Perkawinan tidak boleh kosong jika status Kawin.';
                    }
                    */
                    else if (_selectedStatusHubungan == null) {
                      isValid = false;
                      errorMessage = 'Status Hubungan tidak boleh kosong.';
                    } else if (_selectedKewarganegaraan == null) {
                      isValid = false;
                      errorMessage = 'Kewarganegaraan tidak boleh kosong.';
                    } else if (_namaAyahController.text.isEmpty) {
                      isValid = false;
                      errorMessage = 'Nama Ayah tidak boleh kosong.';
                    } else if (_namaIbuController.text.isEmpty) {
                      isValid = false;
                      errorMessage = 'Nama Ibu tidak boleh kosong.';
                    }

                    if (!isValid) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(errorMessage)),
                      );
                      return;
                    }

                    bool isDuplicateNik = _listAnggotaKeluarga.any((a) =>
                        a.nik == _nikController.text &&
                        (anggotaToEdit == null || a.nik != anggotaToEdit.nik));
                    if (isDuplicateNik) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'NIK anggota keluarga sudah ada di daftar. Mohon gunakan NIK lain.')),
                      );
                      return;
                    }

                    final newAnggota = AnggotaKeluarga(
                      nik: _nikController.text,
                      noKK: _noKKController.text,
                      namaLengkap: _namaLengkapController.text,
                      jenisKelamin: _selectedJenisKelamin!,
                      tempatLahir: _tempatLahirController.text,
                      tanggalLahir: _selectedTanggalLahir!
                          .toIso8601String()
                          .split('T')[0],
                      agama: _selectedAgama!,
                      pendidikan: _selectedPendidikan!,
                      jenisPekerjaan: _selectedJenisPekerjaan!,
                      statusPerkawinan: _selectedStatusPerkawinan!,
                      // Tanggal Perkawinan bisa null
                      tanggalPerkawinan: _selectedTanggalPerkawinan
                          ?.toIso8601String()
                          .split('T')[0],
                      statusHubunganDalamKeluarga: _selectedStatusHubungan!,
                      kewarganegaraan:
                          _selectedKewarganegaraan!, // Perbaikan nama variabel
                      namaAyah: _namaAyahController.text,
                      namaIbu: _namaIbuController.text,
                    );

                    setState(() {
                      if (anggotaToEdit == null) {
                        _listAnggotaKeluarga.add(newAnggota);
                      } else {
                        _listAnggotaKeluarga[index!] = newAnggota;
                      }
                    });
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _noKKController.dispose();
    _namaKepalaKeluargaController.dispose();
    _alamatController.dispose();
    _desaKelurahanController.dispose();
    _kecamatanController.dispose();
    _kabupatenKotaController.dispose();
    _provinsiController.dispose();
    _kodePosController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      widget.kartuKeluargaToEdit == null
                          ? 'Data Kartu Keluarga Utama'
                          : 'Edit Data Kartu Keluarga Utama',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _noKKController,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Kartu Keluarga (KK)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.credit_card),
                      ),
                      keyboardType: TextInputType.number,
                      enabled: widget.kartuKeluargaToEdit == null,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Nomor KK tidak boleh kosong';
                        }
                        if (value.length != 16) {
                          return 'Nomor KK harus 16 digit';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _namaKepalaKeluargaController,
                      decoration: const InputDecoration(
                        labelText: 'Nama Kepala Keluarga',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Nama Kepala Keluarga tidak boleh kosong';
                        }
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
                        if (value == null || value.isEmpty) {
                          return 'Alamat tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedRt,
                            decoration: const InputDecoration(
                              labelText: 'RT',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            items: _listRt.map((String val) {
                              return DropdownMenuItem<String>(
                                value: val,
                                child: Text(val),
                              );
                            }).toList(),
                            onChanged: (String? val) {
                              setState(() {
                                _selectedRt = val;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'RT tidak boleh kosong';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedRw,
                            decoration: const InputDecoration(
                              labelText: 'RW',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            items: _listRw.map((String val) {
                              return DropdownMenuItem<String>(
                                value: val,
                                child: Text(val),
                              );
                            }).toList(),
                            onChanged: (String? val) {
                              setState(() {
                                _selectedRw = val;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'RW tidak boleh kosong';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _desaKelurahanController,
                      decoration: const InputDecoration(
                        labelText: 'Desa/Kelurahan',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.map),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Desa/Kelurahan tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _kecamatanController,
                      decoration: const InputDecoration(
                        labelText: 'Kecamatan',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.map),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kecamatan tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _kabupatenKotaController,
                      decoration: const InputDecoration(
                        labelText: 'Kabupaten/Kota',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.location_city),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kabupaten/Kota tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _provinsiController,
                      decoration: const InputDecoration(
                        labelText: 'Provinsi',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.public),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Provinsi tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _kodePosController,
                      decoration: const InputDecoration(
                        labelText: 'Kode Pos',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.markunread_mailbox),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kode Pos tidak boleh kosong';
                        }
                        if (value.length != 5) {
                          return 'Kode Pos harus 5 digit';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // --- Bagian Pengambilan Gambar KK ---
                    Text(
                      'Gambar Kartu Keluarga (Opsional)',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    // Pratinjau Gambar
                    _imageFile == null
                        ? Center(
                            child: Container(
                              height: 150,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.image,
                                  size: 50, color: Colors.grey[600]),
                            ),
                          )
                        : Image.file(
                            _imageFile!,
                            height: 200,
                            fit: BoxFit.contain,
                          ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Kamera'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Galeri'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'Daftar Anggota Keluarga',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (_noKKController.text.isEmpty ||
                              _noKKController.text.length != 16) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Isi Nomor KK (16 digit) terlebih dahulu untuk menambah anggota.')),
                            );
                            return;
                          }
                          _showAnggotaKeluargaDialog();
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Anggota'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 12.0),
                        ),
                      ),
                    ),
                    const SizedBox(
                        height: 16), // Jarak antara tombol dan list anggota
                    _listAnggotaKeluarga.isEmpty
                        ? const Center(
                            child:
                                Text('Belum ada anggota keluarga ditambahkan.'))
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _listAnggotaKeluarga.length,
                            itemBuilder: (context, index) {
                              final anggota = _listAnggotaKeluarga[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                elevation: 3,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.all(12),
                                  title: Text(
                                    anggota.namaLengkap,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('NIK: ${anggota.nik}'),
                                      Text(
                                          'Status: ${anggota.statusHubunganDalamKeluarga}'),
                                      Text(
                                          'Lahir: ${anggota.tempatLahir}, ${anggota.tanggalLahir}'),
                                    ],
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit,
                                            color: Colors.blue),
                                        tooltip: 'Edit Anggota',
                                        onPressed: () =>
                                            _showAnggotaKeluargaDialog(
                                                anggotaToEdit: anggota,
                                                index: index),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        tooltip: 'Hapus Anggota',
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text('Konfirmasi Hapus'),
                                              content: Text(
                                                  'Yakin ingin menghapus ${anggota.namaLengkap} dari daftar?'),
                                              actions: [
                                                TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(context),
                                                  child: const Text('Batal'),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    setState(() {
                                                      _listAnggotaKeluarga.removeAt(index);
                                                    });
                                                    ScaffoldMessenger.of(context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                          content: Text(
                                                              'Anggota ${anggota.namaLengkap} dihapus dari daftar.')),
                                                    );
                                                    Navigator.pop(context);
                                                  },
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              Colors.red),
                                                  child: const Text('Hapus',
                                                      style: TextStyle(
                                                          color:
                                                              Colors.white)),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),

                    const SizedBox(height: 24),
                    Center(
                      child: ElevatedButton(
                        onPressed: _saveData,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          widget.kartuKeluargaToEdit == null
                              ? 'Simpan Data KK'
                              : 'Update Data KK',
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