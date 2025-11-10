import 'package:flutter/material.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms and Conditions'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terms and Conditions',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Effective Date: ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[600],
                ),
              ),
              Text(
                'App Name: CaloriesLens',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              const _TermsAndConditionsContent(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermsAndConditionsContent extends StatelessWidget {
  const _TermsAndConditionsContent();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final primaryColor = Theme.of(context).colorScheme.primary;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Please read these Terms and Conditions ("Terms") carefully before using the AI Calorie & Nutrition Analyzer app. By using this app, you agree to these Terms which create a binding legal agreement.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '1. Acceptance of Terms',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'By downloading, installing, or using the app, you acknowledge that you have read, understood, and agree to be bound by these Terms. If you do not agree to these Terms, please do not use the app.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '2. App Usage',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'The AI Calorie & Nutrition Analyzer app is designed to provide an estimation of calorie content and nutritional information based on images of food items. The app requires you to provide certain personal information for personalized nutrition analysis.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '3. User Responsibilities',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'You agree to:',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        _buildBulletPoint(context, 'Provide accurate information about yourself'),
        _buildBulletPoint(context, 'Use the app responsibly and not for any illegal purposes'),
        _buildBulletPoint(context, 'Not attempt to reverse engineer or modify the app'),
        _buildBulletPoint(context, 'Not use the app as a substitute for professional medical or dietary advice'),
        const SizedBox(height: 24),
        
        Text(
          '4. AI Analysis Disclaimer',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You acknowledge and agree that:',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              _buildBulletPoint(context, 'The analysis provided by the app is an estimation only and not guaranteed to be 100% accurate', isHighlighted: true),
              _buildBulletPoint(context, 'Results may vary based on image quality, lighting, and the complexity of food items', isHighlighted: true),
              _buildBulletPoint(context, 'The app should not be used as a sole source for dietary decisions or medical purposes', isHighlighted: true),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        Text(
          '5. Third-Party Services',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'The app uses the Google Gemini API for AI analysis. Your use of this app is also subject to Google\'s applicable policies.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade300),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Advertising - Google AdMob',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'The app includes advertisements provided by Google AdMob. By using the app, you agree to:',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              _buildBulletPoint(context, 'The collection and use of data by Google AdMob for advertisement purposes'),
              _buildBulletPoint(context, 'The display of personalized advertisements based on your device information and usage patterns'),
              _buildBulletPoint(context, 'Google\'s advertising policies and terms of service'),
              const SizedBox(height: 8),
              Text(
                'For more information about Google AdMob\'s policies, please visit:',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'https://policies.google.com/technologies/ads',
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        Text(
          '6. Intellectual Property',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'All content in the app, including but not limited to text, graphics, logos, icons, and software, is the property of the app owner and is protected by copyright and other intellectual property laws.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '7. Privacy Policy',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Your use of the app is also governed by our Privacy Policy, which is incorporated into these Terms by reference. Please review our Privacy Policy to understand how we handle your information.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '8. Limitation of Liability',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'To the maximum extent permitted by law, we shall not be liable for any indirect, incidental, special, consequential, or punitive damages resulting from your use or inability to use the app, including but not limited to loss of data, profits, or health consequences from dietary decisions made based on the app\'s analysis.',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        Text(
          '9. Changes to Terms',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'We reserve the right to modify these Terms at any time. Changes will be effective immediately upon posting. Your continued use of the app after any changes indicates your acceptance of the modified Terms.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '10. Governing Law',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'These Terms shall be governed by and construed in accordance with the laws of the jurisdiction in which the app owner operates, without regard to its conflict of law provisions.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          'Contact Us',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'If you have any questions about these Terms, please contact us at:',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Email: terms@calorieslens.com',
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
  
  Widget _buildBulletPoint(BuildContext context, String text, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', 
            style: isHighlighted 
              ? TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                )
              : Theme.of(context).textTheme.bodyMedium,
          ),
          Expanded(
            child: Text(
              text, 
              style: isHighlighted 
                ? TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  )
                : Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
} 