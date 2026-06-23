import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'login.dart';

class SetupAccountScreen extends StatefulWidget {

  final String fullName;
  final String birthDate;
  final String cccd;
  final String phone;
  final String bhyt;

  const SetupAccountScreen({

    super.key,

    required this.fullName,
    required this.birthDate,
    required this.cccd,
    required this.phone,
    required this.bhyt,
  });

  @override
  State<SetupAccountScreen> createState() =>
      _SetupAccountScreenState();
}

class _SetupAccountScreenState
    extends State<SetupAccountScreen> {

  final usernameController =
  TextEditingController();

  final emailController =
  TextEditingController();

  final passwordController =
  TextEditingController();

  final confirmPasswordController =
  TextEditingController();

  bool hidePassword = true;
  bool hideConfirmPassword = true;

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
      const Color(0xFFF3F8ED),

      appBar: AppBar(

        backgroundColor:
        const Color(0xFF1FA34A),

        title: const Text(
          'Tạo tài khoản',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(

        padding:
        const EdgeInsets.all(20),

        child: Column(

          children: [

            const SizedBox(height: 30),

            buildTextField(
              controller:
              usernameController,
              label:
              'Tên đăng nhập',
              icon:
              Icons.person,
            ),

            const SizedBox(height: 20),

            buildTextField(
              controller:
              emailController,
              label:
              'Email',
              icon:
              Icons.email,
              keyboardType: TextInputType.emailAddress,
            ),

            const SizedBox(height: 20),

            buildPasswordField(
              controller:
              passwordController,
              label:
              'Mật khẩu',
              hide:
              hidePassword,
              onToggle: () {

                setState(() {

                  hidePassword =
                  !hidePassword;
                });
              },
            ),

            const SizedBox(height: 20),

            buildPasswordField(
              controller:
              confirmPasswordController,
              label:
              'Xác nhận mật khẩu',
              hide:
              hideConfirmPassword,
              onToggle: () {

                setState(() {

                  hideConfirmPassword =
                  !hideConfirmPassword;
                });
              },
            ),

            const SizedBox(height: 40),

            SizedBox(

              width: double.infinity,
              height: 60,

              child: ElevatedButton(

                onPressed: () async {
                  // 1. Lấy dữ liệu và loại bỏ khoảng trắng thừa (trim)
                  final username = usernameController.text.trim();
                  final email = emailController.text.trim();
                  final password = passwordController.text;
                  final confirmPassword = confirmPasswordController.text;

                  // 2. KIỂM TRA RỖNG
                  if (username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
                    _showPopupMessage(context,'Vui lòng điền đầy đủ tất cả các ô!');
                    return;
                  }

                  // 3. KIỂM TRA ĐỊNH DẠNG EMAIL BẰNG REGEX
                  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(email)) {
                    _showPopupMessage(context,'Email không hợp lệ (Ví dụ: abc@gmail.com)');
                    return;
                  }

                  // 4. KIỂM TRA ĐỘ DÀI MẬT KHẨU (Firebase bắt buộc tối thiểu 6 ký tự)
                  if (password.length < 6) {
                    _showPopupMessage(context,'Mật khẩu phải có ít nhất 6 ký tự!');
                    return;
                  }

                  // 5. KIỂM TRA MẬT KHẨU KHỚP NHAU
                  if (password != confirmPassword) {
                    _showPopupMessage(context,'Mật khẩu xác nhận không khớp!');
                    return;
                  }

                  // 6. ẨN BÀN PHÍM KHI BẮT ĐẦU XỬ LÝ ĐĂNG KÝ
                  FocusScope.of(context).unfocus();

                  // Bắt đầu gọi API đăng ký
                  final result = await AuthService().registerUser(
                    fullName: widget.fullName,
                    birthDate: widget.birthDate,
                    cccd: widget.cccd,
                    phone: widget.phone,
                    bhyt: widget.bhyt,
                    username: username,
                    email: email,
                    password: password,
                  );

                  if (!context.mounted) return;

                  if (result == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tạo tài khoản thành công!'),
                        backgroundColor: Colors.green,
                      ),
                    );

                    // Chuyển về trang đăng nhập và xoá stack cũ
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                          (route) => false,
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },

                style:
                ElevatedButton.styleFrom(

                  backgroundColor:
                  const Color(
                    0xFF1FA34A,
                  ),

                  shape:
                  RoundedRectangleBorder(

                    borderRadius:
                    BorderRadius.circular(
                      18,
                    ),
                  ),
                ),

                child: const Text(

                  'Tạo tài khoản',

                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.white,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTextField({

    required TextEditingController
    controller,

    required String label,

    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {

    return TextField(

      controller: controller,
      keyboardType: keyboardType,

      decoration: InputDecoration(

        labelText: label,

        prefixIcon: Icon(
          icon,
          color: const Color(0xFF1FA34A),
        ),

        enabledBorder:
        OutlineInputBorder(

          borderRadius:
          BorderRadius.circular(
            20,
          ),

          borderSide:
          const BorderSide(
            color: Color(0xFF1FA34A),
            width: 2,
          ),
        ),

        focusedBorder:
        OutlineInputBorder(

          borderRadius:
          BorderRadius.circular(
            20,
          ),

          borderSide:
          const BorderSide(
            color: Color(0xFF1FA34A),
            width: 2,
          ),
        ),
      ),
    );
  }

  Widget buildPasswordField({

    required TextEditingController
    controller,

    required String label,

    required bool hide,

    required VoidCallback onToggle,
  }) {

    return TextField(

      controller: controller,

      obscureText: hide,

      decoration: InputDecoration(

        labelText: label,

        prefixIcon: const Icon(
          Icons.lock,
          color: Color(0xFF1FA34A),
        ),

        suffixIcon: IconButton(

          onPressed: onToggle,

          icon: Icon(

            hide
                ? Icons.visibility_off
                : Icons.visibility,
          ),
        ),

        enabledBorder:
        OutlineInputBorder(

          borderRadius:
          BorderRadius.circular(
            20,
          ),

          borderSide:
          const BorderSide(
            color: Color(0xFF1FA34A),
            width: 2,
          ),
        ),

        focusedBorder:
        OutlineInputBorder(

          borderRadius:
          BorderRadius.circular(
            20,
          ),

          borderSide:
          const BorderSide(
            color: Color(0xFF1FA34A),
            width: 2,
          ),
        ),
      ),
    );
  }
  // Hàm hiển thị thông báo dạng Pop-up nổi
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