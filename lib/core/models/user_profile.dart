import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    required this.createdAt,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
  final rawCreatedAt = data['createdAt'];

  DateTime parsedCreatedAt = DateTime.now();
  if (rawCreatedAt is Timestamp) {
  parsedCreatedAt = rawCreatedAt.toDate();
  } else if (rawCreatedAt is String) {
  parsedCreatedAt = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
  }

  return UserProfile(
  uid: doc.id,
  name: data['name'] as String? ?? 'Користувач',
  email: data['email'] as String? ?? '',
  photoUrl: data['photoUrl'] as String?,
  createdAt: parsedCreatedAt,
  );
  }
}