import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'AppointmentDetailPage.dart';
import 'package:intl/intl.dart';

class AppointmentListPage extends StatelessWidget {
  const AppointmentListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Lịch hẹn của tôi"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments') // Tên collection của bạn
            .where('userId', isEqualTo: uid) // Lọc theo user hiện tại
            .orderBy('createdAt', descending: true) // Sắp xếp mới nhất lên đầu
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Bạn chưa có lịch hẹn nào."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;

              // --- THÊM PHẦN XỬ LÝ NGÀY Ở ĐÂY ---
              String dateString = data['date'] ?? DateTime.now().toString();
              DateTime dateTime = DateTime.parse(dateString);
              String formattedDate = DateFormat('dd/MM/yyyy').format(dateTime);
              // ----------------------------------

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  leading: const CircleAvatar(
                    backgroundColor: Colors.green,
                    child: Icon(Icons.calendar_month, color: Colors.white),
                  ),
                  title: Text(
                    data['hospitalName'] ?? "Bệnh viện",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  // --- CẬP NHẬT SUBTITLE ---
                  subtitle: Text("${data['detail']}\nNgày: $formattedDate"),
                  isThreeLine: true,
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AppointmentDetailPage(
                          data: data,
                          docId: doc.id,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}