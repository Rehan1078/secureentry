import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/auth_service.dart';
import '../widgets/loading_widget.dart';
import 'login_screen.dart';

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  
  bool _hasReadWarnings = false;
  bool _understandsConsequences = false;
  bool _wantsToDelete = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  Future<void> _deleteAccount() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (!_hasReadWarnings || !_understandsConsequences || !_wantsToDelete) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm all requirements before proceeding'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Show final confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Final Confirmation'),
        content: const Text(
          'This is your last chance to cancel. Once you confirm, your account will be permanently deleted and cannot be recovered.\n\nAre you absolutely sure you want to delete your account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('DELETE ACCOUNT'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _performAccountDeletion();
    }
  }

  Future<void> _performAccountDeletion() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    
    try {
      // In a real app, you would also delete user data from Firestore here
      // For now, we'll just delete the Firebase Auth account
      
      // Re-authenticate user before deletion (required by Firebase)
      final credential = await _reauthenticateUser();
      if (credential == null) {
        _showErrorSnackBar('Authentication failed. Cannot delete account.');
        return;
      }

      // Delete the user account
      await authService.user?.delete();
      
      if (mounted) {
        _showSuccessSnackBar('Account deleted successfully');
        
        // Navigate to login screen
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      _showErrorSnackBar('Failed to delete account: $e');
    }
  }

  Future<dynamic> _reauthenticateUser() async {
    // In a real implementation, you would re-authenticate the user
    // For now, we'll return null to indicate this needs to be implemented
    _showErrorSnackBar('Re-authentication required. This feature needs to be implemented with proper credential verification.');
    return null;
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
        title: const Text('Delete Account'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AuthService>(
        builder: (context, authService, child) {
          return LoadingOverlay(
            isLoading: authService.isLoading,
            loadingMessage: 'Deleting account...',
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Warning Header
                    _buildWarningHeader(context),
                    
                    const SizedBox(height: 24),
                    
                    // What Gets Deleted
                    _buildSection(
                      context,
                      'What Will Be Deleted',
                      Icons.delete_forever,
                      Colors.red,
                      [
                        'Your user account and all associated data',
                        'Your profile information and settings',
                        'Your authentication credentials',
                        'All app preferences and configurations',
                        'Any stored user data in our systems',
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Consequences
                    _buildSection(
                      context,
                      'Consequences of Deletion',
                      Icons.warning,
                      Colors.orange,
                      [
                        'You will lose access to all app features',
                        'Your account cannot be recovered',
                        'You will need to create a new account to use the app again',
                        'All your data will be permanently removed',
                        'This action cannot be undone',
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Alternatives
                    _buildSection(
                      context,
                      'Alternatives to Deletion',
                      Icons.help_outline,
                      Colors.blue,
                      [
                        'Contact support if you\'re having issues',
                        'Temporarily disable your account instead',
                        'Update your privacy settings',
                        'Clear your data without deleting the account',
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    
                    // Confirmation Requirements
                    _buildConfirmationSection(context),
                    
                    const SizedBox(height: 24),
                    
                    // Password Verification
                    _buildPasswordSection(context),
                    
                    const SizedBox(height: 32),
                    
                    // Delete Button
                    _buildDeleteButton(context),
                    
                    const SizedBox(height: 16),
                    
                    // Cancel Button
                    _buildCancelButton(context),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWarningHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning,
            color: Colors.red,
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Danger Zone',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Account deletion is permanent and cannot be undone. Please read all information carefully before proceeding.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    List<String> items,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• ', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
                Expanded(
                  child: Text(
                    item,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildConfirmationSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Confirmation Requirements',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildCheckboxTile(
            context,
            'I have read and understood all the warnings above',
            _hasReadWarnings,
            (value) => setState(() => _hasReadWarnings = value ?? false),
          ),
          
          _buildCheckboxTile(
            context,
            'I understand the consequences of deleting my account',
            _understandsConsequences,
            (value) => setState(() => _understandsConsequences = value ?? false),
          ),
          
          _buildCheckboxTile(
            context,
            'I want to permanently delete my account',
            _wantsToDelete,
            (value) => setState(() => _wantsToDelete = value ?? false),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckboxTile(
    BuildContext context,
    String title,
    bool value,
    ValueChanged<bool?> onChanged,
  ) {
    return CheckboxListTile(
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildPasswordSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password Verification',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Current Password',
              hintText: 'Enter your current password',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your current password';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _confirmationController,
            decoration: const InputDecoration(
              labelText: 'Type "DELETE" to confirm',
              hintText: 'Type DELETE in capital letters',
              prefixIcon: Icon(Icons.edit),
            ),
            validator: (value) {
              if (value != 'DELETE') {
                return 'Please type "DELETE" to confirm';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDeleteButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _deleteAccount,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'DELETE MY ACCOUNT',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildCancelButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => Navigator.of(context).pop(),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'Cancel',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
