
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:layer_x_chat_app/app/services/global_variables.dart';
import 'package:layerx_fire_chat/mvvm/model/firebase_user_model.dart';
import 'package:logger/web.dart';

import '../../services/logger_service.dart';

class AuthRepo {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Stream for auth state changes
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  /// Sign Up with Email & Password
  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      GlobalVariables.errorMessages.clear();
      GlobalVariables.errorMessages.add(e.message ?? 'Unknown Error occur!');
      throw e.message ?? 'Sign up failed';
    }
  }

  static Future<void> updateUserDataOnFirebase({required FireBaseUserModel userDataModel}) async {
    try {
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(userDataModel.userAppId)
          .update(userDataModel.toJson());
    } catch (e) {
      LoggerService.e('Failed to update user data: $e : ID ${userDataModel.userAppId}');
      rethrow;
    }
  }

  /// Login with Email & Password
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      GlobalVariables.errorMessages.clear();
      GlobalVariables.errorMessages.add(e.message ?? 'Unknown Error occur!');
      throw e.message ?? 'Login failed';
    }
  }

  /// Forgot Password
  Future<void> forgotPassword({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      GlobalVariables.errorMessages.clear();
      GlobalVariables.errorMessages.add(e.message ?? 'Unknown Error occur!');
      throw e.message ?? 'Failed to send reset email';
    }
  }

  /// Google Sign In
  // Future<UserCredential> signInWithGoogle() async {
  //   try {
  //     final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
  //     if (googleUser == null) throw 'Google sign in aborted';
  //
  //     final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
  //
  //     final credential = GoogleAuthProvider.credential(
  //       accessToken: googleAuth.accessToken,
  //       idToken: googleAuth.idToken,
  //     );
  //
  //     return await _auth.signInWithCredential(credential);
  //   } on FirebaseAuthException catch (e) {
  //     throw e.message ?? 'Google Sign-In failed';
  //   } catch (e) {
  //     throw e.toString();
  //   }
  // }

  /// Logout
  Future<void> logout() async {
    // await GoogleSignIn().signOut();
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      GlobalVariables.errorMessages.clear();
      GlobalVariables.errorMessages.add(e.message ?? 'Unknown Error occur!');
    }
  }
}
