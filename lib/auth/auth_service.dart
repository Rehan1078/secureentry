import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;
  bool _isLoading = false;
  String? _errorMessage;
  bool _isCheckingVerification = false;

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get isCheckingVerification => _isCheckingVerification;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  void _onAuthStateChanged(User? user) {
    _user = user;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      final UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Send email verification
      await result.user?.sendEmailVerification();

      _setLoading(false);
      return result;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _setError(_getErrorMessage(e));
      return null;
    } catch (e) {
      _setLoading(false);
      _setError('An unexpected error occurred. Please try again.');
      return null;
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      final UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      _setLoading(false);
      return result;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _setError(_getErrorMessage(e));
      return null;
    } catch (e) {
      _setLoading(false);
      _setError('An unexpected error occurred. Please try again.');
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      _setLoading(true);
      _setError(null);
      await _auth.signOut();
      _setLoading(false);
    } catch (e) {
      _setLoading(false);
      _setError('Failed to sign out. Please try again.');
    }
  }

  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _setError(null);
      await _auth.sendPasswordResetEmail(email: email.trim());
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      _setError(_getErrorMessage(e));
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to send password reset email. Please try again.');
      return false;
    }
  }

  // Resend email verification
  Future<bool> resendEmailVerification() async {
    try {
      if (_user != null && !_user!.emailVerified) {
        _setLoading(true);
        _setError(null);
        await _user!.sendEmailVerification();
        _setLoading(false);
        return true;
      }
      return false;
    } catch (e) {
      _setLoading(false);
      _setError('Failed to resend verification email. Please try again.');
      return false;
    }
  }

  // Reload the current user from Firebase
  Future<void> reloadUser() async {
    try {
      await _auth.currentUser?.reload();
      _user = _auth.currentUser;
      notifyListeners();
    } catch (_) {
      // ignore, surfaces via auth listeners typically
    }
  }

  // Poll for email verification state for a duration
  Future<bool> pollEmailVerified({Duration interval = const Duration(seconds: 5), int maxAttempts = 24}) async {
    if (_user == null) return false;
    _isCheckingVerification = true;
    notifyListeners();
    try {
      for (int attempt = 0; attempt < maxAttempts; attempt++) {
        await reloadUser();
        if (_user?.emailVerified == true) {
          _isCheckingVerification = false;
          notifyListeners();
          return true;
        }
        await Future.delayed(interval);
      }
      _isCheckingVerification = false;
      notifyListeners();
      return false;
    } catch (_) {
      _isCheckingVerification = false;
      notifyListeners();
      return false;
    }
  }

  // Get user-friendly error messages
  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'An error occurred. Please try again.';
    }
  }

  // Validate email format
  bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  // Validate password strength
  bool isValidPassword(String password) {
    // At least 6 characters
    return password.length >= 6;
  }

  // Get user UID
  String? get userUID => _user?.uid;

  // Get user email
  String? get userEmail => _user?.email;

  // Check if email is verified
  bool get isEmailVerified => _user?.emailVerified ?? false;
}

