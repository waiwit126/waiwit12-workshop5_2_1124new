import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lab5_ex4/screens/home_screen.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

// ===== จุดเริ่มต้นโปรแกรม =====
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // เตรียม Flutter ให้พร้อมก่อนใช้ plugin

  // ถ้ารันบนเว็บ → ใช้ SQLite แบบที่รองรับเว็บ
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(const MainApp()); // เริ่มรันแอป
}

// ===== Widget หลักของทั้งแอป =====
class MainApp extends StatelessWidget {
  const MainApp({super.key});

  // สีธีม BanG Dream (ม่วง)
  static const _primary = Color.fromARGB(255, 66, 15, 133);   // พื้นหลัง
  static const _dark = Color.fromARGB(255, 36, 28, 92);       // AppBar
  static const _accent = Color.fromARGB(255, 219, 129, 241);  // ปุ่ม / ไฮไลท์

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // ซ่อนแถบ DEBUG
      title: 'BanG Dream Diary',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primary,
          brightness: Brightness.dark, // โหมดมืด
        ).copyWith(
          primary: _primary,
          onPrimary: Colors.white,
          secondary: _accent,
          surface: _dark,
        ),
        // สไตล์ AppBar ทั้งแอป
        appBarTheme: const AppBarTheme(
          backgroundColor: _dark,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        // สไตล์ปุ่ม FAB ทั้งแอป
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: _accent,
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(), // หน้าแรก = หน้าหลัก
    );
  }
}