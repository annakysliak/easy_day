import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';
import '../repositories/storage_repository.dart';
import '../repositories/tasks_repository.dart';
import '../repositories/user_repository.dart';
import '../services/local_storage_service.dart';

// Стани створення та редагування профілю користувача (Завдання 7 і 8)
enum AuthOperationStatus { idle, creating, updating, success, error }

class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepo;
  final UserRepository _userRepo;
  final TasksRepository _tasksRepo;
  final StorageRepository _storageRepo;
  final LocalStorageService _storage;

  AuthProvider({
    AuthRepository? authRepository,
    UserRepository? userRepository,
    TasksRepository? tasksRepository,
    StorageRepository? storageRepository,
    LocalStorageService? storageService,
  })  : _authRepo = authRepository ?? AuthRepository(),
        _userRepo = userRepository ?? FirestoreUserRepository(),
        _tasksRepo = tasksRepository ?? FirestoreTasksRepository(),
        _storageRepo = storageRepository ?? SupabaseStorageRepository(),
        _storage = storageService ?? LocalStorageService();

  bool _isLoading = false;
  AuthOperationStatus _operationStatus = AuthOperationStatus.idle;
  String? _errorMessage;

  String _userName = 'Анна';
  String _userEmail = 'annaanna@gmail.com';
  String? _photoUrl;
  bool _notificationsEnabled = true;
  String _defaultPriority = 'Високий';

  bool get isLoading => _isLoading;
  AuthOperationStatus get operationStatus => _operationStatus;
  String? get errorMessage => _errorMessage;

  String get userName => _userName;
  String get userEmail => _userEmail;
  String? get photoUrl => _photoUrl;
  bool get notificationsEnabled => _notificationsEnabled;
  String get defaultPriority => _defaultPriority;

  // Завантаження даних профілю з Cloud Firestore, Firebase Auth та локального сховища
  Future<void> loadProfile() async {
    final firebaseUser = _authRepo.currentUser;
    final localProfile = await _storage.getUserProfile();
    final settings = await _storage.getAppSettings();

    if (firebaseUser != null) {
      try {
        final cloudProfile = await _userRepo.getUserProfile(firebaseUser.uid);
        if (cloudProfile != null) {
          _userName = cloudProfile.name;
          _userEmail = cloudProfile.email;
          _photoUrl = cloudProfile.photoUrl ?? firebaseUser.photoURL;
        } else {
          _userName = firebaseUser.displayName ?? localProfile['name'] ?? 'Анна';
          _userEmail =
              firebaseUser.email ?? localProfile['email'] ?? 'annaanna@gmail.com';
          _photoUrl = firebaseUser.photoURL ?? localProfile['photoUrl'];
        }
      } catch (_) {
        _userName = firebaseUser.displayName ?? localProfile['name'] ?? 'Анна';
        _userEmail =
            firebaseUser.email ?? localProfile['email'] ?? 'annaanna@gmail.com';
        _photoUrl = firebaseUser.photoURL ?? localProfile['photoUrl'];
      }
    } else {
      _userName = localProfile['name'] ?? 'Анна';
      _userEmail = localProfile['email'] ?? 'annaanna@gmail.com';
      _photoUrl = localProfile['photoUrl'];
    }

    _notificationsEnabled = settings['notificationsEnabled'] as bool;
    _defaultPriority = settings['defaultPriority'] as String;
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authRepo.signIn(email: email, password: password);
      await loadProfile();
      await _storage.saveUserProfile(
        name: _userName,
        email: _userEmail,
        photoUrl: _photoUrl,
      );
      _operationStatus = AuthOperationStatus.success;
    } catch (e) {
      _operationStatus = AuthOperationStatus.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Створення нового облікового запису та профілю у Firestore (вимога 4.1.2)
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _operationStatus = AuthOperationStatus.creating;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepo.signUp(name: name, email: email, password: password);
      final uid = _authRepo.currentUser?.uid;
      if (uid != null) {
        final profile = UserProfile(
          uid: uid,
          name: name,
          email: email,
          photoUrl: null,
          createdAt: DateTime.now(),
        );
        await _userRepo.createUserProfile(profile);
      }

      _userName = name;
      _userEmail = email;
      _photoUrl = null;
      await _storage.saveUserProfile(name: name, email: email);
      _operationStatus = AuthOperationStatus.success;
      notifyListeners();
    } catch (e) {
      _operationStatus = AuthOperationStatus.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resetPassword({required String email}) async {
    await _authRepo.resetPassword(email: email);
  }

  // Редагування імені користувача в Auth та Firestore
  Future<void> updateName(String newName) async {
    if (newName.trim().isEmpty) {
      _operationStatus = AuthOperationStatus.error;
      _errorMessage = 'Ім\'я не може бути порожнім.';
      notifyListeners();
      return;
    }

    _setLoading(true);
    _operationStatus = AuthOperationStatus.updating;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepo.updateName(newName: newName.trim());
      final uid = _authRepo.currentUser?.uid;
      if (uid != null) {
        await _userRepo.updateUserName(uid, newName.trim());
      }
      _userName = newName.trim();
      await _storage.saveUserProfile(
        name: _userName,
        email: _userEmail,
        photoUrl: _photoUrl,
      );
      _operationStatus = AuthOperationStatus.success;
      notifyListeners();
    } catch (e) {
      _operationStatus = AuthOperationStatus.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Завантаження файлу фото у Supabase Storage та оновлення профілю (вимога 4.1.4)
  Future<void> uploadAndSetProfilePhoto({
    required Uint8List fileBytes,
    required String fileExtension,
  }) async {
    _setLoading(true);
    _operationStatus = AuthOperationStatus.updating;
    _errorMessage = null;
    notifyListeners();

    try {
      final uid = _authRepo.currentUser?.uid ?? 'guest_user';
      final uploadedUrl = await _storageRepo.uploadAvatar(
        uid: uid,
        fileBytes: fileBytes,
        fileExtension: fileExtension,
      );

      await _authRepo.updateProfilePhoto(photoUrl: uploadedUrl);
      if (_authRepo.currentUser != null) {
        await _userRepo.updateUserPhoto(uid, uploadedUrl);
      }

      _photoUrl = uploadedUrl;
      await _storage.saveUserProfile(
        name: _userName,
        email: _userEmail,
        photoUrl: _photoUrl,
      );
      _operationStatus = AuthOperationStatus.success;
      notifyListeners();
    } catch (e) {
      _operationStatus = AuthOperationStatus.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updatePassword(String newPassword) async {
    _setLoading(true);
    _operationStatus = AuthOperationStatus.updating;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authRepo.updatePassword(newPassword: newPassword);
      _operationStatus = AuthOperationStatus.success;
    } catch (e) {
      _operationStatus = AuthOperationStatus.error;
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateSettings({
    required bool notificationsEnabled,
    required String defaultPriority,
  }) async {
    _notificationsEnabled = notificationsEnabled;
    _defaultPriority = defaultPriority;
    await _storage.saveAppSettings(
      notificationsEnabled: notificationsEnabled,
      defaultPriority: defaultPriority,
    );
    notifyListeners();
  }

  Future<void> signOut() async {
    await _authRepo.signOut();
    await _storage.clearUserData();
    _operationStatus = AuthOperationStatus.idle;
    notifyListeners();
  }

  // Видалення акаунту разом із даними у Firestore та файлами у Supabase Storage (вимога 4.1.13)
  Future<void> deleteAccount() async {
    _setLoading(true);
    try {
      final uid = _authRepo.currentUser?.uid;
      if (uid != null) {
        await _tasksRepo.deleteAllUserTasks(uid);
        await _userRepo.deleteUserProfile(uid);
        await _storageRepo.deleteUserAvatars(uid);
      }
      await _authRepo.deleteAccount();
      await _storage.clearUserData();
      _operationStatus = AuthOperationStatus.idle;
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}