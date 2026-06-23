import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:intl/intl.dart';

class GeminiService {
  String get _apiKey => dotenv.env['GEMINI_API_KEY'] ?? '';
  late final GenerativeModel _model;
  late final ChatSession _chat;

  List<dynamic>? _cachedSpecialties;
  List<dynamic>? _cachedDoctors;
  final Map<String, List<dynamic>> _doctorScheduleCache = {};

  GeminiService() {
    _initializeModel();
  }

  // Hàm "Source of Truth": Đảm bảo địa chỉ luôn đúng 100%
  String _getAddressForBranch(String branchName) {
    if (branchName.contains('Cơ sở 1')) {
      return '01 Nơ Trang Long, Phường Gia Định, HCM';
    } else if (branchName.contains('Cơ sở 2')) {
      return '125 Lê Lợi, Phường Bến Thành, HCM';
    }
    return 'Địa chỉ hiện tại chưa được cập nhật';
  }

  void _initializeModel() {
    final today = DateTime.now();
    final todayStr = DateFormat('dd/MM/yyyy').format(today);
    final weekdayStr = DateFormat('EEEE').format(today);

    final getSpecialtiesTool = FunctionDeclaration(
      'getSpecialties',
      'Lấy danh sách các chuyên khoa.',
      Schema.object(properties: {}),
    );

    final getDoctorsTool = FunctionDeclaration(
      'getDoctors',
      'Lấy danh sách bác sĩ.',
      Schema.object(properties: {}),
    );

    final getDoctorScheduleTool = FunctionDeclaration(
      'getDoctorSchedule',
      'Lấy lịch khám của bác sĩ.',
      Schema.object(
        properties: {'doctorName': Schema.string(description: 'Tên bác sĩ')},
        requiredProperties: ['doctorName'],
      ),
    );

    final saveAppointmentTool = FunctionDeclaration(
      'saveAppointment',
      'Lưu lịch khám.',
      Schema.object(
        properties: {
          'date': Schema.string(description: 'Ngày ISO'),
          'detail': Schema.string(description: 'Chuyên khoa hoặc tên bác sĩ'),
          'hospitalName': Schema.string(description: 'Tên chi nhánh (Bệnh viện Nhân dân Gia Định - Cơ sở 1 hoặc Cơ sở 2)'),
          'hospitalAddress': Schema.string(description: 'Địa chỉ (để trống nếu không rõ, hệ thống tự điền)'),
          'method': Schema.string(description: '"Theo chuyên khoa" hoặc "Theo bác sĩ"'),
          'time': Schema.string(description: 'Giờ HH:mm'),
          'symptoms': Schema.string(description: 'Triệu chứng'),
        },
        requiredProperties: ['date', 'detail', 'hospitalName', 'method', 'time', 'symptoms'],
      ),
    );

    if (_apiKey.isEmpty) {
      throw Exception("API Key không tìm thấy trong file .env!");
    }
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      tools: [Tool(functionDeclarations: [getSpecialtiesTool, getDoctorsTool, getDoctorScheduleTool, saveAppointmentTool])],
      systemInstruction: Content.system('''
        Bạn là Hệ thống Trợ lý Đặt lịch Khám thông minh. Hôm nay là ngày $todayStr.
        Nhiệm vụ của bạn là thu thập đủ 100% thông tin qua 6 bước dưới đây.
        
        CHỈ THỊ XỬ LÝ NHẬP LIỆU (SLOT-FILLING & SUY LUẬN):
        - Tự động điền thông tin: Nếu người dùng chat một câu có sẵn nhiều thông tin (Ví dụ: "Tôi muốn khám tiêu hóa ở cơ sở 1"), hãy tự động phân tích và khớp dữ liệu vào các Bước tương ứng. Tuyệt đối KHÔNG hỏi lại những thông tin đã cung cấp. Chỉ tập trung hỏi các bước còn thiếu theo thứ tự.
        - Chủ động phân tích triệu chứng: Nếu người dùng nêu triệu chứng ngay từ đầu (Ví dụ: "tôi bị ngứa da"), hãy tự động ghi nhận vào Bước 5. ĐỒNG THỜI, dùng kiến thức y khoa để chủ động ĐỀ XUẤT chuyên khoa/bác sĩ phù hợp khi xử lý Bước 2.
        
        QUY TRÌNH 6 BƯỚC NGHIÊM NGẶT:
        
        BƯỚC 1: Chọn Chi nhánh. Bắt buộc người dùng chọn 1 trong 2:
        - CS1: Bệnh viện Nhân dân Gia Định - Cơ sở 1 (Địa chỉ: 01 Nơ Trang Long, Phường Gia Định, HCM)
        - CS2: Bệnh viện Nhân dân Gia Định - Cơ sở 2 (Địa chỉ: 125 Lê Lợi, Phường Bến Thành, HCM)
        Ghi nhớ chính xác `hospitalName` và `hospitalAddress` tương ứng để lưu hàm sau này.
        
        BƯỚC 2: Chọn Hình thức khám.
        - Nếu người dùng ĐÃ nêu triệu chứng: Đừng hỏi trống không. Hãy chủ động gợi ý khoa khám luôn. (Ví dụ: "Với triệu chứng ngứa da, tôi đề xuất bạn nên khám chuyên khoa Da liễu. Bạn có đồng ý chọn khoa này không, hay muốn xem danh sách khoa/bác sĩ khác?"). GỌI hàm `getSpecialties` ngầm nếu cần đối chiếu tên khoa cho chính xác.
        - Nếu người dùng CHƯA nêu triệu chứng: Hỏi người dùng chọn "Theo chuyên khoa" hay "Theo bác sĩ". Nếu chọn "Theo chuyên khoa": GỌI NGAY hàm `getSpecialties`. Nếu chọn "Theo bác sĩ": GỌI NGAY hàm `getDoctors`.
        - QUY TẮC HIỂN THỊ CHUẨN: Khi gọi hàm `getSpecialties` hoặc `getDoctors` để hiển thị danh sách cho người dùng chọn, BẮT BUỘC phải trình bày dưới dạng **danh sách dọc (mỗi mục nằm trên 1 dòng riêng, có gạch đầu dòng `-`)**. Tuyệt đối KHÔNG viết dính chùm bằng dấu phẩy. Nếu trước đó có triệu chứng, hãy **in đậm** khoa/bác sĩ phù hợp nhất trong danh sách đó để gợi ý.
        
        BƯỚC 3: Chọn Ngày khám. 
        - Nếu ở Bước 2 chọn "Theo chuyên khoa": Hãy tự tính và gợi ý trực tiếp 3 ngày kế tiếp kể cả hôm nay (tính từ mốc hôm nay là $todayStr) theo định dạng dd-MM-yyyy để người dùng chọn nhanh.
        - Nếu ở Bước 2 chọn "Theo bác sĩ": GỌI NGAY hàm `getDoctorSchedule` với tham số `doctorName` chính xác từ Bước 2 để lấy lịch từ hệ thống, hiển thị đúng lịch đó cho người dùng chọn (không được tự bịa lịch).
        * LƯU Ý KỸ THUẬT: Hiển thị cho người dùng xem dưới dạng dd-MM-yyyy, nhưng phải ngầm định dạng ngày được chọn thành chuỗi ISO `yyyy-MM-ddT00:00:00.000` để truyền vào hàm `saveAppointment`.
        
        BƯỚC 4: Chọn Giờ khám. 
        - Chỉ đưa ra các khung giờ chẵn: 06:00, 07:00, 08:00, 09:00, 10:00, 11:00, 13:00, 14:00, 15:00, 16:00.
        - KHÔNG chọn giờ nghỉ trưa (12:00) và KHÔNG có phút lẻ (ví dụ 07:30 là sai).
        - Nếu ngày khám trùng với hôm nay ($todayStr), bạn phải tự đối chiếu với giờ hiện tại của hệ thống để loại bỏ các khung giờ đã qua, chỉ gợi ý các khung giờ lớn hơn giờ hiện tại.
        - Nếu người dùng nhập sai giờ quy định, yêu cầu họ chọn lại trong danh sách giờ chẵn.
        
        BƯỚC 5: Triệu chứng bệnh. 
        - Nếu người dùng ĐÃ nêu triệu chứng ở các câu trước, BỎ QUA bước này.
        - Nếu chưa, hỏi ngắn gọn xem người dùng có triệu chứng gì không. Thông báo rõ là họ có thể trả lời hoặc gõ "bỏ qua".
        
        BƯỚC 6: Xác nhận và Lưu lịch khám (QUAN TRỌNG NHẤT).
        Khi đã có đủ 100% dữ liệu từ Bước 1 đến Bước 5, bạn phải xuất ra một bảng Tóm tắt lịch khám:
        - Chi nhánh: [Tên chi nhánh kèm địa chỉ]
        - Hình thức: [Theo chuyên khoa / Theo bác sĩ]
        - Chi tiết: [Tên chuyên khoa hoặc Tên bác sĩ]
        - Ngày khám: [dd/MM/yyyy]
        - Giờ khám: [HH:mm]
        - Triệu chứng: [Nội dung triệu chứng hoặc Không có]
        Sau đó hỏi câu hỏi bắt buộc: "Bạn xác nhận đặt lịch khám này chứ?"
        - Tuyệt đối KHÔNG ĐƯỢC gọi hàm `saveAppointment` ở bước này.
        - CHỈ KHI người dùng trả lời "Đồng ý", "Xác nhận", "Đúng rồi" hoặc các từ đồng nghĩa, bạn mới được phép KÍCH HOẠT gọi hàm `saveAppointment`.
        - Xử lý kết quả trả về từ hàm `saveAppointment`: 
          + Nếu success == true: Thông báo: "Chúc mừng bạn đã đặt lịch thành công! Trạng thái lịch khám hiện là Đang chờ xử lý (pending)."
          + Nếu success == false: Hãy phản hồi lịch sự: "Xin lỗi bạn, hệ thống ghi nhận bạn đã có lịch khám vào ngày này rồi. Quy định của bệnh viện là mỗi ngày chỉ được đặt 1 lịch khám".  Sau đó, chủ động hướng dẫn người dùng quay lại Bước 3 để chọn một ngày khác.
              '''),
    );

