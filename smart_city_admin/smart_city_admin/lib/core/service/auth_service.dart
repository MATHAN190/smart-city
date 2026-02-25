import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_city_admin/core/service/save_user.dart';

class AuthServices {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SaveUser _saveUser = SaveUser();
  //Email sign uo
  Future<User?> register(String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (cred.user != null) {
        await _saveUser.saveUser(cred.user!);
      }
      return cred.user;
    } catch (e) {
      print("Register Error: $e");
      return null;
    }
  }

  //mail Login
  Future<User?> login(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (cred.user != null) {
        await _saveUser.saveIfNotExists(cred.user!);
      }
      return cred.user;
    } catch (e) {
      print("Login Error: $e");
      return null;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
