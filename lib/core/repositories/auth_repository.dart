import 'package:firebase_auth/firebase_auth.dart';

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  User? get currentUser => _firebaseAuth.currentUser;

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      UserCredential credential =
      await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(name);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw Exception('Наданий пароль занадто слабкий.');
      } else if (e.code == 'email-already-in-use') {
        throw Exception('Обліковий запис із цією поштою вже існує.');
      } else {
        throw Exception('Помилка реєстрації: ${e.message}');
      }
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException {
      throw Exception('Не вдалося увійти. Перевірте email і пароль.');
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  Future<void> resetPassword({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw Exception('Помилка відновлення пароля.');
    }
  }

  Future<void> reauthenticate({required String currentPassword}) async {
    final user = currentUser;
    if (user == null || user.email == null) return;
    try {
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
    } on FirebaseAuthException {
      throw Exception('Невірний поточний пароль.');
    }
  }

  Future<void> updatePassword({
    String? oldPassword,
    required String newPassword,
  }) async {
    try {
      if (oldPassword != null && oldPassword.isNotEmpty) {
        await reauthenticate(currentPassword: oldPassword);
      }
      await currentUser?.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw Exception('Потрібен повторний вхід для зміни пароля.');
      }
      throw Exception('Помилка зміни пароля: ${e.message}');
    }
  }

  Future<void> updateProfilePhoto({required String photoUrl}) async {
    try {
      await currentUser?.updatePhotoURL(photoUrl);
    } catch (e) {
      throw Exception('Помилка оновлення фото.');
    }
  }

  Future<void> updateName({required String newName}) async {
    try {
      await currentUser?.updateDisplayName(newName);
    } catch (e) {
      throw Exception('Помилка оновлення імені.');
    }
  }

  Future<void> deleteAccount({String? password}) async {
    try {
      if (password != null && password.isNotEmpty) {
        await reauthenticate(currentPassword: password);
      }
      await currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw Exception(
            'Потрібен повторний вхід. Вийдіть і зайдіть знову, щоб видалити акаунт.');
      }
      throw Exception('Помилка видалення: ${e.message}');
    }
  }
}