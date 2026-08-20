import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:lab5_ex4/models/restaurant.dart';

class RestaurantRepository {
  static const _dbName = 'bangdream_characters.db'; // ชื่อไฟล์ฐานข้อมูล
  static const _tableName = 'characters';            // ชื่อตาราง

  // ===== เปิด / สร้าง database =====
  static Future<Database> _database() async {
    final String path;
    if (kIsWeb) {
      path = _dbName; // บนเว็บใช้ชื่อไฟล์ตรง ๆ
    } else {
      path = join(await getDatabasesPath(), _dbName); // บนมือถือใช้ path เต็ม
    }

    return openDatabase(
      path,
      onCreate: (db, version) {
        // สร้างตารางครั้งแรกที่ติดตั้งแอป
        return db.execute('''
          CREATE TABLE $_tableName(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            menuItems TEXT,
            comment TEXT,
            band TEXT,
            school TEXT,
            imagePath TEXT,
            createdAt TEXT
          )
        ''');
      },
      version: 1,
    );
  }

  // ===== เพิ่มตัวละครใหม่ =====
  static insert({required Restaurant restaurant}) async {
    final db = await _database();
    await db.insert(
      _tableName,
      restaurant.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ===== ดึงรายการทั้งหมด (ใหม่สุดอยู่บน) =====
  static Future<List<Restaurant>> getRestaurants() async {
    final db = await _database();
    final List<Map<String, dynamic>> maps =
        await db.query(_tableName, orderBy: 'id DESC');
    return List.generate(maps.length, (i) {
      return Restaurant(
        id: maps[i]['id'] as int,
        name: maps[i]['name'] as String,
        menuItems: maps[i]['menuItems'] as String,
        comment: maps[i]['comment'] as String,
        band: maps[i]['band'] as String? ?? '',
        school: maps[i]['school'] as String? ?? '',
        imagePath: maps[i]['imagePath'] as String? ?? 'assets/images/1.png',
        createdAt: DateTime.parse(maps[i]['createdAt'] as String),
      );
    });
  }

  // ===== แก้ไขตัวละครตาม id =====
  static update({required Restaurant restaurant}) async {
    final db = await _database();
    await db.update(
      _tableName,
      restaurant.toMap(),
      where: 'id = ?',
      whereArgs: [restaurant.id],
    );
  }

  // ===== ลบตัวละครตาม id =====
  static delete({required Restaurant restaurant}) async {
    final db = await _database();
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [restaurant.id],
    );
  }
}