class IbuHamil {
  static const String tableName = 'ibu_hamil';
  static const String colId = 'id';
  static const String colNikIbu = 'nik_ibu';
  static const String colNoKKIbu = 'no_kk_ibu';
  static const String colNamaIbu = 'nama_ibu';
  static const String colUmurIbu = 'umur_ibu';
  static const String colPendidikanIbu = 'pendidikan_ibu';
  static const String colNoHpIbu = 'no_hp_ibu';
  static const String colNoJknIbu = 'no_jkn_ibu';
  static const String colNamaSuami = 'nama_suami';
  static const String colUmurSuami = 'umur_suami';
  static const String colHamilKe = 'hamil_ke';
  static const String colHpht = 'hpht';
  static const String colHpl = 'hpl';
  static const String colTbCm = 'tb_cm';
  static const String colLilaCm = 'lila_cm';
  static const String colFaktorResiko = 'faktor_resiko';
  static const String colStatusKehamilan = 'status_kehamilan';
  static const String colTanggalUpdateStatus = 'tanggal_update_status';

  int? id;
  String nikIbu;
  String noKkIbu;
  String namaIbu;
  int umurIbu;
  String pendidikanIbu;
  String? noHpIbu;
  String? noJknIbu;
  String namaSuami;
  int? umurSuami; // PERHATIKAN: tipe data di sini sudah benar, `int?`
  int hamilKe;
  String hpht;
  String hpl;
  double tbCm;
  double lilaCm;
  String? faktorResiko;
  String statusKehamilan;
  String tanggalUpdateStatus;

  IbuHamil({
    this.id,
    required this.nikIbu,
    required this.noKkIbu,
    required this.namaIbu,
    required this.umurIbu,
    required this.pendidikanIbu,
    this.noHpIbu,
    this.noJknIbu,
    required this.namaSuami,
    this.umurSuami, // PERHATIKAN: `umurSuami` di konstruktor harus cocok dengan properti `int?`, tidak boleh `required`.
    required this.hamilKe,
    required this.hpht,
    required this.hpl,
    required this.tbCm,
    required this.lilaCm,
    this.faktorResiko,
    required this.statusKehamilan,
    required this.tanggalUpdateStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      colId: id,
      colNikIbu: nikIbu,
      colNoKKIbu: noKkIbu,
      colNamaIbu: namaIbu,
      colUmurIbu: umurIbu,
      colPendidikanIbu: pendidikanIbu,
      colNoHpIbu: noHpIbu,
      colNoJknIbu: noJknIbu,
      colNamaSuami: namaSuami,
      colUmurSuami: umurSuami, // <<-- PERBAIKAN: MENAMBAHKAN KEMBALI `umurSuami`
      colHamilKe: hamilKe,
      colHpht: hpht,
      colHpl: hpl,
      colTbCm: tbCm,
      colLilaCm: lilaCm,
      colFaktorResiko: faktorResiko,
      colStatusKehamilan: statusKehamilan,
      colTanggalUpdateStatus: tanggalUpdateStatus,
    };
  }

  factory IbuHamil.fromMap(Map<String, dynamic> map) {
    return IbuHamil(
      id: map[colId],
      nikIbu: map[colNikIbu],
      noKkIbu: map[colNoKKIbu],
      namaIbu: map[colNamaIbu],
      umurIbu: map[colUmurIbu],
      pendidikanIbu: map[colPendidikanIbu],
      noHpIbu: map[colNoHpIbu],
      noJknIbu: map[colNoJknIbu],
      namaSuami: map[colNamaSuami],
      umurSuami: map[colUmurSuami], // Ini sudah benar
      hamilKe: map[colHamilKe],
      hpht: map[colHpht],
      hpl: map[colHpl],
      tbCm: map[colTbCm],
      lilaCm: map[colLilaCm],
      faktorResiko: map[colFaktorResiko],
      statusKehamilan: map[colStatusKehamilan],
      tanggalUpdateStatus: map[colTanggalUpdateStatus],
    );
  }
}