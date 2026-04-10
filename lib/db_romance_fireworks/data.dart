import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'db_romance_fireworks_entity.dart';
class RomanceFireworksDB extends GetxService {
  static RomanceFireworksDB get to => Get.find();
  late Database _db;
  static const String _dbName = 'romance_fireworks.db';
  static const int _dbVersion = 3;
  static const String _tableSettings = 'app_settings';
  Future<RomanceFireworksDB> init() async {
    await _initDB();
    return this;
  }
  Future<void> _initDB() async {
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      join(dbPath, _dbName),
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableSettings (
        id              INTEGER PRIMARY KEY AUTOINCREMENT,
        sound_enabled   INTEGER NOT NULL DEFAULT 1,
        rocket_visible  INTEGER NOT NULL DEFAULT 1,
        rocket_type     INTEGER NOT NULL DEFAULT 0,
        selected_bg_music INTEGER NOT NULL DEFAULT 0,
        real_scene_category TEXT NOT NULL DEFAULT 'fireworks',
        real_scene_style    TEXT NOT NULL DEFAULT 'random',
        real_scene_color    TEXT NOT NULL DEFAULT 'multicolor',
        real_scene_filter   TEXT NOT NULL DEFAULT 'Normal',
        camera_direction    TEXT NOT NULL DEFAULT 'back',
        updated_at          TEXT NOT NULL
      )
    ''');
  }
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        'ALTER TABLE $_tableSettings ADD COLUMN rocket_type INTEGER NOT NULL DEFAULT 0',
      );
    }
    if (oldVersion < 3) {
      await db.execute(
        'ALTER TABLE $_tableSettings ADD COLUMN selected_bg_music INTEGER NOT NULL DEFAULT 0',
      );
    }
  }
  Future<AppSettings> getSettings() async {
    try {
      final rows = await _db.query(_tableSettings, limit: 1);
      if (rows.isEmpty) {
        final defaults = AppSettings.defaults();
        await insertSettings(defaults);
        return defaults;
      }
      return AppSettings.fromMap(rows.first);
    } catch (e) {
      return AppSettings.defaults();
    }
  }
  Future<void> insertSettings(AppSettings settings) async {
    try {
      await _db.insert(
        _tableSettings,
        settings.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (_) {}
  }
  Future<void> updateSettings(AppSettings settings) async {
    try {
      if (settings.id == null) {
        await insertSettings(settings);
        return;
      }
      await _db.update(
        _tableSettings,
        settings.toMap(),
        where: 'id = ?',
        whereArgs: [settings.id],
      );
    } catch (_) {}
  }
}
