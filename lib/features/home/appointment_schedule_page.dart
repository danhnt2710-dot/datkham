import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'final.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AppointmentSchedulePage extends StatefulWidget {
  final String fullName;
  final int method; // 0 = chuyên khoa, 1 = bác sĩ
  final String khoa;
  final String doctorName;
  final String hospitalName;
  final String hospitalAddress;

  const AppointmentSchedulePage({
    super.key,
    required this.fullName,
    required this.method,
    required this.khoa,
    required this.doctorName,
    required this.hospitalName,
    required this.hospitalAddress,
  });

  @override
  State<AppointmentSchedulePage> createState() =>
      _AppointmentSchedulePageState();
}

class _AppointmentSchedulePageState extends State<AppointmentSchedulePage> {
  List<DateTime> availableDates = [];
  DateTime? selectedDate;

  // ĐÃ SỬA: Đổi mặc định thành --:-- để không bị dính số 14:00 nếu hết giờ
  String selectedTime = "--:--";
  List<String> times = [];

  @override
  void initState() {
    super.initState();
    // ĐÃ SỬA: Không gọi hàm tạo giờ ở đây nữa, vì ta cần đợi load xong ngày mới tạo giờ
    loadSchedule();
  }

  // HÀM MỚI: Tính toán lại giờ khám mỗi khi đổi ngày
  void updateTimesForSelectedDate() {
    if (selectedDate == null) return;

    final now = DateTime.now();
    final List<String> allTimes = [
      "07:00", "08:00", "09:00", "10:00", "11:00",
      "13:00", "14:00", "15:00", "16:00", "17:00",
    ];

    times.clear();

    bool isToday = selectedDate!.year == now.year &&
        selectedDate!.month == now.month &&
        selectedDate!.day == now.day;

    for (final time in allTimes) {
      if (isToday) {
        final parts = time.split(":");
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);

        // Điều kiện giữ lại giờ: Giờ khám phải lớn hơn giờ hiện tại
        if (hour > now.hour || (hour == now.hour && minute > now.minute)) {
          times.add(time);
        }
      } else {
        times.add(time);
      }
    }

