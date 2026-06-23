import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppointmentDetailPage extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId; // Dùng để xóa hoặc cập nhật trạng thái nếu cần

  const AppointmentDetailPage({super.key, required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    // Xử lý dữ liệu
    DateTime date = DateTime.parse(data['date'] ?? DateTime.now().toString());
    String formattedDate = DateFormat('dd/MM/yyyy').format(date);
    String status = data['status'] ?? 'pending';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Chi tiết lịch hẹn", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Status Badge
            // Align(
            //   alignment: Alignment.centerRight,
            //   child: Container(
            //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            //     decoration: BoxDecoration(
            //       color: status == 'pending' ? Colors.orange.shade100 : Colors.green.shade100,
            //       borderRadius: BorderRadius.circular(20),
            //     ),
            //     child: Text(
            //       status == 'pending' ? "Đang chờ xác nhận" : "Đã xác nhận",
            //       style: TextStyle(
            //         color: status == 'pending' ? Colors.orange.shade800 : Colors.green.shade800,
            //         fontWeight: FontWeight.bold,
            //       ),
            //     ),
            //   ),
            // ),
            const SizedBox(height: 20),

            // Card Thông tin chung
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow(Icons.person, "Bệnh nhân", data['patientName']),
                  const Divider(height: 30),
                  _buildInfoRow(Icons.medical_services, data['method'], data['detail']),
                  const Divider(height: 30),
                  _buildInfoRow(Icons.local_hospital, data['hospitalName'], data['hospitalAddress']),
                  const Divider(height: 30),
                  _buildInfoRow(Icons.calendar_month, "Thời gian", "$formattedDate - ${data['time']}"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Card Triệu chứng
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Triệu chứng", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(data['symptoms'] ?? "Không có mô tả", style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Nút Hủy
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  // Gọi hàm hiển thị dialog xác nhận
                  _confirmCancel(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade500,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Hủy lịch hẹn", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hàm hiển thị hộp thoại xác nhận
  // Hàm hiển thị hộp thoại xác nhận
  void _confirmCancel(BuildContext parentContext) { // Truyền parentContext vào đây
    showDialog(
      context: parentContext,
      builder: (BuildContext dialogContext) { // context này là của dialog
        return AlertDialog(
          title: const Text("Xác nhận hủy"),
          content: const Text("Bạn có chắc chắn muốn hủy lịch hẹn này không? Hành động này không thể hoàn tác."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext), // Đóng dialog
              child: const Text("Không"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext); // 1. Đóng dialog bằng dialogContext
                await _deleteAppointment(parentContext); // 2. Gọi xóa bằng parentContext
              },
              child: const Text("Có, hủy lịch", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }


  // Hàm thực hiện xóa trên Firestore
  Future<void> _deleteAppointment(BuildContext parentContext) async {
    try {
      print("Bắt đầu xóa...");

      // 1. Thực hiện xóa trên Firebase
      await FirebaseFirestore.instance.collection('appointments').doc(docId).delete();

      print("Xóa thành công trên Firestore!");

      // 2. Kiểm tra context
      if (!parentContext.mounted) return;

      // 3. Hiển thị SnackBar màu xanh thành công
      ScaffoldMessenger.of(parentContext).showSnackBar(
        const SnackBar(
          content: Text("Đã hủy lịch hẹn thành công!"),
          backgroundColor: Colors.green, // Màu xanh lá bạn muốn
          behavior: SnackBarBehavior.floating, // Để nó nổi lên cho đẹp
          duration: Duration(seconds: 2), // Hiện lâu hơn một chút
        ),
      );

      // 4. Đợi 1 giây để người dùng kịp đọc thông báo rồi mới quay lại trang danh sách
      await Future.delayed(const Duration(milliseconds: 1000));

      if (!parentContext.mounted) return;
      if (Navigator.of(parentContext).canPop()) {
        Navigator.of(parentContext).pop();
      }

    } catch (e) {
      print("Lỗi xảy ra: $e");
      if (!parentContext.mounted) return;
      ScaffoldMessenger.of(parentContext).showSnackBar(
        SnackBar(
          content: Text("Có lỗi xảy ra: $e"),
          backgroundColor: Colors.red, // Màu đỏ nếu có lỗi
        ),
      );
    }
  }

  Widget _buildInfoRow(IconData icon, String title, String content) {
    return Row(
      children: [
        Icon(icon, color: Colors.green, size: 28),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
              Text(content, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
        ),
      ],
    );
  }
}