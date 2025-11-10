import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Privacy Policy',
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
              const _PrivacyPolicyContent(),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacyPolicyContent extends StatelessWidget {
  const _PrivacyPolicyContent();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final primaryColor = Theme.of(context).colorScheme.primary;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your privacy is important to us. This Privacy Policy explains how we handle your information in the AI Calorie & Nutrition Analyzer app. By using this app, you agree to this policy.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '1. Information We Collect',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'We collect the following data from you to help analyze food nutrition:',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        _buildBulletPoint(context, 'Name'),
        _buildBulletPoint(context, 'Age'),
        _buildBulletPoint(context, 'Weight'),
        _buildBulletPoint(context, 'Fitness Goal (e.g., gain/lose weight)'),
        _buildBulletPoint(context, 'Food images (via gallery or camera)'),
        const SizedBox(height: 24),
        
        Text(
          '2. How We Use Your Information',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'All the information you provide is used solely for the purpose of:',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        _buildBulletPoint(context, 'Personalizing your nutrition analysis'),
        _buildBulletPoint(context, 'Displaying calorie and nutrient insights'),
        _buildBulletPoint(context, 'Creating charts and progress visuals based on your inputs'),
        const SizedBox(height: 24),
        
        Text(
          '3. Data Storage and Security',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'We do not store any of your data on any external servers, cloud platforms, or databases.',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'All data is stored locally on your own mobile device using Shared Preferences. This means:',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              _buildBulletPoint(context, 'Your personal details and images never leave your device.', isHighlighted: true),
              _buildBulletPoint(context, 'The developer does not collect, track, or share any user data.', isHighlighted: true),
            ],
          ),
        ),
        const SizedBox(height: 24),
        
        Text(
          '4. Advertising',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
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
                'We use Google AdMob to show advertisements in the app. AdMob may collect certain data from your device such as advertising ID, device information, location (if permission is granted), and app usage for ad personalization and analytics.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Please note that we do not have access to or control over the information collected by AdMob. This data is managed under Google\'s Privacy Policy.',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'For more details, please visit:',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'https://policies.google.com/privacy',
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
          '5. AI-Powered Analysis Disclaimer',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Our app uses Google Gemini AI API to analyze food content from images. While we strive for accuracy, results may vary due to:',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        _buildBulletPoint(context, 'Image quality issues'),
        _buildBulletPoint(context, 'Low lighting or unclear food visibility'),
        _buildBulletPoint(context, 'Mixed or complex food items'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber),
          ),
          child: Text(
            'We do not guarantee 100% accuracy of results, and this information should not replace professional dietary advice.',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        Text(
          '6. Children\'s Privacy',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'This app is not intended for use by individuals under the age of 13. We do not knowingly collect data from children.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '7. Permissions Required',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'The app asks for:',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        _buildBulletPoint(context, 'Camera Access (to take pictures of food)'),
        _buildBulletPoint(context, 'Gallery Access (to select existing food images)'),
        const SizedBox(height: 8),
        Text(
          'These permissions are used strictly for the app\'s features and not for any external data collection.',
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: primaryColor,
          ),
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