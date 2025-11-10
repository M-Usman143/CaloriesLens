import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:calorieslens/providers/food_provider.dart';
import 'package:calorieslens/screens/food_detail_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'dart:typed_data';

class AnalyzeFoodScreen extends StatefulWidget {
  final bool useCamera;

  const AnalyzeFoodScreen({
    super.key,
    required this.useCamera,
  });

  @override
  State<AnalyzeFoodScreen> createState() => _AnalyzeFoodScreenState();
}

class _AnalyzeFoodScreenState extends State<AnalyzeFoodScreen> with SingleTickerProviderStateMixin {
  File? _imageFile;
  Uint8List? _webImage;
  bool _isAnalyzing = false;
  String? _errorMessage;
  late AnimationController _animationController;
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pickImage();
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }


  
  void _showPermissionDialog(Permission permission) {
    String permissionName = 'Storage';
    String permissionDescription = 'access your photos and media';
    
    if (permission == Permission.camera) {
      permissionName = 'Camera';
      permissionDescription = 'take photos';
    } else if (permission == Permission.photos) {
      permissionName = 'Photos';
      permissionDescription = 'access your photos';
    } else if (permission == Permission.storage) {
      permissionName = 'Storage';
      permissionDescription = 'access your photos and media';
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('$permissionName Permission Required'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This app needs $permissionName permission to $permissionDescription.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Please enable it in your device settings:',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                '1. Tap "Open Settings" below',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '2. Tap "Permissions"',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '3. Enable $permissionName permission',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                '4. Return to the app',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                openAppSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickImage() async {
    try {
      // Check permissions first if not on web
      if (!kIsWeb) {
        if (widget.useCamera) {
          // For camera, we need to check camera permission
          final cameraStatus = await Permission.camera.status;
          if (!cameraStatus.isGranted) {
            final result = await Permission.camera.request();
            if (!result.isGranted) {
              setState(() {
                _errorMessage = 'Camera permission is required';
                _showPermissionDialog(Permission.camera);
              });
              return;
            }
          }
        } else {
          // For gallery, check the appropriate permissions based on Android version
          bool hasStoragePermission = false;
          
          // Try photos permission first (for Android 13+)
          final photosStatus = await Permission.photos.status;
          if (photosStatus.isGranted) {
            hasStoragePermission = true;
          } else {
            // Try storage permission
            final storageStatus = await Permission.storage.status;
            if (storageStatus.isGranted) {
              hasStoragePermission = true;
            } else {
              // Request permissions in sequence
              final photosResult = await Permission.photos.request();
              if (photosResult.isGranted) {
                hasStoragePermission = true;
              } else {
                final storageResult = await Permission.storage.request();
                if (storageResult.isGranted) {
                  hasStoragePermission = true;
                }
              }
            }
          }
          
          // If we still don't have permission, show the dialog
          if (!hasStoragePermission) {
            setState(() {
              _errorMessage = 'Storage permission is required';
              _showPermissionDialog(Permission.storage);
            });
            return;
          }
        }
      }
      
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile;

      if (widget.useCamera) {
        pickedFile = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
          maxWidth: 1200,
        );
      } else {
        pickedFile = await picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
          maxWidth: 1200,
        );
      }

      if (pickedFile != null) {
        if (kIsWeb) {
          // Handle web platform
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _webImage = bytes;
            _errorMessage = null;
          });
        } else {
          // Handle mobile platform
          setState(() {
            _imageFile = File(pickedFile!.path);
            _errorMessage = null;
          });
        }
      } else {
        // User canceled the picker
        // User canceled the picker
        if (!mounted) return; // Add this check
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error picking image: $e');
      }
      setState(() {
        _errorMessage = 'Error picking image: $e';
      });
    }
  }

  Future<void> _analyzeImage() async {
    if (_imageFile == null && _webImage == null) return;

    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
      _animationController.repeat();
    });

    try {
      final foodProvider = Provider.of<FoodProvider>(context, listen: false);
      final foodItem = kIsWeb
          ? await foodProvider.analyzeFoodImageWeb(_webImage!)
          : await foodProvider.analyzeFoodImage(_imageFile!);

      if (foodItem != null) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => FoodDetailScreen(foodItem: foodItem),
            ),
          );
        }
      } else {
        if (!mounted) return; // Add mounted check
        setState(() {
          _isAnalyzing = false;
          _errorMessage =
          'Could not analyze the image. Please try again or use manual entry.';
          _animationController.stop();
        });
      }
    } catch (e) {
      if (!mounted) return; // Add mounted check
      setState(() {
        _isAnalyzing = false;
        _errorMessage = 'Error analyzing image: $e';
        _animationController.stop();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analyze Food'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return _buildErrorView();
    }

    if (_imageFile == null && _webImage == null) {
      return _buildLoadingView('Loading camera...');
    }

    if (_isAnalyzing) {
      return _buildAnalyzingView();
    }

    return _buildImagePreview();
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Error',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(200, 45),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzingView() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.primary.withOpacity(0.1),
            Theme.of(context).colorScheme.secondary.withOpacity(0.1),
          ],
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 200,
                    width: 200,
                    child: Lottie.asset(
                      'assets/animations/food-analysis.json',
                      fit: BoxFit.contain,
                      repeat: true,
                      frameRate: FrameRate.max,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Analyzing your food...',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Our AI is identifying the food and calculating nutritional information.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'This may take a moment.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Theme.of(context).colorScheme.primary.withOpacity(0.05),
            Theme.of(context).colorScheme.secondary.withOpacity(0.1),
          ],
        ),
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Hero(
                tag: 'food_image',
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: kIsWeb && _webImage != null
                        ? Image.memory(
                            _webImage!,
                            fit: BoxFit.contain,
                          )
                        : _imageFile != null
                            ? Image.file(
                                _imageFile!,
                                fit: BoxFit.contain,
                              )
                            : const Center(child: Text('No image selected')),
                  ),
                ),
              ),
            ),
          ),
          Card(
            margin: const EdgeInsets.all(16),
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Text(
                    'Ready to analyze?',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Our AI will identify the food and provide nutritional information.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retake'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Theme.of(context).colorScheme.primary,
                          side: BorderSide(color: Theme.of(context).colorScheme.primary),
                          minimumSize: const Size(130, 45),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _analyzeImage,
                        icon: const Icon(Icons.analytics),
                        label: const Text('Analyze'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size(130, 45),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
} 