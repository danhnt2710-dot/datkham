import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;


class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  // 1. Khởi tạo dịch vụ thông báo
  Future<void> initNotification() async {
    try {
      tz.initializeTimeZones();

      try {
        tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
      } catch (e) {
        tz.setLocalLocation(tz.UTC);
      }

      const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('launcher_icon');

      const DarwinInitializationSettings iosSettings =
      DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotificationsPlugin.initialize(settings: initSettings);

      // KÍCH HOẠT XIN QUYỀN: Ép hiển thị hộp thoại hỏi quyền thông báo trên Android 13+
      await _localNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      print("🔔 [Notification] Khởi tạo hệ thống thông báo THÀNH CÔNG!");
    } catch (e) {
      print("❌ [Notification] LỖI KHỞI TẠO: $e");
    }
  }

  // 2. Hàm đồng bộ quét lịch từ Firestore và đặt lịch thông báo
  Future<void> scheduleAppointmentNotifications() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("💡 [Notification] Chưa có user đăng nhập, bỏ qua quét lịch.");
        return;
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('userId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'pending')
          .get();

      await _localNotificationsPlugin.cancelAll();
      final now = DateTime.now();

      print("📊 [Notification] Tìm thấy ${snapshot.docs.length} lịch khám đang chờ xử lý.");

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final String dateStr = data['date'] ?? '';
        final String hospitalName = data['hospitalName'] ?? 'Bệnh viện';
        final String detail = data['detail'] ?? 'Khám bệnh';
        final String time = data['time'] ?? '00:00';

        if (dateStr.isEmpty) continue;

        try {
          DateTime appointmentDate = DateTime.parse(dateStr);
          int baseNotificationId = doc.id.hashCode;

          // MỐC 1: ĐÚNG 6 GIỜ SÁNG NGÀY KHÁM
          DateTime scheduleDateTime6AM = DateTime(
            appointmentDate.year,
            appointmentDate.month,
            appointmentDate.day,
            6,
            0,
          );

          if (scheduleDateTime6AM.isAfter(now)) {
            await _localNotificationsPlugin.zonedSchedule(
              id: baseNotificationId,
              title: '🔔 Nhắc nhở: Hôm nay bạn có lịch khám!',
              body: 'Bạn có lịch khám chuyên khoa "$detail" tại $hospitalName lúc $time.',
              scheduledDate: tz.TZDateTime.from(scheduleDateTime6AM, tz.local),
              notificationDetails: const NotificationDetails(
                android: AndroidNotificationDetails(
                  'appointment_channel_6am',
                  'Nhắc lịch khám buổi sáng',
                  importance: Importance.max,
                  priority: Priority.high,
                ),
              ),
              androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            );
            print("📅 [Notification] Đã lên lịch thông báo 6AM thành công!");
          }

          // MỐC 2: TRƯỚC GIỜ KHÁM CHÍNH XÁC 1 TIẾNG
          List<String> timeParts = time.split(':');
          if (timeParts.length == 2) {
            int hour = int.parse(timeParts[0].trim());
            int minute = int.parse(timeParts[1].trim());

            DateTime exactAppointmentDateTime = DateTime(
              appointmentDate.year,
              appointmentDate.month,
              appointmentDate.day,
              hour,
              minute,
            );

            DateTime scheduleDateTime1HourBefore = exactAppointmentDateTime.subtract(const Duration(hours: 1));

            if (scheduleDateTime1HourBefore.isAfter(now)) {
              await _localNotificationsPlugin.zonedSchedule(
                id: baseNotificationId + 1,
                title: '⏱️ Sắp đến giờ khám: Đừng quên nhé!',
                body: 'Còn 1 tiếng nữa là đến ca khám "$detail" của bạn tại $hospitalName ($time).',
                scheduledDate: tz.TZDateTime.from(scheduleDateTime1HourBefore, tz.local),
                notificationDetails: const NotificationDetails(
                  android: AndroidNotificationDetails(
                    'appointment_channel_1hour',
                    'Nhắc trước giờ khám 1 tiếng',
                    importance: Importance.max,
                    priority: Priority.high,
                  ),
                ),
                androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
              );
              print("📅 [Notification] Đã lên lịch thông báo TRƯỚC 1 TIẾNG tại mốc: $scheduleDateTime1HourBefore");
            } else {
              print("💡 [Notification] Mốc trước 1 tiếng ($scheduleDateTime1HourBefore) đã ở quá khứ, không lên lịch.");
            }
          }
        } catch (e) {
          print("❌ [Notification] Lỗi xử lý một lịch khám cụ thể: $e");
        }
      }
    } catch (e) {
      print("❌ [Notification] Lỗi lấy dữ liệu từ Firestore: $e");
    }
  }

  // 3. Hàm thông báo tức thì (Để test nút bấm)
  // Future<void> showInstantNotification() async {
  //   const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
  //     'test_channel_id2',
  //     'Thông báo Test',
  //     channelDescription: 'Kênh dùng để test thông báo tức thì',
  //     importance: Importance.max,
  //     priority: Priority.high,
  //     autoCancel: false,
  //     ongoing: false,
  //   );
  //   int uniqueTestId = DateTime.now().millisecondsSinceEpoch.hashCode;
  //
  //   await _localNotificationsPlugin.show(
  //     id: uniqueTestId,
  //     title: '🎉 Thử nghiệm thành công!',
  //     body: 'Hệ thống thông báo của app Đặt Khám đã hoạt động thả ga rồi nhé!',
  //     notificationDetails: const NotificationDetails(android: androidDetails),
  //   );
  // }

  // 3. Hàm thông báo tức thì & Tự động lưu Firestore
  Future<void> showNotificationAndSave({
    required String title,
    required String body,
    required String type,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'appointment_status_channel',
      'Trạng thái đặt lịch',
      channelDescription: 'Kênh thông báo kết quả đặt lịch khám',
      importance: Importance.max,
      priority: Priority.high,
    );

    int uniqueId = DateTime.now().millisecondsSinceEpoch.hashCode;

    // 1. Bắn thông báo đẩy lên màn hình điện thoại
    await _localNotificationsPlugin.show(
      id: uniqueId,
      title: title,
      body:  body,
      notificationDetails:  NotificationDetails(android: androidDetails),
    );

    // 2. Lưu thông báo này vào Firestore để hiện trong màn hình NotificationPage
    await saveNotificationToFirestore(
      title: title,
      content: body,
      type: type,
    );
  }

  Future<void> saveNotificationToFirestore({
    required String title,
    required String content,
    required String type,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final expireAt = DateTime.now().add(const Duration(days: 3));

    await FirebaseFirestore.instance.collection('notifications').add({
      'userId': user.uid,
      'title': title,
      'content': content,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
      //'expireAt': Timestamp.fromDate(expireAt),
    });
  }
}