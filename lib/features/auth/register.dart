import 'package:flutter/material.dart';
import 'login.dart';
import 'setup_account.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {

  final TextEditingController fullNameController =
  TextEditingController();

  final TextEditingController birthController =
  TextEditingController();

  final TextEditingController cccdController =
  TextEditingController();

  final TextEditingController phoneController =
  TextEditingController();

  final TextEditingController bhytController =
  TextEditingController();


  @override
  Widget build(BuildContext context) {
    final screenWidth =
        MediaQuery.of(context).size.width;

    return Scaffold(

      backgroundColor:
      const Color(0xFFF3F8ED),

      body: SafeArea(

        child: SingleChildScrollView(

          child: Column(

            children: [

              const SizedBox(height: 30),

              /// LOGO
              Image.asset(
                'assets/images/logo.jpg',

                width: screenWidth * 0.82,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 20),

              /// TITLE
              const Text(
                'BỆNH VIỆN NHÂN DÂN\n GIA ĐỊNH',

                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1FA34A),
                ),

                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 8),

              const Text(
                'GIA DINH HOSPITAL',

                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF8BC79B),
                ),
              ),

              const SizedBox(height: 40),

              const Padding(
                padding:
                EdgeInsets.symmetric(
                  horizontal: 24,
                ),

                child: Text(
                  'Vui lòng nhập thông tin cá nhân để đăng ký tài khoản',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(height: 30),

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
                  BorderRadius.circular(35),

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
                      fullNameController,
                      hint: 'Họ và tên',
                      icon: Icons.person,
                    ),

                    const SizedBox(height: 20),

                    buildTextField(
                      controller:
                      birthController,
                      hint:
                      'Ngày sinh (dd/MM/yyyy)',
                      icon:
                      Icons.calendar_month,
                      readOnly: true,
                      onTap: () {
                        _selectDate(context);
                      },
                    ),

                    const SizedBox(height: 20),

                    buildTextField(
                      controller:
                      cccdController,
                      hint: 'Số CCCD',
                      icon:
                      Icons.badge_outlined,
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 20),

                    buildTextField(
                      controller:
                      phoneController,
                      hint: 'Số điện thoại',
                      icon: Icons.phone,
                      keyboardType: TextInputType.phone,
                    ),

                    const SizedBox(height: 25),

                    buildTextField(
                      controller:
                      bhytController,
                      hint: 'Số bảo hiểm y tế',
                      icon: Icons.health_and_safety,
                      keyboardType: TextInputType.number,
                    ),

                    const SizedBox(height: 25),

                    /// QR BUTTON
                    // Container(
                    //
                    //   width: double.infinity,
                    //   height: 60,
                    //
                    //   decoration: BoxDecoration(
                    //
                    //     border: Border.all(
                    //       color:
                    //       const Color(
                    //         0xFF1FA34A,
                    //       ),
                    //       width: 2,
                    //     ),
                    //
                    //     borderRadius:
                    //     BorderRadius.circular(
                    //       20,
                    //     ),
                    //   ),
                    //
                    //   child: const Row(
                    //
                    //     mainAxisAlignment:
                    //     MainAxisAlignment.center,
                    //
                    //     children: [
                    //
                    //       Icon(
                    //         Icons.qr_code_scanner,
                    //         color:
                    //         Color(0xFF1FA34A),
                    //         size: 30,
                    //       ),
                    //
                    //       SizedBox(width: 10),
                    //
                    //       Text(
                    //         'Quét QR trên Phiếu Khám',
                    //
                    //         style: TextStyle(
                    //           fontSize: 20,
                    //           fontWeight:
                    //           FontWeight.w600,
                    //           color:
                    //           Color(
                    //             0xFF1FA34A,
                    //           ),
                    //         ),
                    //       ),
                    //     ],
                    //   ),
                    // ),

                    const SizedBox(height: 25),

                    /// CONTINUE BUTTON
                    SizedBox(

                      width: double.infinity,
                      height: 60,

                      child: ElevatedButton(

                        style: ElevatedButton.styleFrom(

                          backgroundColor:
                          const Color(0xFF1FA34A),

                          shape: RoundedRectangleBorder(

                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                        ),


                        child: const Text(

                          'Tiếp tục',

                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),
                        onPressed: () {
                          // Ẩn bàn phím khi bấm nút (giúp UI gọn gàng hơn khi hiện pop-up)
                          FocusScope.of(context).unfocus();

                          final fullName = fullNameController.text.trim();
                          final birthDate = birthController.text.trim();
                          final cccd = cccdController.text.trim();
                          final phone = phoneController.text.trim();
                          final bhyt = bhytController.text.trim();

                          // 1. KIỂM TRA RỖNG
                          if (fullName.isEmpty || birthDate.isEmpty || cccd.isEmpty || phone.isEmpty || bhyt.isEmpty) {
                            _showPopupMessage(context, 'Vui lòng điền đầy đủ thông tin!');
                            return;
                          }

                          // 2. KIỂM TRA CCCD (Đúng 12 số, không chứa chữ cái hoặc ký tự đặc biệt)
                          if (!RegExp(r'^\d{12}$').hasMatch(cccd)) {
                            _showPopupMessage(context, 'CCCD không hợp lệ. Phải gồm đúng 12 chữ số!');
                            return;
                          }

                          // 3. KIỂM TRA SỐ ĐIỆN THOẠI (Đúng 10 số, không chứa chữ cái)
                          if (!RegExp(r'^\d{10}$').hasMatch(phone)) {
                            _showPopupMessage(context, 'Số điện thoại không hợp lệ. Phải gồm đúng 10 chữ số!');
                            return;
                          }

                          // 4. KIỂM TRA SỐ BHYT (Đúng 10 số, không chứa chữ cái)
                          if (!RegExp(r'^\d{10}$').hasMatch(bhyt)) {
                            _showPopupMessage(context, 'Số BHYT không hợp lệ. Phải gồm đúng 10 chữ số!');
                            return;
                          }

                          // Nếu vượt qua toàn bộ bước kiểm tra, cho phép chuyển trang
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => SetupAccountScreen(
                                fullName: fullName,
                                birthDate: birthDate,
                                cccd: cccd,
                                phone: phone,
                                bhyt: bhyt,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              GestureDetector(

                onTap: () {

                  Navigator.pushReplacement(

                    context,

                    MaterialPageRoute(
                      builder: (context) =>
                      const LoginScreen(),
                    ),
                  );
                },

                child: const Text(

                  'Quay lại đăng nhập',

                  style: TextStyle(
                    fontSize: 22,
                    color: Color(0xFF1FA34A),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {

    return SizedBox(

      height: 65,

      child: TextField(

        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        onTap: onTap,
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
  // Hàm hiển thị lịch chọn ngày
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(), // Ngày mặc định khi mở lịch
      firstDate: DateTime(1900),   // Giới hạn năm nhỏ nhất
      lastDate: DateTime.now(),    // Giới hạn không cho phép chọn ngày tương lai
      builder: (context, child) {
        // Tuỳ chỉnh màu sắc lịch đồng bộ với màu xanh của App
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1FA34A),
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
        // Định dạng lại thành dd/MM/yyyy
        final day = picked.day.toString().padLeft(2, '0');
        final month = picked.month.toString().padLeft(2, '0');
        final year = picked.year.toString();
        birthController.text = "$day/$month/$year";
      });
    }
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