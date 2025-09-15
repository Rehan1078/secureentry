# SecureEntry - Role-Based Access Control System

## 🎯 **Overview**

SecureEntry implements a comprehensive role-based access control (RBAC) system that provides different user experiences and permissions based on user roles. The system is built on Firebase Firestore and provides secure, scalable role management.

## 👥 **User Roles**

### **1. Administrator (Admin)**
- **Access Level**: Full system access
- **Permissions**: All features available
- **Dashboard**: Admin Dashboard with management tools
- **Responsibilities**: System management, user management, content creation

### **2. Staff Member (Staff)**
- **Access Level**: Limited access
- **Permissions**: View-only and personal features
- **Dashboard**: Staff Dashboard with workspace tools
- **Responsibilities**: View announcements, access company resources

## 🔧 **Technical Implementation**

### **Role Service Architecture**
```dart
class RoleService extends ChangeNotifier {
  UserRole? _currentUserRole;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Core methods
  Future<void> initializeUserRole()
  Future<bool> updateUserRole(String userId, UserRole newRole)
  Future<List<UserDocument>> getAllUsers()
  bool hasPermission(String action)
}
```

### **Role Enumeration**
```dart
enum UserRole {
  admin,
  staff,
}
```

## 🗄️ **Data Structure**

### **User Document in Firestore**
```javascript
users/{userId} {
  role: "admin" | "staff",
  createdAt: timestamp,
  lastLoginAt: timestamp,
  isActive: boolean,
  updatedAt: timestamp,
  deactivatedAt: timestamp (optional)
}
```

### **Role Initialization Process**
1. User logs in successfully
2. `RoleService.initializeUserRole()` is called
3. System checks Firestore for user document
4. If document exists: Load role from Firestore
5. If document doesn't exist: Create new document with default "staff" role
6. Role is cached in memory for performance

## 🔐 **Permission System**

### **Permission Matrix**

| Feature | Admin | Staff | Description |
|---------|-------|-------|-------------|
| `manage_users` | ✅ | ❌ | Add/remove users, assign roles |
| `manage_announcements` | ✅ | ❌ | Create/edit/delete announcements |
| `view_activity_logs` | ✅ | ❌ | Monitor user activity |
| `upload_files` | ✅ | ❌ | Upload company documents |
| `view_announcements` | ✅ | ✅ | View company announcements |
| `view_employee_directory` | ✅ | ✅ | Browse employee directory |
| `download_files` | ✅ | ✅ | Download company documents |
| `update_profile` | ✅ | ✅ | Update personal information |

### **Permission Checking**
```dart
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
```

## 🚀 **Role Initialization Flow**

### **Login Process**
```
User Login → Firebase Auth → Role Service → Firestore Check → Role Assignment → Dashboard Routing
```

### **Detailed Steps**
1. **Authentication**: User provides credentials
2. **Firebase Validation**: Credentials validated by Firebase Auth
3. **Role Initialization**: `RoleService.initializeUserRole()` called
4. **Document Check**: System queries Firestore for user document
5. **Role Assignment**: Role assigned based on document or default
6. **Dashboard Routing**: User redirected to appropriate dashboard

### **Error Handling**
- **Timeout**: 10-second timeout for Firestore queries
- **Network Issues**: Default to "staff" role if connection fails
- **Document Missing**: Create new document with "staff" role
- **Invalid Role**: Default to "staff" role for safety

## 📱 **Dashboard Routing**

### **Main Screen Router**
```dart
Consumer2<AuthService, RoleService>(
  builder: (context, authService, roleService, child) {
    if (roleService.isAdmin) {
      return const AdminDashboard();
    } else if (roleService.isStaff) {
      return const StaffDashboard();
    } else {
      return const LoadingWidget(message: 'Determining access level...');
    }
  },
)
```

### **Role-Based Navigation**
- **Admin Users**: Redirected to `AdminDashboard`
- **Staff Users**: Redirected to `StaffDashboard`
- **Unknown Role**: Loading state with retry mechanism

## 🛠 **Admin Features**

### **User Management**
- View all users in the system
- Assign roles (Admin/Staff)
- Activate/deactivate user accounts
- Monitor user activity

### **Content Management**
- Create and manage announcements
- Upload and manage company files
- Set announcement priorities
- Monitor system usage

### **System Administration**
- View activity logs
- Manage system settings
- Monitor security events
- Generate reports

## 👤 **Staff Features**

### **Workspace Access**
- View company announcements
- Access employee directory
- Download company documents
- Update personal profile

### **Limited Permissions**
- Cannot create or edit announcements
- Cannot manage other users
- Cannot access admin tools
- Cannot view activity logs

## 🔄 **Role Management Operations**

### **Update User Role (Admin Only)**
```dart
Future<bool> updateUserRole(String userId, UserRole newRole) async {
  if (!isAdmin) {
    _setError('Only admins can update user roles');
    return false;
  }
  
  await _firestore.collection('users').doc(userId).update({
    'role': _roleToString(newRole),
    'updatedAt': FieldValue.serverTimestamp(),
  });
}
```

### **Deactivate User (Admin Only)**
```dart
Future<bool> deactivateUser(String userId) async {
  if (!isAdmin) {
    _setError('Only admins can deactivate users');
    return false;
  }
  
  await _firestore.collection('users').doc(userId).update({
    'isActive': false,
    'deactivatedAt': FieldValue.serverTimestamp(),
  });
}
```

## 🔒 **Security Considerations**

### **Role Validation**
- Server-side role validation (Firestore security rules needed)
- Client-side permission checking
- Role-based UI rendering
- Secure role assignment process

### **Data Protection**
- Role information stored securely in Firestore
- No role data in local storage
- Encrypted communication with Firebase
- Audit trail for role changes

### **Access Control**
- Permission-based feature access
- Role-based dashboard routing
- Secure API endpoints
- Protected admin functions

## 📊 **Role Statistics**

### **Default Behavior**
- **New Users**: Automatically assigned "staff" role
- **First Admin**: Must be manually promoted (future feature)
- **Role Persistence**: Roles persist across sessions
- **Role Changes**: Real-time updates via Firestore

### **Performance Optimization**
- **Role Caching**: Roles cached in memory
- **Lazy Loading**: Roles loaded only when needed
- **Efficient Queries**: Optimized Firestore queries
- **State Management**: Reactive role updates

## 🔮 **Future Enhancements**

### **Planned Features**
- **Role Hierarchy**: Multiple admin levels
- **Department Roles**: Department-specific permissions
- **Temporary Roles**: Time-limited role assignments
- **Role Audit Trail**: Complete role change history

### **Advanced Permissions**
- **Granular Permissions**: Feature-level access control
- **Resource Permissions**: Document-level access control
- **Time-based Access**: Scheduled role changes
- **Location-based Access**: Geographic restrictions

## 🚨 **Security Best Practices**

### **Implementation Guidelines**
1. **Always validate roles server-side**
2. **Use principle of least privilege**
3. **Implement role change audit trails**
4. **Regular security reviews**
5. **Monitor for privilege escalation**

### **Firebase Security Rules (Required)**
```javascript
// Firestore Security Rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

---

**Role System Version**: 1.0  
**Last Updated**: December 2024  
**Security Level**: High (with proper Firestore rules)
