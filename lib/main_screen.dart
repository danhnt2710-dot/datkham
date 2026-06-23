import 'package:flutter/material.dart';
import 'features/home/main.dart';
import 'features/home/account_page.dart';
import 'features/home/AppointmentListPage.dart';
import 'features/home/notification_service.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 2; // Mặc định là trang chủ

  // Danh sách các trang
  final List<Widget> _pages = [
    const AccountPage(),
    const Center(child: Text("Kết quả")), // Thay bằng trang Kết quả của bạn
    const Home(),
    const AppointmentListPage(),
    const Center(child: Text("Chức năng")), // Thay bằng trang Chức năng
  ];

  @override
  void initState() {
    super.initState();
    _initNotificationService();
  }

  // 3. ĐƯA HÀM KHỞI TẠO AN TOÀN VÀO ĐÂY
  Future<void> _initNotificationService() async {
    final notificationService = NotificationService();
    await notificationService.initNotification(); // Khởi tạo timezone + cài đặt native
    await notificationService.scheduleAppointmentNotifications(); // Đồng bộ lịch từ Firebase
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex], // Chỉ hiển thị trang tương ứng
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        onTap: (index) {
          setState(() {
            _currentIndex = index; // Chỉ cần update state, không dùng Navigator
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Tài khoản"),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: "Kết quả"),
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Trang chủ"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: "Lịch khám"),
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: "Chức năng"),
        ],
      ),
    );
  }
}