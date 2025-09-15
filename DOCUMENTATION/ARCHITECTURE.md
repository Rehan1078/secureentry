# SecureEntry - Architecture Documentation

## 🏗️ **System Architecture Overview**

SecureEntry follows a **layered architecture** with clear separation of concerns, built on Flutter with Firebase backend services.

### **Architecture Layers**

```
┌─────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                       │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐           │
│  │   Screens   │ │  Widgets    │ │   Themes    │           │
│  │             │ │             │ │             │           │
│  └─────────────┘ └─────────────┘ └─────────────┘           │
└─────────────────────────────────────────────────────────────┘
┌─────────────────────────────────────────────────────────────┐
│                    BUSINESS LOGIC LAYER                     │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐           │
│  │Auth Service │ │Role Service │ │State Mgmt   │           │
│  │             │ │             │ │(Provider)   │           │
│  └─────────────┘ └─────────────┘ └─────────────┘           │
└─────────────────────────────────────────────────────────────┘
┌─────────────────────────────────────────────────────────────┐
│                      DATA LAYER                             │
│  ┌─────────────┐ ┌─────────────┐ ┌─────────────┐           │
│  │Firebase Auth│ │Firestore    │ │Local Storage│           │
│  │             │ │             │ │(Prefs)      │           │
│  └─────────────┘ └─────────────┘ └─────────────┘           │
└─────────────────────────────────────────────────────────────┘
```

## 🔧 **Core Components**

### **1. Authentication Service (`auth_service.dart`)**
- **Purpose**: Handles all authentication operations
- **Responsibilities**:
  - User registration and login
  - Email verification
  - Password reset
  - Session management
  - Error handling and validation

### **2. Role Service (`role_service.dart`)**
- **Purpose**: Manages user roles and permissions
- **Responsibilities**:
  - Role initialization
  - Permission checking
  - User role management
  - Firestore user document management

### **3. State Management (Provider Pattern)**
- **Purpose**: Manages app-wide state
- **Implementation**:
  - `AuthService` - Authentication state
  - `RoleService` - User role state
  - Reactive UI updates

## 📱 **Screen Architecture**

### **Navigation Flow**
```
SplashScreen → OnboardingScreen → LoginScreen
                    ↓
            EmailVerificationScreen → MainScreen
                    ↓
            ┌─────────────────┬─────────────────┐
            │  AdminDashboard │  StaffDashboard │
            └─────────────────┴─────────────────┘
```

### **Screen Categories**

#### **Authentication Screens**
- `SplashScreen` - App initialization
- `OnboardingScreen` - User introduction
- `LoginScreen` - User authentication
- `SignupScreen` - User registration
- `EmailVerificationScreen` - Email verification

#### **Dashboard Screens**
- `MainScreen` - Role-based router
- `AdminDashboard` - Administrative interface
- `StaffDashboard` - Employee interface

#### **Feature Screens**
- `AnnouncementsManagementScreen` - Admin announcements
- `AnnouncementsFeedScreen` - Staff announcements
- `SettingsScreen` - App configuration
- `ProfileEditScreen` - User profile management

#### **Legal/Support Screens**
- `PrivacyPolicyScreen` - Privacy documentation
- `TermsOfServiceScreen` - Terms and conditions
- `HelpSupportScreen` - User assistance
- `AboutAppScreen` - App information
- `AccountDeletionScreen` - Account removal

## 🗄️ **Data Architecture**

### **Firebase Collections**

#### **Users Collection**
```javascript
users/{userId} {
  role: "admin" | "staff",
  createdAt: timestamp,
  lastLoginAt: timestamp,
  isActive: boolean,
  updatedAt: timestamp
}
```

#### **Announcements Collection**
```javascript
announcements/{announcementId} {
  title: string,
  content: string,
  createdAt: timestamp,
  createdBy: string,
  isActive: boolean,
  priority: "normal" | "high" | "urgent",
  updatedAt: timestamp
}
```

### **Local Storage (SharedPreferences)**
- Onboarding completion status
- User preferences
- App settings

## 🔒 **Security Architecture**

### **Authentication Flow**
1. User provides credentials
2. Firebase Authentication validates
3. Role service initializes user role
4. Permission-based access granted

### **Role-Based Access Control**
- **Admin**: Full system access
- **Staff**: Limited feature access
- **Permission Matrix**: Defined in `RoleService`

### **Data Security**
- Firebase Authentication (enterprise-grade)
- Encrypted password storage
- No sensitive data in local storage
- Secure API communication

## 🎨 **UI Architecture**

### **Design System**
- **Theme**: Material Design 3
- **Colors**: Custom color scheme
- **Typography**: Consistent text styles
- **Components**: Reusable custom widgets

### **Widget Hierarchy**
```
MaterialApp
├── MultiProvider
│   ├── AuthService
│   └── RoleService
└── MaterialApp
    ├── Theme
    └── Home (SplashScreen)
```

### **Custom Widgets**
- `CustomTextField` - Form input component
- `LoadingWidget` - Loading indicators
- `ErrorMessageWidget` - Error display
- `LoadingOverlay` - Full-screen loading

## 🔄 **State Management Flow**

### **Authentication State**
```
User Action → AuthService → Firebase → State Update → UI Update
```

### **Role State**
```
Login → RoleService → Firestore → Role Assignment → Dashboard Routing
```

### **Data Flow**
```
User Input → Validation → Service Layer → Firebase → State Update → UI Refresh
```

## 📦 **Dependency Management**

### **Core Dependencies**
- `flutter` - UI framework
- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `provider` - State management

### **Utility Dependencies**
- `shared_preferences` - Local storage
- `url_launcher` - External links
- `package_info_plus` - App information
- `http` - API calls
- `dio` - HTTP client

## 🚀 **Performance Considerations**

### **Optimization Strategies**
- Lazy loading of screens
- Efficient state management
- Minimal rebuilds with Provider
- Optimized Firestore queries
- Image caching and optimization

### **Memory Management**
- Proper disposal of controllers
- Efficient widget lifecycle
- Stream subscription management
- Resource cleanup

## 🔧 **Development Architecture**

### **Project Structure**
```
lib/
├── auth/                 # Authentication logic
├── services/            # Business logic services
├── views/               # Screen components
│   ├── admin/          # Admin-specific screens
│   ├── staff/          # Staff-specific screens
│   └── legal/          # Legal documentation screens
├── widgets/            # Reusable UI components
├── theme/              # App theming
└── main.dart          # App entry point
```

### **Code Organization**
- **Separation of Concerns**: Clear layer separation
- **Single Responsibility**: Each class has one purpose
- **Dependency Injection**: Provider pattern
- **Error Handling**: Centralized error management

## 🔮 **Scalability Considerations**

### **Horizontal Scaling**
- Firebase auto-scaling
- Stateless architecture
- Cloud-based services

### **Feature Scaling**
- Modular screen architecture
- Service-based feature addition
- Role-based feature access

### **Platform Scaling**
- Cross-platform Flutter
- Platform-specific optimizations
- Responsive design patterns

---

**Architecture Version**: 1.0  
**Last Updated**: December 2024
