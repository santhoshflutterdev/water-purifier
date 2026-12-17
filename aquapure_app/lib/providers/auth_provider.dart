import 'dart:async';
import 'package:aquapure_shared/aquapure_shared.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../repositories/user_repository.dart';
import '../services/firebase_auth_service.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService;
  final UserRepository _userRepo;
  final NotificationService _notificationService;

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserModel?>? _userDocSub;

  AuthProvider(
    this._authService,
    this._userRepo,
    this._notificationService,
  ) {
    _listenToAuthState();
  }

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _currentUser != null;
  String? get errorMessage => _errorMessage;

  void _listenToAuthState() {
    _authSub = _authService.authStateChanges.listen((firebaseUser) async {
      await _userDocSub?.cancel();
      if (firebaseUser == null) {
        _currentUser = null;
        _isInitialized = true;
        notifyListeners();
        return;
      }

      // Real-time listener on user doc so dealer approval / profile updates reflect immediately
      _userDocSub = _userRepo.watchUser(firebaseUser.uid).listen((userModel) {
        _currentUser = userModel;
        _isInitialized = true;
        notifyListeners();
      });

      final token = await _notificationService.getFcmToken();
      await _userRepo.updateFcmToken(firebaseUser.uid, token);
    });
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final cred = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      final uid = cred.user?.uid;
      if (uid != null) {
        UserModel? user;
        try {
          user = await _userRepo.getUser(uid).timeout(const Duration(seconds: 8));
        } catch (_) {
          user = null;
        }
        if (user == null) {
          final now = DateTime.now();
          user = UserModel(
            id: uid,
            name: cred.user?.displayName?.isNotEmpty == true
                ? cred.user!.displayName!
                : email.split('@').first,
            email: email.trim(),
            phone: cred.user?.phoneNumber ?? '0000000000',
            role: UserRoles.customer,
            isActive: true,
            createdAt: now,
            updatedAt: now,
          );
          try {
            await _userRepo
                .createUser(user)
                .timeout(const Duration(seconds: 6));
          } catch (_) {}
        }
        if (!user.isActive) {
          await _authService.signOut();
          _errorMessage = 'Your account is deactivated. Please contact support.';
          _setLoading(false);
          return false;
        }
        _currentUser = user;
      }
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Login failed';
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
    String? businessName,
    String? gstNumber,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final cred = await _authService.signUpWithEmail(
        email: email,
        password: password,
      );
      final uid = cred.user!.uid;
      final token = await _notificationService.getFcmToken();
      final now = DateTime.now();

      final newUser = UserModel(
        id: uid,
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        role: role == UserRoles.dealer ? UserRoles.dealer : UserRoles.customer,
        approvalStatus:
            role == UserRoles.dealer ? DealerApprovalStatus.pending : null,
        businessName: role == UserRoles.dealer ? businessName?.trim() : null,
        gstNumber:
            role == UserRoles.dealer ? gstNumber?.trim().toUpperCase() : null,
        fcmToken: token,
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );

      await _userRepo
          .createUser(newUser)
          .timeout(const Duration(seconds: 12));
      _currentUser = newUser;
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Registration failed';
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      return false;
    }
  }

  Future<void> addAddress(AddressModel address) async {
    final user = _currentUser;
    if (user == null) return;
    final updated = [
      ...user.addresses.map((a) => AddressModel(
            id: a.id,
            label: a.label,
            fullName: a.fullName,
            phone: a.phone,
            line1: a.line1,
            line2: a.line2,
            city: a.city,
            state: a.state,
            pincode: a.pincode,
            latitude: a.latitude,
            longitude: a.longitude,
            isDefault: address.isDefault ? false : a.isDefault,
          )),
      address,
    ];
    await _userRepo.saveAddress(user.id, updated);
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    final user = _currentUser;
    if (user == null) return;
    await _userRepo.updateUserFields(user.id, {
      'name': name.trim(),
      'phone': phone.trim(),
    });
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _userDocSub?.cancel();
    super.dispose();
  }
}
