import 'package:datkham/main_screen.dart';
import 'package:flutter/material.dart';
import 'register.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../home/main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final TextEditingController accountController =
  TextEditingController();

  final TextEditingController passwordController =
  TextEditingController();

  bool isHidePassword = true;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {

    final size =
        MediaQuery.of(context).size;

    return Scaffold(

      backgroundColor:
      const Color(0xFFF3F8ED),

      body: SafeArea(

        child: SingleChildScrollView(

          child: Column(

            children: [

              SizedBox(
                height: size.height * 0.04,
              ),

              /// LOGO
              Image.asset(
                'assets/images/logo.jpg',

                width: size.width * 0.82,

                fit: BoxFit.contain,
              ),

              SizedBox(
                height: size.height * 0.02,
              ),

              /// TITLE
              const Text(

                'BỆNH VIỆN NHÂN DÂN GIA ĐỊNH',

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1FA34A),
                ),
              ),

              const SizedBox(height: 6),

              const Text(

                'GIA DINH HOSPITAL',

                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF8BC79B),
                ),
              ),

              SizedBox(
                height: size.height * 0.05,
              ),

              const Padding(

                padding:
                EdgeInsets.symmetric(
                  horizontal: 24,
                ),

                child: Text(

                  'Xin chào, vui lòng đăng nhập để sử dụng hệ thống',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.black87,
                  ),
                ),
              ),

              SizedBox(
                height: size.height * 0.04,
              ),

              /// CARD
              Container(

                margin:
                const EdgeInsets.symmetric(
                  horizontal: 20,
                ),

                padding:
                const EdgeInsets.all(24),

                decoration: BoxDecoration(

                  color: Colors.white,

                  borderRadius:
                  BorderRadius.circular(
                    35,
                  ),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                    ),
                  ],
                ),

                child: Column(

                  children: [

                    buildTextField(

                      controller:
                      accountController,

                      hint:
                      'Tài khoản/CCCD',

                      icon: Icons.person,
                    ),

                    const SizedBox(height: 20),

                    buildPasswordField(),

                    const SizedBox(height: 25),

                    /// LOGIN BUTTON
                    /// LOGIN BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        // 🌟 KHOÁ NÚT BẤM KHI ĐANG LOADING
                        onPressed: isLoading ? null : () async {
                          // Bật trạng thái Loading
                          setState(() {
                            isLoading = true;
                          });

                          try {
                            FocusScope.of(context).unfocus();

                            final account = accountController.text.trim();
                            final password = passwordController.text.trim();

                            if (account.isEmpty || password.isEmpty) {
                              _showPopupMessage(context, "Vui lòng nhập đầy đủ tài khoản và mật khẩu!");
                              return;
                            }

                            // 🌟 TỐI ƯU LOGIC: Phân loại đầu vào thông minh
                            // CCCD luôn là 12 chữ số. Nếu đúng định dạng, ta chỉ tìm theo CCCD. Nếu không, chỉ tìm theo Username.
                            bool isCccdFormat = RegExp(r'^\d{12}$').hasMatch(account);

                            QuerySnapshot<Map<String, dynamic>> result;

                            if (isCccdFormat) {
                              // Chắc chắn nhập CCCD, chỉ quét CCCD (Giảm 1 nửa thời gian)
                              result = await FirebaseFirestore.instance
                                  .collection('users')
                                  .where('cccd', isEqualTo: account)
                                  .get();
                            } else {
                              // Không phải định dạng CCCD, chỉ quét Username
                              result = await FirebaseFirestore.instance
                                  .collection('users')
                                  .where('username', isEqualTo: account)
                                  .get();
                            }

                            if (result.docs.isEmpty) {
                              _showPopupMessage(context, "Không tìm thấy tài khoản hoặc CCCD này!");
                              return;
                            }

                            final realEmail = result.docs.first['email'];

                            await FirebaseAuth.instance.signInWithEmailAndPassword(
                              email: realEmail,
                              password: password,
                            );

                            if (!context.mounted) return;

                            _showPopupMessage(context, "Đăng nhập thành công!", isError: false);

                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MainScreen(),
                              ),
                                  (route) => false,
                            );

                          } on FirebaseAuthException catch (e) {
                            String errorMessage = "Đã xảy ra lỗi đăng nhập!";
                            if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
                              errorMessage = "Mật khẩu không chính xác!";
                            } else if (e.code == 'user-not-found') {
                              errorMessage = "Tài khoản không tồn tại!";
                            } else if (e.code == 'too-many-requests') {
                              errorMessage = "Đăng nhập sai quá nhiều lần. Vui lòng thử lại sau!";
                            }
                            _showPopupMessage(context, errorMessage);
                          } catch (e) {
                            if (!context.mounted) return;
                            _showPopupMessage(context, "Lỗi kết nối, vui lòng thử lại sau!");
                          } finally {
                            // 🌟 Tắt Loading dù thành công hay thất bại
                            if (mounted) {
                              setState(() {
                                isLoading = false;
                              });
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1FA34A),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        // 🌟 THAY ĐỔI GIAO DIỆN NÚT BẤM KHI LOADING
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text(
                          'Đăng nhập',
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(
                height: size.height * 0.04,
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                ),
                child: Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [

                    const SizedBox(),

                    GestureDetector(
                      onTap: () => _showForgotPasswordDialog(context),
                      child: const Text(
                        'Quên mật khẩu?',
                        style: TextStyle(
                          fontSize: 16, // Font hơi nhỏ hơn nút Đăng ký để làm điểm nhấn phụ
                          color: Colors.grey,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                            const RegisterScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Đăng ký tài khoản',
                        style: TextStyle(
                          fontSize: 20,
                          color: Color(0xFF1FA34A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

        ),
      ),
    );
  }

  Widget buildTextField({

    required TextEditingController
    controller,

    required String hint,

    required IconData icon,
  }) {

    return SizedBox(

      height: 65,

      child: TextField(

        controller: controller,

        decoration: InputDecoration(

          hintText: hint,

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

            borderSide: const BorderSide(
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

            borderSide: const BorderSide(
              color: Color(0xFF1FA34A),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildPasswordField() {

    return SizedBox(

      height: 65,

      child: TextField(

        controller: passwordController,

        obscureText: isHidePassword,

        decoration: InputDecoration(

          hintText: 'Mật khẩu',

          prefixIcon: const Icon(
            Icons.lock,
            color: Color(0xFF1FA34A),
          ),

          suffixIcon: IconButton(

            onPressed: () {

              setState(() {

                isHidePassword =
                !isHidePassword;
              });
            },

            icon: Icon(

              isHidePassword
                  ? Icons.visibility_off
                  : Icons.visibility,

              color: Colors.grey,
            ),
          ),

          enabledBorder:
          OutlineInputBorder(

            borderRadius:
            BorderRadius.circular(
              20,
            ),

            borderSide: const BorderSide(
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

            borderSide: const BorderSide(
              color: Color(0xFF1FA34A),
              width: 2,
            ),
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
  void _showForgotPasswordDialog(BuildContext context) {
    final TextEditingController emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Khôi phục mật khẩu"),
        content: TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: "Nhập email đăng ký của bạn",
            prefixIcon: const Icon(Icons.email, color: Color(0xFF1FA34A)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1FA34A)),
            onPressed: () async {
              final email = emailController.text.trim();
              if (email.isEmpty || !email.contains('@')) {
                _showPopupMessage(context, "Vui lòng nhập email hợp lệ!");
                return;
              }

              try {
                // Firebase gửi email
                await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

                if (!mounted) return;
                Navigator.pop(context); // Đóng dialog
                _showPopupMessage(context, "Đã gửi mail! Vui lòng kiểm tra hộp thư.", isError: false);
              } on FirebaseAuthException catch (e) {
                _showPopupMessage(context, "Lỗi: ${e.message}");
              }
            },
            child: const Text("Gửi yêu cầu", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}