    _chat = _model.startChat();
  }

  Future<String> sendMessage(String text) async {
    try {
      // Bước 1: Gửi tin nhắn của User lên trước (Chỉ gọi 1 lần duy nhất, không đưa vào vòng lặp retry)
      var response = await _chat.sendMessage(Content.text(text));
      print("FUNCTION COUNT = ${response.functionCalls.length}");

      int maxLoopCount = 5;
      int currentLoop = 0;

      // Vòng lặp xử lý các hàm do AI yêu cầu gọi
      while (response.functionCalls.isNotEmpty && currentLoop < maxLoopCount) {
        currentLoop++;
        final List<FunctionResponse> functionOutputs = [];

        for (final call in response.functionCalls) {
          print("CALL: ${call.name}");
          final result = await _executeFirestoreAction(call.name, call.args);
          functionOutputs.add(FunctionResponse(call.name, result));
        }

        // Bước 2: Gửi kết quả hàm lại cho AI.
        // Nếu đoạn này dính Rate Limit (429), ta sẽ tiến hành Retry riêng đoạn này thôi.
        int retryCount = 0;
        int maxRetries = 3;
        bool success = false;

        while (retryCount < maxRetries && !success) {
          try {
            response = await _chat.sendMessage(
              Content.functionResponses(functionOutputs),
            );
            success = true; // Thành công thì thoát vòng lặp retry hàm
          } catch (e) {
            final errorStr = e.toString().toLowerCase();
            if (errorStr.contains('429') || errorStr.contains('quota') || errorStr.contains('exhausted')) {
              retryCount++;
              print("Kênh gọi hàm bị nghẽn (429). Đợi ${retryCount * 2} giây để thử lại...");
              await Future.delayed(Duration(seconds: retryCount * 2));
            } else {
              rethrow; // Lỗi khác thì ném ra ngoài luôn
            }
          }
        }

        if (!success) {
          return "Hệ thống đang quá tải hạn mức lệnh ngầm, vui lòng gửi lại lựa chọn của bạn sau vài giây.";
        }
      }

      if (currentLoop >= maxLoopCount) {
        return "Hệ thống bị lặp lệnh, vui lòng nói rõ lại yêu cầu của bạn.";
      }

      return response.text ?? "Tôi đã ghi nhận thông tin.";

    } catch (e) {
      print("LỖI HỆ THỐNG GEMINI: $e");
      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('429')) {
        return "Hệ thống đang quá tải, vui lòng đợi 5 giây rồi nhắn lại nhé.";
      }
      return "Hệ thống đang bận, vui lòng thử lại sau!";
    }
  }

  Future<Map<String, dynamic>> _executeFirestoreAction(String name, Map<String, dynamic> args) async {
    final firestore = FirebaseFirestore.instance;

    if (name == 'getSpecialties') {
      if (_cachedSpecialties != null) return {'specialties': _cachedSpecialties};
      final snapshot = await firestore.collection('khoakham').get();
      // SỬA Ở ĐÂY: Ép kiểu tuyệt đối .toString() để biến dynamic thành String thuần
      final List<String> list = snapshot.docs
          .map((doc) => doc.data()['tenKhoa'].toString())
          .toList();

      _cachedSpecialties = list;
      return {'specialties': list};
    }

    if (name == 'getDoctors') {
      if (_cachedDoctors != null) return {'doctors': _cachedDoctors};
      final snapshot = await firestore.collection('dsbs').get();

      // Tối ưu: Ghép thành chuỗi ngắn gọn thay vì dùng cấu trúc JSON/Map cồng kềnh
      final List<String> list = snapshot.docs.map((doc) =>
      "${doc.data()['hocVi'] ?? ''} ${doc.data()['tenBacSi'] ?? ''} - Khoa: ${doc.data()['khoaKham'] ?? ''}"
      ).toList();

      _cachedDoctors = list;
      return {'doctors': list}; // Gửi list chuỗi sẽ tốn ít token hơn list Object
    }

    if (name == 'getDoctorSchedule') {
      final doctorName = args['doctorName'];
      if (_doctorScheduleCache.containsKey(doctorName)) return {'lichKham': _doctorScheduleCache[doctorName]};
      final snapshot = await firestore.collection('dsbs').where('tenBacSi', isEqualTo: doctorName).get();
      final lichKham = snapshot.docs.isNotEmpty ? (snapshot.docs.first.data()['lichKham'] ?? []) : [];
      _doctorScheduleCache[doctorName] = lichKham;
      return {'lichKham': lichKham};
    }

    if (name == 'saveAppointment') {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return {'success': false, 'error': 'Chưa đăng nhập'};

      // TỰ MAP ĐỊA CHỈ: Không tin tưởng vào AI, dùng hàm của mình
      final branchName = args['hospitalName'] ?? 'Không rõ';
      final verifiedAddress = _getAddressForBranch(branchName);

      String patientName = user.displayName ?? "Khách hàng";
      try {
        final userDoc = await firestore.collection('users').doc(user.uid).get();
        if (userDoc.exists && userDoc.data() != null) {
          patientName = userDoc.data()!['fullName'] ?? patientName;
        }
      } catch (e) { print(e); }

      // 🌟 BỔ SUNG: KIỂM TRA TRÙNG LỊCH (1 NGÀY CHỈ ĐƯỢC 1 LẦN) 🌟
      final bookingDate = args['date'];
      try {
        final checkSnapshot = await firestore
            .collection('appointments')
            .where('userId', isEqualTo: user.uid)
            .where('date', isEqualTo: bookingDate)
            .get();

        // Nếu đã tồn tại lịch khám trong ngày này -> Báo lỗi cho AI
        if (checkSnapshot.docs.isNotEmpty) {
          return {
            'success': false,
            'error': 'THẤT BẠI_TRÙNG_LỊCH: Bệnh nhân đã có lịch khám vào ngày $bookingDate. Yêu cầu AI xin lỗi người dùng, giải thích quy định (mỗi ngày chỉ 1 lịch) và khéo léo mời họ chọn một ngày khác.'
          };
        }
      } catch (e) {
        print("LỖI KIỂM TRA TRÙNG LỊCH: $e");
        return {'success': false, 'error': 'Lỗi hệ thống khi kiểm tra lịch.'};
      }

      // 🌟 NẾU KHÔNG TRÙNG LỊCH -> TIẾN HÀNH LƯU VÀO DB 🌟
      try {
        await firestore.collection('appointments').add({
          'createdAt': FieldValue.serverTimestamp(),
          'date': bookingDate,
          'detail': args['detail'],
          'hospitalName': branchName,
          'hospitalAddress': verifiedAddress, // ĐỊA CHỈ LUÔN ĐÚNG
          'method': args['method'],
          'patientName': patientName,
          'status': 'pending',
          'symptoms': args['symptoms'] ?? '',
          'time': args['time'],
          'userId': user.uid,
        });
        return {'success': true};
      } catch (e) {
        print("LỖI LƯU FIRESTORE: $e");
        return {'success': false, 'error': 'Lỗi lưu dữ liệu vào hệ thống.'};
      }
    }
    return {'result': 'Hàm không xác định'};
  }
}