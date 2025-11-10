import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calorieslens/models/food_item.dart';
import 'package:calorieslens/services/gemini_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class FoodProvider with ChangeNotifier {
  List<FoodItem> _foodItems = [];
  List<FoodItem> get foodItems => [..._foodItems];
  
  final GeminiService _geminiService = GeminiService();
  final Uuid _uuid = const Uuid();
  
  static const String _foodItemsKey = 'food_items';
  
  FoodProvider() {
    _loadFoodItems();
  }
  
  Future<void> initialize() async {
    await _loadFoodItems();
  }
  
  Future<void> _loadFoodItems() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? foodItemsJson = prefs.getString(_foodItemsKey);
      
      if (foodItemsJson != null) {
        final List<dynamic> decodedData = jsonDecode(foodItemsJson);
        _foodItems = decodedData.map((item) => FoodItem.fromJson(item)).toList();
        _foodItems.sort((a, b) => b.timestamp.compareTo(a.timestamp));
        debugPrint('Loaded ${_foodItems.length} food items from storage');
        notifyListeners();
      } else {
        debugPrint('No food items found in storage');
      }
    } catch (e) {
      debugPrint('Error loading food items: $e');
    }
  }
  
  Future<void> _saveFoodItems() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String encodedData = jsonEncode(_foodItems.map((item) => item.toJson()).toList());
    await prefs.setString(_foodItemsKey, encodedData);
  }
  
  Future<FoodItem?> analyzeFoodImage(File imageFile) async {
    final FoodItem? foodItem = await _geminiService.analyzeFoodImage(imageFile);
    
    if (foodItem != null) {
      // Save the image locally if not on web
      String? imagePath;
      if (!kIsWeb) {
        imagePath = await _saveImageLocally(imageFile, foodItem.id);
      }
      
      // Create a new food item with the image path
      final FoodItem newFoodItem = FoodItem(
        id: foodItem.id,
        name: foodItem.name,
        description: foodItem.description,
        calories: foodItem.calories,
        carbs: foodItem.carbs,
        protein: foodItem.protein,
        fat: foodItem.fat,
        vitamins: foodItem.vitamins,
        minerals: foodItem.minerals,
        imageUrl: imagePath,
        timestamp: foodItem.timestamp,
      );
      
      _foodItems.add(newFoodItem);
      _foodItems.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      await _saveFoodItems();
      notifyListeners();
      
      return newFoodItem;
    }
    
    return null;
  }
  
  Future<FoodItem?> analyzeFoodImageWeb(Uint8List imageBytes) async {
    final FoodItem? foodItem = await _geminiService.analyzeFoodImageWeb(imageBytes);
    
    if (foodItem != null) {
      // Create a new food item (no image path for web)
      final FoodItem newFoodItem = FoodItem(
        id: foodItem.id,
        name: foodItem.name,
        description: foodItem.description,
        calories: foodItem.calories,
        carbs: foodItem.carbs,
        protein: foodItem.protein,
        fat: foodItem.fat,
        vitamins: foodItem.vitamins,
        minerals: foodItem.minerals,
        imageUrl: null, // No image path for web
        timestamp: foodItem.timestamp,
      );
      
      _foodItems.add(newFoodItem);
      _foodItems.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      await _saveFoodItems();
      notifyListeners();
      
      return newFoodItem;
    }
    
    return null;
  }
  
  Future<String> _saveImageLocally(File imageFile, String id) async {
    if (kIsWeb) {
      // For web, we don't save images locally
      return '';
    }
    
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String imagesDir = '${appDir.path}/food_images';
    
    // Create the directory if it doesn't exist
    final Directory imagesDirObj = Directory(imagesDir);
    if (!await imagesDirObj.exists()) {
      await imagesDirObj.create(recursive: true);
    }
    
    final String imagePath = '$imagesDir/$id.jpg';
    await imageFile.copy(imagePath);
    
    return imagePath;
  }
  
  Future<void> addFoodItem(FoodItem foodItem) async {
    _foodItems.add(foodItem);
    _foodItems.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _saveFoodItems();
    notifyListeners();
  }
  
  Future<void> updateFoodItem(FoodItem updatedFoodItem) async {
    final int index = _foodItems.indexWhere((item) => item.id == updatedFoodItem.id);
    
    if (index != -1) {
      _foodItems[index] = updatedFoodItem;
      await _saveFoodItems();
      notifyListeners();
    }
  }
  
  Future<void> deleteFoodItem(String id) async {
    _foodItems.removeWhere((item) => item.id == id);
    await _saveFoodItems();
    notifyListeners();
  }
  
  double getTotalCaloriesForDay(DateTime date) {
    final List<FoodItem> itemsForDay = _foodItems.where((item) {
      return item.timestamp.year == date.year &&
             item.timestamp.month == date.month &&
             item.timestamp.day == date.day;
    }).toList();
    
    return itemsForDay.fold(0, (sum, item) => sum + item.calories);
  }
  
  Map<String, double> getMacronutrientsForDay(DateTime date) {
    final List<FoodItem> itemsForDay = _foodItems.where((item) {
      return item.timestamp.year == date.year &&
             item.timestamp.month == date.month &&
             item.timestamp.day == date.day;
    }).toList();
    
    double totalCarbs = 0;
    double totalProtein = 0;
    double totalFat = 0;
    
    for (final item in itemsForDay) {
      totalCarbs += item.carbs;
      totalProtein += item.protein;
      totalFat += item.fat;
    }
    
    return {
      'carbs': totalCarbs,
      'protein': totalProtein,
      'fat': totalFat,
    };
  }
  
  List<FoodItem> getFoodItemsForDay(DateTime date) {
    return _foodItems.where((item) {
      return item.timestamp.year == date.year &&
             item.timestamp.month == date.month &&
             item.timestamp.day == date.day;
    }).toList();
  }
  
  Future<void> addManualFoodItem({
    required String name,
    required String description,
    required double calories,
    required double carbs,
    required double protein,
    required double fat,
    Map<String, double>? vitamins,
    Map<String, double>? minerals,
  }) async {
    final FoodItem newFoodItem = FoodItem(
      id: _uuid.v4(),
      name: name,
      description: description,
      calories: calories,
      carbs: carbs,
      protein: protein,
      fat: fat,
      vitamins: vitamins,
      minerals: minerals,
      imageUrl: null,
      timestamp: DateTime.now(),
    );
    
    _foodItems.add(newFoodItem);
    _foodItems.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    await _saveFoodItems();
    notifyListeners();
  }
} 