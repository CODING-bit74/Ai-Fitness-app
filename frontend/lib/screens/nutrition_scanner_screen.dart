import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import '../utils/credit_handler.dart';

class NutritionScannerScreen extends StatefulWidget {
  const NutritionScannerScreen({super.key});

  @override
  State<NutritionScannerScreen> createState() => _NutritionScannerScreenState();
}

class _NutritionScannerScreenState extends State<NutritionScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final ImagePicker _picker = ImagePicker();
  File? _scannedImage;
  bool _isAnalyzing = false;
  String? _errorMessage;

  // Nutritional Data State
  String _foodName = "Avocado Toast";
  String _calories = "~350 kcal";
  String _protein = "12g";
  String _carbs = "25g";
  String _fats = "18g";
  bool _dataLoaded = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Simulated Camera Feed Background
          _buildCameraFeed(),

          // 2. Top App Bar overlay
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildTopAppBar(context),
          ),

          // 3. Center Scanner Reticle & Detected Food Label
          _buildScannerReticle(),

          // 4. Floating AR Nutritional Data Pills
          _buildNutritionDataPills(),

          // 5. Bottom Instructions & Action Bar
          Positioned(
            bottom: 30,
            left: 0,
            right: 0,
            child: _buildBottomControls(),
          ),
        ],
      ),
    );
  }

  // ============== WIDGET BUILDERS ==============

  Widget _buildCameraFeed() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Placeholder for the "Live Camera" or "Selected Image"
        if (_scannedImage != null)
          Image.file(_scannedImage!, fit: BoxFit.cover)
        else
          Image.network(
            'https://images.unsplash.com/photo-1541519227354-08fa5d50c44d?auto=format&fit=crop&q=80&w=2000', // High res Avocado Toast
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: const Color(0xFF2A2A2A),
                child: const Center(
                  child: Icon(
                    Icons.restaurant_outlined,
                    color: Colors.white54,
                    size: 64,
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildTopAppBar(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back Button
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),

            // Title
            const Text(
              'Nutrition Scanner',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            // Action / Flash Icon
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.flash_on,
                color: Color(0xFFFF8C00),
                size: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannerReticle() {
    return Stack(
      children: [
        // Center Bracket Frame
        Align(
          alignment: Alignment.center,
          child: Container(
            width: 250,
            height: 250,
            margin: const EdgeInsets.only(bottom: 60), // Offset slightly up
            child: Stack(
              children: [
                // Top Left
                Positioned(
                  top: 0,
                  left: 0,
                  child: _buildCorner(top: true, left: true),
                ),
                // Top Right
                Positioned(
                  top: 0,
                  right: 0,
                  child: _buildCorner(top: true, left: false),
                ),
                // Bottom Left
                Positioned(
                  bottom: 0,
                  left: 0,
                  child: _buildCorner(top: false, left: true),
                ),
                // Bottom Right
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: _buildCorner(top: false, left: false),
                ),
              ],
            ),
          ),
        ),

        // Food Detected Pill
        Align(
          alignment: Alignment.center,
          child: fractionalTranslation(
            translation: const Offset(0, -2.5), // Positioned above reticle
            child: AnimatedOpacity(
              opacity: _dataLoaded || !_isAnalyzing ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.85,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF8C00),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Colors.black,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _dataLoaded ? 'Detected: $_foodName' : 'Scan your meal',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Analyzing Overlay
        if (_isAnalyzing)
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFFF8C00).withOpacity(0.5),
                ),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFFFF8C00)),
                  SizedBox(height: 16),
                  Text(
                    'AI Analyzing Nutritional Profile...',
                    style: TextStyle(
                      color: Color(0xFFFF8C00),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget fractionalTranslation({
    required Offset translation,
    required Widget child,
  }) {
    return FractionalTranslation(translation: translation, child: child);
  }

  Widget _buildCorner({required bool top, required bool left}) {
    const double length = 30.0;
    const double thickness = 4.0;
    const Color cornerColor = Color(0xFFFF8C00);

    return Container(
      width: length,
      height: length,
      decoration: BoxDecoration(
        border: Border(
          top: top
              ? const BorderSide(color: cornerColor, width: thickness)
              : BorderSide.none,
          bottom: !top
              ? const BorderSide(color: cornerColor, width: thickness)
              : BorderSide.none,
          left: left
              ? const BorderSide(color: cornerColor, width: thickness)
              : BorderSide.none,
          right: !left
              ? const BorderSide(color: cornerColor, width: thickness)
              : BorderSide.none,
        ),
        borderRadius: BorderRadius.only(
          topLeft: top && left ? const Radius.circular(8) : Radius.zero,
          topRight: top && !left ? const Radius.circular(8) : Radius.zero,
          bottomLeft: !top && left ? const Radius.circular(8) : Radius.zero,
          bottomRight: !top && !left ? const Radius.circular(8) : Radius.zero,
        ),
      ),
      child: // Subtle glow behind lines
      Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: cornerColor.withOpacity(0.5),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionDataPills() {
    if (!_dataLoaded && !_isAnalyzing) return const SizedBox.shrink();
    if (_isAnalyzing) return const SizedBox.shrink();

    return Stack(
      children: [
        // Left Pill: Protein
        Positioned(
          top: MediaQuery.of(context).size.height * 0.45,
          left: 20,
          child: _buildDataPill(
            label: 'PROTEIN',
            value: _protein,
            color: const Color(0xFFFF8C00),
            pointerAlign: Alignment.centerRight,
            lineWidth: 60,
          ),
        ),

        // Right Pill: Calories
        Positioned(
          top: MediaQuery.of(context).size.height * 0.38,
          right: 20,
          child: _buildDataPill(
            label: 'CALORIES',
            value: _calories,
            color: const Color(0xFFFF8C00),
            pointerAlign: Alignment.centerLeft,
            lineWidth: 40,
          ),
        ),

        // Bottom Right Pill: Carbs & Fats
        Positioned(
          bottom: MediaQuery.of(context).size.height * 0.32,
          right: 30,
          child: _buildSplitPill(
            label1: 'CARBS',
            value1: _carbs,
            label2: 'FATS',
            value2: _fats,
            color: const Color(0xFFFF8C00),
            pointerAlign: Alignment.topLeft,
            lineHeight: 30,
          ),
        ),
      ],
    );
  }

  Widget _buildDataPill({
    required String label,
    required String value,
    required Color color,
    required Alignment pointerAlign,
    required double lineWidth,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: pointerAlign == Alignment.centerRight
          ? TextDirection.ltr
          : TextDirection.rtl,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E).withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        // AR Focus Line connecting to the food
        Container(
          width: lineWidth,
          height: 2,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.8),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.6),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSplitPill({
    required String label1,
    required String value1,
    required String label2,
    required String value2,
    required Color color,
    required Alignment pointerAlign,
    required double lineHeight,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // AR Focus Line connecting to the food (vertical)
        Container(
          width: 2,
          height: lineHeight,
          margin: const EdgeInsets.only(right: 32),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.8),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.6),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E).withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label1,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Container(
                width: 1,
                height: 36,
                color: Colors.white.withValues(alpha: 0.15),
                margin: const EdgeInsets.symmetric(horizontal: 24),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label2,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value2,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomControls() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Instruction Toast
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: const Text(
            'Point camera at your meal for instant analysis',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
          ),
        ),

        const SizedBox(height: 10),

        // Camera Control Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Gallery Button
              _buildSecondaryButton(
                icon: Icons.photo_library,
                label: 'GALLERY',
                onTap: () => _processImageUpload(ImageSource.gallery),
              ),

              // Primary Shutter Scan Button
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return GestureDetector(
                    onTap: _isAnalyzing ? null : _showImageSourceDialog,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _isAnalyzing
                            ? Colors.grey
                            : const Color(0xFFFF8C00),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black, width: 4),
                        boxShadow: [
                          if (!_isAnalyzing)
                            BoxShadow(
                              color: const Color(0xFFFF8C00).withOpacity(0.4),
                              blurRadius: 30 * _pulseAnimation.value,
                              spreadRadius: 5 * _pulseAnimation.value,
                            ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          _isAnalyzing ? Icons.hourglass_empty : Icons.blur_on,
                          color: Colors.black,
                          size: 32,
                        ),
                      ),
                    ),
                  );
                },
              ),

              // Manual Input Button
              _buildSecondaryButton(
                icon: Icons.edit_note_rounded,
                label: 'MANUAL',
                onTap: _showManualEntrySheet,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSecondaryButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  // ============== LOGIC & DATA METHODS ==============

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Select Food Image',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2A2A2A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, color: Color(0xFFFF8C00)),
                ),
                title: const Text(
                  'Take a Photo',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _processImageUpload(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2A2A2A),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_library,
                    color: Color(0xFFFF8C00),
                  ),
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _processImageUpload(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _processImageUpload(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) return;

      setState(() {
        _scannedImage = File(image.path);
        _isAnalyzing = true;
        _dataLoaded = false;
        _errorMessage = null;
      });

      // Call the backend API
      final response = await ApiService.analyzeFoodImage(image.path);

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];
        setState(() {
          _foodName = data['food_name'] ?? 'Unknown Food';
          _calories = "~${data['calories']} kcal";
          _protein = "${data['protein_g']}g";
          _carbs = "${data['carbs_g']}g";
          _fats = "${data['fats_g']}g";
          _isAnalyzing = false;
          _dataLoaded = true;
        });
      } else {
        setState(() {
          _isAnalyzing = false;
          _errorMessage = response['message'] ?? 'Failed to analyze food.';
        });
        _showErrorSnackBar(_errorMessage!);
      }
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _errorMessage = 'Error: $e';
      });
      if (mounted && !CreditHandler.handlePotentialCreditError(context, e)) {
        _showErrorSnackBar('Network error or server unavailable.');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showManualEntrySheet() {
    bool isSearching = false;
    List<dynamic> searchResults = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 24,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Manual Food Entry',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white54),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search food (e.g. 100g Chicken Breast)...',
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.1),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: Colors.white54,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: isSearching
                            ? const Padding(
                                padding: EdgeInsets.all(12.0),
                                child: SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFFFF8C00),
                                  ),
                                ),
                              )
                            : null,
                      ),
                      onSubmitted: (value) async {
                        if (value.trim().isEmpty) return;
                        setModalState(() {
                          isSearching = true;
                          searchResults = [];
                        });

                        try {
                          final response = await ApiService.searchFood(value);
                          if (response['success'] == true) {
                            setModalState(() {
                              searchResults = response['results'] ?? [];
                            });
                          }
                        } catch (e) {
                          if (mounted &&
                              !CreditHandler.handlePotentialCreditError(
                                context,
                                e,
                              )) {
                            _showErrorSnackBar('Search failed: $e');
                          }
                        } finally {
                          setModalState(() {
                            isSearching = false;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    if (!isSearching && searchResults.isEmpty)
                      const Expanded(
                        child: Center(
                          child: Text(
                            'Type a food and hit enter to search.',
                            style: TextStyle(color: Colors.white54),
                          ),
                        ),
                      ),
                    if (searchResults.isNotEmpty)
                      Expanded(
                        child: ListView.separated(
                          itemCount: searchResults.length,
                          separatorBuilder: (context, index) => Divider(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                          itemBuilder: (context, index) {
                            final item = searchResults[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                item['food_name'] ?? 'Unknown',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                '${item['calories']} kcal • P: ${item['protein_g']}g • C: ${item['carbs_g']}g • F: ${item['fats_g']}g',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              trailing: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFFF8C00),
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: () async {
                                  Navigator.pop(context); // Close sheet
                                  await _logSelectedManualFood(item);
                                },
                                child: const Text(
                                  'Log',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _logSelectedManualFood(Map<String, dynamic> foodItem) async {
    setState(() {
      _isAnalyzing = true;
      _dataLoaded = false;
      _errorMessage = null;
    });

    try {
      final response = await ApiService.logManualFood(foodItem);

      if (response['success'] == true && response['data'] != null) {
        final data = response['data'];
        setState(() {
          _foodName = data['food_name'] ?? 'Unknown Food';
          _calories = "~${data['calories']} kcal";
          _protein = "${data['protein_g']}g";
          _carbs = "${data['carbs_g']}g";
          _fats = "${data['fats_g']}g";
          _isAnalyzing = false;
          _dataLoaded = true;
        });
      } else {
        setState(() {
          _isAnalyzing = false;
          _errorMessage = response['message'] ?? 'Failed to log food.';
        });
        _showErrorSnackBar(_errorMessage!);
      }
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _errorMessage = 'Error: $e';
      });
      _showErrorSnackBar('Network error or server unavailable.');
    }
  }
}
