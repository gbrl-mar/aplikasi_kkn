class KartuKeluarga {
  static const tableName = 'kartu_keluarga'; // Nama tabel
  static const colNoKK = 'no_kk';
  static const colNamaKepalaKeluarga = 'nama_kepala_keluarga';
  static const colAlamat = 'alamat';
  static const colRt = 'rt';
  static const colRw = 'rw';
  static const colDesaKelurahan = 'desa_kelurahan';
  static const colKecamatan = 'kecamatan';
  static const colKabupatenKota = 'kabupaten_kota';
  static const colProvinsi = 'provinsi';
  static const colKodePos = 'kode_pos';
  static const colPathGambarKK = 'path_gambar_kk'; // Kolom baru untuk path gambar

  static const List<String> values = [
      colNoKK, colNamaKepalaKeluarga, colAlamat, colRt, colRw,
      colDesaKelurahan, colKecamatan, colKabupatenKota, colProvinsi,
      colKodePos, colPathGambarKK
    ];

  String noKK;
  String namaKepalaKeluarga;
  String alamat;
  String rt;
  String rw;
  String desaKelurahan;
  String kecamatan;
  String kabupatenKota;
  String provinsi;
  String kodePos;
  String? pathGambarKK; // Opsional, bisa null

  KartuKeluarga({
    required this.noKK,
    required this.namaKepalaKeluarga,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.desaKelurahan,
    required this.kecamatan,
    required this.kabupatenKota,
    required this.provinsi,
    required this.kodePos,
    this.pathGambarKK, // Jadikan opsional
  });

  // Konversi KartuKeluarga object menjadi Map
  Map<String, dynamic> toMap() {
    return {
      colNoKK: noKK,
      colNamaKepalaKeluarga: namaKepalaKeluarga,
      colAlamat: alamat,
      colRt: rt,
      colRw: rw,
      colDesaKelurahan: desaKelurahan,
      colKecamatan: kecamatan,
      colKabupatenKota: kabupatenKota,
      colProvinsi: provinsi,
      colKodePos: kodePos,
      colPathGambarKK: pathGambarKK,
    };
  }

  // Konversi Map menjadi KartuKeluarga object
  factory KartuKeluarga.fromMap(Map<String, dynamic> map) {
    return KartuKeluarga(
      noKK: map[colNoKK] as String,
      namaKepalaKeluarga: map[colNamaKepalaKeluarga] as String,
      alamat: map[colAlamat] as String,
      rt: map[colRt] as String,
      rw: map[colRw] as String,
      desaKelurahan: map[colDesaKelurahan] as String,
      kecamatan: map[colKecamatan] as String,
      kabupatenKota: map[colKabupatenKota] as String,
      provinsi: map[colProvinsi] as String,
      kodePos: map[colKodePos] as String,
      pathGambarKK: map[colPathGambarKK] as String?, // Opsional
    );
  }
}