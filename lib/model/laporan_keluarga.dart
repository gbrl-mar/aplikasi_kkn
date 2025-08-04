// lib/model/laporan_keluarga.dart

class LaporanKeluarga {
  static const String tableName = 'laporan_keluarga';

  static const String colId = 'id';
  static const String colBulan = 'bulan';
  static const String colTahun = 'tahun';

  // Data Awal Bulan
  static const String colAwalBulanLaki = 'awal_bulan_laki';
  static const String colAwalBulanPerempuan = 'awal_bulan_perempuan';

  // Perubahan Keluarga
  static const String colDatangLaki = 'datang_laki';
  static const String colDatangPerempuan = 'datang_perempuan';
  static const String colPindahLaki = 'pindah_laki';
  static const String colPindahPerempuan = 'pindah_perempuan';
  static const String colMatiLaki = 'mati_laki';
  static const String colMatiPerempuan = 'mati_perempuan';
  // DIGANTI: Dari 'lahir' menjadi 'pemekaran'
  static const String colPemekaranLaki = 'pemekaran_laki';
  static const String colPemekaranPerempuan = 'pemekaran_perempuan';


  final int? id;
  final String bulan;
  final int tahun;
  final int awalBulanLaki;
  final int awalBulanPerempuan;
  final int datangLaki;
  final int datangPerempuan;
  final int pindahLaki;
  final int pindahPerempuan;
  final int matiLaki;
  final int matiPerempuan;
  // DIGANTI: Properti 'lahir...' menjadi 'pemekaran...'
  final int pemekaranLaki;
  final int pemekaranPerempuan;

  LaporanKeluarga({
    this.id,
    required this.bulan,
    required this.tahun,
    this.awalBulanLaki = 0,
    this.awalBulanPerempuan = 0,
    required this.datangLaki,
    required this.datangPerempuan,
    required this.pindahLaki,
    required this.pindahPerempuan,
    required this.matiLaki,
    required this.matiPerempuan,
    // DIGANTI: Constructor untuk 'pemekaran'
    required this.pemekaranLaki,
    required this.pemekaranPerempuan,
  });

  // --- GETTERS (Data Terhitung) ---

  int get awalBulanJumlah => awalBulanLaki + awalBulanPerempuan;
  int get datangJumlah => datangLaki + datangPerempuan;
  int get pindahJumlah => pindahLaki + pindahPerempuan;
  int get matiJumlah => matiLaki + matiPerempuan;
  int get pemekaranJumlah => pemekaranLaki + pemekaranPerempuan;

  // DIUPDATE: Logika penghitungan data akhir bulan
  int get akhirBulanLaki => awalBulanLaki + datangLaki + pemekaranLaki - pindahLaki - matiLaki;
  int get akhirBulanPerempuan => awalBulanPerempuan + datangPerempuan + pemekaranPerempuan - pindahPerempuan - matiPerempuan;
  int get akhirBulanJumlah => akhirBulanLaki + akhirBulanPerempuan;

  // --- KONVERSI MAP (Untuk Database) ---

  Map<String, dynamic> toMap() {
    return {
      colId: id,
      colBulan: bulan,
      colTahun: tahun,
      colAwalBulanLaki: awalBulanLaki,
      colAwalBulanPerempuan: awalBulanPerempuan,
      colDatangLaki: datangLaki,
      colDatangPerempuan: datangPerempuan,
      colPindahLaki: pindahLaki,
      colPindahPerempuan: pindahPerempuan,
      colMatiLaki: matiLaki,
      colMatiPerempuan: matiPerempuan,
      // DIGANTI: Menyimpan data 'pemekaran'
      colPemekaranLaki: pemekaranLaki,
      colPemekaranPerempuan: pemekaranPerempuan,
    };
  }

  factory LaporanKeluarga.fromMap(Map<String, dynamic> map) {
    return LaporanKeluarga(
      id: map[colId],
      bulan: map[colBulan],
      tahun: map[colTahun],
      awalBulanLaki: map[colAwalBulanLaki] ?? 0,
      awalBulanPerempuan: map[colAwalBulanPerempuan] ?? 0,
      datangLaki: map[colDatangLaki] ?? 0,
      datangPerempuan: map[colDatangPerempuan] ?? 0,
      pindahLaki: map[colPindahLaki] ?? 0,
      pindahPerempuan: map[colPindahPerempuan] ?? 0,
      matiLaki: map[colMatiLaki] ?? 0,
      matiPerempuan: map[colMatiPerempuan] ?? 0,
      // DIGANTI: Membaca data 'pemekaran'
      pemekaranLaki: map[colPemekaranLaki] ?? 0,
      pemekaranPerempuan: map[colPemekaranPerempuan] ?? 0,
    );
  }
}