import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:calorieslens/models/user_profile.dart';
import 'package:calorieslens/models/weight_entry.dart';

class UserProvider with ChangeNotifier {
  UserProfile? _userProfile;
  bool _hasCompletedOnboarding = false;
  WeightGoal? _weightGoal;
  
  UserProfile? get userProfile => _userProfile;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  bool get isProfileComplete => _userProfile != null;
  WeightGoal? get weightGoal => _weightGoal;

  // Initialize the provider by loading data from SharedPreferences
  Future<void> initialize() async {
    await _loadUserProfile();
    await _loadOnboardingStatus();
    await _loadWeightGoal();
  }

  // Load user profile from SharedPreferences
  Future<void> _loadUserProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userProfileJson = prefs.getString('user_profile');
      
      if (userProfileJson != null) {
        final Map<String, dynamic> userMap = json.decode(userProfileJson);
        _userProfile = UserProfile.fromJson(userMap);
        debugPrint('Loaded user profile: ${_userProfile?.name}');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  // Load onboarding status from SharedPreferences
  Future<void> _loadOnboardingStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasCompletedOnboarding = prefs.getBool('has_completed_onboarding') ?? false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading onboarding status: $e');
    }
  }

  // Load weight goal from SharedPreferences
  Future<void> _loadWeightGoal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final weightGoalJson = prefs.getString('weight_goal');
      
      if (weightGoalJson != null) {
        final Map<String, dynamic> goalMap = json.decode(weightGoalJson);
        _weightGoal = WeightGoal.fromJson(goalMap);
        debugPrint('Loaded weight goal: target ${_weightGoal?.targetWeight} kg');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading weight goal: $e');
    }
  }

  // Save user profile to SharedPreferences
  Future<void> _saveUserProfile() async {
    try {
      if (_userProfile != null) {
        final prefs = await SharedPreferences.getInstance();
        final userProfileJson = json.encode(_userProfile!.toJson());
        await prefs.setString('user_profile', userProfileJson);
        debugPrint('Saved user profile: ${_userProfile?.name}');
      }
    } catch (e) {
      debugPrint('Error saving user profile: $e');
    }
  }

  // Save onboarding status to SharedPreferences
  Future<void> _saveOnboardingStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_completed_onboarding', _hasCompletedOnboarding);
    } catch (e) {
      debugPrint('Error saving onboarding status: $e');
    }
  }

  // Save weight goal to SharedPreferences
  Future<void> _saveWeightGoal() async {
    try {
      if (_weightGoal != null) {
        final prefs = await SharedPreferences.getInstance();
        final weightGoalJson = json.encode(_weightGoal!.toJson());
        await prefs.setString('weight_goal', weightGoalJson);
        debugPrint('Saved weight goal: target ${_weightGoal?.targetWeight} kg');
      }
    } catch (e) {
      debugPrint('Error saving weight goal: $e');
    }
  }

  // Create a new user profile
  Future<void> createUserProfile({
    required String name,
    required double height,
    required double weight,
    required String gender,
    required String goal,
    required int age,
    required double targetWeight,
    required double activityLevel,
  }) async {
    final now = DateTime.now();
    _userProfile = UserProfile(
      id: const Uuid().v4(),
      name: name,
      height: height,
      weight: weight,
      gender: gender,
      goal: goal,
      age: age,
      targetWeight: targetWeight,
      activityLevel: activityLevel,
      createdAt: now,
      updatedAt: now,
    );
    
    await _saveUserProfile();
    notifyListeners();
  }

  // Update existing user profile
  Future<void> updateUserProfile({
    String? name,
    double? height,
    double? weight,
    String? gender,
    String? goal,
    int? age,
    double? targetWeight,
    double? activityLevel,
  }) async {
    if (_userProfile == null) return;

    _userProfile = _userProfile!.copyWith(
      name: name,
      height: height,
      weight: weight,
      gender: gender,
      goal: goal,
      age: age,
      targetWeight: targetWeight,
      activityLevel: activityLevel,
      updatedAt: DateTime.now(),
    );
    
    await _saveUserProfile();
    notifyListeners();
  }

  // Create or update weight goal
  Future<void> createOrUpdateWeightGoal({
    required double targetWeight,
    required DateTime targetDate,
    required String method,
    required double weeklyGoal,
  }) async {
    if (_userProfile == null) return;

    final now = DateTime.now();
    
    // If weight goal doesn't exist, create one
    if (_weightGoal == null) {
      _weightGoal = WeightGoal(
        id: const Uuid().v4(),
        targetWeight: targetWeight,
        startDate: now,
        targetDate: targetDate,
        method: method,
        weeklyGoal: weeklyGoal,
        entries: [
          WeightEntry(
            id: const Uuid().v4(),
            weight: _userProfile!.weight,
            date: now,
            notes: 'Initial weight',
          ),
        ],
      );
    } else {
      // Update existing weight goal
      final updatedEntries = List<WeightEntry>.from(_weightGoal!.entries);
      
      _weightGoal = WeightGoal(
        id: _weightGoal!.id,
        targetWeight: targetWeight,
        startDate: _weightGoal!.startDate,
        targetDate: targetDate,
        method: method,
        weeklyGoal: weeklyGoal,
        entries: updatedEntries,
      );
    }
    
    await _saveWeightGoal();
    notifyListeners();
  }

  // Add a new weight entry
  Future<void> addWeightEntry({
    required double weight,
    String notes = '',
  }) async {
    if (_weightGoal == null) return;

    final now = DateTime.now();
    final newEntry = WeightEntry(
      id: const Uuid().v4(),
      weight: weight,
      date: now,
      notes: notes,
    );
    
    final updatedEntries = List<WeightEntry>.from(_weightGoal!.entries)..add(newEntry);
    
    _weightGoal = WeightGoal(
      id: _weightGoal!.id,
      targetWeight: _weightGoal!.targetWeight,
      startDate: _weightGoal!.startDate,
      targetDate: _weightGoal!.targetDate,
      method: _weightGoal!.method,
      weeklyGoal: _weightGoal!.weeklyGoal,
      entries: updatedEntries,
    );
    
    // Also update the current weight in the user profile
    await updateUserProfile(weight: weight);
    
    await _saveWeightGoal();
    notifyListeners();
  }

  // Delete a weight entry
  Future<void> deleteWeightEntry(String entryId) async {
    if (_weightGoal == null) return;

    final updatedEntries = _weightGoal!.entries.where((entry) => entry.id != entryId).toList();
    
    if (updatedEntries.isEmpty || updatedEntries.length == _weightGoal!.entries.length) {
      return; // No entry found with that ID or can't delete the last entry
    }
    
    _weightGoal = WeightGoal(
      id: _weightGoal!.id,
      targetWeight: _weightGoal!.targetWeight,
      startDate: _weightGoal!.startDate,
      targetDate: _weightGoal!.targetDate,
      method: _weightGoal!.method,
      weeklyGoal: _weightGoal!.weeklyGoal,
      entries: updatedEntries,
    );
    
    await _saveWeightGoal();
    notifyListeners();
  }

  // Reset weight goal
  Future<void> resetWeightGoal() async {
    _weightGoal = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('weight_goal');
    notifyListeners();
  }

  // Set onboarding as completed
  Future<void> completeOnboarding() async {
    _hasCompletedOnboarding = true;
    await _saveOnboardingStatus();
    notifyListeners();
  }

  // Reset user profile (for logout or testing)
  Future<void> resetUserProfile() async {
    _userProfile = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_profile');
    await resetWeightGoal();
    notifyListeners();
  }

  // Reset onboarding status (for testing)
  Future<void> resetOnboardingStatus() async {
    _hasCompletedOnboarding = false;
    await _saveOnboardingStatus();
    notifyListeners();
  }

  // Get weight loss tips
  List<Map<String, String>> getWeightLossTips() {
    return [
      {
        'title': 'Create a Calorie Deficit',
        'description': 'Aim to consume 500 calories less than your daily needs to lose about 1 pound per week.',
      },
      {
        'title': 'Increase Protein Intake',
        'description': 'Protein helps preserve muscle mass and increases satiety. Aim for 1.6-2.2g per kg of body weight.',
      },
      {
        'title': 'Stay Hydrated',
        'description': 'Drink water before meals to help reduce hunger and increase fullness.',
      },
      {
        'title': 'Prioritize Whole Foods',
        'description': 'Focus on vegetables, fruits, lean proteins, and whole grains to maximize nutrition while reducing calories.',
      },
      {
        'title': 'Regular Exercise',
        'description': 'Combine strength training and cardio for optimal fat loss while preserving muscle.',
      },
      {
        'title': 'Get Enough Sleep',
        'description': 'Aim for 7-9 hours of quality sleep to regulate hunger hormones and support recovery.',
      },
      {
        'title': 'Manage Stress',
        'description': 'High stress can lead to emotional eating and fat storage. Practice meditation or yoga.',
      },
    ];
  }

  // Get weight gain tips
  List<Map<String, String>> getWeightGainTips() {
    return [
      {
        'title': 'Create a Calorie Surplus',
        'description': 'Aim to consume 500 calories more than your daily needs to gain about 1 pound per week.',
      },
      {
        'title': 'Increase Protein Intake',
        'description': 'Protein is essential for muscle growth. Aim for 1.6-2.2g per kg of body weight.',
      },
      {
        'title': 'Eat More Frequently',
        'description': 'Try eating 5-6 smaller meals throughout the day to increase total calorie intake.',
      },
      {
        'title': 'Focus on Nutrient-Dense Foods',
        'description': 'Choose calorie-dense foods like nuts, avocados, whole grains, and healthy oils.',
      },
      {
        'title': 'Strength Training',
        'description': 'Prioritize resistance training to ensure weight gain comes from muscle, not just fat.',
      },
      {
        'title': 'Post-Workout Nutrition',
        'description': 'Consume protein and carbs within 30-60 minutes after training to maximize muscle growth.',
      },
      {
        'title': 'Track Your Progress',
        'description': 'Monitor your weight, measurements, and strength gains to ensure you are on the right track.',
      },
    ];
  }

  // Get tips based on user's goal
  List<Map<String, String>> getTipsBasedOnGoal() {
    if (_userProfile == null) return [];
    
    if (_userProfile!.goal.toLowerCase() == 'loss') {
      return getWeightLossTips();
    } else {
      return getWeightGainTips();
    }
  }
  
  // Get method suggestions based on user's goal
  List<Map<String, String>> getWeightMethodSuggestions() {
    if (_userProfile == null) return [];
    
    if (_userProfile!.goal.toLowerCase() == 'loss') {
      return [
        {
          'value': 'diet',
          'label': 'Diet',
          'description': 'Focus on calorie deficit through dietary changes',
        },
        {
          'value': 'exercise',
          'label': 'Exercise',
          'description': 'Focus on burning calories through regular exercise',
        },
        {
          'value': 'both',
          'label': 'Diet & Exercise',
          'description': 'Balanced approach combining dietary changes and exercise',
        },
      ];
    } else {
      return [
        {
          'value': 'diet',
          'label': 'Diet',
          'description': 'Focus on calorie surplus through dietary changes',
        },
        {
          'value': 'exercise',
          'label': 'Exercise',
          'description': 'Focus on building muscle through strength training',
        },
        {
          'value': 'both',
          'label': 'Diet & Exercise',
          'description': 'Balanced approach combining calorie surplus and strength training',
        },
      ];
    }
  }
} 