class WeightEntry {
  final String id;
  final double weight; // in kg
  final DateTime date;
  final String notes;

  WeightEntry({
    required this.id,
    required this.weight,
    required this.date,
    this.notes = '',
  });

  factory WeightEntry.fromJson(Map<String, dynamic> json) {
    return WeightEntry(
      id: json['id'],
      weight: json['weight'].toDouble(),
      date: DateTime.parse(json['date']),
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'weight': weight,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }
}

class WeightGoal {
  final String id;
  final double targetWeight; // in kg
  final DateTime startDate;
  final DateTime targetDate;
  final String method; // 'diet', 'exercise', 'both'
  final double weeklyGoal; // kg per week
  final List<WeightEntry> entries;

  WeightGoal({
    required this.id,
    required this.targetWeight,
    required this.startDate,
    required this.targetDate,
    required this.method,
    required this.weeklyGoal,
    this.entries = const [],
  });

  factory WeightGoal.fromJson(Map<String, dynamic> json) {
    return WeightGoal(
      id: json['id'],
      targetWeight: json['targetWeight'].toDouble(),
      startDate: DateTime.parse(json['startDate']),
      targetDate: DateTime.parse(json['targetDate']),
      method: json['method'],
      weeklyGoal: json['weeklyGoal'].toDouble(),
      entries: (json['entries'] as List?)
          ?.map((entry) => WeightEntry.fromJson(entry))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'targetWeight': targetWeight,
      'startDate': startDate.toIso8601String(),
      'targetDate': targetDate.toIso8601String(),
      'method': method,
      'weeklyGoal': weeklyGoal,
      'entries': entries.map((entry) => entry.toJson()).toList(),
    };
  }

  // Calculate progress percentage
  double calculateProgress() {
    if (entries.isEmpty) return 0.0;
    
    final sortedEntries = List<WeightEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));
    
    final initialWeight = sortedEntries.first.weight;
    final currentWeight = sortedEntries.last.weight;
    final totalWeightToLose = initialWeight - targetWeight;
    
    if (totalWeightToLose == 0) return 1.0; // Already at target
    
    final weightLostSoFar = initialWeight - currentWeight;
    return weightLostSoFar / totalWeightToLose.abs();
  }
  
  // Calculate weekly progress
  Map<DateTime, double> getWeeklyProgress() {
    final Map<DateTime, double> weeklyData = {};
    
    if (entries.isEmpty) return weeklyData;
    
    final sortedEntries = List<WeightEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));
    
    // Group entries by week
    for (var entry in sortedEntries) {
      final weekStart = DateTime(
        entry.date.year, 
        entry.date.month, 
        entry.date.day - entry.date.weekday + 1,
      );
      weeklyData[weekStart] = entry.weight;
    }
    
    return weeklyData;
  }
  
  // Check if on track with weekly goal
  bool isOnTrack() {
    if (entries.length < 2) return true; // Not enough data
    
    final sortedEntries = List<WeightEntry>.from(entries)
      ..sort((a, b) => a.date.compareTo(b.date));
    
    final firstEntry = sortedEntries.first;
    final lastEntry = sortedEntries.last;
    
    final weeksDifference = lastEntry.date.difference(firstEntry.date).inDays / 7;
    if (weeksDifference < 1) return true; // Less than a week of data
    
    final weightDifference = firstEntry.weight - lastEntry.weight;
    final actualWeeklyLoss = weightDifference / weeksDifference;
    
    // For weight loss, actualWeeklyLoss should be positive and >= weeklyGoal
    // For weight gain, actualWeeklyLoss should be negative and abs >= weeklyGoal
    if (targetWeight < firstEntry.weight) { // weight loss goal
      return actualWeeklyLoss >= weeklyGoal * 0.7; // 70% of goal is considered on track
    } else { // weight gain goal
      return -actualWeeklyLoss >= weeklyGoal * 0.7; // 70% of goal is considered on track
    }
  }
} 