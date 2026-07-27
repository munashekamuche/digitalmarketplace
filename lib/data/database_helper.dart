import 'dart:convert';
import 'dart:math';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/crop.dart';
import '../models/farm.dart';
import '../models/supplier.dart';
import 'seed_data.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'agrimarket.db';
  static const _dbVersion = 1;
  static const _uuid = Uuid();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE crops (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        image_emoji TEXT NOT NULL,
        soil_types TEXT NOT NULL,
        rainfall TEXT NOT NULL,
        temperature TEXT NOT NULL,
        growing_season TEXT NOT NULL,
        required_inputs TEXT NOT NULL,
        suitable_districts TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE suppliers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        district TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        rating REAL NOT NULL,
        products TEXT NOT NULL,
        phone TEXT NOT NULL,
        is_open INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE farms (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        district TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        size_hectares REAL NOT NULL,
        soil_type TEXT NOT NULL,
        registered_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE activity_log (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        icon TEXT NOT NULL,
        title TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await _seed(db);
  }

  Future<void> _seed(Database db) async {
    final batch = db.batch();

    for (final crop in SeedData.crops) {
      batch.insert('crops', _cropToMap(crop));
    }
    for (final supplier in SeedData.suppliers) {
      batch.insert('suppliers', _supplierToMap(supplier));
    }
    batch.insert('farms', _farmToMap(SeedData.defaultFarm));
    batch.insert('activity_log', {
      'icon': 'grass',
      'title': 'Initial crop database seeded',
      'created_at': DateTime.now().toIso8601String(),
    });
    batch.insert('activity_log', {
      'icon': 'store',
      'title': 'Supplier directory loaded',
      'created_at': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
    });
    batch.insert('activity_log', {
      'icon': 'person_add',
      'title': 'Sample farm registered in Marondera',
      'created_at': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    });

    await batch.commit(noResult: true);
  }

  // ── Crops ──────────────────────────────────────────────

  Future<List<Crop>> getCrops({String? query, String? category}) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];

    if (query != null && query.trim().isNotEmpty) {
      where.add('(name LIKE ? OR description LIKE ? OR category LIKE ?)');
      final q = '%${query.trim()}%';
      args.addAll([q, q, q]);
    }
    if (category != null && category != 'All') {
      where.add('category = ?');
      args.add(category);
    }

    final rows = await db.query(
      'crops',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'name ASC',
    );
    return rows.map(_cropFromMap).toList();
  }

  Future<Crop?> getCropById(String id) async {
    final db = await database;
    final rows = await db.query('crops', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return _cropFromMap(rows.first);
  }

  Future<void> insertCrop(Crop crop) async {
    final db = await database;
    final id = crop.id.isEmpty ? _uuid.v4() : crop.id;
    await db.insert('crops', _cropToMap(crop.copyWith(id: id)));
    await _log('grass', 'Crop "${crop.name}" added');
  }

  Future<void> updateCrop(Crop crop) async {
    final db = await database;
    await db.update('crops', _cropToMap(crop), where: 'id = ?', whereArgs: [crop.id]);
    await _log('grass', 'Crop "${crop.name}" updated');
  }

  Future<void> deleteCrop(String id) async {
    final db = await database;
    final crop = await getCropById(id);
    await db.delete('crops', where: 'id = ?', whereArgs: [id]);
    if (crop != null) await _log('grass', 'Crop "${crop.name}" deleted');
  }

  Future<int> cropCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM crops');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  List<Crop> getRecommendations(List<Crop> crops, String district, String soilType) {
    return crops.map((crop) {
      var score = 50;
      if (crop.suitableDistricts.contains(district)) score += 30;
      if (crop.soilTypes.contains(soilType)) score += 20;
      return crop.copyWith(suitabilityScore: score.clamp(0, 100));
    }).toList()
      ..sort((a, b) => b.suitabilityScore.compareTo(a.suitabilityScore));
  }

  // ── Suppliers ──────────────────────────────────────────

  Future<List<Supplier>> getSuppliers({Farm? farm, List<String>? inputs}) async {
    final db = await database;
    final rows = await db.query('suppliers', orderBy: 'name ASC');
    var suppliers = rows.map((row) {
      final supplier = _supplierFromMap(row);
      if (farm != null) {
        return supplier.copyWith(
          distanceKm: _haversineKm(
            farm.latitude,
            farm.longitude,
            supplier.latitude,
            supplier.longitude,
          ),
        );
      }
      return supplier;
    }).toList();

    if (inputs != null && inputs.isNotEmpty) {
      suppliers = suppliers.where((s) {
        return s.products.any(
          (p) => inputs.any(
            (i) => p.toLowerCase().contains(i.split(' ').first.toLowerCase()),
          ),
        );
      }).toList();
    }

    suppliers.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return suppliers;
  }

  Future<Supplier?> getSupplierById(String id) async {
    final db = await database;
    final rows = await db.query('suppliers', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return _supplierFromMap(rows.first);
  }

  Future<void> insertSupplier(Supplier supplier) async {
    final db = await database;
    final id = supplier.id.isEmpty ? _uuid.v4() : supplier.id;
    await db.insert('suppliers', _supplierToMap(supplier.copyWith(id: id)));
    await _log('store', 'Supplier "${supplier.name}" added');
  }

  Future<void> updateSupplier(Supplier supplier) async {
    final db = await database;
    await db.update(
      'suppliers',
      _supplierToMap(supplier),
      where: 'id = ?',
      whereArgs: [supplier.id],
    );
    await _log('store', 'Supplier "${supplier.name}" updated');
  }

  Future<void> deleteSupplier(String id) async {
    final db = await database;
    final supplier = await getSupplierById(id);
    await db.delete('suppliers', where: 'id = ?', whereArgs: [id]);
    if (supplier != null) await _log('store', 'Supplier "${supplier.name}" deleted');
  }

  Future<int> supplierCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) AS c FROM suppliers');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // ── Farms ──────────────────────────────────────────────

  Future<Farm?> getFarm() async {
    final db = await database;
    final rows = await db.query('farms', orderBy: 'registered_at DESC', limit: 1);
    if (rows.isEmpty) return null;
    return _farmFromMap(rows.first);
  }

  Future<void> saveFarm(Farm farm) async {
    final db = await database;
    await db.delete('farms');
    final id = farm.id.isEmpty ? _uuid.v4() : farm.id;
    await db.insert('farms', _farmToMap(farm.copyWith(id: id)));
    await _log('person_add', 'Farm "${farm.name}" registered in ${farm.district}');
  }

  Future<void> deleteFarm() async {
    final db = await database;
    await db.delete('farms');
  }

  // ── Activity ───────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getRecentActivity({int limit = 10}) async {
    final db = await database;
    return db.query('activity_log', orderBy: 'created_at DESC', limit: limit);
  }

  Future<void> _log(String icon, String title) async {
    final db = await database;
    await db.insert('activity_log', {
      'icon': icon,
      'title': title,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // ── Helpers ────────────────────────────────────────────

  Map<String, dynamic> _cropToMap(Crop crop) => {
        'id': crop.id,
        'name': crop.name,
        'category': crop.category,
        'description': crop.description,
        'image_emoji': crop.imageEmoji,
        'soil_types': jsonEncode(crop.soilTypes),
        'rainfall': crop.rainfall,
        'temperature': crop.temperature,
        'growing_season': crop.growingSeason,
        'required_inputs': jsonEncode(crop.requiredInputs),
        'suitable_districts': jsonEncode(crop.suitableDistricts),
      };

  Crop _cropFromMap(Map<String, dynamic> map) => Crop(
        id: map['id'] as String,
        name: map['name'] as String,
        category: map['category'] as String,
        description: map['description'] as String,
        imageEmoji: map['image_emoji'] as String,
        soilTypes: _decodeList(map['soil_types']),
        rainfall: map['rainfall'] as String,
        temperature: map['temperature'] as String,
        growingSeason: map['growing_season'] as String,
        requiredInputs: _decodeList(map['required_inputs']),
        suitableDistricts: _decodeList(map['suitable_districts']),
      );

  Map<String, dynamic> _supplierToMap(Supplier s) => {
        'id': s.id,
        'name': s.name,
        'location': s.location,
        'district': s.district,
        'latitude': s.latitude,
        'longitude': s.longitude,
        'rating': s.rating,
        'products': jsonEncode(s.products),
        'phone': s.phone,
        'is_open': s.isOpen ? 1 : 0,
      };

  Supplier _supplierFromMap(Map<String, dynamic> map) => Supplier(
        id: map['id'] as String,
        name: map['name'] as String,
        location: map['location'] as String,
        district: map['district'] as String,
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
        distanceKm: 0,
        rating: (map['rating'] as num).toDouble(),
        products: _decodeList(map['products']),
        phone: map['phone'] as String,
        isOpen: (map['is_open'] as int) == 1,
      );

  Map<String, dynamic> _farmToMap(Farm farm) => {
        'id': farm.id,
        'name': farm.name,
        'district': farm.district,
        'latitude': farm.latitude,
        'longitude': farm.longitude,
        'size_hectares': farm.sizeHectares,
        'soil_type': farm.soilType,
        'registered_at': farm.registeredAt.toIso8601String(),
      };

  Farm _farmFromMap(Map<String, dynamic> map) => Farm(
        id: map['id'] as String,
        name: map['name'] as String,
        district: map['district'] as String,
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
        sizeHectares: (map['size_hectares'] as num).toDouble(),
        soilType: map['soil_type'] as String,
        registeredAt: DateTime.parse(map['registered_at'] as String),
      );

  List<String> _decodeList(dynamic value) {
    if (value == null) return [];
    final decoded = jsonDecode(value as String);
    return (decoded as List).map((e) => e.toString()).toList();
  }

  double _haversineKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return double.parse((r * c).toStringAsFixed(1));
  }

  double _toRad(double deg) => deg * pi / 180;

  Future<void> ensureInitialized() async {
    await database;
  }
}
