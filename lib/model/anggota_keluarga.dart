class AnggotaKeluarga {
  static const tableName = 'anggota_keluarga';
  static const colNik = 'nik';
  static const colNoKK = 'no_kk';
  static const colNamaLengkap = 'nama_lengkap';
  static const colJenisKelamin = 'jenis_kelamin';
  static const colTempatLahir = 'tempat_lahir';
  static const colTanggalLahir = 'tanggal_lahir';
  static const colAgama = 'agama';
  static const colPendidikan = 'pendidikan';
  static const colJenisPekerjaan = 'jenis_pekerjaan';
  static const colStatusPerkawinan = 'status_perkawinan';
  static const colTanggalPerkawinan = 'tanggal_perkawinan';
  static const colStatusHubunganDalamKeluarga = 'status_hubungan_dalam_keluarga';
  static const colKewarganegaraan = 'kewarganegaraan';
  static const colNamaAyah = 'nama_ayah';
  static const colNamaIbu = 'nama_ibu';

  static const List<String> values = [
    colNik, colNoKK, colNamaLengkap, colJenisKelamin, colTempatLahir,
    colTanggalLahir, colAgama, colPendidikan, colJenisPekerjaan,
    colStatusPerkawinan, colTanggalPerkawinan, colStatusHubunganDalamKeluarga,
    colKewarganegaraan, colNamaAyah, colNamaIbu
  ];

  String nik;
  String noKK; // Akan menjadi Foreign Key
  String namaLengkap;
  String jenisKelamin;
  String tempatLahir;
  String tanggalLahir; // Simpan sebagai String 'YYYY-MM-DD'
  String agama;
  String pendidikan;
  String jenisPekerjaan;
  String statusPerkawinan;
  String? tanggalPerkawinan; // Opsional
  String statusHubunganDalamKeluarga;
  String kewarganegaraan;
  String namaAyah;
  String namaIbu;

  AnggotaKeluarga({
    required this.nik,
    required this.noKK,
    required this.namaLengkap,
    required this.jenisKelamin,
    required this.tempatLahir,
    required this.tanggalLahir,
    required this.agama,
    required this.pendidikan,
    required this.jenisPekerjaan,
    required this.statusPerkawinan,
    this.tanggalPerkawinan, // Opsional
    required this.statusHubunganDalamKeluarga,
    required this.kewarganegaraan,
    required this.namaAyah,
    required this.namaIbu,
  });

  // Konversi AnggotaKeluarga object menjadi Map
  Map<String, dynamic> toMap() {
    return {
      colNik: nik,
      colNoKK: noKK,
      colNamaLengkap: namaLengkap,
      colJenisKelamin: jenisKelamin,
      colTempatLahir: tempatLahir,
      colTanggalLahir: tanggalLahir,
      colAgama: agama,
      colPendidikan: pendidikan,
      colJenisPekerjaan: jenisPekerjaan,
      colStatusPerkawinan: statusPerkawinan,
      colTanggalPerkawinan: tanggalPerkawinan,
      colStatusHubunganDalamKeluarga: statusHubunganDalamKeluarga,
      colKewarganegaraan: kewarganegaraan,
      colNamaAyah: namaAyah,
      colNamaIbu: namaIbu,
    };
  }

  // Konversi Map menjadi AnggotaKeluarga object
  factory AnggotaKeluarga.fromMap(Map<String, dynamic> map) {
    return AnggotaKeluarga(
      nik: map[colNik] as String,
      noKK: map[colNoKK] as String,
      namaLengkap: map[colNamaLengkap] as String,
      jenisKelamin: map[colJenisKelamin] as String,
      tempatLahir: map[colTempatLahir] as String,
      tanggalLahir: map[colTanggalLahir] as String,
      agama: map[colAgama] as String,
      pendidikan: map[colPendidikan] as String,
      jenisPekerjaan: map[colJenisPekerjaan] as String,
      statusPerkawinan: map[colStatusPerkawinan] as String,
      tanggalPerkawinan: map[colTanggalPerkawinan] as String?, // Opsional
      statusHubunganDalamKeluarga: map[colStatusHubunganDalamKeluarga] as String,
      kewarganegaraan: map[colKewarganegaraan] as String,
      namaAyah: map[colNamaAyah] as String,
      namaIbu: map[colNamaIbu] as String,
    );
  }
}