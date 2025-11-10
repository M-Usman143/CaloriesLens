class UserProfile {
  final String id;
  final String name;
  final double height; // in cm
  final double weight; // in kg
  final String gender; // 'male' or 'female'
  final String goal; // 'gain' or 'loss'
  final int age;
  final double targetWeight; // in kg
  final double activityLevel; // 1.2 (sedentary) to 1.9 (very active)
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({
    required this.id,
    required this.name,
    required this.height,
    required this.weight,
    required this.gender,
    required this.goal,
    required this.age,
    required this.targetWeight,
    required this.activityLevel,
    required this.createdAt,
    required this.updatedAt,
  });

  // Calculate BMR (Basal Metabolic Rate) using Mifflin-St Jeor Equation
  double calculateBMR() {
    if (gender.toLowerCase() == 'male') {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    }
  }

  // Calculate daily calorie needs
  double calculateDailyCalories() {
    return calculateBMR() * activityLevel;
  }

  // Calculate target calories based on goal
  double calculateTargetCalories() {
    double dailyCalories = calculateDailyCalories();
    if (goal.toLowerCase() == 'loss') {
      return dailyCalories - 500; // 500 calorie deficit for weight loss
    } else {
      return dailyCalories + 500; // 500 calorie surplus for weight gain
    }
  }

  // Calculate BMI (Body Mass Index)
  double calculateBMI() {
    return weight / ((height / 100) * (height / 100));
  }

  // Get BMI category
  String getBMICategory() {
    double bmi = calculateBMI();
    if (bmi < 18.5) {
      return 'Underweight';
    } else if (bmi >= 18.5 && bmi < 25) {
      return 'Normal';
    } else if (bmi >= 25 && bmi < 30) {
      return 'Overweight';
    } else {
      return 'Obese';
    }
  }

  // Get recommended macronutrient distribution
  Map<String, double> getRecommendedMacros() {
    double targetCalories = calculateTargetCalories();
    
    if (goal.toLowerCase() == 'gain') {
      // Higher protein and carbs for muscle gain
      return {
        'protein': (targetCalories * 0.3) / 4, // 30% protein (4 calories per gram)
        'carbs': (targetCalories * 0.5) / 4,   // 50% carbs (4 calories per gram)
        'fat': (targetCalories * 0.2) / 9,     // 20% fat (9 calories per gram)
      };
    } else {
      // Higher protein, moderate fat, lower carbs for weight loss
      return {
        'protein': (targetCalories * 0.35) / 4, // 35% protein
        'carbs': (targetCalories * 0.4) / 4,    // 40% carbs
        'fat': (targetCalories * 0.25) / 9,     // 25% fat
      };
    }
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      name: json['name'],
      height: json['height'].toDouble(),
      weight: json['weight'].toDouble(),
      gender: json['gender'],
      goal: json['goal'],
      age: json['age'],
      targetWeight: json['targetWeight'].toDouble(),
      activityLevel: json['activityLevel'].toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'height': height,
      'weight': weight,
      'gender': gender,
      'goal': goal,
      'age': age,
      'targetWeight': targetWeight,
      'activityLevel': activityLevel,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? name,
    double? height,
    double? weight,
    String? gender,
    String? goal,
    int? age,
    double? targetWeight,
    double? activityLevel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      gender: gender ?? this.gender,
      goal: goal ?? this.goal,
      age: age ?? this.age,
      targetWeight: targetWeight ?? this.targetWeight,
      activityLevel: activityLevel ?? this.activityLevel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
} 