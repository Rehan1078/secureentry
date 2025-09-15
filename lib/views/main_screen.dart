import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_service.dart';
import '../services/role_service.dart';
import '../widgets/loading_widget.dart';
import 'login_screen.dart';
import 'settings_screen.dart';
import 'admin/admin_dashboard.dart';
import 'staff/staff_dashboard.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure Entry'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            tooltip: 'Settings',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _handleLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Consumer2<AuthService, RoleService>(
        builder: (context, authService, roleService, child) {
          if (authService.isLoading || roleService.isLoading) {
            return const LoadingWidget(message: 'Loading...');
          }

          if (!authService.isAuthenticated || authService.user == null) {
            // If not authenticated, navigate to login
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginScreen()),
                (route) => false,
              );
            });
            return const LoadingWidget(message: 'Redirecting...');
          }

          // Route to appropriate dashboard based on role
          if (roleService.isAdmin) {
            return const AdminDashboard();
          } else if (roleService.isStaff) {
            return const StaffDashboard();
          } else {
            // Role not determined yet, try to initialize
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              await roleService.initializeUserRole();
            });
            return const LoadingWidget(message: 'Determining access level...');
          }
        },
      ),
    );
  }


  Future<void> _handleLogout() async {
    final navigator = Navigator.of(context);
    final authService = Provider.of<AuthService>(context, listen: false);
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await authService.signOut();
      
      if (mounted) {
        navigator.pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }
}
