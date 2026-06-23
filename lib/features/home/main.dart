import 'dart:async';
import 'package:datkham/features/chatbot/chat_box_widget.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'account_page.dart';
import 'ProcedurePage.dart';
import 'appointment_method_page.dart';
import 'notification_service.dart';
import 'notification_page.dart';


class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {

  final PageController _pageController = PageController();


  int _currentPage = 0;

  int currentIndex = 2;

  late Timer _timer;

  final List<Map<String, String>> banners = [

    {
      "title": "Tư vấn y tế trực tuyến",
      "subtitle": "Đặt lịch với bác sĩ chuyên khoa",
      "link": "https://bvndgiadinh.org.vn/?p=15096",
      "image": "assets/images/logo.jpg",
    },

    {
      "title": "Khám sức khỏe tổng quát",
      "subtitle": "Dịch vụ nhanh chóng và tiện lợi",
      "link": "https://bvndgiadinh.org.vn/?p=2181",
      "image": "assets/images/khamsuckhoetongquat.png",
    },

    {
      "title": "Kênh YouTube",
      "subtitle": "Cập nhật thông tin mới nhất",
      "link": "https://www.youtube.com/@B%E1%BB%87nhvi%E1%BB%87nNh%C3%A2nd%C3%A2nGia%C4%90%E1%BB%8Bnh",
      "image": "assets/images/youtube.png",
    },
  ];

