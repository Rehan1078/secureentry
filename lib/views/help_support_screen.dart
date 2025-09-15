import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  
  final List<FAQItem> _faqs = [
    FAQItem(
      question: 'How do I create an account?',
      answer: 'To create an account, tap "Sign Up" on the login screen, enter your email address and create a strong password. You\'ll receive a verification email to complete the registration process.',
    ),
    FAQItem(
      question: 'I didn\'t receive the verification email',
      answer: 'Check your spam/junk folder first. If you still don\'t see it, tap "Resend verification email" on the email verification screen. Make sure you entered the correct email address.',
    ),
    FAQItem(
      question: 'How do I reset my password?',
      answer: 'On the login screen, tap "Forgot Password?" and enter your email address. You\'ll receive an email with instructions to reset your password.',
    ),
    FAQItem(
      question: 'Can I change my email address?',
      answer: 'Yes, you can change your email address in the Profile Edit screen. You\'ll need to verify your new email address before it becomes active.',
    ),
    FAQItem(
      question: 'How do I delete my account?',
      answer: 'Go to Settings > Account Management > Delete Account. Please note that account deletion is permanent and cannot be undone.',
    ),
    FAQItem(
      question: 'Is my data secure?',
      answer: 'Yes, we use industry-standard encryption and security measures to protect your data. Your password is encrypted and never stored in plain text.',
    ),
    FAQItem(
      question: 'What should I do if I can\'t log in?',
      answer: 'First, make sure your email is verified. If you\'re still having trouble, try resetting your password or contact our support team for assistance.',
    ),
    FAQItem(
      question: 'Can I use the app on multiple devices?',
      answer: 'Yes, you can log in to your account on multiple devices. Your account information will be synchronized across all devices.',
    ),
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendSupportEmail() async {
    if (_subjectController.text.trim().isEmpty || _messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in both subject and message'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@secureentry.app',
      query: 'subject=${Uri.encodeComponent(_subjectController.text.trim())}&body=${Uri.encodeComponent(_messageController.text.trim())}',
    );

    try {
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
        _subjectController.clear();
        _messageController.clear();
      } else {
        _showErrorSnackBar('Could not open email client');
      }
    } catch (e) {
      _showErrorSnackBar('Error opening email client: $e');
    }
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
        title: const Text('Help & Support'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Contact Support Section
            _buildContactSection(context),
            
            // FAQ Section
            _buildFAQSection(context),
            
            // Additional Help Section
            _buildAdditionalHelpSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.support_agent,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'Contact Support',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Need help? Send us a message and we\'ll get back to you as soon as possible.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          
          // Subject Field
          TextFormField(
            controller: _subjectController,
            decoration: const InputDecoration(
              labelText: 'Subject',
              hintText: 'Brief description of your issue',
              prefixIcon: Icon(Icons.subject),
            ),
          ),
          const SizedBox(height: 16),
          
          // Message Field
          TextFormField(
            controller: _messageController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Message',
              hintText: 'Describe your issue in detail...',
              prefixIcon: Icon(Icons.message),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          
          // Send Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _sendSupportEmail,
              icon: const Icon(Icons.send),
              label: const Text('Send Message'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.help_outline,
                color: Theme.of(context).colorScheme.primary,
                size: 28,
              ),
              const SizedBox(width: 12),
              Text(
                'Frequently Asked Questions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          ..._faqs.map((faq) => _buildFAQItem(context, faq)),
        ],
      ),
    );
  }

  Widget _buildFAQItem(BuildContext context, FAQItem faq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        title: Text(
          faq.question,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              faq.answer,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalHelpSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Additional Resources',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildHelpCard(
            context,
            'Privacy Policy',
            'Learn how we protect your data',
            Icons.privacy_tip_outlined,
            () => _showComingSoon('Privacy Policy'),
          ),
          
          _buildHelpCard(
            context,
            'Terms of Service',
            'Read our terms and conditions',
            Icons.description_outlined,
            () => _showComingSoon('Terms of Service'),
          ),
          
          _buildHelpCard(
            context,
            'App Tutorial',
            'Learn how to use SecureEntry',
            Icons.play_circle_outline,
            () => _showComingSoon('App Tutorial'),
          ),
          
          _buildHelpCard(
            context,
            'System Status',
            'Check if our services are running',
            Icons.health_and_safety_outlined,
            () => _showComingSoon('System Status'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          leading: Icon(
            icon,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap,
        ),
      ),
    );
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature will be available in a future update'),
        backgroundColor: Colors.blue,
      ),
    );
  }
}

class FAQItem {
  final String question;
  final String answer;

  FAQItem({
    required this.question,
    required this.answer,
  });
}
