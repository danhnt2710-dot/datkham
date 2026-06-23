import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SeedData {
  static final FirebaseFirestore firestore =
      FirebaseFirestore.instance;

  static Future<void> seedKhoaKham() async {
    final List<String> khoaKhams = [
      "Nội Tiêu Hóa",
      "Nội Tiết",
      "Nội Tổng Quát",
      "Nội Tim Mạch",
      "Da Liễu",
      "Nội Thần Kinh",
      "Ghép Thận",
      "Lão Học",
      "Mắt",
      "Ngoại Lồng Ngực Mạch Máu",
      "Ngoại Niệu (Nam Khoa)",
      "Ngoại Tiêu Hóa - Hậu Môn - Trực Tràng",
      "Nội Cơ Xương Khớp",
      "Nội Hô Hấp",
      "Sản Phụ Khoa",
      "Tai Mũi Họng",
      "Tâm Thể Trị Liệu",
      "Tim Mạch Can Thiệp",
      "Ung Bướu - Hóa Trị liệu UB",
    ];

    for (String khoa in khoaKhams) {
      await firestore.collection("khoakham").add({
        "tenKhoa": khoa,
      });
    }

    print("Đã seed khoa khám");
  }

  static Future<void> seedBacSi() async {
    final String jsonString =
    await rootBundle.loadString(
      'assets/data/dsbs.json',
    );

    final List<dynamic> doctors =
    json.decode(jsonString);

    for (var doctor in doctors) {
      await firestore.collection("dsbs").add({
        "tenBacSi": doctor["name"],
        "hocVi": doctor["title"],
        "khoaKham": doctor["department"],
        "lichKham": doctor["schedule"],
      });
    }

    print("Đã seed danh sách bác sĩ");
  }

  static Future<void> seedAll() async {
    await seedKhoaKham();
    await seedBacSi();
    print("Seed hoàn tất");
  }
}