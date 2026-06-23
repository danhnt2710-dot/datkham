import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'edit_profile_page.dart';
import '../auth/login.dart';
import 'main.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {

  int currentIndex = 0;

  Future<DocumentSnapshot<Map<String, dynamic>>> getUserData() {

    final user = FirebaseAuth.instance.currentUser;

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user!.uid)
        .get();
  }

  @override
  Widget build(BuildContext context) {
    print(FirebaseAuth.instance.currentUser?.uid);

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
      //     // Trang chủ
      //     if (index == 2) {
      //       Navigator.pushReplacement(
      //         context,
      //         MaterialPageRoute(
      //           builder: (context) => const Home(),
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

        child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(

          future: getUserData(),

          builder: (context, snapshot) {

            if (snapshot.connectionState ==
                ConnectionState.waiting) {

              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (!snapshot.hasData ||
                !snapshot.data!.exists) {

              return const Center(
                child: Text("Không tìm thấy dữ liệu"),
              );
            }

            final userDoc = snapshot.data!;

            final data = userDoc.data()!;

            return RefreshIndicator(

              onRefresh: () async {

                setState(() {});
              },

              child: SingleChildScrollView(

                physics:
                const AlwaysScrollableScrollPhysics(),

                padding: const EdgeInsets.all(16),

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    // Header
                    Row(

                      children: [

                        CircleAvatar(

                          radius: 28,

                          backgroundColor: Colors.white,

                          child: const Icon(

                            Icons.local_hospital,

                            color: Colors.green,

                            size: 35,
                          ),
                        ),

                        const SizedBox(width: 12),

                        const Column(

                          crossAxisAlignment:
                          CrossAxisAlignment.start,

                          children: [

                            Text(

                              "BỆNH VIỆN NHÂN DÂN GIA ĐỊNH",

                              style: TextStyle(

                                color: Colors.green,

                                fontSize: 14,

                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            Text(

                              "THÔNG TIN TÀI KHOẢN",

                              style: TextStyle(
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),

                        const Spacer(),

                        const Icon(
                          Icons.notifications_none,
                          color: Colors.green,
                        ),

                        const SizedBox(width: 10),

                        const Icon(
                          Icons.qr_code,
                          color: Colors.green,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    Row(

                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,

                      children: [

                        const Text(

                          "Thông tin tài khoản",

                          style: TextStyle(

                            fontSize: 24,

                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        ElevatedButton.icon(

                          onPressed: () async {

                            await Navigator.push(

                              context,

                              MaterialPageRoute(

                                builder: (context) =>
                                    EditProfilePage(
                                      docId: userDoc.id,
                                    ),
                              ),
                            );

                            setState(() {});
                          },

                          style:
                          ElevatedButton.styleFrom(

                            backgroundColor:
                            Colors.green.shade50,

                            foregroundColor:
                            Colors.green,

                            elevation: 0,

                            shape:
                            RoundedRectangleBorder(

                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                          ),

                          icon: const Icon(Icons.edit),

                          label:
                          const Text("Chỉnh sửa"),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Card thông tin
                    Container(

                      width: double.infinity,

                      padding: const EdgeInsets.all(20),

                      decoration: BoxDecoration(

                        color: Colors.white,

                        borderRadius:
                        BorderRadius.circular(20),

                        boxShadow: [

                          BoxShadow(

                            color: Colors.black12,

                            blurRadius: 10,

                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Column(

                        children: [

                          buildInfoItem(
                            Icons.person_outline,
                            "Họ và tên",
                            data['fullName'] ?? '',
                          ),

                          buildInfoItem(
                            Icons.phone_outlined,
                            "Số điện thoại",
                            data['phone'] ?? '',
                          ),

                          buildInfoItem(
                            Icons.badge_outlined,
                            "CCCD",
                            data['cccd'] ?? '',
                          ),

                          buildInfoItem(
                            Icons.health_and_safety,
                            "BHYT",
                            data['bhyt'] ?? '',
                          ),

                          buildInfoItem(
                            Icons.cake_outlined,
                            "Ngày sinh",
                            data['birthDate'] ?? '',
                          ),

                          buildInfoItem(
                            Icons.email_outlined,
                            "Email",
                            data['email'] ?? '',
                          ),

                          buildInfoItem(
                            Icons.account_circle_outlined,
                            "Tài khoản",
                            data['username'] ?? '',
                          ),
                        ],
                      ),
                    ),
                    SizedBox(

                      width: double.infinity,

                      height: 50,

                      child: ElevatedButton.icon(

                        onPressed: () async {

                          try {

                            await FirebaseAuth.instance.signOut();

                            if (!mounted) return;

                            Navigator.pushAndRemoveUntil(

                              context,

                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),

                                  (route) => false,
                            );

                          } catch (e) {

                            print("Lỗi logout: $e");
                          }
                        },

                        style: ElevatedButton.styleFrom(

                          backgroundColor: Colors.red,

                          shape: RoundedRectangleBorder(

                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),

                        icon: const Icon(
                          Icons.logout,
                          color: Colors.white,
                        ),

                        label: const Text(

                          "Đăng xuất",

                          style: TextStyle(

                            color: Colors.white,

                            fontSize: 16,

                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildInfoItem(
      IconData icon,
      String title,
      String value,
      ) {

    return Padding(

      padding: const EdgeInsets.only(bottom: 20),

      child: Column(

        children: [

          Row(

            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              Icon(
                icon,
                color: Colors.green,
                size: 28,
              ),

              const SizedBox(width: 15),

              Expanded(

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    Text(

                      "$title:",

                      style: const TextStyle(

                        fontSize: 18,

                        fontWeight:
                        FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(

                      value,

                      style: const TextStyle(
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          const Divider(),
        ],
      ),
    );
  }
}