import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';
import '../models/weight_log_model.dart';
import '../services/firestore_service.dart';
import '../services/health_calculator.dart';

/// Manages Firebase Authentication and the signed-in user's Firestore profile.
class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestore = FirestoreService();

  User? _firebaseUser;
  UserModel? _userProfile;
  bool _isLoading = false;
  String? _errorMessage;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserModel?>? _profileSub;

  User? get firebaseUser => _firebaseUser;
  UserModel? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _firebaseUser != null;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _authSub = _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? user) {
    _firebaseUser = user;
    _profileSub?.cancel();
    if (user != null) {
      _profileSub = _firestore.userStream(user.uid).listen((profile) {
        _userProfile = profile;
        notifyListeners();
      });
    } else {
      _userProfile = null;
      notifyListeners();
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e);
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String gender,
    required int age,
    required double weight,
    required double height,
    String village = '',
    String district = '',
    String province = '',
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = cred.user!.uid;
      final bmr = HealthCalculator.calculateBmr(
        gender: gender,
        weightKg: weight,
        heightCm: height,
        age: age,
      );
      final defaultGoal = HealthCalculator.calculateTdee(bmr, 1.375).roundToDouble();

      final newUser = UserModel(
        uid: uid,
        name: name.trim(),
        email: email.trim(),
        gender: gender,
        age: age,
        weight: weight,
        height: height,
        dailyCalorieGoal: defaultGoal,
        village: village.trim(),
        district: district.trim(),
        province: province.trim(),
        createdAt: DateTime.now(),
      );
      await _firestore.createUser(newUser);

      // Record initial weight & BMI in weight_logs
      final bmi = HealthCalculator.calculateBmi(weight, height);
      await _firestore.addWeightLog(
        WeightLogModel(
          weightId: _firestore.newWeightLogId(),
          uid: uid,
          weight: weight,
          bmi: double.parse(bmi.toStringAsFixed(1)),
          date: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        ),
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e);
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateProfile(UserModel updated) async {
    _setLoading(true);
    try {
      await _firestore.updateUser(updated);
      _userProfile = updated;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'ອີເມວ ຫຼື ລະຫັດຜ່ານບໍ່ຖືກຕ້ອງ';
      case 'wrong-password':
        return 'ລະຫັດຜ່ານບໍ່ຖືກຕ້ອງ';
      case 'email-already-in-use':
        return 'ອີເມວນີ້ຖືກໃຊ້ງານແລ້ວ';
      case 'weak-password':
        return 'ລະຫັດຜ່ານຕ້ອງມີຢ່າງໜ້ອຍ 6 ຕົວອັກສອນ';
      case 'invalid-email':
        return 'ກະລຸນາປ້ອນອີເມວໃຫ້ຖືກຕ້ອງ';
      default:
        return e.message ?? 'ການຢືນຢັນຕົວຕົນລົ້ມເຫຼວ';
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
