import 'package:datkham/features/home/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FinalPage extends StatefulWidget {
  final String fullName;
  final int method;
  final String khoa;
  final String doctorName;
  final DateTime selectedDate;
  final String selectedTime;
  final String hospitalName;
  final String hospitalAddress;

  const FinalPage({
    super.key,
    required this.fullName,
    required this.method,
    required this.khoa,
    required this.doctorName,
    required this.selectedDate,
    required this.selectedTime,
    required this.hospitalName,
    required this.hospitalAddress,
  });

  @override
  State<FinalPage> createState() => _FinalPageState();
}

class _FinalPageState extends State<FinalPage> {
  String trieuChung = "";
  bool isLoading = false; // Thêm biến để hiện loading khi đang save

  // Hàm xử lý lưu dữ liệu
  Future<void> submitAppointment() async {
    setState(() => isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("Người dùng chưa đăng nhập");

      await FirebaseFirestore.instance.collection('appointments').add({
        'userId': user.uid,
        'patientName': widget.fullName,
        'hospitalName': widget.hospitalName,
        'hospitalAddress': widget.hospitalAddress,
        'method': widget.method == 0 ? "Theo chuyên khoa" : "Theo bác sĩ",
        'detail': widget.method == 0 ? widget.khoa : widget.doctorName,
        'date': widget.selectedDate.toIso8601String(),
        'time': widget.selectedTime,
        'symptoms': trieuChung,
        'status': 'pending', // Trạng thái chờ xác nhận
        'createdAt': FieldValue.serverTimestamp(),
      });
      // 2. ĐỒNG THỜI: Lên lịch ngầm cho ngày đi khám (Nhắc nhở lúc 6h sáng)
      await NotificationService().scheduleAppointmentNotifications();
      //await NotificationService().showInstantNotification();
      String formattedDate = "${widget.selectedDate.day}/${widget.selectedDate.month}/${widget.selectedDate.year}";
      String tenDichVu = widget.method == 0 ? widget.khoa : widget.doctorName;

      await NotificationService().showNotificationAndSave(
        title: 'Đặt lịch khám thành công',
        body: 'Bạn đã đặt lịch khám $tenDichVu tại ${widget.hospitalName} vào lúc ${widget.selectedTime} ngày $formattedDate.',
        type: 'Lịch khám',
      );


      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Đặt lịch thành công!"), backgroundColor: Colors.green),
      );
      // Quay về trang chủ sau khi xong
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      print("❌ LỖI TẠI FINAL_PAGE: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi: ${e.toString()}"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    String ngayKham = "${widget.selectedDate.day}/${widget.selectedDate.month}/${widget.selectedDate.year}";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text("Xác nhận"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STEPPER
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildStep("1", "Phương thức", true),
                buildStep("2", "Lịch khám", true),
                buildStep("3", "Xác nhận", false),
              ],
            ),
            const SizedBox(height: 20),
            const Center(
              child: Text(
                "Nhập triệu chứng và xác nhận",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
            const Divider(height: 30),
            // TIÊU ĐỀ
            const Row(
              children: [
                Icon(Icons.check_box, color: Colors.green, size: 28),
                SizedBox(width: 8),
                Text(
                  "Xác nhận thông tin đặt lịch",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            const Text(
              "Vui lòng kiểm tra thông tin và nhập triệu chứng",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            // NHẬP TRIỆU CHỨNG
            const Row(
              children: [
                Icon(Icons.edit_document, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  "Triệu chứng/Lý do khám:",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              maxLines: 4,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: "Mô tả triệu chứng, tình trạng sức khỏe ...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.green),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.green, width: 2),
                ),
              ),
              // ĐÂY LÀ CHỖ GIÚP DỮ LIỆU NHẢY REAL-TIME XUỐNG BÊN DƯỚI
              onChanged: (value) {
                setState(() {
                  trieuChung = value;
                });
              },
            ),
            const SizedBox(height: 5),
            const Text(
              "💡 Thông tin chi tiết sẽ giúp bác sĩ chuẩn bị tốt hơn cho buổi khám",
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 20),

            // CARD THÔNG TIN
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("THÔNG TIN ĐẶT LỊCH", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                  const Divider(color: Colors.green),
                  buildInfoRow("Bệnh nhân:", widget.fullName),

                  // DỮ LIỆU ĐỘNG TỪ TRANG TRƯỚC:
                  buildInfoRow("Chi nhánh:", "${widget.hospitalName}\n${widget.hospitalAddress}"),

                  buildInfoRow("Phương thức:", widget.method == 0 ? "Theo chuyên khoa" : "Theo bác sĩ"),
                  buildInfoRow(
                    widget.method == 0 ? "Chuyên khoa:" : "Bác sĩ:",
                    widget.method == 0 ? widget.khoa : widget.doctorName,
                  ),
                  buildInfoRow("Thời gian:", "$ngayKham - ${widget.selectedTime}"),
                  buildInfoRow(
                    "Triệu chứng:",
                    trieuChung.trim().isEmpty ? "(Chưa có thông tin)" : trieuChung,
                    isHighlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // NÚT XÁC NHẬN
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : submitAppointment, // Disable nút khi đang loading
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("XÁC NHẬN ĐẶT LỊCH", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- CÁC WIDGET PHỤ TRỢ ---
  Widget buildInfoRow(String title, String content, {bool isHighlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(title, style: TextStyle(color: Colors.grey.shade700))),
          Expanded(child: Text(content, style: TextStyle(fontWeight: FontWeight.bold, color: isHighlight ? Colors.red.shade700 : Colors.black87))),
        ],
      ),
    );
  }

  Widget buildStep(String step, String title, bool active) {
    return Column(
      children: [
        CircleAvatar(radius: 18, backgroundColor: active ? Colors.green : Colors.grey.shade300, child: Text(step, style: const TextStyle(color: Colors.white))),
        const SizedBox(height: 5),
        Text(title, style: TextStyle(color: active ? Colors.green : Colors.grey, fontSize: 11)),
      ],
    );
  }
}