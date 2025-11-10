import 'dart:io';
import 'package:flutter/material.dart';
import 'package:calorieslens/models/food_item.dart';
import 'package:calorieslens/utils/date_utils.dart';
import 'package:calorieslens/services/ad_service.dart';

class FoodDetailScreen extends StatefulWidget {
  final FoodItem foodItem;

  const FoodDetailScreen({
    super.key,
    required this.foodItem,
  });

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  @override
  void initState() {
    super.initState();
    // Show interstitial ad when food details are displayed
    _showInterstitialAd();
  }

  Future<void> _showInterstitialAd() async {
    // Give the UI a moment to build before showing the ad
    await Future.delayed(const Duration(milliseconds: 500));
    
    // Show the interstitial ad
    final adService = AdService();
    await adService.showInterstitialAd();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section
            if (widget.foodItem.imageUrl != null)
              SizedBox(
                width: double.infinity,
                height: 250,
                child: Image.file(
                  File(widget.foodItem.imageUrl!),
                  fit: BoxFit.cover,
                ),
              ),
            
            // Food name and description
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.foodItem.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateUtil.formatDateTime(widget.foodItem.timestamp),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.foodItem.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
            
            const Divider(),
            
            // Nutritional information
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nutritional Information',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  
                  // Calories
                  _buildNutrientRow(
                    context,
                    'Calories',
                    '${widget.foodItem.calories.toStringAsFixed(0)} kcal',
                    Colors.red,
                  ),
                  const SizedBox(height: 16),
                  
                  // Macronutrients
                  Text(
                    'Macronutrients',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _buildNutrientRow(
                    context,
                    'Carbohydrates',
                    '${widget.foodItem.carbs.toStringAsFixed(1)} g',
                    Colors.blue,
                  ),
                  const SizedBox(height: 8),
                  _buildNutrientRow(
                    context,
                    'Protein',
                    '${widget.foodItem.protein.toStringAsFixed(1)} g',
                    Colors.green,
                  ),
                  const SizedBox(height: 8),
                  _buildNutrientRow(
                    context,
                    'Fat',
                    '${widget.foodItem.fat.toStringAsFixed(1)} g',
                    Colors.orange,
                  ),
                  
                  // Vitamins
                  if (widget.foodItem.vitamins != null && widget.foodItem.vitamins!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Vitamins',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...widget.foodItem.vitamins!.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: _buildNutrientRow(
                          context,
                          entry.key,
                          '${entry.value.toStringAsFixed(1)} mg',
                          Colors.purple,
                        ),
                      );
                    }),
                  ],
                  
                  // Minerals
                  if (widget.foodItem.minerals != null && widget.foodItem.minerals!.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      'Minerals',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ...widget.foodItem.minerals!.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: _buildNutrientRow(
                          context,
                          entry.key,
                          '${entry.value.toStringAsFixed(1)} mg',
                          Colors.teal,
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientRow(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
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
}