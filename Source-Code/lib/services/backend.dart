import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';

class UserFacingException implements Exception {
  UserFacingException(this.message);
  final String message;
  @override
  String toString() => message;
}

class BackendAccount {
  const BackendAccount({required this.uid, this.email, this.name});
  final String uid;
  final String? email;
  final String? name;
}

abstract class AppBackend {
  bool get isCloud;
  BackendAccount? get currentAccount;
  Stream<BackendAccount?> get authStateChanges;
  Future<void> init();
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
  Future<void> sendPasswordReset(String email);
  Future<void> updateDisplayName(String name);
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
  Future<void> deleteAccount();
  Future<void> updateEmail(String newEmail);
  Future<Map<String, dynamic>?> loadUserData(String uid);
  Future<void> saveUserData(String uid, Map<String, dynamic> data);
  Future<void> deleteUserData(String uid);
}

/// Attempts to initialise Firebase when build-time options are supplied.
/// The app gracefully uses encrypted-hash local storage when Firebase is not
/// configured (for example, for an offline preview build).
Future<bool> tryInitializeFirebase() async {
  final options = DefaultFirebaseOptions.androidOptionsOrNull;
  if (options == null) return false;
  try {
    await Firebase.initializeApp(options: options);
    return true;
  } catch (_) {
    return false;
  }
}

class FirebaseBackend implements AppBackend {
  FirebaseBackend() {
    _auth.authStateChanges().listen((user) {
      _current = user == null
          ? null
          : BackendAccount(
              uid: user.uid,
              email: user.email,
              name: user.displayName,
            );
      _controller.add(_current);
    });
    _current = _accountFromUser(_auth.currentUser);
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final StreamController<BackendAccount?> _controller =
      StreamController<BackendAccount?>.broadcast();
  BackendAccount? _current;

  BackendAccount? _accountFromUser(User? user) {
    if (user == null) return null;
    return BackendAccount(
      uid: user.uid,
      email: user.email,
      name: user.displayName,
    );
  }

  @override
  bool get isCloud => true;

  @override
  BackendAccount? get currentAccount =>
      _current ?? _accountFromUser(_auth.currentUser);

  @override
  Stream<BackendAccount?> get authStateChanges => _controller.stream;

  @override
  Future<void> init() async {}

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw UserFacingException('Unable to create account. Please try again.');
      }
      await user.updateDisplayName(name.trim());
      await _db.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await user.reload();
      _current = _accountFromUser(_auth.currentUser);
      _controller.add(_current);
    } on FirebaseAuthException catch (e) {
      throw UserFacingException(_authMessage(e));
    } on FirebaseException catch (e) {
      throw UserFacingException(e.message ?? 'Cloud storage error.');
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      _current = _accountFromUser(credential.user);
      _controller.add(_current);
    } on FirebaseAuthException catch (e) {
      throw UserFacingException(_authMessage(e));
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    _current = null;
    _controller.add(null);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw UserFacingException(_authMessage(e));
    }
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) throw UserFacingException('Please sign in again.');
    try {
      await user.updateDisplayName(name.trim());
      await _db.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      await user.reload();
      _current = _accountFromUser(_auth.currentUser);
      _controller.add(_current);
    } on FirebaseException catch (e) {
      throw UserFacingException(e.message ?? 'Unable to update profile.');
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw UserFacingException('Please sign in again.');
    }
    try {
      final credential = EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on FirebaseAuthException catch (e) {
      throw UserFacingException(_authMessage(e));
    }
  }

  @override
  Future<void> updateEmail(String newEmail) async {
    final user = _auth.currentUser;
    if (user == null) throw UserFacingException('Please sign in again.');
    try {
      await user.verifyBeforeUpdateEmail(newEmail.trim());
    } on FirebaseAuthException catch (e) {
      throw UserFacingException(_authMessage(e));
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw UserFacingException('Please sign in again.');
    try {
      await _db.collection('users').doc(user.uid).delete();
      await user.delete();
      _current = null;
      _controller.add(null);
    } on FirebaseAuthException catch (e) {
      throw UserFacingException(_authMessage(e));
    } on FirebaseException catch (e) {
      throw UserFacingException(e.message ?? 'Unable to delete account.');
    }
  }

  @override
  Future<Map<String, dynamic>?> loadUserData(String uid) async {
    try {
      final doc = await _db
          .collection('users')
          .doc(uid)
          .collection('appData')
          .doc('main')
          .get();
      final raw = doc.data();
      if (raw == null) return null;
      final data = raw['payload'];
      if (data is Map) return Map<String, dynamic>.from(data);
      return null;
    } on FirebaseException catch (e) {
      throw UserFacingException(e.message ?? 'Unable to load cloud data.');
    }
  }

  @override
  Future<void> saveUserData(String uid, Map<String, dynamic> data) async {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('appData')
          .doc('main')
          .set({
        'payload': data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw UserFacingException(e.message ?? 'Unable to save cloud data.');
    }
  }

  @override
  Future<void> deleteUserData(String uid) async {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('appData')
          .doc('main')
          .delete();
    } on FirebaseException catch (e) {
      throw UserFacingException(e.message ?? 'Unable to delete cloud data.');
    }
  }

  String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered. Please sign in.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'requires-recent-login':
        return 'Please sign out and sign in again before this action.';
      case 'network-request-failed':
        return 'Network unavailable. Please check your connection.';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
