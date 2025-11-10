import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:calorieslens/providers/user_provider.dart';
import 'package:calorieslens/providers/theme_provider.dart';
import 'package:calorieslens/models/user_profile.dart';
import 'package:calorieslens/screens/privacy_policy_screen.dart';
import 'package:calorieslens/screens/terms_of_service_screen.dart';
import 'package:calorieslens/widgets/banner_ad_widget.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:calorieslens/models/weight_entry.dart';
import 'package:calorieslens/screens/weight_goal_screen.dart';
import 'package:calorieslens/widgets/status_bar_manager.dart';
import 'package:flutter/services.dart';

class ProfileDashboardScreen extends StatefulWidget {
  const ProfileDashboardScreen({super.key});

  @override
  State<ProfileDashboardScreen> createState() => _ProfileDashboardScreenState();
}

class _ProfileDashboardScreenState extends State<ProfileDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final userProfile = userProvider.userProfile;
    
    if (userProfile == null) {
      return const Center(
        child: Text('No profile data available. Please complete onboarding.'),
      );
    }
    
    // Force black status bar icons in light mode for this screen
    final isDarkMode = Provider.of<ThemeProvider>(context).isDarkMode;
    SystemChrome.setSystemUIOverlayStyle(
      isDarkMode
          ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
          : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent)
    );
    
    return StatusBarManager(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Your Profile'),
          bottom: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Overview'),
              Tab(text: 'Stats'),
              Tab(text: 'Tips'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildOverviewTab(userProfile),
            _buildStatsTab(userProfile),
            _buildTipsTab(userProfile, userProvider),
          ],
        ),
      ),
    );
  }
  
  Widget _buildOverviewTab(UserProfile userProfile) {
    // Ensure we have a valid name to display
    final String displayName = userProfile.name.trim().isNotEmpty ? userProfile.name.trim() : "User";
    // Get the first letter of the first name for the avatar
    final String firstLetter = displayName.split(' ')[0][0].toUpperCase();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                        child: Text(
                          firstLetter,
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${userProfile.age} years old • ${userProfile.gender.capitalize()}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Goal: ${userProfile.goal.capitalize()} weight',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: userProfile.goal.toLowerCase() == 'loss'
                                    ? Colors.red[700]
                                    : Colors.green[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoColumn('Height', '${userProfile.height.toStringAsFixed(1)} cm'),
                      _buildInfoColumn('Weight', '${userProfile.weight.toStringAsFixed(1)} kg'),
                      _buildInfoColumn('BMI', userProfile.calculateBMI().toStringAsFixed(1)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      'BMI Category: ${userProfile.getBMICategory()}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getBMICategoryColor(userProfile.getBMICategory()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Calorie summary card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Calorie Summary',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildCalorieRow(
                    'Basal Metabolic Rate (BMR)',
                    '${userProfile.calculateBMR().toStringAsFixed(0)} cal',
                    'Calories your body needs at complete rest',
                  ),
                  const Divider(height: 24),
                  _buildCalorieRow(
                    'Daily Calorie Needs',
                    '${userProfile.calculateDailyCalories().toStringAsFixed(0)} cal',
                    'Calories needed to maintain current weight',
                  ),
                  const Divider(height: 24),
                  _buildCalorieRow(
                    'Target Daily Calories',
                    '${userProfile.calculateTargetCalories().toStringAsFixed(0)} cal',
                    userProfile.goal.toLowerCase() == 'loss'
                        ? 'Calorie target for weight loss'
                        : 'Calorie target for weight gain',
                    isHighlighted: true,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Weight goal card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Weight Goal',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Consumer<UserProvider>(
                        builder: (context, userProvider, _) {
                          final weightGoal = userProvider.weightGoal;
                          return Icon(
                            weightGoal != null ? Icons.check_circle : Icons.add_circle_outline,
                            color: weightGoal != null ? Colors.green : Colors.grey,
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWeightColumn(
                        'Current',
                        '${userProfile.weight.toStringAsFixed(1)} kg',
                        Colors.blue,
                      ),
                      Icon(
                        Icons.arrow_forward,
                        color: Colors.grey[400],
                      ),
                      _buildWeightColumn(
                        'Target',
                        '${userProfile.targetWeight.toStringAsFixed(1)} kg',
                        userProfile.goal.toLowerCase() == 'loss'
                            ? Colors.red[700]!
                            : Colors.green[700]!,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: _calculateWeightProgressPercentage(userProfile),
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      userProfile.goal.toLowerCase() == 'loss'
                          ? Colors.red[700]!
                          : Colors.green[700]!,
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      userProfile.goal.toLowerCase() == 'loss'
                          ? 'You want to lose ${(userProfile.weight - userProfile.targetWeight).toStringAsFixed(1)} kg'
                          : 'You want to gain ${(userProfile.targetWeight - userProfile.weight).toStringAsFixed(1)} kg',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: userProfile.goal.toLowerCase() == 'loss'
                            ? Colors.red[700]
                            : Colors.green[700],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Estimated time: ${_calculateEstimatedTime(userProfile)} weeks',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  Consumer<UserProvider>(
                    builder: (context, userProvider, _) {
                      final weightGoal = userProvider.weightGoal;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (weightGoal != null) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: _buildGoalProgressIndicator(weightGoal, userProfile),
                            ),
                          ],
                          Center(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(builder: (context) => const WeightGoalScreen()),
                                );
                              },
                              icon: Icon(weightGoal != null ? Icons.edit : Icons.add),
                              label: Text(weightGoal != null ? 'Manage Goal' : 'Set Goal'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: userProfile.goal.toLowerCase() == 'loss'
                                    ? Colors.red
                                    : Colors.blue,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatsTab(UserProfile userProfile) {
    final macros = userProfile.getRecommendedMacros();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Macronutrient distribution card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recommended Macronutrients',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Based on your ${userProfile.goal.toLowerCase()} goal',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 200,
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            value: macros['protein']!,
                            title: 'Protein',
                            color: Colors.red[400],
                            radius: 80,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          PieChartSectionData(
                            value: macros['carbs']!,
                            title: 'Carbs',
                            color: Colors.blue[400],
                            radius: 80,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          PieChartSectionData(
                            value: macros['fat']!,
                            title: 'Fat',
                            color: Colors.amber[400],
                            radius: 80,
                            titleStyle: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                        sectionsSpace: 2,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildMacroLegend('Protein', macros['protein']!.toStringAsFixed(0), Colors.red[400]!),
                      _buildMacroLegend('Carbs', macros['carbs']!.toStringAsFixed(0), Colors.blue[400]!),
                      _buildMacroLegend('Fat', macros['fat']!.toStringAsFixed(0), Colors.amber[400]!),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Calorie breakdown card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Calorie Breakdown',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildCalorieBreakdownRow(
                    'Protein',
                    '${(macros['protein']! * 4).toStringAsFixed(0)} cal',
                    macros['protein']! * 4 / userProfile.calculateTargetCalories(),
                    Colors.red[400]!,
                  ),
                  const SizedBox(height: 16),
                  _buildCalorieBreakdownRow(
                    'Carbohydrates',
                    '${(macros['carbs']! * 4).toStringAsFixed(0)} cal',
                    macros['carbs']! * 4 / userProfile.calculateTargetCalories(),
                    Colors.blue[400]!,
                  ),
                  const SizedBox(height: 16),
                  _buildCalorieBreakdownRow(
                    'Fat',
                    '${(macros['fat']! * 9).toStringAsFixed(0)} cal',
                    macros['fat']! * 9 / userProfile.calculateTargetCalories(),
                    Colors.amber[400]!,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Activity level card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Activity Level',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        _getActivityIcon(userProfile.activityLevel),
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getActivityLevelName(userProfile.activityLevel),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getActivityLevelDescription(userProfile.activityLevel),
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: (userProfile.activityLevel - 1.2) / 0.7, // 1.2 to 1.9 range
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTipsTab(UserProfile userProfile, UserProvider userProvider) {
    final tips = userProvider.getTipsBasedOnGoal();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Ad at the top of the tips section
          const BannerAdWidget(
            size: AdSize.largeBanner,
            padding: 16.0,
          ),
          
          Text(
            userProfile.goal.toLowerCase() == 'loss'
                ? 'Weight Loss Tips'
                : 'Weight Gain Tips',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Personalized recommendations based on your profile',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          
          // Tips list
          ...List.generate(tips.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              tips[index]['title']!,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        tips[index]['description']!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          
          const SizedBox(height: 16),
          
          // Additional advice card
          Card(
            elevation: 4,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Pro Tip',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    userProfile.goal.toLowerCase() == 'loss'
                        ? 'Take photos of your meals with our app to track calories and stay accountable to your weight loss goals.'
                        : 'Take photos of your meals with our app to ensure you\'re getting enough calories and nutrients for your weight gain goals.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          
          // Add a section for app info and legal
          const SizedBox(height: 24),
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'App Information',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfoLink(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrivacyPolicyScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                  _buildInfoLink(
                    icon: Icons.gavel_outlined,
                    title: 'Terms of Service',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TermsOfServiceScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(),
                  _buildInfoLink(
                    icon: Icons.info_outline,
                    title: 'About CaloriesLens',
                    subtitle: 'Version 6',
                    onTap: () {
                      // Show about dialog or navigate to about screen
                      showAboutDialog(
                        context: context,
                        applicationName: 'CaloriesLens',
                        applicationVersion: '6.0.0',
                        applicationIcon: Image.asset(
                          'assets/images/calories.png',
                          width: 48,
                          height: 48,
                        ),
                        applicationLegalese: '© 2023-${DateTime.now().year} CaloriesLens Team. All rights reserved.',
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoColumn(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
  
  Widget _buildCalorieRow(String title, String value, String description, {bool isHighlighted = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
                  color: isHighlighted ? Theme.of(context).colorScheme.primary : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 1,
          child: Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: isHighlighted ? Theme.of(context).colorScheme.primary : null,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
  
  Widget _buildWeightColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: color,
          ),
        ),
      ],
    );
  }
  
  Widget _buildMacroLegend(String name, String grams, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$grams g',
          style: TextStyle(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
  
  Widget _buildCalorieBreakdownRow(String label, String value, double percentage, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(color),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 4),
        Text(
          '${(percentage * 100).toStringAsFixed(0)}%',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
  
  Color _getBMICategoryColor(String category) {
    switch (category) {
      case 'Underweight':
        return Colors.blue[700]!;
      case 'Normal':
        return Colors.green[700]!;
      case 'Overweight':
        return Colors.orange[700]!;
      case 'Obese':
        return Colors.red[700]!;
      default:
        return Colors.grey[700]!;
    }
  }
  
  double _calculateWeightProgressPercentage(UserProfile userProfile) {
    if (userProfile.goal.toLowerCase() == 'loss') {
      // For weight loss
      if (userProfile.weight <= userProfile.targetWeight) {
        return 1.0; // Goal achieved
      }
      // Calculate how far along they are
      double totalToLose = userProfile.weight - userProfile.targetWeight;
      double currentProgress = userProfile.weight - userProfile.targetWeight;
      return 1.0 - (currentProgress / totalToLose);
    } else {
      // For weight gain
      if (userProfile.weight >= userProfile.targetWeight) {
        return 1.0; // Goal achieved
      }
      // Calculate how far along they are
      double totalToGain = userProfile.targetWeight - userProfile.weight;
      double currentProgress = userProfile.weight - userProfile.targetWeight;
      return (currentProgress + totalToGain) / totalToGain;
    }
  }
  
  String _calculateEstimatedTime(UserProfile userProfile) {
    // Assuming healthy weight change is about 0.5-1 kg per week
    double weightDifference = (userProfile.goal.toLowerCase() == 'loss')
        ? userProfile.weight - userProfile.targetWeight
        : userProfile.targetWeight - userProfile.weight;
    
    // Calculate weeks (assuming 0.5 kg per week)
    double weeks = weightDifference / 0.5;
    
    // Round to nearest whole number
    return weeks.round().toString();
  }
  
  IconData _getActivityIcon(double activityLevel) {
    if (activityLevel <= 1.2) {
      return Icons.weekend; // Sedentary
    } else if (activityLevel <= 1.4) {
      return Icons.directions_walk; // Lightly active
    } else if (activityLevel <= 1.6) {
      return Icons.directions_run; // Moderately active
    } else if (activityLevel <= 1.8) {
      return Icons.fitness_center; // Very active
    } else {
      return Icons.sports; // Extra active
    }
  }
  
  String _getActivityLevelName(double activityLevel) {
    if (activityLevel <= 1.2) {
      return 'Sedentary';
    } else if (activityLevel <= 1.4) {
      return 'Lightly Active';
    } else if (activityLevel <= 1.6) {
      return 'Moderately Active';
    } else if (activityLevel <= 1.8) {
      return 'Very Active';
    } else {
      return 'Extra Active';
    }
  }
  
  String _getActivityLevelDescription(double activityLevel) {
    if (activityLevel <= 1.2) {
      return 'Little or no exercise, desk job';
    } else if (activityLevel <= 1.4) {
      return 'Light exercise 1-3 days/week';
    } else if (activityLevel <= 1.6) {
      return 'Moderate exercise 3-5 days/week';
    } else if (activityLevel <= 1.8) {
      return 'Hard exercise 6-7 days/week';
    } else {
      return 'Very hard exercise & physical job';
    }
  }
  
  Widget _buildGoalProgressIndicator(WeightGoal weightGoal, UserProfile userProfile) {
    final progress = weightGoal.calculateProgress();
    final isLoss = userProfile.goal.toLowerCase() == 'loss';
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isLoss ? Colors.red : Colors.blue,
                  ),
                  minHeight: 10,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('${(progress * 100).toStringAsFixed(0)}%'),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          weightGoal.isOnTrack()
              ? 'On track with your goal'
              : 'Working towards your goal',
          style: TextStyle(
            fontSize: 12,
            color: weightGoal.isOnTrack() ? Colors.green : Colors.orange,
          ),
        ),
      ],
    );
  }
  
  Widget _buildInfoLink({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}

// Extension to capitalize first letter of a string
extension StringExtension on String {
  String capitalize() {
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
} 