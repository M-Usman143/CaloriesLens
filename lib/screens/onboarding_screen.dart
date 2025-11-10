import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:calorieslens/providers/user_provider.dart';
import 'package:calorieslens/screens/home_screen.dart';
import 'package:lottie/lottie.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  final _formKey = GlobalKey<FormState>();
  
  int _currentPage = 0;
  final int _totalPages = 6;
  
  // User data
  String _name = '';
  double _height = 170.0; // Default height in cm
  double _weight = 70.0; // Default weight in kg
  String _gender = 'male'; // Default gender
  int _age = 30; // Default age
  String _goal = 'loss'; // Default goal
  double _targetWeight = 65.0; // Default target weight
  double _activityLevel = 1.4; // Default activity level (lightly active)
  
  // Activity level descriptions
  final Map<double, String> _activityLevels = {
    1.2: 'Sedentary (little or no exercise)',
    1.4: 'Lightly active (light exercise 1-3 days/week)',
    1.6: 'Moderately active (moderate exercise 3-5 days/week)',
    1.8: 'Very active (hard exercise 6-7 days/week)',
    1.9: 'Extra active (very hard exercise & physical job)',
  };

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _submitForm();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      
      await userProvider.createUserProfile(
        name: _name,
        height: _height,
        weight: _weight,
        gender: _gender,
        goal: _goal,
        age: _age,
        targetWeight: _targetWeight,
        activityLevel: _activityLevel,
      );
      
      await userProvider.completeOnboarding();
      
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Progress indicator
              LinearProgressIndicator(
                value: (_currentPage + 1) / _totalPages,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
              
              // Page content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (int page) {
                    setState(() {
                      _currentPage = page;
                    });
                  },
                  children: [
                    _buildWelcomePage(),
                    _buildNamePage(),
                    _buildGenderAgePage(),
                    _buildHeightWeightPage(),
                    _buildGoalPage(),
                    _buildActivityLevelPage(),
                  ],
                ),
              ),
              
              // Navigation buttons
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back button (hidden on first page)
                    _currentPage > 0
                        ? TextButton(
                            onPressed: _previousPage,
                            child: const Text('Back'),
                          )
                        : const SizedBox(width: 80),
                    
                    // Next/Submit button
                    ElevatedButton(
                      onPressed: _nextPage,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(120, 45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        _currentPage < _totalPages - 1 ? 'Next' : 'Submit',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Welcome page
  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 200,
            child: Lottie.asset(
              'assets/animations/welcome.json',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Welcome to CaloriesLens!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Let\'s set up your profile to provide personalized nutrition recommendations.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'We\'ll need some basic information about you.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Name page
  Widget _buildNamePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What\'s your name?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We\'ll use this to personalize your experience.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            TextFormField(
              initialValue: _name,
              decoration: InputDecoration(
                labelText: 'Your Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your name';
                }
                return null;
              },
              onChanged: (value) {
                setState(() {
                  _name = value.trim();
                });
              },
              onSaved: (value) {
                _name = value!.trim();
              },
            ),
          ],
        ),
      ),
    );
  }

  // Gender and age page
  Widget _buildGenderAgePage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Gender & Age',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This helps us calculate your calorie needs accurately.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            
            // Gender selection
            Text(
              'Gender',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _gender = 'male';
                      });
                    },
                    child: Card(
                      elevation: _gender == 'male' ? 4 : 1,
                      color: _gender == 'male'
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _gender == 'male'
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.male,
                              size: 48,
                              color: _gender == 'male'
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Male',
                              style: TextStyle(
                                fontWeight: _gender == 'male'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: _gender == 'male'
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _gender = 'female';
                      });
                    },
                    child: Card(
                      elevation: _gender == 'female' ? 4 : 1,
                      color: _gender == 'female'
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _gender == 'female'
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.female,
                              size: 48,
                              color: _gender == 'female'
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Female',
                              style: TextStyle(
                                fontWeight: _gender == 'female'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: _gender == 'female'
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Age input
            Text(
              'Age',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: _age.toString(),
              decoration: InputDecoration(
                labelText: 'Your Age',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.cake),
                suffixText: 'years',
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your age';
                }
                final age = int.tryParse(value);
                if (age == null || age < 12 || age > 120) {
                  return 'Please enter a valid age between 12 and 120';
                }
                return null;
              },
              onSaved: (value) {
                _age = int.parse(value!);
              },
            ),
          ],
        ),
      ),
    );
  }

  // Height and weight page
  Widget _buildHeightWeightPage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Height & Weight',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This helps us calculate your BMI and calorie needs.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            
            // Height slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Height',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${_height.toStringAsFixed(1)} cm',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: _height,
              min: 120,
              max: 220,
              divisions: 100,
              activeColor: Theme.of(context).colorScheme.primary,
              inactiveColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              label: '${_height.toStringAsFixed(1)} cm',
              onChanged: (value) {
                setState(() {
                  _height = value;
                });
              },
            ),
            
            const SizedBox(height: 24),
            
            // Weight slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Current Weight',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${_weight.toStringAsFixed(1)} kg',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: _weight,
              min: 30,
              max: 200,
              divisions: 170,
              activeColor: Theme.of(context).colorScheme.primary,
              inactiveColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              label: '${_weight.toStringAsFixed(1)} kg',
              onChanged: (value) {
                setState(() {
                  _weight = value;
                  // Update target weight based on current weight if it's the first time
                  if (_targetWeight == 65.0) {
                    _targetWeight = _goal == 'loss' ? value - 5 : value + 5;
                  }
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  // Goal page
  Widget _buildGoalPage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'What\'s your goal?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'We\'ll customize your nutrition plan based on your goal.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            
            // Goal selection
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _goal = 'loss';
                        _targetWeight = _weight - 5; // Default target: lose 5kg
                      });
                    },
                    child: Card(
                      elevation: _goal == 'loss' ? 4 : 1,
                      color: _goal == 'loss'
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _goal == 'loss'
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.trending_down,
                              size: 48,
                              color: _goal == 'loss'
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Lose Weight',
                              style: TextStyle(
                                fontWeight: _goal == 'loss'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: _goal == 'loss'
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _goal = 'gain';
                        _targetWeight = _weight + 5; // Default target: gain 5kg
                      });
                    },
                    child: Card(
                      elevation: _goal == 'gain' ? 4 : 1,
                      color: _goal == 'gain'
                          ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                          : null,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _goal == 'gain'
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.trending_up,
                              size: 48,
                              color: _goal == 'gain'
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Gain Weight',
                              style: TextStyle(
                                fontWeight: _goal == 'gain'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: _goal == 'gain'
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Target weight slider
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Target Weight',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  '${_targetWeight.toStringAsFixed(1)} kg',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            Slider(
              value: _targetWeight,
              min: 30,
              max: 200,
              divisions: 170,
              activeColor: Theme.of(context).colorScheme.primary,
              inactiveColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              label: '${_targetWeight.toStringAsFixed(1)} kg',
              onChanged: (value) {
                setState(() {
                  _targetWeight = value;
                });
              },
            ),
            
            // Display weight difference
            Center(
              child: Text(
                _goal == 'loss'
                    ? 'You want to lose ${(_weight - _targetWeight).toStringAsFixed(1)} kg'
                    : 'You want to gain ${(_targetWeight - _weight).toStringAsFixed(1)} kg',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _goal == 'loss'
                      ? Colors.red[700]
                      : Colors.green[700],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Activity level page
  Widget _buildActivityLevelPage() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Activity Level',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'This helps us calculate your daily calorie needs.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            
            // Activity level selection
            ...List.generate(_activityLevels.length, (index) {
              final level = _activityLevels.keys.elementAt(index);
              final description = _activityLevels[level]!;
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _activityLevel = level;
                    });
                  },
                  child: Card(
                    elevation: _activityLevel == level ? 4 : 1,
                    color: _activityLevel == level
                        ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                        : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: _activityLevel == level
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Radio<double>(
                            value: level,
                            groupValue: _activityLevel,
                            activeColor: Theme.of(context).colorScheme.primary,
                            onChanged: (value) {
                              setState(() {
                                _activityLevel = value!;
                              });
                            },
                          ),
                          Expanded(
                            child: Text(
                              description,
                              style: TextStyle(
                                fontWeight: _activityLevel == level
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: _activityLevel == level
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
} 