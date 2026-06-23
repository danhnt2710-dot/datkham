import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<String?> registerUser({

    required String fullName,
    required String birthDate,
    required String cccd,
    required String phone,
    required String bhyt,
    required String username,
    required String email,
    required String password,


  }) async {

    try {

      /// CHECK CCCD

      final checkCccd =
      await _firestore
          .collection('users')
          .where(
        'cccd',
        isEqualTo: cccd,
      )
          .get();

      if (checkCccd.docs.isNotEmpty) {

        return 'CCCD đã tồn tại';
      }

      /// CHECK PHONE

      final checkPhone =
      await _firestore
          .collection('users')
          .where(
        'phone',
        isEqualTo: phone,
      )
          .get();

      if (checkPhone.docs.isNotEmpty) {

        return 'Số điện thoại đã tồn tại';
      }

      final checkBhyt =
      await _firestore
          .collection('users')
          .where(
        'bhyt',
        isEqualTo: bhyt,
      )
          .get();

      if (checkBhyt.docs.isNotEmpty) {

        return 'Số BHYT đã tồn tại';
      }

      /// CHECK USERNAME

      final checkUsername =
      await _firestore
          .collection('users')
          .where(
        'username',
        isEqualTo: username,
      )
          .get();

      if (checkUsername.docs.isNotEmpty) {

        return 'Tên tài khoản đã tồn tại';
      }

      /// CHECK EMAIL

      final checkEmail =
      await _firestore
          .collection('users')
          .where(
        'email',
        isEqualTo: email,
      )
          .get();

      if (checkEmail.docs.isNotEmpty) {

        return 'Email đã tồn tại';
      }

      /// EMAIL FIREBASE AUTH
      //
      // final fakeEmail =
      //     '$cccd@gmail.com';

      /// FIREBASE AUTH

      final userCredential =
      await _auth
          .createUserWithEmailAndPassword(

        email: email,

        password: password,
      );

      /// SAVE FIRESTORE

      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set({

        'uid':
        userCredential.user!.uid,

        'fullName':
        fullName,

        'birthDate':
        birthDate,

        'cccd':
        cccd,

        'phone':
        phone,

        'bhyt':
        bhyt,

        'username':
        username,

        'email':
        email,

        'createdAt':
        Timestamp.now(),
      });

      return null;

    } on FirebaseAuthException catch (e) {

      return e.message;

    } catch (e) {

      return e.toString();
    }
  }
}