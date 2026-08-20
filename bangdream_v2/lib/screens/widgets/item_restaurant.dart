import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:lab5_ex4/models/restaurant.dart';
import 'package:lab5_ex4/screens/add-restaurant/add_restaurant_screen.dart';

class ItemRestaurant extends StatelessWidget {
  final Restaurant restaurant;   // ข้อมูลตัวละคร 1 คน
  final VoidCallback? onChanged; // บอกหน้าหลักให้รีเฟรชหลังแก้ไข/ลบ

  const ItemRestaurant({
    super.key,
    required this.restaurant,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // แตะการ์ด → ไปหน้าแก้ไข
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddRestaurantScreen(restaurant: restaurant),
          ),
        ).then((_) => onChanged?.call());
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 97, 51, 182),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // ----- รูปตัวละคร -----
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                restaurant.imagePath,
                width: 72,
                height: 72,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 72,
                  height: 72,
                  color: const Color.fromARGB(255, 50, 30, 90),
                  child: const Icon(Icons.person, color: Colors.white54, size: 36),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // ----- ชื่อ + วันเกิด + วง + ความคิดเห็น -----
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.itim(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 219, 129, 241),
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (restaurant.menuItems.isNotEmpty)
                    Text(
                      '🎂 ${restaurant.menuItems}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.itim(fontSize: 14, color: const Color(0xFFD0C0FF)),
                    ),
                  Text(
                    '🎸 ${restaurant.band}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.itim(fontSize: 13, color: const Color(0xFFB8A8E0)),
                  ),
                  if (restaurant.comment.isNotEmpty)
                    Text(
                      restaurant.comment,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5)),
                    ),
                ],
              ),
            ),

            // ----- วันที่ + ลูกศร -----
            Column(
              children: [
                Text(
                  DateFormat('d MMM').format(restaurant.createdAt),
                  style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.45)),
                ),
                const SizedBox(height: 8),
                const Icon(Icons.chevron_right, color: Colors.white38, size: 22),
              ],
            ),
          ],
        ),
      ),
    );
  }
}