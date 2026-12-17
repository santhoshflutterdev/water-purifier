import 'dart:async';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AdminAuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserModel? _adminUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _error;
  StreamSubscription<User?>? _sub;

  AdminAuthProvider() {
    _sub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  UserModel? get adminUser => _adminUser;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _adminUser != null;
  String? get error => _error;

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      _adminUser = null;
      _isInitialized = true;
      notifyListeners();
      return;
    }

    try {
      final doc =
          await _db.collection(FirestoreCollections.users).doc(user.uid).get();
      if (doc.exists && doc.data() != null) {
        final model = UserModel.fromMap(doc.data()!, id: doc.id);
        if (model.isAdmin && model.isActive) {
          _adminUser = model;
        } else {
          await _auth.signOut();
          _adminUser = null;
          _error = 'Access denied: Administrator privileges required.';
        }
      } else {
        await _auth.signOut();
        _adminUser = null;
      }
    } catch (e) {
      _error = e.toString();
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user?.uid;
      if (uid != null) {
        final doc =
            await _db.collection(FirestoreCollections.users).doc(uid).get();
        if (doc.exists && doc.data() != null) {
          final model = UserModel.fromMap(doc.data()!, id: doc.id);
          if (!model.isAdmin) {
            await _auth.signOut();
            _error = 'Only Administrator accounts can access the Web Dashboard.';
            _isLoading = false;
            notifyListeners();
            return false;
          }
          _adminUser = model;
        } else {
          await _auth.signOut();
          _error = 'Admin profile not found in Firestore users collection.';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _error = e.message ?? 'Authentication failed';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _adminUser = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
