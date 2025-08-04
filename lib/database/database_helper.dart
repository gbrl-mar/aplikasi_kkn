import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/kartu_keluarga.dart';
import '../model/anggota_keluarga.dart';
import '../model/ibu_hamil.dart';
import '../model/dataBayibalita.dart';
import '../model/laporan_penduduk.dart';
import '../model/kematian_warga.dart';
import '../model/laporan_keluarga.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, 'kartu_keluarga_app.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // ... (Tabel KartuKeluarga, AnggotaKeluarga, IbuHamil, DataBayiBalita, LaporanPenduduk tetap sama)

    // Tabel KartuKeluarga
    await db.execute('''
      CREATE TABLE ${KartuKeluarga.tableName} (
        ${KartuKeluarga.colNoKK} TEXT PRIMARY KEY,
        ${KartuKeluarga.colNamaKepalaKeluarga} TEXT,
        ${KartuKeluarga.colAlamat} TEXT,
        ${KartuKeluarga.colRt} TEXT,
        ${KartuKeluarga.colRw} TEXT,
        ${KartuKeluarga.colDesaKelurahan} TEXT,
        ${KartuKeluarga.colKecamatan} TEXT,
        ${KartuKeluarga.colKabupatenKota} TEXT,
        ${KartuKeluarga.colProvinsi} TEXT,
        ${KartuKeluarga.colKodePos} TEXT,
        ${KartuKeluarga.colPathGambarKK} TEXT
      )
    ''');

    // Tabel AnggotaKeluarga
    await db.execute('''
      CREATE TABLE ${AnggotaKeluarga.tableName} (
        ${AnggotaKeluarga.colNik} TEXT PRIMARY KEY,
        ${AnggotaKeluarga.colNoKK} TEXT,
        ${AnggotaKeluarga.colNamaLengkap} TEXT,
        ${AnggotaKeluarga.colJenisKelamin} TEXT,
        ${AnggotaKeluarga.colTempatLahir} TEXT,
        ${AnggotaKeluarga.colTanggalLahir} TEXT,
        ${AnggotaKeluarga.colAgama} TEXT,
        ${AnggotaKeluarga.colPendidikan} TEXT,
        ${AnggotaKeluarga.colJenisPekerjaan} TEXT,
        ${AnggotaKeluarga.colStatusPerkawinan} TEXT,
        ${AnggotaKeluarga.colTanggalPerkawinan} TEXT,
        ${AnggotaKeluarga.colStatusHubunganDalamKeluarga} TEXT,
        ${AnggotaKeluarga.colKewarganegaraan} TEXT,
        ${AnggotaKeluarga.colNamaAyah} TEXT,
        ${AnggotaKeluarga.colNamaIbu} TEXT,
        FOREIGN KEY (${AnggotaKeluarga.colNoKK}) REFERENCES ${KartuKeluarga.tableName}(${KartuKeluarga.colNoKK}) ON DELETE CASCADE
      )
    ''');

    // Tabel IbuHamil
    await db.execute('''
      CREATE TABLE ${IbuHamil.tableName} (
        ${IbuHamil.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${IbuHamil.colNikIbu} TEXT,
        ${IbuHamil.colNoKKIbu} TEXT,
        ${IbuHamil.colNamaIbu} TEXT,
        ${IbuHamil.colUmurIbu} INTEGER,
        ${IbuHamil.colPendidikanIbu} TEXT,
        ${IbuHamil.colNoHpIbu} TEXT,
        ${IbuHamil.colNoJknIbu} TEXT,
        ${IbuHamil.colNamaSuami} TEXT,
        ${IbuHamil.colUmurSuami} INTEGER,
        ${IbuHamil.colHamilKe} INTEGER,
        ${IbuHamil.colHpht} TEXT,
        ${IbuHamil.colHpl} TEXT,
        ${IbuHamil.colTbCm} REAL,
        ${IbuHamil.colLilaCm} REAL,
        ${IbuHamil.colFaktorResiko} TEXT,
        ${IbuHamil.colStatusKehamilan} TEXT,
        ${IbuHamil.colTanggalUpdateStatus} TEXT,
        FOREIGN KEY (${IbuHamil.colNikIbu}) REFERENCES ${AnggotaKeluarga.tableName}(${AnggotaKeluarga.colNik}) ON DELETE CASCADE,
        FOREIGN KEY (${IbuHamil.colNoKKIbu}) REFERENCES ${KartuKeluarga.tableName}(${KartuKeluarga.colNoKK}) ON DELETE CASCADE
      )
    ''');

    // Tabel DataBayiBalita
    await db.execute('''
      CREATE TABLE ${DataBayiBalita.tableName} (
        ${DataBayiBalita.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DataBayiBalita.colNamaBayi} TEXT,
        ${DataBayiBalita.colNikBayi} TEXT,
        ${DataBayiBalita.colTanggalLahir} TEXT,
        ${DataBayiBalita.colJenisKelamin} TEXT,
        ${DataBayiBalita.colUmur} INTEGER,
        ${DataBayiBalita.colNamaAyah} TEXT,
        ${DataBayiBalita.colNamaIbu} TEXT,
        ${DataBayiBalita.colAlamat} TEXT,
        ${DataBayiBalita.colBB} REAL,
        ${DataBayiBalita.colPB} REAL,
        ${DataBayiBalita.colLK} REAL,
        ${DataBayiBalita.colKeterangan} TEXT
      )
    ''');

    // Tabel LaporanPenduduk
    await db.execute('''
      CREATE TABLE ${LaporanPenduduk.tableName} (
        ${LaporanPenduduk.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${LaporanPenduduk.colBulan} TEXT,
        ${LaporanPenduduk.colTahun} INTEGER,
        ${LaporanPenduduk.colAwalBulanLaki} INTEGER,
        ${LaporanPenduduk.colAwalBulanPerempuan} INTEGER,
        ${LaporanPenduduk.colAwalBulanJumlah} INTEGER,
        ${LaporanPenduduk.colLahirLaki} INTEGER,
        ${LaporanPenduduk.colLahirPerempuan} INTEGER,
        ${LaporanPenduduk.colLahirJumlah} INTEGER,
        ${LaporanPenduduk.colDatangLaki} INTEGER,
        ${LaporanPenduduk.colDatangPerempuan} INTEGER,
        ${LaporanPenduduk.colDatangJumlah} INTEGER,
        ${LaporanPenduduk.colPindahLaki} INTEGER,
        ${LaporanPenduduk.colPindahPerempuan} INTEGER,
        ${LaporanPenduduk.colPindahJumlah} INTEGER,
        ${LaporanPenduduk.colMatiLaki} INTEGER,
        ${LaporanPenduduk.colMatiPerempuan} INTEGER,
        ${LaporanPenduduk.colMatiJumlah} INTEGER,
        ${LaporanPenduduk.colAkhirBulanLaki} INTEGER,
        ${LaporanPenduduk.colAkhirBulanPerempuan} INTEGER,
        ${LaporanPenduduk.colAkhirBulanJumlah} INTEGER
      )
    ''');

  
    await db.execute('''
      CREATE TABLE ${LaporanKeluarga.tableName} (
        ${LaporanKeluarga.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${LaporanKeluarga.colBulan} TEXT,
        ${LaporanKeluarga.colTahun} INTEGER,
        ${LaporanKeluarga.colAwalBulanLaki} INTEGER,
        ${LaporanKeluarga.colAwalBulanPerempuan} INTEGER,
        ${LaporanKeluarga.colDatangLaki} INTEGER,
        ${LaporanKeluarga.colDatangPerempuan} INTEGER,
        ${LaporanKeluarga.colPindahLaki} INTEGER,
        ${LaporanKeluarga.colPindahPerempuan} INTEGER,
        ${LaporanKeluarga.colMatiLaki} INTEGER,
        ${LaporanKeluarga.colMatiPerempuan} INTEGER,
        ${LaporanKeluarga.colPemekaranLaki} INTEGER,
        ${LaporanKeluarga.colPemekaranPerempuan} INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE ${KematianWarga.tableName} (
        ${KematianWarga.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${KematianWarga.colNikWarga} TEXT,
        ${KematianWarga.colNoKKWarga} TEXT,
        ${KematianWarga.colNamaWarga} TEXT,
        ${KematianWarga.colTanggalKematian} TEXT,
        ${KematianWarga.colTempatKematian} TEXT,
        ${KematianWarga.colPenyebabKematian} TEXT,
        ${KematianWarga.colUmurSaatMeninggal} INTEGER,
        ${KematianWarga.colStatusPemakaman} TEXT,
        ${KematianWarga.colTanggalPemakaman} TEXT,
        ${KematianWarga.colLokasiPemakaman} TEXT,
        FOREIGN KEY (${KematianWarga.colNikWarga}) REFERENCES ${AnggotaKeluarga.tableName}(${AnggotaKeluarga.colNik}) ON DELETE CASCADE,
        FOREIGN KEY (${KematianWarga.colNoKKWarga}) REFERENCES ${KartuKeluarga.tableName}(${KartuKeluarga.colNoKK}) ON DELETE CASCADE
      )
    ''');
  }

  // --- Operasi CRUD untuk KartuKeluarga ---
  // ... (kode Anda untuk KartuKeluarga tidak berubah)
  Future<int> insertKartuKeluarga(KartuKeluarga kk) async {
    final db = await database;
    return await db.insert(
      KartuKeluarga.tableName,
      kk.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  Future<List<KartuKeluarga>> getKartuKeluarga() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(KartuKeluarga.tableName);
    return List.generate(maps.length, (i) {
      return KartuKeluarga.fromMap(maps[i]);
    });
  }
  Future<KartuKeluarga?> getKartuKeluargaByNoKK(String noKK) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      KartuKeluarga.tableName,
      where: '${KartuKeluarga.colNoKK} = ?',
      whereArgs: [noKK],
    );
    if (maps.isNotEmpty) {
      return KartuKeluarga.fromMap(maps.first);
    }
    return null;
  }
  Future<List<KartuKeluarga>> searchKartuKeluargaByNamaKepala(String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      KartuKeluarga.tableName,
      where: '${KartuKeluarga.colNamaKepalaKeluarga} LIKE ?',
      whereArgs: ['%$query%'],
    );
    return List.generate(maps.length, (i) {
      return KartuKeluarga.fromMap(maps[i]);
    });
  }
  Future<int> updateKartuKeluarga(KartuKeluarga kk) async {
    final db = await database;
    return await db.update(
      KartuKeluarga.tableName,
      kk.toMap(),
      where: '${KartuKeluarga.colNoKK} = ?',
      whereArgs: [kk.noKK],
    );
  }
  Future<int> deleteKartuKeluarga(String noKK) async {
    final db = await database;
    return await db.delete(
      KartuKeluarga.tableName,
      where: '${KartuKeluarga.colNoKK} = ?',
      whereArgs: [noKK],
    );
  }

  // --- Operasi CRUD untuk AnggotaKeluarga ---
  // ... (kode Anda untuk AnggotaKeluarga tidak berubah)

  Future<List<AnggotaKeluarga>> getAnggotaKeluargaByRtAndNama({
    String? rt,
    String? namaLengkap,
  }) async {
    final db = await database;
    List<Map<String, dynamic>> maps = [];

    // Jika hanya RT yang dipilih atau keduanya
    if (rt != null && rt.isNotEmpty) {
      // Dapatkan semua KK yang ada di RT tersebut
      final List<Map<String, dynamic>> kkMaps = await db.query(
        KartuKeluarga.tableName,
        where: '${KartuKeluarga.colRt} = ?',
        whereArgs: [rt],
      );

      // Kumpulkan semua no_kk dari hasil query
      List<String> noKkList = kkMaps.map((kkMap) => kkMap[KartuKeluarga.colNoKK] as String).toList();

      if (noKkList.isEmpty) {
        return []; // Tidak ada KK di RT ini, jadi tidak ada anggota
      }

      // Buat query untuk anggota keluarga
      String whereClause = '${AnggotaKeluarga.colNoKK} IN (${List.filled(noKkList.length, '?').join(',')})';
      List<dynamic> whereArgs = List.from(noKkList);

      if (namaLengkap != null && namaLengkap.isNotEmpty) {
        whereClause += ' AND ${AnggotaKeluarga.colNamaLengkap} LIKE ?';
        whereArgs.add('%$namaLengkap%');
      }
      
      maps = await db.query(
        AnggotaKeluarga.tableName,
        where: whereClause,
        whereArgs: whereArgs,
        orderBy: AnggotaKeluarga.colNamaLengkap, // Urutkan berdasarkan nama
      );

    } else if (namaLengkap != null && namaLengkap.isNotEmpty) {
      // Jika hanya nama yang diisi (tidak ada filter RT spesifik)
      maps = await db.query(
        AnggotaKeluarga.tableName,
        where: '${AnggotaKeluarga.colNamaLengkap} LIKE ?',
        whereArgs: ['%$namaLengkap%'],
        orderBy: AnggotaKeluarga.colNamaLengkap,
      );
    } else {
      // Jika tidak ada filter, ambil semua anggota keluarga
      maps = await db.query(AnggotaKeluarga.tableName, orderBy: AnggotaKeluarga.colNamaLengkap);
    }

    return List.generate(maps.length, (i) {
      return AnggotaKeluarga.fromMap(maps[i]);
    });
  }

  Future<int> insertAnggotaKeluarga(AnggotaKeluarga anggota) async {
    final db = await database;
    return await db.insert(
      AnggotaKeluarga.tableName,
      anggota.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  Future<List<AnggotaKeluarga>> getAnggotaKeluargaByNoKK(String noKK) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      AnggotaKeluarga.tableName,
      where: '${AnggotaKeluarga.colNoKK} = ?',
      whereArgs: [noKK],
    );
    return List.generate(maps.length, (i) {
      return AnggotaKeluarga.fromMap(maps[i]);
    });
  }
  Future<AnggotaKeluarga?> getAnggotaKeluargaByNik(String nik) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      AnggotaKeluarga.tableName,
      where: '${AnggotaKeluarga.colNik} = ?',
      whereArgs: [nik],
    );
    if (maps.isNotEmpty) {
      return AnggotaKeluarga.fromMap(maps.first);
    }
    return null;
  }
  Future<int> updateAnggotaKeluarga(AnggotaKeluarga anggota) async {
    final db = await database;
    return await db.update(
      AnggotaKeluarga.tableName,
      anggota.toMap(),
      where: '${AnggotaKeluarga.colNik} = ?',
      whereArgs: [anggota.nik],
    );
  }
  Future<int> deleteAnggotaKeluarga(String nik) async {
    final db = await database;
    return await db.delete(
      AnggotaKeluarga.tableName,
      where: '${AnggotaKeluarga.colNik} = ?',
      whereArgs: [nik],
    );
  }

  // --- Operasi CRUD untuk IbuHamil ---
  // ... (kode Anda untuk IbuHamil tidak berubah)
  Future<int> insertIbuHamil(IbuHamil ibuHamil) async {
    final db = await database;
    return await db.insert(IbuHamil.tableName, ibuHamil.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }
  Future<List<IbuHamil>> getIbuHamil() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(IbuHamil.tableName);
    return List.generate(maps.length, (i) {
      return IbuHamil.fromMap(maps[i]);
    });
  }
  Future<IbuHamil?> getIbuHamilById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      IbuHamil.tableName,
      where: '${IbuHamil.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return IbuHamil.fromMap(maps.first);
    }
    return null;
  }
  Future<List<IbuHamil>> getIbuHamilByNik(String nikIbu) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      IbuHamil.tableName,
      where: '${IbuHamil.colNikIbu} = ?',
      whereArgs: [nikIbu],
    );
    return List.generate(maps.length, (i) {
      return IbuHamil.fromMap(maps[i]);
    });
  }
  Future<int> updateIbuHamil(IbuHamil ibuHamil) async {
    final db = await database;
    return await db.update(
      IbuHamil.tableName,
      ibuHamil.toMap(),
      where: '${IbuHamil.colId} = ?',
      whereArgs: [ibuHamil.id],
    );
  }
  Future<int> deleteIbuHamil(int id) async {
    final db = await database;
    return await db.delete(
      IbuHamil.tableName,
      where: '${IbuHamil.colId} = ?',
      whereArgs: [id],
    );
  }

  // --- Operasi CRUD untuk DataBayiBalita ---
  // ... (kode Anda untuk DataBayiBalita tidak berubah)
  Future<int> insertDataBayiBalita(DataBayiBalita bayiBalita) async {
    final db = await database;
    return await db.insert(DataBayiBalita.tableName, bayiBalita.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }
  Future<List<DataBayiBalita>> getDataBayiBalita() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(DataBayiBalita.tableName);
    return List.generate(maps.length, (i) {
      return DataBayiBalita.fromMap(maps[i]);
    });
  }
  Future<DataBayiBalita?> getDataBayiBalitaById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      DataBayiBalita.tableName,
      where: '${DataBayiBalita.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return DataBayiBalita.fromMap(maps.first);
    }
    return null;
  }
  Future<List<DataBayiBalita>> getDataBayiBalitaByNik(String nikBayi) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      DataBayiBalita.tableName,
      where: '${DataBayiBalita.colNikBayi} = ?',
      whereArgs: [nikBayi],
    );
    return List.generate(maps.length, (i) {
      return DataBayiBalita.fromMap(maps[i]);
    });
  }
  Future<int> updateDataBayiBalita(DataBayiBalita bayiBalita) async {
    final db = await database;
    return await db.update(
      DataBayiBalita.tableName,
      bayiBalita.toMap(),
      where: '${DataBayiBalita.colId} = ?',
      whereArgs: [bayiBalita.id],
    );
  }
  Future<int> deleteDataBayiBalita(int id) async {
    final db = await database;
    return await db.delete(
      DataBayiBalita.tableName,
      where: '${DataBayiBalita.colId} = ?',
      whereArgs: [id],
    );
  }

  // --- Operasi CRUD untuk LaporanPenduduk ---
  // ... (kode Anda untuk LaporanPenduduk tidak berubah)
  Future<int> insertLaporanPenduduk(LaporanPenduduk laporan) async {
    final db = await database;
    return await db.insert(LaporanPenduduk.tableName, laporan.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }
  Future<List<LaporanPenduduk>> getLaporanPenduduk() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(LaporanPenduduk.tableName);
    return List.generate(maps.length, (i) {
      return LaporanPenduduk.fromMap(maps[i]);
    });
  }
  Future<LaporanPenduduk?> getLaporanPendudukByBulanTahun(String bulan, int tahun) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      LaporanPenduduk.tableName,
      where: '${LaporanPenduduk.colBulan} = ? AND ${LaporanPenduduk.colTahun} = ?',
      whereArgs: [bulan, tahun],
    );
    if (maps.isNotEmpty) {
      return LaporanPenduduk.fromMap(maps.first);
    }
    return null;
  }
  Future<int> updateLaporanPenduduk(LaporanPenduduk laporan) async {
    final db = await database;
    return await db.update(
      LaporanPenduduk.tableName,
      laporan.toMap(),
      where: '${LaporanPenduduk.colId} = ?',
      whereArgs: [laporan.id],
    );
  }
  Future<int> deleteLaporanPenduduk(int id) async {
    final db = await database;
    return await db.delete(
      LaporanPenduduk.tableName,
      where: '${LaporanPenduduk.colId} = ?',
      whereArgs: [id],
    );
  }

  // --- Operasi CRUD untuk LaporanKeluarga (BARU) ---
  Future<int> insertLaporanKeluarga(LaporanKeluarga laporan) async {
    final db = await database;
    return await db.insert(LaporanKeluarga.tableName, laporan.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }
  Future<List<LaporanKeluarga>> getLaporanKeluarga() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(LaporanKeluarga.tableName);
    return List.generate(maps.length, (i) {
      return LaporanKeluarga.fromMap(maps[i]);
    });
  }
  Future<LaporanKeluarga?> getLaporanKeluargaByBulanTahun(String bulan, int tahun) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      LaporanKeluarga.tableName,
      where: '${LaporanKeluarga.colBulan} = ? AND ${LaporanKeluarga.colTahun} = ?',
      whereArgs: [bulan, tahun],
    );
    if (maps.isNotEmpty) {
      return LaporanKeluarga.fromMap(maps.first);
    }
    return null;
  }
  Future<int> updateLaporanKeluarga(LaporanKeluarga laporan) async {
    final db = await database;
    return await db.update(
      LaporanKeluarga.tableName,
      laporan.toMap(),
      where: '${LaporanKeluarga.colId} = ?',
      whereArgs: [laporan.id],
    );
  }
  Future<int> deleteLaporanKeluarga(int id) async {
    final db = await database;
    return await db.delete(
      LaporanKeluarga.tableName,
      where: '${LaporanKeluarga.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<int> insertKematianWarga(KematianWarga kematian) async {
    final db = await database;
    return await db.insert(KematianWarga.tableName, kematian.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<KematianWarga>> getKematianWarga() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(KematianWarga.tableName);
    return List.generate(maps.length, (i) {
      return KematianWarga.fromMap(maps[i]);
    });
  }

  Future<KematianWarga?> getKematianWargaById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      KematianWarga.tableName,
      where: '${KematianWarga.colId} = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return KematianWarga.fromMap(maps.first);
    }
    return null;
  }
  
  Future<List<KematianWarga>> getKematianWargaByNik(String nikWarga) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      KematianWarga.tableName,
      where: '${KematianWarga.colNikWarga} = ?',
      whereArgs: [nikWarga],
    );
    return List.generate(maps.length, (i) {
      return KematianWarga.fromMap(maps[i]);
    });
  }

  Future<int> updateKematianWarga(KematianWarga kematian) async {
    final db = await database;
    return await db.update(
      KematianWarga.tableName,
      kematian.toMap(),
      where: '${KematianWarga.colId} = ?',
      whereArgs: [kematian.id],
    );
  }

  Future<int> deleteKematianWarga(int id) async {
    final db = await database;
    return await db.delete(
      KematianWarga.tableName,
      where: '${KematianWarga.colId} = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getAnggotaPendudukForReport({
    String? rt,
    String? namaLengkap, // Jika nanti ada search bar di laporan ini
  }) async {
    final db = await database;
    List<dynamic> whereArgs = [];
    String whereClause = '';

    List<String> conditions = [];

    // Lakukan JOIN antara AnggotaKeluarga dan KartuKeluarga
    String query = '''
      SELECT 
        ak.${AnggotaKeluarga.colNik}, 
        ak.${AnggotaKeluarga.colNamaLengkap}, 
        ak.${AnggotaKeluarga.colNoKK}, 
        ak.${AnggotaKeluarga.colPendidikan}, 
        ak.${AnggotaKeluarga.colJenisPekerjaan}, 
        ak.${AnggotaKeluarga.colTanggalLahir}, 
        ak.${AnggotaKeluarga.colTempatLahir}, 
        ak.${AnggotaKeluarga.colStatusHubunganDalamKeluarga}, 
        ak.${AnggotaKeluarga.colNamaAyah}, 
        ak.${AnggotaKeluarga.colNamaIbu},
        kk.${KartuKeluarga.colDesaKelurahan} -- Ambil desa/kelurahan dari KK
      FROM ${AnggotaKeluarga.tableName} ak
      JOIN ${KartuKeluarga.tableName} kk 
      ON ak.${AnggotaKeluarga.colNoKK} = kk.${KartuKeluarga.colNoKK}
    ''';

    if (rt != null && rt.isNotEmpty && rt != 'Semua RT') { // Tambahan filter 'Semua RT'
      conditions.add('kk.${KartuKeluarga.colRt} = ?');
      whereArgs.add(rt);
    }

    if (namaLengkap != null && namaLengkap.isNotEmpty) {
      conditions.add('ak.${AnggotaKeluarga.colNamaLengkap} LIKE ?');
      whereArgs.add('%$namaLengkap%');
    }

    if (conditions.isNotEmpty) {
      whereClause = ' WHERE ' + conditions.join(' AND ');
    }

    query += whereClause + ' ORDER BY kk.${KartuKeluarga.colRt}, ak.${AnggotaKeluarga.colNamaLengkap}';

    final List<Map<String, dynamic>> maps = await db.rawQuery(query, whereArgs);
    return maps; // Mengembalikan List<Map> langsung
  }

  Future<List<Map<String, dynamic>>> getKematianWargaForReport({
    String? rt,
  }) async {
    final db = await database;
    List<dynamic> whereArgs = [];
    String whereClause = '';

    List<String> conditions = [];

    // Query dengan JOIN ke tabel KartuKeluarga
    String query = '''
      SELECT 
        kw.${KematianWarga.colId},
        kw.${KematianWarga.colNikWarga},
        kw.${KematianWarga.colNoKKWarga},
        kw.${KematianWarga.colNamaWarga},
        kw.${KematianWarga.colTanggalKematian},
        kw.${KematianWarga.colTempatKematian},
        kw.${KematianWarga.colPenyebabKematian},
        kw.${KematianWarga.colUmurSaatMeninggal},
        kw.${KematianWarga.colStatusPemakaman},
        kw.${KematianWarga.colTanggalPemakaman},
        kw.${KematianWarga.colLokasiPemakaman},
        kk.${KartuKeluarga.colRt},
        kk.${KartuKeluarga.colDesaKelurahan}
      FROM ${KematianWarga.tableName} kw
      JOIN ${KartuKeluarga.tableName} kk 
      ON kw.${KematianWarga.colNoKKWarga} = kk.${KartuKeluarga.colNoKK}
    ''';

    if (rt != null && rt.isNotEmpty && rt != 'Semua RT') {
      conditions.add('kk.${KartuKeluarga.colRt} = ?');
      whereArgs.add(rt);
    }

    if (conditions.isNotEmpty) {
      whereClause = ' WHERE ' + conditions.join(' AND ');
    }

    query += whereClause + ' ORDER BY kk.${KartuKeluarga.colRt}, kw.${KematianWarga.colNamaWarga}';

    final List<Map<String, dynamic>> maps = await db.rawQuery(query, whereArgs);
    return maps;
  }
}