import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:calorieslens/providers/food_provider.dart';
import 'package:calorieslens/utils/date_utils.dart';
import 'package:calorieslens/widgets/nutrition_chart.dart';
import 'package:calorieslens/widgets/banner_ad_widget.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  String _selectedPeriod = '7 Days';
  final List<String> _periods = ['7 Days', '30 Days'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner ad at the top of stats page
          const BannerAdWidget(
            size: AdSize.mediumRectangle,
            padding: 16.0,
          ),
          
          // Period selector
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Time Period:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  DropdownButton<String>(
                    value: _selectedPeriod,
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedPeriod = newValue;
                        });
                      }
                    },
                    items: _periods.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Calories chart
          _buildCaloriesChart(),
          
          const SizedBox(height: 24),
          
          // Macronutrient distribution
          _buildMacronutrientDistribution(),
          
          const SizedBox(height: 24),
          
          // Statistics summary
          _buildStatisticsSummary(),
          
          // Another banner ad at the bottom
          const BannerAdWidget(
            padding: 16.0,
          ),
        ],
      ),
    );
  }

  Widget _buildCaloriesChart() {
    return Consumer<FoodProvider>(
      builder: (context, foodProvider, child) {
        final List<DateTime> dates;
        final List<double> calorieValues = [];
        
        if (_selectedPeriod == '7 Days') {
          dates = DateUtil.getLast7Days();
        } else {
          dates = DateUtil.getLast30Days();
        }
        
        for (final date in dates) {
          calorieValues.add(foodProvider.getTotalCaloriesForDay(date));
        }
        
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calorie Intake',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Last ${_selectedPeriod == '7 Days' ? '7' : '30'} days',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 250,
                  child: CaloriesBarChart(
                    dates: dates,
                    calorieValues: calorieValues,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMacronutrientDistribution() {
    return Consumer<FoodProvider>(
      builder: (context, foodProvider, child) {
        double totalCarbs = 0;
        double totalProtein = 0;
        double totalFat = 0;
        
        final List<DateTime> dates;
        
        if (_selectedPeriod == '7 Days') {
          dates = DateUtil.getLast7Days();
        } else {
          dates = DateUtil.getLast30Days();
        }
        
        for (final date in dates) {
          final macros = foodProvider.getMacronutrientsForDay(date);
          totalCarbs += macros['carbs'] ?? 0;
          totalProtein += macros['protein'] ?? 0;
          totalFat += macros['fat'] ?? 0;
        }
        
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Macronutrient Distribution',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Last ${_selectedPeriod == '7 Days' ? '7' : '30'} days',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                if (totalCarbs == 0 && totalProtein == 0 && totalFat == 0)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No data available for this period'),
                    ),
                  )
                else
                  Column(
                    children: [
                      SizedBox(
                        height: 200,
                        child: MacronutrientPieChart(
                          carbs: totalCarbs,
                          protein: totalProtein,
                          fat: totalFat,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildLegendItem('Carbs', Colors.blue),
                          _buildLegendItem('Protein', Colors.green),
                          _buildLegendItem('Fat', Colors.orange),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMacroStat(
                            'Carbs',
                            '${totalCarbs.toStringAsFixed(1)}g',
                            Colors.blue,
                          ),
                          _buildMacroStat(
                            'Protein',
                            '${totalProtein.toStringAsFixed(1)}g',
                            Colors.green,
                          ),
                          _buildMacroStat(
                            'Fat',
                            '${totalFat.toStringAsFixed(1)}g',
                            Colors.orange,
                          ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatisticsSummary() {
    return Consumer<FoodProvider>(
      builder: (context, foodProvider, child) {
        double totalCalories = 0;
        int daysWithData = 0;
        double maxCalories = 0;
        double minCalories = double.infinity;
        DateTime? maxCaloriesDate;
        DateTime? minCaloriesDate;
        
        final List<DateTime> dates;
        
        if (_selectedPeriod == '7 Days') {
          dates = DateUtil.getLast7Days();
        } else {
          dates = DateUtil.getLast30Days();
        }
        
        for (final date in dates) {
          final calories = foodProvider.getTotalCaloriesForDay(date);
          
          if (calories > 0) {
            daysWithData++;
            totalCalories += calories;
            
            if (calories > maxCalories) {
              maxCalories = calories;
              maxCaloriesDate = date;
            }
            
            if (calories < minCalories) {
              minCalories = calories;
              minCaloriesDate = date;
            }
          }
        }
        
        final double avgCalories = daysWithData > 0 ? totalCalories / daysWithData : 0;
        
        if (minCalories == double.infinity) {
          minCalories = 0;
        }
        
        return Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Statistics Summary',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Last ${_selectedPeriod == '7 Days' ? '7' : '30'} days',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                if (daysWithData == 0)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text('No data available for this period'),
                    ),
                  )
                else
                  Column(
                    children: [
                      _buildStatItem(
                        'Average Daily Calories',
                        '${avgCalories.toStringAsFixed(0)} kcal',
                        Icons.trending_up,
                      ),
                      const Divider(),
                      _buildStatItem(
                        'Highest Calorie Day',
                        '${maxCalories.toStringAsFixed(0)} kcal on ${DateUtil.formatDateShort(maxCaloriesDate!)}',
                        Icons.arrow_upward,
                      ),
                      const Divider(),
                      _buildStatItem(
                        'Lowest Calorie Day',
                        '${minCalories.toStringAsFixed(0)} kcal on ${DateUtil.formatDateShort(minCaloriesDate!)}',
                        Icons.arrow_downward,
                      ),
                      const Divider(),
                      _buildStatItem(
                        'Days Tracked',
                        '$daysWithData out of ${dates.length} days',
                        Icons.calendar_today,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(label),
      ],
    );
  }

  Widget _buildMacroStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 