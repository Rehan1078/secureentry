import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/loading_widget.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isEditingName = false;
  bool _isEditingEmail = false;
  bool _isChangingPassword = false;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.user;
    
    _nameController.text = user?.displayName ?? '';
    _emailController.text = user?.email ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final authService = Provider.of<AuthService>(context, listen: false);
    bool hasChanges = false;

    // Update display name if changed
    if (_isEditingName && _nameController.text.trim() != authService.user?.displayName) {
      try {
        await authService.user?.updateDisplayName(_nameController.text.trim());
        hasChanges = true;
      } catch (e) {
        _showErrorSnackBar('Failed to update name: $e');
        return;
      }
    }

    // Update email if changed
    if (_isEditingEmail && _emailController.text.trim() != authService.user?.email) {
      try {
        // Note: Email update requires re-authentication in Firebase
        // This is a placeholder for the actual implementation
        _showErrorSnackBar('Email update requires re-authentication. This feature will be implemented in a future update.');
        return;
      } catch (e) {
        _showErrorSnackBar('Failed to update email: $e');
        return;
      }
    }

    // Change password if requested
    if (_isChangingPassword) {
      try {
        // Note: Password update requires re-authentication in Firebase
        // This is a placeholder for the actual implementation
        _showErrorSnackBar('Password update requires re-authentication. This feature will be implemented in a future update.');
        return;
      } catch (e) {
        _showErrorSnackBar('Failed to update password: $e');
        return;
      }
    }

    if (hasChanges) {
      _showSuccessSnackBar('Profile updated successfully.');
      setState(() {
        _isEditingName = false;
        _isEditingEmail = false;
        _isChangingPassword = false;
      });
      _clearPasswordFields();
    }
  }

  void _clearPasswordFields() {
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _updateProfile,
            child: const Text(
              'Save',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Consumer<AuthService>(
        builder: (context, authService, child) {
          return LoadingOverlay(
            isLoading: authService.isLoading,
            loadingMessage: 'Updating profile...',
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Profile Picture Section
                    _buildProfilePictureSection(context, authService),
                    
                    const SizedBox(height: 24),
                    
                    // Personal Information
                    _buildSection(
                      context,
                      'Personal Information',
                      [
                        _buildEditableField(
                          context,
                          'Full Name',
                          _nameController,
                          Icons.person_outline,
                          _isEditingName,
                          () => setState(() => _isEditingName = !_isEditingName),
                          validator: (value) {
                            if (_isEditingName && (value == null || value.trim().isEmpty)) {
                              return 'Please enter your full name';
                            }
                            if (_isEditingName && value!.trim().length < 2) {
                              return 'Name must be at least 2 characters';
                            }
                            return null;
                          },
                        ),
                        _buildEditableField(
                          context,
                          'Email Address',
                          _emailController,
                          Icons.email_outlined,
                          _isEditingEmail,
                          () => setState(() => _isEditingEmail = !_isEditingEmail),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (_isEditingEmail && (value == null || value.trim().isEmpty)) {
                              return 'Please enter your email';
                            }
                            if (_isEditingEmail && !authService.isValidEmail(value!)) {
                              return 'Please enter a valid email address';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Security Section
                    _buildSection(
                      context,
                      'Security',
                      [
                        _buildPasswordChangeSection(context),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Account Information
                    _buildSection(
                      context,
                      'Account Information',
                      [
                        _buildReadOnlyField(
                          context,
                          'User ID',
                          authService.userUID ?? 'N/A',
                          Icons.fingerprint,
                        ),
                        _buildReadOnlyField(
                          context,
                          'Email Verification',
                          authService.isEmailVerified ? 'Verified' : 'Not Verified',
                          authService.isEmailVerified ? Icons.verified : Icons.warning,
                          valueColor: authService.isEmailVerified ? Colors.green : Colors.orange,
                        ),
                        _buildReadOnlyField(
                          context,
                          'Account Created',
                          _formatDate(authService.user?.metadata.creationTime),
                          Icons.calendar_today,
                        ),
                        _buildReadOnlyField(
                          context,
                          'Last Sign In',
                          _formatDate(authService.user?.metadata.lastSignInTime),
                          Icons.access_time,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfilePictureSection(BuildContext context, AuthService authService) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.white,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Profile picture upload will be available in a future update'),
                          backgroundColor: Colors.orange,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Profile Picture',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap the camera icon to change your profile picture',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 16),
        Container(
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

  Widget _buildEditableField(
    BuildContext context,
    String label,
    TextEditingController controller,
    IconData icon,
    bool isEditing,
    VoidCallback onToggleEdit, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: isEditing
          ? CustomTextField(
              label: label,
              controller: controller,
              keyboardType: keyboardType,
              validator: validator,
            )
          : Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
      subtitle: isEditing
          ? null
          : Text(
              controller.text.isEmpty ? 'Not set' : controller.text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
      trailing: IconButton(
        icon: Icon(isEditing ? Icons.check : Icons.edit),
        onPressed: onToggleEdit,
        color: Theme.of(context).colorScheme.primary,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildReadOnlyField(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Color? valueColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        value,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: valueColor ?? Theme.of(context).colorScheme.onSurface,
        ),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }

  Widget _buildPasswordChangeSection(BuildContext context) {
    return ExpansionTile(
      title: Text(
        'Change Password',
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        _isChangingPassword ? 'Enter new password' : 'Update your password',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      leading: Icon(
        Icons.lock_outline,
        color: Theme.of(context).colorScheme.primary,
      ),
      trailing: IconButton(
        icon: Icon(_isChangingPassword ? Icons.close : Icons.edit),
        onPressed: () {
          setState(() {
            _isChangingPassword = !_isChangingPassword;
            if (!_isChangingPassword) {
              _clearPasswordFields();
            }
          });
        },
      ),
      children: _isChangingPassword
          ? [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    CustomPasswordField(
                      label: 'Current Password',
                      controller: _currentPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your current password';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomPasswordField(
                      label: 'New Password',
                      controller: _newPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a new password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomPasswordField(
                      label: 'Confirm New Password',
                      controller: _confirmPasswordController,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your new password';
                        }
                        if (value != _newPasswordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ]
          : [],
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Unknown';
    return '${date.day}/${date.month}/${date.year} at ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
