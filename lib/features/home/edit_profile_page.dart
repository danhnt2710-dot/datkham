import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProfilePage extends StatefulWidget {

  final String docId;

  const EditProfilePage({
    super.key,
    required this.docId,
  });

  @override
  State<EditProfilePage> createState() =>
      _EditProfilePageState();
}

class _EditProfilePageState
    extends State<EditProfilePage> {

  final TextEditingController fullNameController =
  TextEditingController();

  final TextEditingController phoneController =
  TextEditingController();

  final TextEditingController cccdController =
  TextEditingController();

  final TextEditingController bhytController =
  TextEditingController();

  final TextEditingController birthDateController =
  TextEditingController();

  final TextEditingController emailController =
  TextEditingController();

  final TextEditingController usernameController =
  TextEditingController();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    loadUserData();
  }

  Future<void> loadUserData() async {

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.docId)
        .get();

    final data = doc.data();

    if (data != null) {

      fullNameController.text =
          data['fullName'] ?? '';

      phoneController.text =
          data['phone'] ?? '';

      cccdController.text =
          data['cccd'] ?? '';

      bhytController.text =
          data['bhyt'] ?? '';

      birthDateController.text =
          data['birthDate'] ?? '';

      emailController.text =
          data['email'] ?? '';

      usernameController.text =
          data['username'] ?? '';
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text("Chỉnh sửa thông tin"),

        backgroundColor: Colors.green,

        foregroundColor: Colors.white,
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : SingleChildScrollView(

        padding: const EdgeInsets.all(16),

        child: Column(

          children: [

            buildTextField(
              fullNameController,
              "Họ và tên",
              Icons.person_outline,
            ),

            buildTextField(
              phoneController,
              "Số điện thoại",
              Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),

            buildTextField(
              cccdController,
              "CCCD",
              Icons.badge_outlined,
              keyboardType: TextInputType.number,
            ),

            buildTextField(
              bhytController,
              "BHYT",
              Icons.health_and_safety,
              keyboardType: TextInputType.number,
            ),

            buildTextField(
              birthDateController,
              "Ngày sinh",
              Icons.cake_outlined,
              readOnly: true,
              onTap: (){
                _selectDate(context);
              }
            ),

            buildTextField(
              emailController,
              "Email",
              Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),

            buildTextField(
              usernameController,
              "Tài khoản",
              Icons.account_circle_outlined,
            ),

            const SizedBox(height: 30),

            SizedBox(

              width: double.infinity,

              height: 50,

              child: ElevatedButton(

                onPressed: () async {

                  final fullName = fullNameController.text.trim();

                  final phone = phoneController.text.trim();

                  final cccd = cccdController.text.trim();

                  final bhyt = bhytController.text.trim();

                  final birthDate = birthDateController.text.trim();

                  final email = emailController.text.trim();

                  final username = usernameController.text.trim();

                  // 1. Kiểm tra trống
                  if (fullName.isEmpty || phone.isEmpty || cccd.isEmpty ||bhyt.isEmpty || birthDate.isEmpty || email.isEmpty || username.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Vui lòng nhập đầy đủ thông tin")),
                    );
                    return;
                  }

                  // 2. Kiểm tra định dạng CCCD (12 số)
                  if (!RegExp(r'^\d{12}$').hasMatch(cccd)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('CCCD không hợp lệ (Phải đúng 12 số)')),
                    );
                    return;
                  }

                  // 3. Kiểm tra định dạng Số điện thoại (10 số)
                  if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Số điện thoại không hợp lệ (Phải đúng 10 số)')),
                    );
                    return;
                  }

                  //Kiểm tra định dạng Số bhyt (10 số)
                  if (!RegExp(r'^\d{10}$').hasMatch(bhyt)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Số BHYT không hợp lệ')),
                    );
                    return;
                  }

                  // 4. Kiểm tra định dạng Email
                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(email)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Email không hợp lệ (Ví dụ: abc@gmail.com)')),
                    );
                    return;
                  }

                  // Hạ bàn phím xuống khi bắt đầu lưu
                  FocusScope.of(context).unfocus();

                  // Tìm dữ liệu bị trùng
                  final checkData = await FirebaseFirestore.instance
                      .collection('users')
                      .get();

                  bool isPhoneExist = false;

                  bool isEmailExist = false;

                  bool isCccdExist = false;

                  bool isBhytExist = false;

                  bool isUsernameExist = false;

                  for (var doc in checkData.docs) {

                    // Bỏ qua chính tài khoản hiện tại
                    if (doc.id == widget.docId) continue;

                    final data = doc.data();

                    if (data['phone'] == phone) {
                      isPhoneExist = true;
                    }

                    if (data['email'] == email) {
                      isEmailExist = true;
                    }

                    if (data['cccd'] == cccd) {
                      isCccdExist = true;
                    }

                    if (data['bhyt'] == bhyt) {
                      isBhytExist = true;
                    }

                    if (data['username'] == username) {
                      isUsernameExist = true;
                    }
                  }

                  // Báo lỗi
                  if (isPhoneExist) {

                    ScaffoldMessenger.of(context).showSnackBar(

                      const SnackBar(
                        content: Text("Số điện thoại đã tồn tại"),
                      ),
                    );

                    return;
                  }

                  if (isEmailExist) {

                    ScaffoldMessenger.of(context).showSnackBar(

                      const SnackBar(
                        content: Text("Email đã tồn tại"),
                      ),
                    );

                    return;
                  }

                  if (isCccdExist) {

                    ScaffoldMessenger.of(context).showSnackBar(

                      const SnackBar(
                        content: Text("CCCD đã tồn tại"),
                      ),
                    );

                    return;
                  }

                  if (isBhytExist) {

                    ScaffoldMessenger.of(context).showSnackBar(

                      const SnackBar(
                        content: Text("BHYT đã tồn tại"),
                      ),
                    );

                    return;
                  }

                  if (isUsernameExist) {

                    ScaffoldMessenger.of(context).showSnackBar(

                      const SnackBar(
                        content: Text("Tên tài khoản đã tồn tại"),
                      ),
                    );

                    return;
                  }

                  // Cập nhật dữ liệu
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(widget.docId)
                      .update({

                    'fullName': fullName,

                    'phone': phone,

                    'cccd': cccd,

                    'bhyt': bhyt,

                    'birthDate': birthDate,

                    'email': email,

                    'username': username,
                  });

                  ScaffoldMessenger.of(context).showSnackBar(

                    const SnackBar(
                      content: Text("Cập nhật thành công"),
                    ),
                  );

                  Navigator.pop(context);
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),

                child: const Text(

                  "Lưu thay đổi",

                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(
      TextEditingController controller,
      String label,
      IconData icon, {
        TextInputType keyboardType = TextInputType.text,
        bool readOnly = false,
        VoidCallback? onTap,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType, // Gọi bàn phím tương ứng
        readOnly: readOnly,         // Khóa gõ phím nếu cần
        onTap: onTap,               // Xử lý sự kiện nhấn
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
  Future<void> _selectDate(BuildContext context) async {
    // Phân tích ngày cũ trên ô text (nếu có) để set mặc định cho lịch
    DateTime initialDate = DateTime.now();
    if (birthDateController.text.isNotEmpty) {
      try {
        final parts = birthDateController.text.split('/');
        if (parts.length == 3) {
          initialDate = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        }
      } catch (e) {
        initialDate = DateTime.now();
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(), // Không cho chọn ngày ở tương lai
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.green,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        final day = picked.day.toString().padLeft(2, '0');
        final month = picked.month.toString().padLeft(2, '0');
        final year = picked.year.toString();
        birthDateController.text = "$day/$month/$year";
      });
    }
  }
}