  @override
  void initState() {

    super.initState();
    //NotificationService().scheduleAppointmentNotifications();

    _timer = Timer.periodic(
      const Duration(seconds: 5),
          (timer) {

        if (!mounted) return;

        if (_currentPage < banners.length - 1) {

          _currentPage++;

        } else {

          _currentPage = 0;
        }

        _pageController.animateToPage(

          _currentPage,

          duration: const Duration(milliseconds: 500),

          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void dispose() {

    _timer.cancel();

    _pageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      // backgroundColor: const Color(0xffF5F7F6),
      //
      // bottomNavigationBar: BottomNavigationBar(
      //
      //   currentIndex: currentIndex,
      //
      //   type: BottomNavigationBarType.fixed,
      //
      //   selectedItemColor: Colors.green,
      //
      //   onTap: (index) {
      //
      //     if (index == currentIndex) return;
      //
      //     if (index == 0) {
      //
      //       Navigator.pushReplacement(
      //
      //         context,
      //
      //         MaterialPageRoute(
      //           builder: (context) => const AccountPage(),
      //         ),
      //       );
      //     }
      //   },
      //
      //   items: const [
      //
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.person),
      //       label: "Tài khoản",
      //     ),
      //
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.assignment),
      //       label: "Kết quả",
      //     ),
      //
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.home),
      //       label: "Trang chủ",
      //     ),
      //
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.calendar_today),
      //       label: "Lịch khám",
      //     ),
      //
      //     BottomNavigationBarItem(
      //       icon: Icon(Icons.menu),
      //       label: "Chức năng",
      //     ),
      //   ],
      // ),

      body: SafeArea(

        child: ListView(

          padding: const EdgeInsets.all(16),

          children: [

            // Header
            Row(

              children: [

                CircleAvatar(

                  radius: 30,

                  backgroundColor: Colors.white,

                  child: ClipOval(

                    child: Image.asset(

                      'assets/images/logo.jpg',

                      width: 52,
                      height: 52,

                      fit: BoxFit.cover,
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: const [

                    Text(

                      "BỆNH VIỆN NHÂN DÂN GIA ĐINH",

                      style: TextStyle(

                        fontSize: 15,

                        fontWeight: FontWeight.bold,

                        color: Colors.green,
                      ),
                    ),

                    Text(

                      "NHÂN DÂN GIA ĐỊNH HOSPITAL",

                      style: TextStyle(
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                IconButton(
                  icon: const Icon(
                    Icons.notifications_none,
                    color: Colors.green,
                  ),
                  onPressed: () {
                    // Mở trang thông báo khi bấm vào
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationPage(), // Thay bằng class trang thông báo thực tế của bạn
                      ),
                    );
                  },
                ),

                const SizedBox(width: 10),

                // const Icon(
                //   Icons.qr_code,
                //   color: Colors.green,
                // ),
              ],
            ),

            const SizedBox(height: 20),

            // Grid menu
            GridView.count(

              shrinkWrap: true,

              crossAxisCount: 3,

              physics: const NeverScrollableScrollPhysics(),

              crossAxisSpacing: 12,

              mainAxisSpacing: 12,

              children: [

                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProcedurePage(),
                      ),
                    );
                  },
                  child: _buildMenu(
                    Icons.medical_services,
                    "Quy trình\nkhám bệnh",
                  ),
                ),

                _buildMenu(
                  Icons.assignment,
                  "Kết quả\nkhám bệnh",

                ),

                _buildMenu(
                  Icons.qr_code,
                  "Đăng nhập\nKIOSK",
                ),


                GestureDetector(
                  onTap: () {

                    Navigator.push(
                      context,

                      MaterialPageRoute(
                        builder: (_) =>
                        const AppointmentMethodPage(),
                      ),
                    );
                  },

                  child: _buildMenu(
                    Icons.calendar_today,
                    "Đặt lịch\nkhám bệnh",
                  ),
                ),

                _buildMenu(
                  Icons.menu,
                  "Chức năng\nkhác",
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Banner slider
            SizedBox(

              height: 150,

              child: PageView.builder(

                controller: _pageController,

                itemCount: banners.length,

                itemBuilder: (context, index) {

                  final item = banners[index];
                  final String imagePath = item['image'] ?? "";

                  return GestureDetector(

                    onTap: () async {

                      final uri = Uri.parse(item['link']!);

                      await launchUrl(uri);
                    },

                    child: Container(

                      margin: const EdgeInsets.symmetric(horizontal: 2),

                      padding: const EdgeInsets.all(16),

                      decoration: BoxDecoration(

                        color: imagePath.isEmpty ? Colors.green : null,

                        borderRadius: BorderRadius.circular(16),
                        image: imagePath.isNotEmpty
                            ? DecorationImage(
                          image: AssetImage(imagePath),
                          fit: BoxFit.cover, // Phủ đầy khung hình
                          // Làm tối ảnh để chữ màu trắng nổi bật hơn
                          colorFilter: ColorFilter.mode(
                            Colors.black12.withOpacity(0.3),
                            BlendMode.darken,
                          ),
                        )
                            : null,
                      ),

                      child: Column(

                        crossAxisAlignment: CrossAxisAlignment.start,

                        mainAxisAlignment: MainAxisAlignment.end,

                        children: [

                          Text(

                            item['title']!,

                            style: const TextStyle(

                              color: Colors.white,

                              fontSize: 20,

                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(

                            item['subtitle']!,

                            style: const TextStyle(

                              color: Colors.white70,

                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Tiêu đề
            const Row(

              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [

                Text(

                  "Bài viết nổi bật",

                  style: TextStyle(

                    fontSize: 18,

                    fontWeight: FontWeight.bold,
                  ),
                ),

                Icon(
                  Icons.refresh,
                  color: Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Articles
            StreamBuilder(

              stream: FirebaseFirestore.instance
                  .collection('articles')
                  .snapshots(),

              builder: (context, snapshot) {

                if (!snapshot.hasData) {

                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final articles = snapshot.data!.docs;

                return Column(

                  children: articles.map((doc) {

                    final data = doc.data();

                    return Padding(

                      padding: const EdgeInsets.only(bottom: 10),

                      child: buildArticle(

                        data['title'] ?? '',

                        data['link'] ?? '',
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),

      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF1FA34A),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true, // Quan trọng để full chiều cao
            backgroundColor: Colors.transparent, // Để viền bo tròn của UI tự nổi lên
            builder: (context) => const ChatBoxWidget(), // Gọi widget vừa tạo
          );
        },
        child: const Icon(Icons.smart_toy, color: Colors.white),
      ),
    );
  }

  Widget _buildMenu(
      IconData icon,
      String title,
      {
        bool isHighlight = false,
      }) {

    return Container(

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: isHighlight
            ? Border.all(
          color: Colors.green,
          width: 2,
        )
            : null,
      ),

      child: Column(

        mainAxisAlignment: MainAxisAlignment.center,

        children: [

          Icon(
            icon,
            color: Colors.green,
            size: 30,
          ),

          const SizedBox(height: 8),

          Text(
            title,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget buildArticle(
      String title,
      String link,
      ) {

    return GestureDetector(

      onTap: () async {

        if (link.isEmpty) return;

        final Uri uri = Uri.parse(link);

        await launchUrl(uri);
      },

      child: Container(

        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius: BorderRadius.circular(12),
        ),

        child: Row(

          children: [

            Container(

              width: 60,
              height: 60,

              decoration: BoxDecoration(

                color: Colors.green[100],

                borderRadius: BorderRadius.circular(12),
              ),

              child: const Icon(

                Icons.article,

                color: Colors.green,
              ),
            ),

            const SizedBox(width: 10),

            Expanded(

              child: Text(

                title,

                style: const TextStyle(

                  fontWeight: FontWeight.bold,

                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}