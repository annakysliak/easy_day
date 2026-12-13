import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_item.dart';

abstract class TasksRepository {
  String generateTaskId(String uid);
  Future<List<TaskItem>> getTasks(String uid);
  Stream<List<TaskItem>> watchTasks(String uid);
  Future<void> addTask(String uid, TaskItem task);
  Future<void> updateTask(String uid, TaskItem task);
  Future<void> deleteTask(String uid, String taskId);
  Future<void> deleteAllUserTasks(String uid);
}

class FirestoreTasksRepository implements TasksRepository {
  final FirebaseFirestore _firestore;

  FirestoreTasksRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference _tasksCollection(String uid) {
    return _firestore.collection('users').doc(uid).collection('tasks');
  }

  @override
  String generateTaskId(String uid) {
    return _tasksCollection(uid).doc().id;
  }

  @override
  Future<List<TaskItem>> getTasks(String uid) async {
    final snapshot = await _tasksCollection(uid).get();
    return snapshot.docs.map((doc) => TaskItem.fromFirestore(doc)).toList();
  }

  @override
  Stream<List<TaskItem>> watchTasks(String uid) {
    return _tasksCollection(uid).snapshots().map(
          (snapshot) =>
          snapshot.docs.map((doc) => TaskItem.fromFirestore(doc)).toList(),
    );
  }

  @override
  Future<void> addTask(String uid, TaskItem task) async {
    if (task.id.isEmpty) {
      await _tasksCollection(uid).add(task.toFirestore());
    } else {
      await _tasksCollection(uid).doc(task.id).set(task.toFirestore());
    }
  }

  @override
  Future<void> updateTask(String uid, TaskItem task) async {
    await _tasksCollection(uid).doc(task.id).update(task.toFirestore());
  }

  @override
  Future<void> deleteTask(String uid, String taskId) async {
    await _tasksCollection(uid).doc(taskId).delete();
  }

  @override
  Future<void> deleteAllUserTasks(String uid) async {
    final snapshot = await _tasksCollection(uid).get();
    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}