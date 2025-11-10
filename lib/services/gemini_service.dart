import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:calorieslens/models/food_item.dart';
import 'package:uuid/uuid.dart';

class GeminiService {
  // API key provided by the user
  static const String apiKey = 'AIzaSyDjPs3kG6RdKcdRcP5ZYoZyadzPvWKqlp0';
  // Updated to use the more advanced gemini-1.5-flash model
  static const String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';
  
  final Uuid _uuid = const Uuid();

  Future<FoodItem?> analyzeFoodImage(File imageFile) async {
    try {
      // Convert image to base64
      final List<int> imageBytes = await imageFile.readAsBytes();
      final String base64Image = base64Encode(imageBytes);

      if (kIsWeb) {
        return _getMockFoodItem();
      }
      
      // Prepare the request body with improved prompt
      final Map<String, dynamic> requestBody = {
        'contents': [
          {
            'parts': [
              {
                'text': '''
                You are a nutritional analysis expert. Analyze this food image and provide detailed nutritional information.
                
                Instructions:
                1. Identify the food item(s) in the image with high accuracy
                2. Provide a brief but detailed description of the food
                3. Estimate the calories and macronutrients (carbs, protein, fat) per serving
                4. List any vitamins and minerals if applicable with their approximate values
                
                Format your response as a valid JSON object with the following structure:
                {
                  "name": "Food Name",
                  "description": "Detailed description of the food",
                  "calories": 123.4,
                  "carbs": 12.3,
                  "protein": 12.3,
                  "fat": 12.3,
                  "vitamins": {
                    "vitamin A": 12.3,
                    "vitamin C": 12.3
                  },
                  "minerals": {
                    "calcium": 12.3,
                    "iron": 12.3
                  }
                }
                
                Only respond with the JSON object, no additional text. Ensure all numeric values are numbers, not strings.
                If you cannot identify the food with confidence, respond with a JSON object for the most likely food item.
                '''
              },
              {
                'inline_data': {
                  'mime_type': 'image/jpeg',
                  'data': base64Image
                }
              }
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.1,
          'topK': 32,
          'topP': 1,
          'maxOutputTokens': 4096,
        }
      };

      return await _makeApiRequest(requestBody);
    } catch (e) {
      if (kDebugMode) {
        print('Error analyzing food image: $e');
      }
      return _getMockFoodItem(); // Return mock data on error
    }
  }
  
  Future<FoodItem?> analyzeFoodImageWeb(Uint8List imageBytes) async {
    try {

      // Always return mock data for web
      return _getMockFoodItem();
    } catch (e) {
      if (kDebugMode) {
        print('Error analyzing food image on web: $e');
      }
      return _getMockFoodItem();
    }
  }
  
  Future<FoodItem?> _makeApiRequest(Map<String, dynamic> requestBody) async {
    try {
      // Make the API request with timeout
      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        
        // Debug the response
        if (kDebugMode) {
          print('API Response: ${response.body}');
        }
        
        // Check if the response has the expected structure
        if (responseData.containsKey('candidates') && 
            responseData['candidates'].isNotEmpty && 
            responseData['candidates'][0].containsKey('content') &&
            responseData['candidates'][0]['content'].containsKey('parts') &&
            responseData['candidates'][0]['content']['parts'].isNotEmpty) {
          
          final String generatedText = responseData['candidates'][0]['content']['parts'][0]['text'];
          
          // Extract JSON from the response text
          final RegExp jsonRegex = RegExp(r'{[\s\S]*}');
          final Match? match = jsonRegex.firstMatch(generatedText);
          
          if (match != null) {
            final String jsonStr = match.group(0)!;
            
            try {
              final Map<String, dynamic> foodData = jsonDecode(jsonStr);
              
              // Create a FoodItem from the parsed data
              return FoodItem(
                id: _uuid.v4(),
                name: foodData['name'] ?? 'Unknown Food',
                description: foodData['description'] ?? 'No description available',
                calories: (foodData['calories'] is num) ? (foodData['calories'] as num).toDouble() : 0.0,
                carbs: (foodData['carbs'] is num) ? (foodData['carbs'] as num).toDouble() : 0.0,
                protein: (foodData['protein'] is num) ? (foodData['protein'] as num).toDouble() : 0.0,
                fat: (foodData['fat'] is num) ? (foodData['fat'] as num).toDouble() : 0.0,
                vitamins: foodData['vitamins'] != null 
                    ? _convertToDoubleMap(foodData['vitamins']) 
                    : null,
                minerals: foodData['minerals'] != null 
                    ? _convertToDoubleMap(foodData['minerals']) 
                    : null,
                imageUrl: null, // We'll save the image locally
                timestamp: DateTime.now(),
              );
            } catch (e) {
              if (kDebugMode) {
                print('Error parsing JSON: $e');
              }
              if (kDebugMode) {
                print('JSON string: $jsonStr');
              }
              return _getMockFoodItem();
            }
          } else {
            if (kDebugMode) {
              print('No JSON found in response: $generatedText');
            }
            return _getMockFoodItem();
          }
        } else {
          if (kDebugMode) {
            print('Unexpected response structure: $responseData');
          }
          return _getMockFoodItem();
        }
      } else {
        if (kDebugMode) {
          print('Error response: ${response.statusCode} - ${response.body}');
        }
        return _getMockFoodItem();
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error making API request: $e');
      }
      return _getMockFoodItem();
    }
  }
  
  // Helper method to convert map values to double
  Map<String, double> _convertToDoubleMap(Map<String, dynamic> map) {
    final result = <String, double>{};
    map.forEach((key, value) {
      if (value is num) {
        result[key] = value.toDouble();
      } else if (value is String) {
        try {
          result[key] = double.parse(value);
        } catch (e) {
          result[key] = 0.0;
        }
      } else {
        result[key] = 0.0;
      }
    });
    return result;
  }
  
  // Mock food item for web demo or when API fails
  FoodItem _getMockFoodItem() {
    // Create a list of mock food items to randomly select from
    final List<FoodItem> mockFoodItems = [
      FoodItem(
        id: _uuid.v4(),
        name: 'Grilled Chicken Salad',
        description: 'Fresh mixed greens with grilled chicken breast, cherry tomatoes, cucumber, and balsamic vinaigrette.',
        calories: 320,
        carbs: 12.5,
        protein: 28.3,
        fat: 18.2,
        vitamins: {
          'Vitamin A': 120.5,
          'Vitamin C': 35.8,
          'Vitamin K': 45.2,
        },
        minerals: {
          'Calcium': 78.3,
          'Iron': 2.1,
          'Potassium': 320.5,
        },
        imageUrl: null,
        timestamp: DateTime.now(),
      ),
      FoodItem(
        id: _uuid.v4(),
        name: 'Chocolate Chip Cookie',
        description: 'Freshly baked chocolate chip cookie with semi-sweet chocolate chunks and a soft, chewy texture.',
        calories: 180,
        carbs: 24.5,
        protein: 2.1,
        fat: 9.3,
        vitamins: {
          'Vitamin B1': 0.1,
          'Vitamin B2': 0.1,
        },
        minerals: {
          'Iron': 0.8,
          'Magnesium': 12.4,
        },
        imageUrl: null,
        timestamp: DateTime.now(),
      ),
      FoodItem(
        id: _uuid.v4(),
        name: 'Vegetable Stir Fry',
        description: 'Mixed vegetables stir-fried with tofu in a savory soy-ginger sauce, served over brown rice.',
        calories: 380,
        carbs: 58.2,
        protein: 15.7,
        fat: 10.3,
        vitamins: {
          'Vitamin A': 210.5,
          'Vitamin C': 65.8,
          'Vitamin K': 35.2,
          'Vitamin B6': 0.4,
        },
        minerals: {
          'Calcium': 120.3,
          'Iron': 3.5,
          'Potassium': 450.5,
          'Magnesium': 85.2,
        },
        imageUrl: null,
        timestamp: DateTime.now(),
      ),
    ];
    
    // Return a random mock food item
    return mockFoodItems[DateTime.now().millisecond % mockFoodItems.length];
  }
} 