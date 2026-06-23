import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // Thêm vào pubspec.yaml để định dạng thời gian nếu cần

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  @override
  void initState() {
    super.initState();
    _cleanupOldNotifications();
  }

  // Hàm tính khoảng thời gian động (Ví dụ: "1 phút trước", "2 giờ trước")
  String _formatElapsedTime(Timestamp? timestamp) {
    if (timestamp == null) return "Vừa xong";
    final DateTime notificationDate = timestamp.toDate();
    final Duration difference = DateTime.now().difference(notificationDate);

    if (difference.inMinutes < 1) return "Vừa xong";
    if (difference.inMinutes < 60) return "${difference.inMinutes} phút trước";
    if (difference.inHours < 24) return "${difference.inHours} giờ trước";
    return DateFormat('dd/MM/yyyy').format(notificationDate);
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F8ED), // Màu nền xanh nhạt theo thiết kế app
      appBar: AppBar(
        backgroundColor: const Color(0xFF1FA34A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Thông báo',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () async {
              // 1. Gọi hàm dọn rác trước
              await _cleanupOldNotifications();

              // 2. Không cần setState, vì StreamBuilder sẽ tự động nhận thấy thay đổi
              // trên Firestore và tự cập nhật lại danh sách!
              _showPopupMessage(
                  context,
                  "Đã làm mới danh sách!",
                  isError: false // Để màu xanh lá cây
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 1. Ô TÌM KIẾM THÔNG BÁO
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm kiếm thông báo...',
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 16),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF1FA34A), size: 26),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                fillColor: Colors.white,
                filled: true,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF1FA34A), width: 1.5),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(color: Color(0xFF1FA34A), width: 2),
                ),
              ),
            ),
          ),

          /// 2. STREAMBUILDER LẤY DỮ LIỆU THÔNG BÁO
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notifications')
                  .where('userId', isEqualTo: currentUser?.uid)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF1FA34A)));
                }

                // Lọc danh sách theo truy vấn tìm kiếm nếu có gõ chữ
                List<QueryDocumentSnapshot> docs = snapshot.data?.docs ?? [];
                if (_searchQuery.isNotEmpty) {
                  docs = docs.where((doc) {
                    final title = (doc['title'] ?? '').toString().toLowerCase();
                    final content = (doc['content'] ?? '').toString().toLowerCase();
                    return title.contains(_searchQuery) || content.contains(_searchQuery);
                  }).toList();
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// 3. DÒNG HIỂN THỊ TỔNG SỐ THÔNG BÁO
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      color: const Color(0xFFE8F4DC),
                      child: Text(
                        'Tổng: ${docs.length} thông báo',
                        style: const TextStyle(
                          color: Color(0xFF1FA34A),
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ),

                    /// 4. DANH SÁCH THÔNG BÁO CHÍNH
                    Expanded(
                      child: docs.isEmpty
                          ? Center(
                        child: Text(
                          _searchQuery.isEmpty ? "Bạn không có thông báo nào" : "Không tìm thấy thông báo phù hợp",
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                        ),
                      )
                          : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data = docs[index].data() as Map<String, dynamic>;
                          return _buildNotificationCard(data, docs[index].id);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// CARD THÔNG BÁO CHI TIẾT THEO ẢNH MẪU
  Widget _buildNotificationCard(Map<String, dynamic> data, String docId) {
    final String title = data['title'] ?? 'Đặt lịch khám';
    final String type = data['type'] ?? 'Lịch khám';
    final String content = data['content'] ?? '';
    final Timestamp? createdAt = data['createdAt'] as Timestamp?;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// KHỐI ICON KÉP (Lịch + Bệnh viện)
          Row(
            children: [
              // Icon tờ lịch mini giống thiết kế
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: const Text(
                        'JULY',
                        style: TextStyle(color: Colors.white, fontSize: 6, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      '17',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              // Icon bệnh viện kế bên
              const Icon(Icons.local_hospital, color: Color(0xFF68B2A0), size: 24),
            ],
          ),
          const SizedBox(width: 14),

          /// KHỐI NỘI DUNG VĂN BẢN
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    Icon(Icons.more_vert, color: Colors.grey.shade400, size: 20),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  type,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF1FA34A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.access_time_outlined, color: Colors.grey.shade400, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      _formatElapsedTime(createdAt),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // Hàm dọn rác thủ công: Xóa các thông báo đã quá 3 ngày
  Future<void> _cleanupOldNotifications() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final threeDaysAgo = DateTime.now().subtract(const Duration(days: 3));

    // Tìm tất cả thông báo của user này mà có createdAt < 3 ngày trước
    final querySnapshot = await FirebaseFirestore.instance
        .collection('notifications')
        .where('userId', isEqualTo: user.uid)
        .where('createdAt', isLessThan: Timestamp.fromDate(threeDaysAgo))
        .get();

    // Xóa hàng loạt (Batch delete) để tiết kiệm tài nguyên
    if (querySnapshot.docs.isNotEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      for (var doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      print("🧹 [Cleanup] Đã dọn dẹp ${querySnapshot.docs.length} thông báo cũ.");
    }
  }
  void _showPopupMessage(BuildContext context, String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
        behavior: SnackBarBehavior.floating, // Ép thành dạng Pop-up nổi
        margin: const EdgeInsets.only(bottom: 30, left: 20, right: 20), // Cách lề để tạo khoảng nổi
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // Bo tròn góc
        ),
        duration: const Duration(seconds: 1), // Tự tắt sau 1 giây
      ),
    );
  }
}