import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:calorieslens/providers/food_provider.dart';
import 'package:calorieslens/providers/theme_provider.dart';
import 'package:calorieslens/screens/analyze_food_screen.dart';
import 'package:calorieslens/screens/food_detail_screen.dart';
import 'package:calorieslens/screens/manual_entry_screen.dart';
import 'package:calorieslens/screens/profile_dashboard_screen.dart';
import 'package:calorieslens/screens/stats_screen.dart';
import 'package:calorieslens/utils/date_utils.dart';
import 'package:calorieslens/widgets/banner_ad_widget.dart';
import 'package:calorieslens/widgets/customer_privacy_checker.dart';
import 'package:calorieslens/widgets/food_item_card.dart';
import 'package:calorieslens/widgets/nutrition_chart.dart';
import 'package:calorieslens/widgets/status_bar_manager.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();
  
  @override
  void initState() {
    super.initState();
    // Force black status bar icons in light mode when this screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final isDarkMode = Provider.of<ThemeProvider>(context, listen: false).isDarkMode;
      SystemChrome.setSystemUIOverlayStyle(
        isDarkMode
            ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
            : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent)
      );
      
      // Show privacy policy dialog for new users
      CustomerPrivacyChecker.showPrivacyDialog(context);
    });
  }
  
  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return StatusBarManager(
      child: Scaffold(
        appBar: AppBar(
          title: const Text('CaloriesLens'),
          actions: [
            IconButton(
              icon: Icon(
                Provider.of<ThemeProvider>(context).isDarkMode
                    ? Icons.light_mode
                    : Icons.dark_mode,
              ),
              onPressed: () {
                Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
              },
            ),
          ],
        ),
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          children: [
            _buildDashboardPage(),
            const StatsScreen(),
            const ProfileDashboardScreen(),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Stats',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
        floatingActionButton: _selectedIndex == 0
            ? FloatingActionButton(
                onPressed: () {
                  _showAddFoodOptions(context);
                },
                child: const Icon(Icons.add),
              )
            : null,
      ),
    );
  }

  Widget _buildDashboardPage() {
    return Consumer<FoodProvider>(
      builder: (context, foodProvider, child) {
        final today = DateTime.now();
        final totalCalories = foodProvider.getTotalCaloriesForDay(today);
        final macros = foodProvider.getMacronutrientsForDay(today);
        final todayItems = foodProvider.getFoodItemsForDay(today);

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Banner Ad
              const BannerAdWidget(),
              
              // Today's summary
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Today\'s Summary',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          DateUtil.formatDate(today),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 200,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total Calories',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${totalCalories.toStringAsFixed(0)} kcal',
                                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (macros['carbs']! > 0 ||
                                  macros['protein']! > 0 ||
                                  macros['fat']! > 0)
                                Expanded(
                                  flex: 4,
                                  child: Container(
                                    height: 160,
                                    alignment: Alignment.center,
                                    child: MacronutrientPieChart(
                                      carbs: macros['carbs']!,
                                      protein: macros['protein']!,
                                      fat: macros['fat']!,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMacroInfo(
                              context,
                              'Carbs',
                              '${macros['carbs']!.toStringAsFixed(1)}g',
                              Colors.blue,
                            ),
                            _buildMacroInfo(
                              context,
                              'Protein',
                              '${macros['protein']!.toStringAsFixed(1)}g',
                              Colors.green,
                            ),
                            _buildMacroInfo(
                              context,
                              'Fat',
                              '${macros['fat']!.toStringAsFixed(1)}g',
                              Colors.orange,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Middle Banner Ad (Rectangle format for image/video ads)
              const BannerAdWidget(size: AdSize.mediumRectangle),
              
              // Today's food items
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Today\'s Food Items',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: 8),
              if (todayItems.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(
                          Icons.no_food,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No food items recorded today',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap the + button to add a food item',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: todayItems.length,
                  itemBuilder: (context, index) {
                    final foodItem = todayItems[index];
                    return FoodItemCard(
                      foodItem: foodItem,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FoodDetailScreen(
                              foodItem: foodItem,
                            ),
                          ),
                        );
                      },
                      onDelete: () {
                        _showDeleteConfirmation(context, foodItem.id);
                      },
                    );
                  },
                ),
              
              // Bottom Banner Ad
              const BannerAdWidget(),
              
              // Add some padding at the bottom
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMacroInfo(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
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

  void _showAddFoodOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AnalyzeFoodScreen(
                        useCamera: true,
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AnalyzeFoodScreen(
                        useCamera: false,
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Manual Entry'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ManualEntryScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(BuildContext context, String foodItemId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Food Item'),
        content: const Text('Are you sure you want to delete this food item?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<FoodProvider>(context, listen: false)
                  .deleteFoodItem(foodItemId);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
} 