import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SaveUser {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  //save User
  Future<void> saveUser(User user) async {
    final userRef = _db.collection('users').doc(user.uid);

    await userRef.set({
      'uid': user.uid,
      'email': user.email,
      'createdAt': FieldValue.serverTimestamp(),
      'lastLogin': FieldValue.serverTimestamp(),
    });
  }

  //save if not
  Future<void> saveIfNotExists(User user) async {
    final userRef = _db.collection('users').doc(user.uid);
    final snap = await userRef.get();
    if (!snap.exists) {
      await userRef.update({'lastLogin': FieldValue.serverTimestamp()});
    }
  }
}
