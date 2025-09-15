import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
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
              'Information We Collect',
              [
                'We collect information you provide directly to us, such as when you create an account, use our services, or contact us for support.',
                'Account Information: Email address, password (encrypted), and profile information.',
                'Usage Information: Information about how you use our app, including authentication logs and device information.',
                'Device Information: Device type, operating system, and unique device identifiers.',
              ],
            ),
            
            _buildSection(
              context,
              'How We Use Your Information',
              [
                'To provide, maintain, and improve our authentication services.',
                'To verify your identity and secure your account.',
                'To send you important updates about your account and our services.',
                'To respond to your inquiries and provide customer support.',
                'To detect, prevent, and address technical issues and security threats.',
              ],
            ),
            
            _buildSection(
              context,
              'Information Sharing',
              [
                'We do not sell, trade, or otherwise transfer your personal information to third parties.',
                'We may share your information only in the following circumstances:',
                '• With your explicit consent',
                '• To comply with legal obligations',
                '• To protect our rights and prevent fraud',
                '• With service providers who assist us in operating our app (under strict confidentiality agreements)',
              ],
            ),
            
            _buildSection(
              context,
              'Data Security',
              [
                'We implement appropriate security measures to protect your personal information.',
                'Your password is encrypted and never stored in plain text.',
                'We use industry-standard encryption for data transmission.',
                'Access to your personal information is restricted to authorized personnel only.',
                'We regularly review our security practices and update them as needed.',
              ],
            ),
            
            _buildSection(
              context,
              'Data Retention',
              [
                'We retain your account information for as long as your account is active.',
                'Authentication logs are retained for security purposes for a limited period.',
                'You can request deletion of your account and associated data at any time.',
                'Some information may be retained longer if required by law or for legitimate business purposes.',
              ],
            ),
            
            _buildSection(
              context,
              'Your Rights',
              [
                'Access: You can view and update your account information.',
                'Deletion: You can delete your account and request data deletion.',
                'Portability: You can export your account data.',
                'Correction: You can correct inaccurate information.',
                'Opt-out: You can opt out of non-essential communications.',
              ],
            ),
            
            _buildSection(
              context,
              'Cookies and Tracking',
              [
                'We use minimal cookies and tracking technologies necessary for app functionality.',
                'We do not use cookies for advertising or third-party tracking.',
                'You can control cookie settings through your device preferences.',
              ],
            ),
            
            _buildSection(
              context,
              'Children\'s Privacy',
              [
                'Our app is not intended for children under 13 years of age.',
                'We do not knowingly collect personal information from children under 13.',
                'If we become aware that we have collected information from a child under 13, we will delete it immediately.',
              ],
            ),
            
            _buildSection(
              context,
              'Changes to This Policy',
              [
                'We may update this Privacy Policy from time to time.',
                'We will notify you of any material changes via email or app notification.',
                'Your continued use of our app after changes constitutes acceptance of the updated policy.',
                'We encourage you to review this policy periodically.',
              ],
            ),
            
            _buildSection(
              context,
              'Contact Us',
              [
                'If you have any questions about this Privacy Policy, please contact us:',
                'Email: privacy@secureentry.app',
                'Address: SecureEntry Privacy Team, 123 Security St, Safe City, SC 12345',
                'Last updated: ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Agreement Checkbox
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'By using SecureEntry, you acknowledge that you have read and understood this Privacy Policy.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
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
