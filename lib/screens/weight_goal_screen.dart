import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:calorieslens/models/weight_entry.dart';
import 'package:calorieslens/providers/user_provider.dart';

class WeightGoalScreen extends StatefulWidget {
  const WeightGoalScreen({super.key});

  @override
  State<WeightGoalScreen> createState() => _WeightGoalScreenState();
}

class _WeightGoalScreenState extends State<WeightGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();

  double _targetWeight = 0;
  DateTime _targetDate = DateTime.now().add(const Duration(days: 90)); // 3 months default
  String _method = 'both';
  double _weeklyGoal = 0.5; // kg per week

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  void _initializeData() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final weightGoal = userProvider.weightGoal;
    final userProfile = userProvider.userProfile;

    if (userProfile != null) {
      _targetWeight = userProfile.targetWeight;
    }

    if (weightGoal != null) {
      _targetWeight = weightGoal.targetWeight;
      _targetDate = weightGoal.targetDate;
      _method = weightGoal.method;
      _weeklyGoal = weightGoal.weeklyGoal;
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _saveWeightGoal() async {
    if (_formKey.currentState?.validate() != true) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    await userProvider.createOrUpdateWeightGoal(
      targetWeight: _targetWeight,
      targetDate: _targetDate,
      method: _method,
      weeklyGoal: _weeklyGoal,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Weight goal saved successfully!')),
      );
    }
  }

  Future<void> _addWeightEntry() async {
    if (_weightController.text.isEmpty) return;

    final weight = double.tryParse(_weightController.text);
    if (weight == null) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    await userProvider.addWeightEntry(
      weight: weight,
      notes: _notesController.text,
    );

    if (mounted) {
      _weightController.clear();
      _notesController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Weight entry added successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weight Goal Management'),
      ),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          final userProfile = userProvider.userProfile;
          final weightGoal = userProvider.weightGoal;

          if (userProfile == null) {
            return const Center(
              child: Text('Please complete your profile first'),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Weight Goal Configuration Card
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Set Your Weight Goal',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Target Weight Field
                          TextFormField(
                            initialValue: _targetWeight.toString(),
                            decoration: const InputDecoration(
                              labelText: 'Target Weight (kg)',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your target weight';
                              }
                              final weight = double.tryParse(value);
                              if (weight == null || weight <= 0) {
                                return 'Please enter a valid weight';
                              }
                              return null;
                            },
                            onChanged: (value) {
                              final weight = double.tryParse(value);
                              if (weight != null) {
                                setState(() {
                                  _targetWeight = weight;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          
                          // Target Date Field
                          InkWell(
                            onTap: () async {
                              final pickedDate = await showDatePicker(
                                context: context,
                                initialDate: _targetDate,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                              );
                              
                              if (pickedDate != null) {
                                setState(() {
                                  _targetDate = pickedDate;
                                });
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Target Date',
                                border: OutlineInputBorder(),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(DateFormat.yMMMd().format(_targetDate)),
                                  const Icon(Icons.calendar_today),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Method Selection
                          Text(
                            'How will you achieve your goal?',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: userProvider.getWeightMethodSuggestions().length,
                            itemBuilder: (context, index) {
                              final method = userProvider.getWeightMethodSuggestions()[index];
                              return RadioListTile<String>(
                                title: Text(method['label']!),
                                subtitle: Text(method['description']!),
                                value: method['value']!,
                                groupValue: _method,
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _method = value;
                                    });
                                  }
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          
                          // Weekly Goal Slider
                          Text(
                            'Weekly Goal: $_weeklyGoal kg',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Slider(
                            value: _weeklyGoal,
                            min: 0.1,
                            max: 1.0,
                            divisions: 9,
                            label: _weeklyGoal.toString(),
                            onChanged: (value) {
                              setState(() {
                                _weeklyGoal = double.parse(value.toStringAsFixed(1));
                              });
                            },
                          ),
                          
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _saveWeightGoal,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text('Save Goal'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Weight Tracking and Progress Card
                if (weightGoal != null) ...[
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Progress',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Progress Indicator
                          Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: weightGoal.calculateProgress(),
                                  backgroundColor: Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    userProfile.goal.toLowerCase() == 'loss'
                                        ? Colors.red
                                        : Colors.blue,
                                  ),
                                  minHeight: 10,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                '${(weightGoal.calculateProgress() * 100).toStringAsFixed(1)}%',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          
                          // Start and Target Weights
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Start: ${weightGoal.entries.isNotEmpty ? weightGoal.entries.first.weight.toStringAsFixed(1) : '?'} kg',
                                      style: Theme.of(context).textTheme.bodyLarge,
                                    ),
                                    Text(
                                      'Date: ${weightGoal.entries.isNotEmpty ? DateFormat.yMMMd().format(weightGoal.entries.first.date) : 'N/A'}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'Target: ${weightGoal.targetWeight.toStringAsFixed(1)} kg',
                                      style: Theme.of(context).textTheme.bodyLarge,
                                    ),
                                    Text(
                                      'Date: ${DateFormat.yMMMd().format(weightGoal.targetDate)}',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          
                          const Divider(),
                          
                          // Weight Progress Chart
                          if (weightGoal.entries.length > 1) ...[
                            const SizedBox(height: 16),
                            Text(
                              'Weight Progress',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 200,
                              child: _buildWeightChart(weightGoal, userProfile.goal.toLowerCase() == 'loss'),
                            ),
                          ],
                          
                          const SizedBox(height: 16),
                          
                          // Add Weight Entry Form
                          Text(
                            'Add New Weight Entry',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  controller: _weightController,
                                  decoration: const InputDecoration(
                                    labelText: 'Weight (kg)',
                                    border: OutlineInputBorder(),
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 3,
                                child: TextField(
                                  controller: _notesController,
                                  decoration: const InputDecoration(
                                    labelText: 'Notes (optional)',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _addWeightEntry,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text('Add Entry'),
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Weight Entries List
                          Text(
                            'Weight History',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          if (weightGoal.entries.isNotEmpty)
                            _buildWeightEntriesList(weightGoal, userProvider),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeightChart(WeightGoal weightGoal, bool isLossGoal) {
    final entries = List<WeightEntry>.from(weightGoal.entries)
      ..sort((a, b) => a.date.compareTo(b.date));
    
    if (entries.isEmpty) {
      return const Center(child: Text('No weight data available'));
    }
    
    final spots = entries.asMap().entries.map((entry) {
      final index = entry.key.toDouble();
      final weight = entry.value.weight;
      return FlSpot(index, weight);
    }).toList();
    
    final minY = spots.map((spot) => spot.y).reduce((min, val) => min < val ? min : val) - 1;
    final maxY = spots.map((spot) => spot.y).reduce((max, val) => max > val ? max : val) + 1;
    
    // Add target weight as the last point on an ideal line
    final idealSpots = <FlSpot>[];
    if (entries.isNotEmpty) {
      // Start point
      idealSpots.add(FlSpot(0, entries.first.weight));
      // End point (target)
      idealSpots.add(FlSpot(
        (weightGoal.targetDate.difference(entries.first.date).inDays / 7).toDouble(),
        weightGoal.targetWeight
      ));
    }
    
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 10),
                );
              },
              reservedSize: 40,
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < entries.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      DateFormat('MM/dd').format(entries[index].date),
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 30,
            ),
          ),
        ),
        borderData: FlBorderData(show: true),
        minX: 0,
        maxX: (entries.length - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          // Actual weight line
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: isLossGoal ? Colors.red : Colors.blue,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: true),
          ),
          // Ideal weight line (target)
          LineChartBarData(
            spots: idealSpots,
            isCurved: false,
            color: Colors.grey.withOpacity(0.5),
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            dashArray: [5, 5],
          ),
        ],
      ),
    );
  }

  Widget _buildWeightEntriesList(WeightGoal weightGoal, UserProvider userProvider) {
    final entries = List<WeightEntry>.from(weightGoal.entries)
      ..sort((a, b) => b.date.compareTo(a.date)); // Latest first
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        return ListTile(
          title: Text('${entry.weight.toStringAsFixed(1)} kg'),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat.yMMMd().format(entry.date)),
              if (entry.notes.isNotEmpty)
                Text(
                  entry.notes,
                  style: const TextStyle(fontStyle: FontStyle.italic),
                ),
            ],
          ),
          trailing: index > 0 // Don't allow deleting the first entry
              ? IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Entry'),
                        content: const Text('Are you sure you want to delete this weight entry?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    
                    if (confirm == true) {
                      await userProvider.deleteWeightEntry(entry.id);
                    }
                  },
                )
              : null,
        );
      },
    );
  }
} 