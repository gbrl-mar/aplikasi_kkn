class KematianWarga {
  static const String tableName = 'kematian_warga';


  static const String colId = 'id';
  static const String colNikWarga = 'nik_warga';
  static const String colNoKKWarga = 'no_kk_warga';
  static const String colNamaWarga = 'nama_warga';
  static const String colTanggalKematian = 'tanggal_kematian';
  static const String colTempatKematian = 'tempat_kematian';
  static const String colPenyebabKematian = 'penyebab_kematian';
  static const String colUmurSaatMeninggal = 'umur_saat_meninggal';
  static const String colStatusPemakaman = 'status_pemakaman';
  static const String colTanggalPemakaman = 'tanggal_pemakaman';
  static const String colLokasiPemakaman = 'lokasi_pemakaman';

  int? id;
  String nikWarga;
  String noKkWarga;
  String namaWarga;
  String tanggalKematian;
  String tempatKematian;
  String penyebabKematian;
  int umurSaatMeninggal;
  String statusPemakaman;
  String? tanggalPemakaman; // Opsional
  String? lokasiPemakaman;  // Opsional

  KematianWarga({
    this.id,
    required this.nikWarga,
    required this.noKkWarga,
    required this.namaWarga,
    required this.tanggalKematian,
    required this.tempatKematian,
    required this.penyebabKematian,
    required this.umurSaatMeninggal,
    required this.statusPemakaman,
    this.tanggalPemakaman,
    this.lokasiPemakaman,
  });

  // Mengubah objek KematianWarga menjadi Map untuk disimpan ke database
  Map<String, dynamic> toMap() {
    return {
      colId: id,
      colNikWarga: nikWarga,
      colNoKKWarga: noKkWarga,
      colNamaWarga: namaWarga,
      colTanggalKematian: tanggalKematian,
      colTempatKematian: tempatKematian,
      colPenyebabKematian: penyebabKematian,
      colUmurSaatMeninggal: umurSaatMeninggal,
      colStatusPemakaman: statusPemakaman,
      colTanggalPemakaman: tanggalPemakaman,
      colLokasiPemakaman: lokasiPemakaman,
    };
  }

  // Mengubah Map dari database menjadi objek KematianWarga
  factory KematianWarga.fromMap(Map<String, dynamic> map) {
    return KematianWarga(
      id: map[colId],
      nikWarga: map[colNikWarga],
      noKkWarga: map[colNoKKWarga],
      namaWarga: map[colNamaWarga],
      tanggalKematian: map[colTanggalKematian],
      tempatKematian: map[colTempatKematian],
      penyebabKematian: map[colPenyebabKematian],
      umurSaatMeninggal: map[colUmurSaatMeninggal],
      statusPemakaman: map[colStatusPemakaman],
      tanggalPemakaman: map[colTanggalPemakaman],
      lokasiPemakaman: map[colLokasiPemakaman],
    );
  }
}