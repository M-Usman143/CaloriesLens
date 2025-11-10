# CaloriesLens

A Flutter app that analyzes food images to provide nutritional information and helps users track their calorie intake based on their weight goals.

## Features

### User Profile Management
- Personalized user profiles with name, height, weight, gender, age, and weight goals
- BMI calculation and categorization
- Calorie needs calculation based on user's profile and activity level
- Weight goal tracking with progress visualization

### Food Analysis
- Analyze food images to identify food items and their nutritional content
- Manual entry option for food items
- Track daily calorie intake and macronutrient distribution

### Personalized Recommendations
- Weight loss or weight gain tips based on user's goal
- Recommended macronutrient distribution
- Daily calorie targets

### Statistics and Tracking
- Visual representation of nutritional data
- Progress tracking towards weight goals
- Historical food intake data

## Getting Started

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` to start the app

## Dependencies

- flutter: The Flutter SDK
- provider: For state management
- http: For making API requests
- image_picker: For capturing and selecting images
- shared_preferences: For storing user preferences
- fl_chart: For charts and graphs
- lottie: For animations
- permission_handler: For handling permissions
- and more...

## Required Assets

Make sure to add the following assets:
- assets/images/icon.jpg - App icon image
- assets/animations/welcome.json - Welcome animation
- assets/animations/food-analysis.json - Food analysis animation

## License

This project is licensed under the MIT License - see the LICENSE file for details.
