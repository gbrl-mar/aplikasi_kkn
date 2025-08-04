class DataBayiBalita {
  static const String tableName = 'data_bayi_balita';

  // Nama-nama kolom di database
  static const String colId = 'id';
  static const String colNamaBayi = 'namaBayi';
  static const String colNikBayi = 'nikBayi';
  static const String colTanggalLahir = 'tanggalLahir';
  static const String colJenisKelamin = 'jenisKelamin';
  static const String colUmur = 'umur';
  static const String colNamaAyah = 'namaAyah';
  static const String colNamaIbu = 'namaIbu';
  static const String colAlamat = 'alamat';
  static const String colBB = 'bb'; // Berat Badan
  static const String colPB = 'pb'; // Panjang Badan
  static const String colLK = 'lk'; // Lingkar Kepala
  static const String colKeterangan = 'keterangan';

  int? id;
  String namaBayi;
  String nikBayi;
  String tanggalLahir;
  String jenisKelamin;
  int umur;
  String namaAyah;
  String namaIbu;
  String alamat;
  double bb;
  double pb;
  double lk;
  String? keterangan; // Opsional

  DataBayiBalita({
    this.id,
    required this.namaBayi,
    required this.nikBayi,
    required this.tanggalLahir,
    required this.jenisKelamin,
    required this.umur,
    required this.namaAyah,
    required this.namaIbu,
    required this.alamat,
    required this.bb,
    required this.pb,
    required this.lk,
    this.keterangan,
  });

  // Mengubah objek DataBayiBalita menjadi Map untuk disimpan ke database
  Map<String, dynamic> toMap() {
    return {
      colId: id,
      colNamaBayi: namaBayi,
      colNikBayi: nikBayi,
      colTanggalLahir: tanggalLahir,
      colJenisKelamin: jenisKelamin,
      colUmur: umur,
      colNamaAyah: namaAyah,
      colNamaIbu: namaIbu,
      colAlamat: alamat,
      colBB: bb,
      colPB: pb,
      colLK: lk,
      colKeterangan: keterangan,
    };
  }

  // Mengubah Map dari database menjadi objek DataBayiBalita
  factory DataBayiBalita.fromMap(Map<String, dynamic> map) {
    return DataBayiBalita(
      id: map[colId],
      namaBayi: map[colNamaBayi],
      nikBayi: map[colNikBayi],
      tanggalLahir: map[colTanggalLahir],
      jenisKelamin: map[colJenisKelamin],
      umur: map[colUmur],
      namaAyah: map[colNamaAyah],
      namaIbu: map[colNamaIbu],
      alamat: map[colAlamat],
      bb: map[colBB],
      pb: map[colPB],
      lk: map[colLK],
      keterangan: map[colKeterangan],
    );
  }
}