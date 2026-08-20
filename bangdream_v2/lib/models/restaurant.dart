// ===== คลาสเก็บข้อมูลตัวละคร 1 คน =====
class Restaurant {
  int? id;              // รหัสจาก SQLite (null = ยังไม่บันทึก)
  String name;          // ชื่อตัวละคร
  String menuItems;     // วันเกิด / รายละเอียด
  String comment;       // ความคิดเห็น
  String band;          // วง
  String school;        // โรงเรียน
  String imagePath;     // พาธรูป เช่น assets/images/8.png
  DateTime createdAt;   // วันเวลาที่สร้าง

  Restaurant({
    this.id,
    required this.name,
    required this.menuItems,
    required this.comment,
    required this.band,
    required this.school,
    required this.imagePath,
    required this.createdAt,
  });

  // แปลงเป็น Map เพื่อส่งให้ SQLite บันทึก
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'menuItems': menuItems,
      'comment': comment,
      'band': band,
      'school': school,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

// ===== รายชื่อวง BanG Dream =====
const List<String> bangDreamBands = [
  "Poppin'Party",
  "Afterglow",
  "Pastel*Palettes",
  "Roselia",
  "Hello, Happy World!",
  "RAISE A SUILEN",
  "Morfonica",
  "MyGO!!!!!",
  "Ave Mujica",
];

// ===== รายชื่อโรงเรียน =====
const List<String> bangDreamSchools = [
  "โรงเรียนสตรีฮานาซากิกาวะ",
  "โรงเรียนสตรีฮาเนโอกะ",
  "สถาบันสตรีสึกิโนะโมริ",
];

// ===== พาธรูปตัวละคร (เริ่มจากรูปที่ 8 ถึง 52) =====
final List<String> bangDreamImages = [
  for (int i = 8; i <= 52; i++) 'assets/images/$i.png',
];