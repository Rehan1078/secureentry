import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_service.dart';
import 'profile_edit_screen.dart';
import 'account_deletion_screen.dart';
import 'legal/privacy_policy_screen.dart';
import 'legal/terms_of_service_screen.dart';
import 'help_support_screen.dart';
import 'about_app_screen.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AuthService>(
        builder: (context, authService, child) {
          return SingleChildScrollView(
            child: Column(
              children: [
                // Profile Section
                _buildProfileSection(context, authService),
                
                // Account Settings
                _buildSettingsSection(
                  context,
                  'Account',
                  [
                    _buildSettingsTile(
                      context,
                      'Edit Profile',
                      'Update your personal information',
                      Icons.person_outline,
                      () => _navigateToProfileEdit(),
                    ),
                    _buildSettingsTile(
                      context,
                      'Change Password',
                      'Update your account password',
                      Icons.lock_outline,
                      () => _showChangePasswordDialog(),
                    ),
                    _buildSettingsTile(
                      context,
                      'Email Verification',
                      authService.isEmailVerified ? 'Verified' : 'Not verified',
                      authService.isEmailVerified ? Icons.verified : Icons.warning,
                      authService.isEmailVerified ? null : () => _resendVerification(),
                      trailing: authService.isEmailVerified 
                          ? Icon(Icons.check_circle, color: Colors.green)
                          : Icon(Icons.warning, color: Colors.orange),
                    ),
                  ],
                ),
                
                // App Settings
                _buildSettingsSection(
                  context,
                  'App Settings',
                  [
                    _buildSwitchTile(
                      context,
                      'Notifications',
                      'Receive app notifications',
                      Icons.notifications_outlined,
                      _notificationsEnabled,
                      (value) => setState(() => _notificationsEnabled = value),
                    ),
                    _buildSwitchTile(
                      context,
                      'Dark Mode',
                      'Switch between light and dark themes',
                      Icons.dark_mode_outlined,
                      _darkModeEnabled,
                      (value) => setState(() => _darkModeEnabled = value),
                    ),
                  ],
                ),
                
                // Privacy & Legal
                _buildSettingsSection(
                  context,
                  'Privacy & Legal',
                  [
                    _buildSettingsTile(
                      context,
                      'Privacy Policy',
                      'How we protect your data',
                      Icons.privacy_tip_outlined,
                      () => _navigateToPrivacyPolicy(),
                    ),
                    _buildSettingsTile(
                      context,
                      'Terms of Service',
                      'Terms and conditions',
                      Icons.description_outlined,
                      () => _navigateToTermsOfService(),
                    ),
                  ],
                ),
                
                // Support
                _buildSettingsSection(
                  context,
                  'Support',
                  [
                    _buildSettingsTile(
                      context,
                      'Help & Support',
                      'Get help and contact support',
                      Icons.help_outline,
                      () => _navigateToHelpSupport(),
                    ),
                    _buildSettingsTile(
                      context,
                      'About App',
                      'App version and information',
                      Icons.info_outline,
                      () => _navigateToAboutApp(),
                    ),
                  ],
                ),
                
                // Danger Zone
                _buildSettingsSection(
                  context,
                  'Account Management',
                  [
                    _buildSettingsTile(
                      context,
                      'Delete Account',
                      'Permanently delete your account',
                      Icons.delete_forever_outlined,
                      () => _navigateToAccountDeletion(),
                      textColor: Colors.red,
                      iconColor: Colors.red,
                    ),
                    _buildSettingsTile(
                      context,
                      'Sign Out',
                      'Sign out of your account',
                      Icons.logout,
                      () => _handleSignOut(),
                      textColor: Colors.orange,
                      iconColor: Colors.orange,
                    ),
                  ],
                ),
                
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileSection(BuildContext context, AuthService authService) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: Icon(
              Icons.person,
              size: 30,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  authService.user?.displayName ?? 'User',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  authService.user?.email ?? 'No email',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: authService.isEmailVerified ? Colors.green : Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    authService.isEmailVerified ? 'Verified' : 'Unverified',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _navigateToProfileEdit(),
            icon: Icon(
              Icons.edit,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingsTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback? onTap, {
    Widget? trailing,
    Color? textColor,
    Color? iconColor,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? Theme.of(context).colorScheme.primary,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor ?? Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right) : null),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: Theme.of(context).colorScheme.primary,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  void _navigateToProfileEdit() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const ProfileEditScreen()),
    );
  }

  void _navigateToPrivacyPolicy() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
    );
  }

  void _navigateToTermsOfService() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const TermsOfServiceScreen()),
    );
  }

  void _navigateToHelpSupport() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const HelpSupportScreen()),
    );
  }

  void _navigateToAboutApp() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AboutAppScreen()),
    );
  }

  void _navigateToAccountDeletion() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => const AccountDeletionScreen()),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: const Text('Password change functionality will be implemented in a future update. For now, you can reset your password using the "Forgot Password" option on the login screen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _resendVerification() {
    final authService = Provider.of<AuthService>(context, listen: false);
    authService.resendEmailVerification().then((success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Verification email sent successfully'
                : 'Failed to send verification email',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    });
  }

  void _handleSignOut() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final authService = Provider.of<AuthService>(context, listen: false);
              await authService.signOut();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
