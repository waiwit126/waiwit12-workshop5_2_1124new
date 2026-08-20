import 'package:flutter/gestures.dart'; // สำหรับ PointerDeviceKind
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lab5_ex4/models/restaurant.dart';
import 'package:lab5_ex4/repository/restaurant_repository.dart';

class AddRestaurantScreen extends StatefulWidget {
  final Restaurant? restaurant; // null = เพิ่ม, มีค่า = แก้ไข

  const AddRestaurantScreen({super.key, required this.restaurant});

  @override
  State<AddRestaurantScreen> createState() => _AddRestaurantScreenState();
}

class _AddRestaurantScreenState extends State<AddRestaurantScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;    // ช่องชื่อ
  late final TextEditingController _menuCtrl;    // ช่องวันเกิด
  late final TextEditingController _commentCtrl; // ช่องความคิดเห็น
  String _band = bangDreamBands.first;           // วงที่เลือก
  String _school = bangDreamSchools.first;       // โรงเรียนที่เลือก
  String _imagePath = bangDreamImages.first;     // รูปที่เลือก

  bool get _isEdit => widget.restaurant != null; // โหมดแก้ไขหรือไม่

  @override
  void initState() {
    super.initState();
    final r = widget.restaurant;
    // ถ้าเป็นโหมดแก้ไข → เติมค่าเดิมลงช่อง
    _nameCtrl = TextEditingController(text: r?.name ?? '');
    _menuCtrl = TextEditingController(text: r?.menuItems ?? '');
    _commentCtrl = TextEditingController(text: r?.comment ?? '');
    if (r != null) {
      _band = r.band.isNotEmpty ? r.band : bangDreamBands.first;
      _school = r.school.isNotEmpty ? r.school : bangDreamSchools.first;
      _imagePath = r.imagePath.isNotEmpty ? r.imagePath : bangDreamImages.first;
    }
  }

  @override
  void dispose() {
    // ปล่อย controller กัน memory leak
    _nameCtrl.dispose();
    _menuCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 66, 15, 133),

      // ===== แถบด้านบน =====
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 36, 28, 92),
        foregroundColor: Colors.white,
        title: Text(
          _isEdit ? 'แก้ไขตัวละคร' : 'เพิ่มตัวละคร BanG Dream',
          style: GoogleFonts.itim(fontSize: 18),
        ),
        actions: [
          // ปุ่มลบ (โผล่เฉพาะตอนแก้ไข)
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: _confirmDelete,
            ),
        ],
      ),

      // ===== ฟอร์ม =====
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // รูป preview ใหญ่
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    _imagePath,
                    height: 140,
                    width: 140,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 140,
                      width: 140,
                      color: const Color.fromARGB(255, 50, 30, 90),
                      child: const Icon(Icons.person, size: 56, color: Colors.white38),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // ช่องชื่อ (บังคับกรอก)
              _FieldLabel('ชื่อตัวละคร'),
              TextFormField(
                controller: _nameCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _dec('เช่น Kasumi Toyama'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'กรุณากรอกชื่อ' : null,
              ),
              const SizedBox(height: 14),

              // ช่องวันเกิด
              _FieldLabel('วันเกิด / รายละเอียด'),
              TextFormField(
                controller: _menuCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _dec('เช่น 6 กรกฎาคม'),
              ),
              const SizedBox(height: 14),

              // ช่องความคิดเห็น
              _FieldLabel('ความคิดเห็น'),
              TextFormField(
                controller: _commentCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _dec('เขียนอะไรก็ได้...'),
                maxLines: 3,
              ),
              const SizedBox(height: 14),

              // Dropdown เลือกวง
              _FieldLabel('วง'),
              DropdownButtonFormField<String>(
                initialValue: _band,
                dropdownColor: const Color.fromARGB(255, 50, 30, 90),
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: _dec(null),
                items: bangDreamBands
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _band = v);
                },
              ),
              const SizedBox(height: 14),

              // Dropdown เลือกโรงเรียน
              _FieldLabel('โรงเรียน'),
              DropdownButtonFormField<String>(
                initialValue: _school,
                dropdownColor: const Color.fromARGB(255, 50, 30, 90),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: _dec(null),
                items: bangDreamSchools
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _school = v);
                },
              ),
              const SizedBox(height: 14),

              // แถบเลือกรูป (รองรับคอม / เว็บ)
              _FieldLabel('เลือกรูปตัวละคร'),
              SizedBox(
                height: 110,
                child: ScrollConfiguration(
                  // ให้ลากด้วยเมาส์ + แทร็กแพด ได้
                  behavior: ScrollConfiguration.of(context).copyWith(
                    dragDevices: {
                      PointerDeviceKind.touch,
                      PointerDeviceKind.mouse,
                      PointerDeviceKind.trackpad,
                    },
                  ),
                  child: Scrollbar(
                    thumbVisibility: true, // โชว์แถบเลื่อนตลอดบนคอม
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      primary: false, // ไม่แย่ง scroll กับหน้าแนวตั้ง
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: bangDreamImages.length,
                      itemBuilder: (context, index) {
                        final path = bangDreamImages[index];
                        final selected = path == _imagePath; // รูปนี้ถูกเลือกอยู่ไหม
                        return GestureDetector(
                          onTap: () => setState(() => _imagePath = path), // แตะแล้วเปลี่ยนรูป
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFFB388FF) // ขอบม่วงตอนเลือก
                                    : Colors.transparent,
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(7),
                              child: Image.asset(
                                path,
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const SizedBox(width: 76, height: 76),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // ปุ่มบันทึก / อัปเดต
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 219, 129, 241),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _save,
                  child: Text(
                    _isEdit ? 'อัปเดต' : 'บันทึก',
                    style: GoogleFonts.itim(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // สไตล์ช่องกรอกข้อความ
  InputDecoration _dec(String? hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.35)),
      filled: true,
      fillColor: const Color.fromARGB(255, 50, 30, 90),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  // ===== บันทึก / อัปเดต =====
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return; // ถ้าชื่อว่าง → ไม่บันทึก

    final restaurant = Restaurant(
      id: widget.restaurant?.id,
      name: _nameCtrl.text.trim(),
      menuItems: _menuCtrl.text.trim(),
      comment: _commentCtrl.text.trim(),
      band: _band,
      school: _school,
      imagePath: _imagePath,
      createdAt: widget.restaurant?.createdAt ?? DateTime.now(),
    );

    if (_isEdit) {
      await RestaurantRepository.update(restaurant: restaurant);
    } else {
      await RestaurantRepository.insert(restaurant: restaurant);
    }
    if (mounted) Navigator.pop(context); // กลับหน้าหลัก
  }

  // ===== ยืนยันการลบ =====
  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 50, 30, 90),
        title: Text('ยืนยันการลบ', style: GoogleFonts.itim(color: Colors.white)),
        content: Text(
          'ลบ "${widget.restaurant!.name}" ใช่หรือไม่?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ไม่', style: TextStyle(color: Colors.white60)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await RestaurantRepository.delete(restaurant: widget.restaurant!);
              if (mounted) Navigator.pop(context); // กลับหน้าหลัก
            },
            child: const Text('ใช่', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}

// ===== ป้ายชื่อช่องกรอก =====
class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.itim(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white70,
        ),
      ),
    );
  }
}