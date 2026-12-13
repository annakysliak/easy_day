import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

abstract class UserRepository {
  Future<UserProfile?> getUserProfile(String uid);
  Future<void> createUserProfile(UserProfile profile);
  Future<void> updateUserName(String uid, String newName);
  Future<void> updateUserPhoto(String uid, String? photoUrl);
  Future<void> deleteUserProfile(String uid);
}

class FirestoreUserRepository implements UserRepository {
  final FirebaseFirestore _firestore;

  FirestoreUserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _usersCollection =>
      _firestore.collection('users');

  @override
  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _usersCollection.doc(uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromFirestore(doc);
  }

  @override
  Future<void> createUserProfile(UserProfile profile) async {
    await _usersCollection.doc(profile.uid).set(profile.toFirestore());
  }

  @override
  Future<void> updateUserName(String uid, String newName) async {
    await _usersCollection.doc(uid).set(
      {'name': newName},
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> updateUserPhoto(String uid, String? photoUrl) async {
    await _usersCollection.doc(uid).set(
      {'photoUrl': photoUrl},
      SetOptions(merge: true),
    );
  }

  @override
  Future<void> deleteUserProfile(String uid) async {
    await _usersCollection.doc(uid).delete();
  }
}