class FoodItem {
  final String id;
  final String name;
  final String description;
  final double calories;
  final double carbs;
  final double protein;
  final double fat;
  final Map<String, double>? vitamins;
  final Map<String, double>? minerals;
  final String? imageUrl;
  final DateTime timestamp;

  FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    this.vitamins,
    this.minerals,
    this.imageUrl,
    required this.timestamp,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      calories: json['calories'].toDouble(),
      carbs: json['carbs'].toDouble(),
      protein: json['protein'].toDouble(),
      fat: json['fat'].toDouble(),
      vitamins: json['vitamins'] != null
          ? Map<String, double>.from(json['vitamins'])
          : null,
      minerals: json['minerals'] != null
          ? Map<String, double>.from(json['minerals'])
          : null,
      imageUrl: json['imageUrl'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'calories': calories,
      'carbs': carbs,
      'protein': protein,
      'fat': fat,
      'vitamins': vitamins,
      'minerals': minerals,
      'imageUrl': imageUrl,
      'timestamp': timestamp.toIso8601String(),
    };
  }
} 