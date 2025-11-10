import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerPrivacyChecker {
  static const String _privacyAcceptedKey = 'privacy_policy_accepted';

  // Check if user has already accepted the privacy policy
  static Future<bool> hasAcceptedPrivacy() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_privacyAcceptedKey) ?? false;
  }

  // Mark privacy policy as accepted
  static Future<void> markPrivacyAsAccepted() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_privacyAcceptedKey, true);
  }

  // Show privacy policy dialog
  static Future<void> showPrivacyDialog(BuildContext context) async {
    bool hasAccepted = await hasAcceptedPrivacy();

    if (context.mounted) { // ADD THIS CHECK
      // If user has already accepted, don't show the dialog
      if (hasAccepted) {
        return;
      }

      // Show the dialog and prevent dismissing by tapping outside
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) => _PrivacyPolicyDialog(),
      );
    }
  }
}

class _PrivacyPolicyDialog extends StatefulWidget {
  @override
  _PrivacyPolicyDialogState createState() => _PrivacyPolicyDialogState();
}

class _PrivacyPolicyDialogState extends State<_PrivacyPolicyDialog> {
  bool _showTerms = false;
  bool _acceptedPolicy = false;

  @override
  Widget build(BuildContext context) {
    return PopScope( // ✅ REPLACED WillPopScope with PopScope
      canPop: false, // ✅ REPLACED onWillPop with canPop
      child: AlertDialog(
        titlePadding: EdgeInsets.all(16),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        title: Text(
          _showTerms ? 'Terms of Service' : 'Privacy Policy',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_showTerms) _buildPrivacyPolicy(),
                if (_showTerms) _buildTermsOfService(),

                SizedBox(height: 16),

                if (_showTerms) _buildAcceptanceCheckbox(),

                SizedBox(height: 24),
              ],
            ),
          ),
        ),
        actions: [
          if (!_showTerms)
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _showTerms = true;
                });
              },
              child: Text('Next'),
            ),
          if (_showTerms)
            ElevatedButton(
              onPressed: _acceptedPolicy ? () async {
                await CustomerPrivacyChecker.markPrivacyAsAccepted();
                if (context.mounted) Navigator.of(context).pop();
              } : null,
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: _acceptedPolicy
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey,
              ),
              child: Text('Close'),
            ),
        ],
      ),
    );
  }

  Widget _buildPrivacyPolicy() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Privacy Policy',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Effective Date: ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            fontSize: 12,
          ),
        ),
        Text(
          'App Name: CaloriesLens',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            fontSize: 12,
          ),
        ),
        SizedBox(height: 16),
        Text(
          'Your privacy is important to us. This Privacy Policy explains how we handle your information in the AI Calorie & Nutrition Analyzer app. By using this app, you agree to this policy.',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 16),
        Text(
          '1. INFORMATION WE COLLECT',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'We collect the following data from you to help analyze food nutrition:',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• Name'),
              Text('• Age'),
              Text('• Weight'),
              Text('• Fitness Goal (e.g., gain/lose weight)'),
              Text('• Food images (via gallery or camera)'),
            ],
          ),
        ),
        SizedBox(height: 16),
        Text(
          '2. HOW WE USE YOUR INFORMATION',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'All the information you provide is used solely for the purpose of:',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• Personalizing your nutrition analysis'),
              Text('• Displaying calorie and nutrient insights'),
              Text('• Creating charts and progress visuals based on your inputs'),
            ],
          ),
        ),
        SizedBox(height: 16),
        Text(
          '3. DATA STORAGE AND SECURITY',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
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
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: primaryColor,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'All data is stored locally on your own mobile device using Shared Preferences. This means:',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 4),
              Text('• Your personal details and images never leave your device.',
                style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 14),
              ),
              Text('• The developer does not collect, track, or share any user data.',
                style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 14),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        Text(
          '4. ADVERTISING',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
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
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 8),
              Text(
                'Please note that we do not have access to or control over the information collected by AdMob. This data is managed under Google\'s Privacy Policy.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'For more details, please visit: https://policies.google.com/privacy',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        Text(
          '5. AI-POWERED ANALYSIS DISCLAIMER',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Our app uses Google Gemini AI API to analyze food content from images. While we strive for accuracy, results may vary due to:',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• Image quality issues'),
              Text('• Low lighting or unclear food visibility'),
              Text('• Mixed or complex food items'),
            ],
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber),
          ),
          child: Text(
            'We do not guarantee 100% accuracy of results, and this information should not replace professional dietary advice.',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        SizedBox(height: 16),
        Text(
          '6. CHILDREN\'S PRIVACY',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'This app is not intended for use by individuals under the age of 13. We do not knowingly collect data from children.',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 16),
        Text(
          '7. PERMISSIONS REQUIRED',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'The app asks for:',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• Camera Access (to take pictures of food)'),
              Text('• Gallery Access (to select existing food images)'),
            ],
          ),
        ),
        SizedBox(height: 8),
        Text(
          'These permissions are used strictly for the app\'s features and not for any external data collection.',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildTermsOfService() {
    final primaryColor = Theme.of(context).colorScheme.primary;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Terms of Service',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Effective Date: ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            fontSize: 12,
          ),
        ),
        Text(
          'App Name: CaloriesLens',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            fontSize: 12,
          ),
        ),
        SizedBox(height: 16),
        Text(
          'These Terms of Service govern your use of the AI Calorie & Nutrition Analyzer app. By using this app, you agree to these terms.',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 16),
        Text(
          '1. APP PURPOSE',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'This app is designed to provide AI-based calorie and nutrient estimation from food images provided by the user. It is intended for informational purposes only and not to be used for medical or nutritional advice.',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        SizedBox(height: 16),
        Text(
          '2. USER RESPONSIBILITY',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• You are responsible for the accuracy of the information you enter (age, weight, fitness goal).'),
              Text('• You are responsible for the quality of food images uploaded.'),
            ],
          ),
        ),
        SizedBox(height: 16),
        Text(
          '3. AI LIMITATIONS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Our AI model (Gemini API) may not always produce perfect results due to:',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('• Poor image quality'),
              Text('• Ambiguous or complex food items'),
              Text('• External environmental factors'),
            ],
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.amber.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.amber),
          ),
          child: Text(
            'We are not responsible for any misinterpretation of data or fitness outcomes based on the analysis.',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        SizedBox(height: 16),
        Text(
          '4. DATA USAGE',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            'We do not collect, store, or sell any user data. All data remains on your device only. We follow Google Play policies strictly.',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: primaryColor,
              fontSize: 14,
            ),
          ),
        ),
        SizedBox(height: 16),
        Text(
          '5. ADVERTISING',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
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
                'The app includes advertisements provided by Google AdMob. By using the app, you agree to:',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• The collection and use of data by Google AdMob for advertisement purposes'),
                    Text('• The display of personalized advertisements based on your device information'),
                    Text('• Google\'s advertising policies and terms of service'),
                  ],
                ),
              ),
              SizedBox(height: 8),
              Text(
                'For more information about Google AdMob\'s policies, please visit: https://policies.google.com/technologies/ads',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 16),
        Text(
          '6. CHANGES AND UPDATES',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'We reserve the right to update this app or its features without prior notice. Terms and policies may change; users are encouraged to review them regularly.',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
        SizedBox(height: 16),
        Text(
          '7. TERMINATION',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'We reserve the right to discontinue or suspend your access to the app if it is misused or abused.',
          style: TextStyle(
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildAcceptanceCheckbox() {
    return Row(
      children: [
        Checkbox(
          value: _acceptedPolicy,
          onChanged: (bool? value) {
            setState(() {
              _acceptedPolicy = value ?? false;
            });
          },
        ),
        Expanded(
          child: Text(
            'I accept all policies and terms of service',
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
} 