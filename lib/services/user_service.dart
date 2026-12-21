import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/user_model.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<bool> registerUser({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      UserCredential res = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (res.user != null) {
        await res.user!.updateDisplayName(fullName.trim());
        UserModel newUser = UserModel(
          id: res.user!.uid,
          fullName: fullName.trim(),
          email: email.trim(),
          phone: phone.trim(),
          role: 'User',
          status: 'Active',
          createdAt: DateTime.now().toIso8601String(),
        );
        await _dbRef.child('users/${res.user!.uid}').set(newUser.toMap());
        return true;
      }
      return false;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential res = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (res.user != null) {
        DataSnapshot snapshot = await _dbRef.child('users/${res.user!.uid}').get();
        if (snapshot.exists && snapshot.value != null) {
          UserModel user = UserModel.fromSnapshot(snapshot);
          if (user.status == 'Blocked') {
            await _auth.signOut();
            throw FirebaseAuthException(
              code: 'user-blocked',
              message: 'Tài khoản của bạn đã bị khóa bởi quản trị viên.',
            );
          }
        }
      }
      return res;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> changePassword(String newPassword) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) {
        throw FirebaseAuthException(
          code: 'no-current-user',
          message: 'Bạn chưa đăng nhập.',
        );
      }
      await user.updatePassword(newPassword);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfile({
    required String uid,
    required String fullName,
    required String phone,
  }) async {
    try {
      await _auth.currentUser?.updateDisplayName(fullName.trim());
      await _dbRef.child('users/$uid').update({
        'fullName': fullName.trim(),
        'phone': phone.trim(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Stream<UserModel?> getUserStream(String uid) {
    return _dbRef.child('users/$uid').onValue.map((event) {
      if (event.snapshot.exists && event.snapshot.value != null) {
        return UserModel.fromSnapshot(event.snapshot);
      }
      return null;
    });
  }

  Stream<List<UserModel>> getAllUsersStream() {
    return _dbRef.child('users').onValue.map((event) {
      List<UserModel> usersList = [];
      if (event.snapshot.value != null) {
        final dataMap = Map<String, dynamic>.from(event.snapshot.value as Map);
        dataMap.forEach((key, value) {
          final userSnapshot = event.snapshot.child(key);
          usersList.add(UserModel.fromSnapshot(userSnapshot));
        });
      }
      return usersList;
    });
  }

  Future<void> updateUserStatus(String uid, String newStatus) async {
    await _dbRef.child('users/$uid').update({'status': newStatus});
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    await _dbRef.child('users/$uid').update({'role': newRole});
  }

  Future<void> deleteUser(String uid) async {
    await _dbRef.child('users/$uid').remove();
  }

  String getErrorMessage(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'weak-password':
          return 'Mật khẩu quá yếu (tối thiểu 6 ký tự).';
        case 'email-already-in-use':
          return 'Email này đã được sử dụng.';
        case 'user-not-found':
          return 'Không tìm thấy tài khoản với email này.';
        case 'wrong-password':
          return 'Mật khẩu không chính xác.';
        case 'invalid-credential':
          return 'Email hoặc mật khẩu không chính xác.';
        case 'invalid-email':
          return 'Định dạng email không hợp lệ.';
        case 'requires-recent-login':
          return 'Vui lòng đăng xuất và đăng nhập lại trước khi đổi mật khẩu.';
        case 'user-blocked':
          return error.message ?? 'Tài khoản đã bị khóa.';
        default:
          return error.message ?? 'Đã xảy ra lỗi xác thực (${error.code}).';
      }
    }
    return 'Đã xảy ra lỗi: $error';
  }
}
