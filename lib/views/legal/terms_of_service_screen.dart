import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              context,
              'Acceptance of Terms',
              [
                'By accessing and using SecureEntry, you accept and agree to be bound by the terms and provision of this agreement.',
                'If you do not agree to abide by the above, please do not use this service.',
                'These terms apply to all visitors, users, and others who access or use the service.',
              ],
            ),
            
            _buildSection(
              context,
              'Description of Service',
              [
                'SecureEntry is a secure authentication application that provides:',
                '• User account creation and management',
                '• Secure login and authentication services',
                '• Email verification and password reset functionality',
                '• Account security features and monitoring',
                'We reserve the right to modify or discontinue the service at any time.',
              ],
            ),
            
            _buildSection(
              context,
              'User Accounts',
              [
                'You must provide accurate and complete information when creating an account.',
                'You are responsible for maintaining the confidentiality of your account credentials.',
                'You must notify us immediately of any unauthorized use of your account.',
                'You are responsible for all activities that occur under your account.',
                'We reserve the right to suspend or terminate accounts that violate these terms.',
              ],
            ),
            
            _buildSection(
              context,
              'Acceptable Use',
              [
                'You agree to use SecureEntry only for lawful purposes and in accordance with these terms.',
                'You may not:',
                '• Attempt to gain unauthorized access to any part of the service',
                '• Use the service to transmit malicious code or harmful content',
                '• Interfere with or disrupt the service or servers',
                '• Create multiple accounts to circumvent restrictions',
                '• Use automated systems to access the service without permission',
                '• Violate any applicable laws or regulations',
              ],
            ),
            
            _buildSection(
              context,
              'Privacy and Data Protection',
              [
                'Your privacy is important to us. Please review our Privacy Policy for information about how we collect, use, and protect your data.',
                'By using our service, you consent to the collection and use of information as described in our Privacy Policy.',
                'We implement appropriate security measures to protect your personal information.',
                'You have the right to access, update, or delete your personal information.',
              ],
            ),
            
            _buildSection(
              context,
              'Intellectual Property',
              [
                'The SecureEntry service and its original content, features, and functionality are owned by us and are protected by international copyright, trademark, and other intellectual property laws.',
                'You may not copy, modify, distribute, sell, or lease any part of our service without our written permission.',
                'You retain ownership of any content you submit to our service.',
                'By submitting content, you grant us a license to use, modify, and display such content.',
              ],
            ),
            
            _buildSection(
              context,
              'Service Availability',
              [
                'We strive to provide continuous service availability, but we do not guarantee uninterrupted access.',
                'We may perform maintenance, updates, or modifications that temporarily affect service availability.',
                'We are not liable for any downtime or service interruptions.',
                'We reserve the right to modify or discontinue features at any time.',
              ],
            ),
            
            _buildSection(
              context,
              'Limitation of Liability',
              [
                'To the maximum extent permitted by law, SecureEntry shall not be liable for any indirect, incidental, special, consequential, or punitive damages.',
                'Our total liability to you for any damages shall not exceed the amount you paid us for the service in the 12 months preceding the claim.',
                'We do not guarantee that the service will be error-free or uninterrupted.',
                'You use the service at your own risk.',
              ],
            ),
            
            _buildSection(
              context,
              'Indemnification',
              [
                'You agree to defend, indemnify, and hold harmless SecureEntry and its officers, directors, employees, and agents from any claims, damages, or expenses arising from your use of the service or violation of these terms.',
                'This includes reasonable attorneys\' fees and costs.',
                'We reserve the right to assume the exclusive defense and control of any matter subject to indemnification.',
              ],
            ),
            
            _buildSection(
              context,
              'Termination',
              [
                'We may terminate or suspend your account immediately, without prior notice, for any reason, including breach of these terms.',
                'You may terminate your account at any time by contacting us or using the account deletion feature.',
                'Upon termination, your right to use the service will cease immediately.',
                'We may retain certain information as required by law or for legitimate business purposes.',
              ],
            ),
            
            _buildSection(
              context,
              'Governing Law',
              [
                'These terms shall be governed by and construed in accordance with the laws of the jurisdiction in which SecureEntry operates.',
                'Any disputes arising from these terms shall be resolved in the courts of competent jurisdiction.',
                'If any provision of these terms is found to be unenforceable, the remaining provisions shall remain in full force and effect.',
              ],
            ),
            
            _buildSection(
              context,
              'Changes to Terms',
              [
                'We reserve the right to modify these terms at any time.',
                'We will notify users of any material changes via email or app notification.',
                'Your continued use of the service after changes constitutes acceptance of the new terms.',
                'If you do not agree to the modified terms, you must stop using the service.',
              ],
            ),
            
            _buildSection(
              context,
              'Contact Information',
              [
                'If you have any questions about these Terms of Service, please contact us:',
                'Email: legal@secureentry.app',
                'Address: SecureEntry Legal Team, 123 Security St, Safe City, SC 12345',
                'Last updated: ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Agreement Notice
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_outlined,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'By using SecureEntry, you agree to be bound by these Terms of Service. Please read them carefully.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<String> content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          ...content.map((text) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                height: 1.5,
              ),
            ),
          )),
        ],
      ),
    );
  }
}
