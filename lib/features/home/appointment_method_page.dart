import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'SelectDataPage.dart';
import 'appointment_schedule_page.dart';

class AppointmentMethodPage extends StatefulWidget {
  const AppointmentMethodPage({super.key});

  @override
  State<AppointmentMethodPage> createState() => _AppointmentMethodPageState();
}

class _AppointmentMethodPageState extends State<AppointmentMethodPage> {
  String fullName = "";
  int selectedHospital = 0;
  int selectedMethod = 0;

  // Thêm 2 biến để lưu kết quả trả về từ SelectDataPage
  String? selectedKhoa;
  dynamic selectedDoctor; // Dùng dynamic vì SelectDataPage trả về QueryDocumentSnapshot cho bác sĩ

  final List<Map<String, String>> hospitals = [
    {
      "name": "Bệnh viện Nhân dân Gia Định - Cơ sở 1",
      "address": "01 Nơ Trang Long, Phường Gia Định, HCM"
    },
    {
      "name": "Bệnh viện Nhân dân Gia Định - Cơ sở 2",
      "address": "125 Lê Lợi, Phường Bến Thành, HCM"
    },
  ];

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

    setState(() {
      fullName = doc.data()?['fullName'] ?? '';
    });
  }

  void chooseHospital() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView.builder(
          itemCount: hospitals.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: const Icon(
                Icons.local_hospital,
                color: Colors.green,
              ),
              title: Text(hospitals[index]['name']!),
              subtitle: Text(hospitals[index]['address']!),
              onTap: () {
                setState(() {
                  selectedHospital = index;
                });
                Navigator.pop(context);
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        title: const Text("Chọn phương thức"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// STEP
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildStep("1", "Chọn phương thức", true),
                buildStep("2", "Chọn lịch khám", false),
                buildStep("3", "Xác nhận", false),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              "Chọn phương thức đặt lịch",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              "Đặt lịch khám cho: $fullName",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 25),
            const Text(
              "Chọn cơ sở khám",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: Colors.green,
                    size: 40,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hospitals[selectedHospital]['name']!,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(hospitals[selectedHospital]['address']!),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: chooseHospital,
                    child: const Text("Đổi"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "Chọn cách đặt lịch",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 15),

            /// CARD CHỌN THEO CHUYÊN KHOA
            Card(
              child: ListTile(
                leading: Radio<int>(
                  value: 0,
                  groupValue: selectedMethod,
                  onChanged: (value) {
                    setState(() {
                      selectedMethod = value!;
                      // ĐÃ THÊM: Xóa trắng dữ liệu bác sĩ khi người dùng chọn phương thức "Khoa"
                      selectedDoctor = null;
                    });
                  },
                ),
                title: const Text("Theo chuyên khoa"),
                // Hiển thị tên khoa nếu đã chọn, ngược lại hiện text mặc định
                subtitle: Text(
                  selectedKhoa != null
                      ? "Đã chọn: $selectedKhoa"
                      : "Chọn khoa khám, hệ thống sẽ gợi ý bác sĩ phù hợp",
                  style: TextStyle(
                    color: selectedKhoa != null ? Colors.green : Colors.grey,
                    fontWeight: selectedKhoa != null ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                onTap: () async {
                  // Đổi trạng thái radio button và xóa dữ liệu đối nghịch
                  setState(() {
                    selectedMethod = 0;
                    selectedDoctor = null; // ĐÃ THÊM: Tránh lưu nhầm bác sĩ cũ
                  });

                  // Gọi BottomSheet chọn chuyên khoa
                  final result = await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const SelectDataPage(
                      isDoctor: false,
                    ),
                  );

                  if (result != null) {
                    setState(() {
                      selectedKhoa = result;
                    });
                  }
                },
              ),
            ),

            const SizedBox(height: 10),

            /// CARD CHỌN THEO BÁC SĨ
            Card(
              child: ListTile(
                leading: Radio<int>(
                  value: 1,
                  groupValue: selectedMethod,
                  onChanged: (value) {
                    setState(() {
                      selectedMethod = value!;
                      // ĐÃ THÊM: Xóa trắng dữ liệu khoa khi người dùng chọn phương thức "Bác sĩ"
                      selectedKhoa = null;
                    });
                  },
                ),
                title: const Text("Theo bác sĩ"),
                // Hiển thị tên bác sĩ nếu đã chọn, ngược lại hiện text mặc định
                subtitle: Text(
                  selectedDoctor != null
                      ? "Đã chọn: ${selectedDoctor['tenBacSi']} - ${selectedDoctor['khoaKham']}"
                      : "Chọn trực tiếp bác sĩ mong muốn khám",
                  style: TextStyle(
                    color: selectedDoctor != null ? Colors.green : Colors.grey,
                    fontWeight: selectedDoctor != null ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                onTap: () async {
                  // Đổi trạng thái radio button và xóa dữ liệu đối nghịch
                  setState(() {
                    selectedMethod = 1;
                    selectedKhoa = null; // ĐÃ THÊM: Tránh lưu nhầm khoa cũ
                  });

                  // Gọi BottomSheet chọn bác sĩ
                  final result = await showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const SelectDataPage(
                      isDoctor: true,
                    ),
                  );

                  if (result != null) {
                    setState(() {
                      selectedDoctor = result;
                    });
                  }
                },
              ),
            ),

            const SizedBox(height: 40),

            /// NÚT TIẾP TỤC
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  // 1. Kiểm tra xem người dùng đã chọn đầy đủ chưa trước khi cho qua trang
                  if (selectedMethod == 0 && selectedKhoa == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Vui lòng chọn chuyên khoa!")),
                    );
                    return;
                  }

                  if (selectedMethod == 1 && selectedDoctor == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Vui lòng chọn bác sĩ!")),
                    );
                    return;
                  }

                  // 2. Chuyển trang và ÉP KIỂU DỮ LIỆU ĐÚNG CHUẨN
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AppointmentSchedulePage(
                        // Đảm bảo bạn đang truyền đúng biến tên bệnh nhân của bạn vào đây
                        fullName: fullName,

                        method: selectedMethod,

                        // Nếu chọn khoa (method 0), truyền chuỗi tên khoa, ngược lại truyền rỗng
                        khoa: selectedMethod == 0 ? selectedKhoa.toString() : "",

                        // QUAN TRỌNG NHẤT: Trích xuất đúng chữ 'tenBacSi' từ Firebase snapshot
                        // Nếu chọn bác sĩ (method 1), lấy tên. Ngược lại truyền rỗng
                        doctorName: selectedMethod == 1
                            ? selectedDoctor['tenBacSi'].toString()
                            : "",
                        hospitalName: hospitals[selectedHospital]['name']!,
                        hospitalAddress: hospitals[selectedHospital]['address']!,
                      ),
                    ),
                  );
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                child: const Text(
                  "Tiếp tục",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),

              ),
            ),
          ],
        ),
        ),
    );
  }

  Widget buildStep(
      String step,
      String title,
      bool active,
      ) {
    return Column(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: active ? Colors.green : Colors.grey.shade300,
          child: Text(
            step,
            style: TextStyle(
              color: active ? Colors.white : Colors.black,
            ),
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 90,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? Colors.green : Colors.grey,
            ),
          ),
        ),
      ],
    );
  }
}