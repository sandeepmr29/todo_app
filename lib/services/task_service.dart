import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;


  Future<void> addTask(Task task) async {
    print(task.toMap());
    await _db.collection('tasks').add(task.toMap());
  }


  Future<void> updateTask(Task task) async {
    if (task.id != null) {
      await _db.collection('tasks').doc(task.id).update(task.toMap());
    }
  }


  Future<void> deleteTask(String id) async {
    await _db.collection('tasks').doc(id).delete();
  }


  Stream<List<Task>> getTasks(String sharedEmail,String userId) {
    return _db
        .collection('tasks')
        .where('sharedWith', arrayContainsAny: [sharedEmail, userId])
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => Task.fromMap(doc.data(), doc.id))
        .toList());
  }
}