    if (times.isNotEmpty) {
      selectedTime = times.first;
    } else {
      selectedTime = "--:--";
      if (isToday) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              // In thẳng giờ hệ thống mà App đang đọc ra thông báo
              content: Text("Đã hết giờ! (App đang hiểu giờ hiện tại là: ${now.hour}h${now.minute})"),
              duration: const Duration(seconds: 4),
            ),
          );
        });
      }
    }
  }

  Future<void> loadSchedule() async {
    if (widget.method == 0) {
      final now = DateTime.now();
      availableDates = List.generate(
        4,
            (index) => DateTime(now.year, now.month, now.day + index),
      );

      selectedDate = availableDates.first;

      if (!mounted) return;

      setState(() {
        updateTimesForSelectedDate(); // ĐÃ THÊM: Tạo danh sách giờ sau khi có ngày
      });
      return;
    }

    final result = await FirebaseFirestore.instance
        .collection("dsbs")
        .where("tenBacSi", isEqualTo: widget.doctorName)
        .get();

    if (result.docs.isEmpty) {
      if (!mounted) return;
      setState(() {});
      return;
    }

    final data = result.docs.first.data();
    final List<dynamic> lichKham = data["lichKham"] ?? [];
    final now = DateTime.now();

    for (int i = 0; i < 4; i++) {
      final date = DateTime(now.year, now.month, now.day + i);
      final thu = getThu(date);

      if (lichKham.contains(thu)) {
        availableDates.add(date);
      }
    }

    if (availableDates.isNotEmpty) {
      selectedDate = availableDates.first;
    }

    if (!mounted) return;

    setState(() {
      updateTimesForSelectedDate(); // ĐÃ THÊM: Tạo danh sách giờ sau khi có ngày
    });
  }

  String getThu(DateTime date) {
    switch (date.weekday) {
      case 1: return "Thứ 2";
      case 2: return "Thứ 3";
      case 3: return "Thứ 4";
      case 4: return "Thứ 5";
      case 5: return "Thứ 6";
      case 6: return "Thứ 7";
      default: return "CN";
    }
  }

  String getShortThu(DateTime date) {
    switch (date.weekday) {
      case 1: return "T2";
      case 2: return "T3";
      case 3: return "T4";
      case 4: return "T5";
      case 5: return "T6";
      case 6: return "T7";
      default: return "CN";
    }
  }

  String formatDate(DateTime date) {
    return "${date.day}/${date.month}";
  }

  void chooseTime() {
    if (times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Không có giờ khám nào khả dụng")),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return ListView.builder(
          itemCount: times.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: const Icon(
                Icons.access_time,
                color: Colors.green,
              ),
              title: Text(times[index]),
              onTap: () {
                setState(() {
                  selectedTime = times[index];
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
        title: const Text("Chọn lịch khám"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                buildStep("1", "Chọn phương thức", true),
                buildStep("2", "Chọn lịch khám", true),
                buildStep("3", "Xác nhận", false),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              "Chọn ngày và giờ khám",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              "Bệnh nhân: ${widget.fullName}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 5),
            Text(
              widget.method == 0
                  ? "Theo chuyên khoa: ${widget.khoa}"
                  : "Theo bác sĩ: ${widget.doctorName}",
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 30),
            const Text(
              "Chọn ngày khám",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 15),
            if (availableDates.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    "Không có lịch khám",
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              )
            else
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: availableDates.length,
                  itemBuilder: (context, index) {
                    final date = availableDates[index];
                    final selected = selectedDate == date;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedDate = date;
                          // ĐÃ THÊM: Tính lại danh sách giờ khi người dùng chọn ngày khác
                          updateTimesForSelectedDate();
                        });
                      },
                      child: Container(
                        width: 110,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: selected ? Colors.green : Colors.white,
                          border: Border.all(color: Colors.green),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              getShortThu(date),
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.black,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              formatDate(date),
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.black,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 30),
            const Text(
              "Giờ khám",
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
                border: Border.all(
                  color: Colors.green,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 40,
                    color: Colors.green,
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedTime, // Sẽ hiển thị --:-- nếu hết giờ
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        if (selectedDate != null)
                          Text(
                            "Ngày: ${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                          ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 35,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton.icon(
                onPressed: chooseTime,
                icon: const Icon(Icons.edit),
                label: const Text("Đổi giờ khám"),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () async {
                  if (selectedTime == "--:--") {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Vui lòng chọn một giờ khám hợp lệ!"),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // 🌟 1. HIỆN LOADING KHI ĐANG CHECK FIREBASE (Tùy chọn UX)
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.green)),
                  );

                  try {
                    // 🌟 2. KIỂM TRA LỊCH TRÙNG TRONG FIRESTORE
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      final checkSnapshot = await FirebaseFirestore.instance
                          .collection('appointments')
                          .where('userId', isEqualTo: user.uid)
                          .where('date', isEqualTo: selectedDate!.toIso8601String())
                          .get();

                      // Nếu list kết quả trả về không rỗng -> Tức là ngày này đã có lịch đặt rồi
                      if (checkSnapshot.docs.isNotEmpty) {
                        // Tắt vòng xoay loading
                        if (mounted) Navigator.pop(context);

                        final ngayDaDat = "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}";

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Ngày $ngayDaDat bạn đã đặt lịch khám rồi. Mỗi ngày chỉ được đặt 1 lần!"),
                              backgroundColor: Colors.orange.shade700,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                        return; // ⛔ Dừng lại, không cho chạy sang trang FinalPage nữa
                      }
                    }

                    // Tắt vòng xoay loading
                    if (mounted) Navigator.pop(context);

                    // 🌟 3. NẾU KHÔNG BỊ TRÙNG THÌ CHO ĐI TIẾP SANG FINAL PAGE
                    if (!mounted) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FinalPage(
                          fullName: widget.fullName,
                          method: widget.method,
                          khoa: widget.khoa,
                          doctorName: widget.doctorName,
                          selectedDate: selectedDate!,
                          selectedTime: selectedTime,
                          hospitalName: widget.hospitalName,
                          hospitalAddress: widget.hospitalAddress,
                        ),
                      ),
                    );
                  } catch (e) {
                    if (mounted) Navigator.pop(context); // Tắt loading nếu lỗi
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Lỗi kiểm tra lịch: $e"), backgroundColor: Colors.red),
                      );
                    }
                  }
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

  Widget buildStep(String step, String title, bool active) {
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
          width: 100,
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