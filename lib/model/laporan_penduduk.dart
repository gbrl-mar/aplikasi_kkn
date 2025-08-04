class LaporanPenduduk {
  static const String tableName = 'laporan_penduduk';

  // Nama-nama kolom di database
  static const String colId = 'id';
  static const String colBulan = 'bulan';
  static const String colTahun = 'tahun';
  
  // Data Awal Bulan
  static const String colAwalBulanLaki = 'awal_bulan_laki';
  static const String colAwalBulanPerempuan = 'awal_bulan_perempuan';
  static const String colAwalBulanJumlah = 'awal_bulan_jumlah';

  // Kelahiran
  static const String colLahirLaki = 'lahir_laki';
  static const String colLahirPerempuan = 'lahir_perempuan';
  static const String colLahirJumlah = 'lahir_jumlah';

  // Kedatangan
  static const String colDatangLaki = 'datang_laki';
  static const String colDatangPerempuan = 'datang_perempuan';
  static const String colDatangJumlah = 'datang_jumlah';

  // Kepindahan (Pindah)
  static const String colPindahLaki = 'pindah_laki';
  static const String colPindahPerempuan = 'pindah_perempuan';
  static const String colPindahJumlah = 'pindah_jumlah';

  // Kematian (Mati)
  static const String colMatiLaki = 'mati_laki';
  static const String colMatiPerempuan = 'mati_perempuan';
  static const String colMatiJumlah = 'mati_jumlah';

  // Data Akhir Bulan
  static const String colAkhirBulanLaki = 'akhir_bulan_laki';
  static const String colAkhirBulanPerempuan = 'akhir_bulan_perempuan';
  static const String colAkhirBulanJumlah = 'akhir_bulan_jumlah';

  // Properti Kelas
  int? id;
  String bulan;
  int tahun;
  int awalBulanLaki;
  int awalBulanPerempuan;
  int awalBulanJumlah;
  int lahirLaki;
  int lahirPerempuan;
  int lahirJumlah;
  int datangLaki;
  int datangPerempuan;
  int datangJumlah;
  int pindahLaki;
  int pindahPerempuan;
  int pindahJumlah;
  int matiLaki;
  int matiPerempuan;
  int matiJumlah;
  int akhirBulanLaki;
  int akhirBulanPerempuan;
  int akhirBulanJumlah;

  LaporanPenduduk({
    this.id,
    required this.bulan,
    required this.tahun,
    this.awalBulanLaki = 0,
    this.awalBulanPerempuan = 0,
    this.awalBulanJumlah = 0,
    required this.lahirLaki,
    required this.lahirPerempuan,
    required this.lahirJumlah,
    required this.datangLaki,
    required this.datangPerempuan,
    required this.datangJumlah,
    required this.pindahLaki,
    required this.pindahPerempuan,
    required this.pindahJumlah,
    required this.matiLaki,
    required this.matiPerempuan,
    required this.matiJumlah,
    this.akhirBulanLaki = 0,
    this.akhirBulanPerempuan = 0,
    this.akhirBulanJumlah = 0,
  });

  // Method untuk mengubah objek menjadi Map
  Map<String, dynamic> toMap() {
    return {
      colId: id,
      colBulan: bulan,
      colTahun: tahun,
      colAwalBulanLaki: awalBulanLaki,
      colAwalBulanPerempuan: awalBulanPerempuan,
      colAwalBulanJumlah: awalBulanJumlah,
      colLahirLaki: lahirLaki,
      colLahirPerempuan: lahirPerempuan,
      colLahirJumlah: lahirJumlah,
      colDatangLaki: datangLaki,
      colDatangPerempuan: datangPerempuan,
      colDatangJumlah: datangJumlah,
      colPindahLaki: pindahLaki,
      colPindahPerempuan: pindahPerempuan,
      colPindahJumlah: pindahJumlah,
      colMatiLaki: matiLaki,
      colMatiPerempuan: matiPerempuan,
      colMatiJumlah: matiJumlah,
      colAkhirBulanLaki: akhirBulanLaki,
      colAkhirBulanPerempuan: akhirBulanPerempuan,
      colAkhirBulanJumlah: akhirBulanJumlah,
    };
  }

  // Method untuk membuat objek dari Map
  factory LaporanPenduduk.fromMap(Map<String, dynamic> map) {
    return LaporanPenduduk(
      id: map[colId],
      bulan: map[colBulan],
      tahun: map[colTahun],
      awalBulanLaki: map[colAwalBulanLaki],
      awalBulanPerempuan: map[colAwalBulanPerempuan],
      awalBulanJumlah: map[colAwalBulanJumlah],
      lahirLaki: map[colLahirLaki],
      lahirPerempuan: map[colLahirPerempuan],
      lahirJumlah: map[colLahirJumlah],
      datangLaki: map[colDatangLaki],
      datangPerempuan: map[colDatangPerempuan],
      datangJumlah: map[colDatangJumlah],
      pindahLaki: map[colPindahLaki],
      pindahPerempuan: map[colPindahPerempuan],
      pindahJumlah: map[colPindahJumlah],
      matiLaki: map[colMatiLaki],
      matiPerempuan: map[colMatiPerempuan],
      matiJumlah: map[colMatiJumlah],
      akhirBulanLaki: map[colAkhirBulanLaki],
      akhirBulanPerempuan: map[colAkhirBulanPerempuan],
      akhirBulanJumlah: map[colAkhirBulanJumlah],
    );
  }
}