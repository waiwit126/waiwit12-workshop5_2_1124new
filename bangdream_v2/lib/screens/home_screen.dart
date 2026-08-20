import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lab5_ex4/models/restaurant.dart';
import 'package:lab5_ex4/repository/restaurant_repository.dart';
import 'package:lab5_ex4/screens/add-restaurant/add_restaurant_screen.dart';
import 'package:lab5_ex4/screens/widgets/item_restaurant.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 66, 15, 133),

      // ===== แถบด้านบน =====
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 36, 28, 92),
        centerTitle: true,
        elevation: 0,
        title: ShaderMask(
          // ชื่อแอปแบบไล่สี
          shaderCallback: (bounds) {
            return const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFAEDCFF),
                Color(0xFFB388FF),
                Color(0xFF7B68EE),
                Color(0xFF3D2C8D),
              ],
            ).createShader(bounds);
          },
          child: Text(
            "วง BanG Dream ที่คุณชอบ",
            style: GoogleFonts.itim(
              textStyle: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.1,
              ),
            ),
          ),
        ),
        actions: [
          // ปุ่มรีเฟรช → ดึงข้อมูลใหม่
          IconButton(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),

      // ===== เนื้อหาหลัก =====
      body: FutureBuilder<List<Restaurant>>(
        future: RestaurantRepository.getRestaurants(), // ดึงข้อมูลจาก SQLite
        builder: (context, snapshot) {
          // กำลังโหลด
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFFB388FF)),
            );
          }
          // เกิด error
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'เกิดข้อผิดพลาด: ${snapshot.error}',
                style: const TextStyle(color: Colors.white70),
              ),
            );
          }
          // ยังไม่มีข้อมูล → แสดงหน้าว่าง
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _EmptyState(onAdd: () => _openAddScreen(context));
          }
          // มีข้อมูล → แสดงลิสต์
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            itemCount: snapshot.data!.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) => ItemRestaurant(
              restaurant: snapshot.data![index],
              onChanged: () => setState(() {}), // หลังแก้ไข/ลบ ให้รีเฟรช
            ),
          );
        },
      ),

      // ===== ปุ่มเพิ่มตัวละคร =====
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddScreen(context),
        backgroundColor: const Color.fromARGB(255, 219, 129, 241),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('เพิ่มตัวละคร', style: GoogleFonts.itim(fontSize: 16)),
      ),
    );
  }

  // เปิดหน้าเพิ่มตัวละคร (restaurant: null = โหมดเพิ่ม)
  void _openAddScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddRestaurantScreen(restaurant: null),
      ),
    ).then((_) => setState(() {})); // กลับมาแล้วรีเฟรชลิสต์
  }
}

// ===== หน้าว่างเมื่อยังไม่มีตัวละคร =====
class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 97, 51, 182),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFB388FF), width: 2),
              ),
              child: const Icon(Icons.music_note, size: 48, color: Colors.white70),
            ),
            const SizedBox(height: 20),
            Text(
              'ยังไม่มีตัวละครที่บันทึกไว้',
              style: GoogleFonts.itim(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'แตะปุ่ม "เพิ่มตัวละคร" เพื่อบันทึก\nตัวละคร BanG Dream คนแรกของคุณ',
              textAlign: TextAlign.center,
              style: GoogleFonts.itim(fontSize: 15, color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }
}