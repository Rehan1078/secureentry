import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum UserRole {
  admin,
  staff,
}

class RoleService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  UserRole? _currentUserRole;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  UserRole? get currentUserRole => _currentUserRole;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAdmin => _currentUserRole == UserRole.admin;
  bool get isStaff => _currentUserRole == UserRole.staff;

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

  // Initialize user role when user logs in
  Future<void> initializeUserRole() async {
    final user = _auth.currentUser;
    if (user == null) {
      _currentUserRole = null;
      notifyListeners();
      return;
    }

    _setLoading(true);
    _setError(null);

    try {
      // Add timeout to prevent infinite loading
      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 10));

      if (doc.exists) {
        final roleString = doc.data()?['role'] as String?;
        _currentUserRole = _stringToRole(roleString);
      } else {
        // First time user - default to staff role
        _currentUserRole = UserRole.staff;
        await _createUserDocument(user.uid, UserRole.staff);
      }
    } catch (e) {
      _setError('Failed to load user role: $e');
      // Default to staff role if there's an error
      _currentUserRole = UserRole.staff;
    } finally {
      _setLoading(false);
    }
  }

  // Create user document in Firestore
  Future<void> _createUserDocument(String uid, UserRole role) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'role': _roleToString(role),
        'createdAt': FieldValue.serverTimestamp(),
        'lastLoginAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });
    } catch (e) {
      _setError('Failed to create user document: $e');
    }
  }

  // Update user role (admin only)
  Future<bool> updateUserRole(String userId, UserRole newRole) async {
    if (!isAdmin) {
      _setError('Only admins can update user roles');
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      await _firestore.collection('users').doc(userId).update({
        'role': _roleToString(newRole),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to update user role: $e');
      _setLoading(false);
      return false;
    }
  }

  // Get all users (admin only)
  Future<List<UserDocument>> getAllUsers() async {
    if (!isAdmin) {
      _setError('Only admins can view all users');
      return [];
    }

    _setLoading(true);
    _setError(null);

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .get();

      final users = <UserDocument>[];
      for (final doc in querySnapshot.docs) {
        final data = doc.data();
        users.add(UserDocument(
          id: doc.id,
          role: _stringToRole(data['role'] as String?),
          createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
          lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
          isActive: data['isActive'] as bool? ?? true,
        ));
      }
      _setLoading(false);
      return users;
    } catch (e) {
      _setError('Failed to fetch users: $e');
      _setLoading(false);
      return [];
    }
  }

  // Deactivate user account (admin only)
  Future<bool> deactivateUser(String userId) async {
    if (!isAdmin) {
      _setError('Only admins can deactivate users');
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      await _firestore.collection('users').doc(userId).update({
        'isActive': false,
        'deactivatedAt': FieldValue.serverTimestamp(),
      });
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Failed to deactivate user: $e');
      _setLoading(false);
      return false;
    }
  }

  // Update last login timestamp
  Future<void> updateLastLogin() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Don't show error for this background operation
      if (kDebugMode) {
        print('Failed to update last login: $e');
      }
    }
  }

  // Helper methods
  String _roleToString(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'admin';
      case UserRole.staff:
        return 'staff';
    }
  }

  UserRole _stringToRole(String? roleString) {
    switch (roleString) {
      case 'admin':
        return UserRole.admin;
      case 'staff':
        return UserRole.staff;
      default:
        return UserRole.staff; // Default to staff
    }
  }

  // Get role display name
  String getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.staff:
        return 'Staff Member';
    }
  }

  // Check if user has permission for a specific action
  bool hasPermission(String action) {
    switch (action) {
      case 'manage_users':
      case 'manage_announcements':
      case 'view_activity_logs':
      case 'upload_files':
        return isAdmin;
      case 'view_announcements':
      case 'view_employee_directory':
      case 'download_files':
      case 'update_profile':
        return isAdmin || isStaff;
      default:
        return false;
    }
  }

  // Reset role service
  void reset() {
    _currentUserRole = null;
    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
  }
}

class UserDocument {
  final String id;
  final UserRole? role;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;
  final bool isActive;

  UserDocument({
    required this.id,
    this.role,
    this.createdAt,
    this.lastLoginAt,
    this.isActive = true,
  });
}
