import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/task_model.dart';
import '../utils/app_constants.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── USERS ──
  Stream<List<UserModel>> getInternsStream() {
    return _db
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: AppConstants.roleIntern)
        .snapshots()
        .map((s) => s.docs.map(UserModel.fromFirestore).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  Future<List<UserModel>> getInterns() async {
    final s = await _db
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: AppConstants.roleIntern)
        .get();
    final list = s.docs.map(UserModel.fromFirestore).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<UserModel?> getUserById(String uid) async {
    final d = await _db.collection(AppConstants.usersCollection).doc(uid).get();
    return d.exists ? UserModel.fromFirestore(d) : null;
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection(AppConstants.usersCollection).doc(uid).update(data);
  }

  // ── TASKS ──
  Future<void> createTask(TaskModel task) async {
    final ref = _db.collection(AppConstants.tasksCollection).doc();
    await ref.set(task.copyWith(taskId: ref.id).toMap());
  }

  Future<void> updateTask(String id, Map<String, dynamic> data) async {
    data['updatedAt'] = Timestamp.fromDate(DateTime.now());
    await _db.collection(AppConstants.tasksCollection).doc(id).update(data);
  }

  Future<void> deleteTask(String id) async {
    await _db.collection(AppConstants.tasksCollection).doc(id).delete();
  }

  // No orderBy on single-field queries to avoid index requirements
  Stream<List<TaskModel>> getAllTasksStream() {
    return _db
        .collection(AppConstants.tasksCollection)
        .snapshots()
        .map((s) => s.docs.map(TaskModel.fromFirestore).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  Stream<List<TaskModel>> getInternTasksStream(String internId) {
    return _db
        .collection(AppConstants.tasksCollection)
        .where('assignedTo', isEqualTo: internId)
        .snapshots()
        .map((s) => s.docs.map(TaskModel.fromFirestore).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
  }

  Stream<TaskModel?> getTaskStream(String id) {
    return _db
        .collection(AppConstants.tasksCollection)
        .doc(id)
        .snapshots()
        .map((d) => d.exists ? TaskModel.fromFirestore(d) : null);
  }

  Future<void> submitTask({
    required String taskId,
    required String submissionText,
    required String submissionLink,
  }) async {
    await updateTask(taskId, {
      'status': AppConstants.statusSubmitted,
      'submissionText': submissionText,
      'submissionLink': submissionLink,
    });
  }

  Future<void> updateTaskStatus(String id, String status) async {
    await updateTask(id, {'status': status});
  }

  Future<void> reviewTask({
    required String taskId,
    required String status,
    required String feedback,
  }) async {
    await updateTask(taskId, {'status': status, 'feedback': feedback});
  }
}
