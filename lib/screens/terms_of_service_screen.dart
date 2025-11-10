import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terms of Service',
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
                'App Name: AI Calorie & Nutrition Analyzer',
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 24),
              const _TermsOfServiceContent(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermsOfServiceContent extends StatelessWidget {
  const _TermsOfServiceContent();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final primaryColor = Theme.of(context).colorScheme.primary;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'These Terms of Service govern your use of the AI Calorie & Nutrition Analyzer app. By using this app, you agree to these terms.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '1. App Purpose',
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
            'This app is designed to provide AI-based calorie and nutrient estimation from food images provided by the user. It is intended for informational purposes only and not to be used for medical or nutritional advice.',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        Text(
          '2. User Responsibility',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        _buildBulletPoint(
          context, 
          'You are responsible for the accuracy of the information you enter (age, weight, fitness goal).'
        ),
        _buildBulletPoint(
          context, 
          'You are responsible for the quality of food images uploaded.'
        ),
        const SizedBox(height: 24),
        
        Text(
          '3. AI Limitations',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Our AI model (Gemini API) may not always produce perfect results due to:',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        _buildBulletPoint(context, 'Poor image quality'),
        _buildBulletPoint(context, 'Ambiguous or complex food items'),
        _buildBulletPoint(context, 'External environmental factors'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber),
          ),
          child: Text(
            'We are not responsible for any misinterpretation of data or fitness outcomes based on the analysis.',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        Text(
          '4. Data Usage',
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
            'We do not collect, store, or sell any user data. All data remains on your device only. We follow Google Play policies strictly.',
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        Text(
          '5. Changes and Updates',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'We reserve the right to update this app or its features without prior notice. Terms and policies may change; users are encouraged to review them regularly.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
        Text(
          '6. Termination',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'We reserve the right to discontinue or suspend your access to the app if it is misused or abused.',
          style: textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        
      ],
    );
  }
  
  Widget _buildBulletPoint(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: Theme.of(context).textTheme.bodyMedium),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
} 