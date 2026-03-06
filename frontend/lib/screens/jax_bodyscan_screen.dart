import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import 'dart:io';

class JaxBodyscanScreen extends StatefulWidget {
  const JaxBodyscanScreen({super.key});

  @override
  State<JaxBodyscanScreen> createState() => _JaxBodyscanScreenState();
}

class _JaxBodyscanScreenState extends State<JaxBodyscanScreen> {
  File? _selectedImage;
  bool _isUploading = false;
  Map<String, dynamic>? _scanResults;
  String _selectedTab = 'Front';

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _scanResults = null;
        });
        _uploadImage(image.path);
      }
    } catch (e) {
      _showError('Failed to pick image: $e');
    }
  }

  Future<void> _uploadImage(String filePath) async {
    setState(() => _isUploading = true);

    try {
      final response = await ApiService.uploadBodyScanImage(filePath);
      if (mounted) {
        setState(() {
          _scanResults = response['data'];
          _isUploading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);
        _showError('Failed to analyze scan: $e');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'JAX BodyScan™',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 20,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              'REAL-TIME PHYSIQUE INTELLIGENCE',
              style: TextStyle(
                color: Color(0xFFFF9800),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Scanner Container
            GestureDetector(
              onTap: _scanResults == null && !_isUploading
                  ? () => _showImageSourceDialog()
                  : null,
              child: Container(
                height: MediaQuery.of(context).size.height * 0.55,
                decoration: BoxDecoration(
                  color: const Color(0xFF141414),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E5FF).withValues(alpha: 0.1),
                      blurRadius: 40,
                      spreadRadius: 0,
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                    width: 1,
                  ),
                ),
                child: Stack(
                  children: [
                    // Background Image
                    if (_selectedImage != null)
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(32),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(_selectedImage!, fit: BoxFit.cover),
                              // Gradient Overlay to make text readable
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                    colors: [
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.8),
                                    ],
                                    stops: const [0.3, 1.0],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.camera_alt_outlined,
                              color: Colors.white.withValues(alpha: 0.3),
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'TAP TO UPLOAD',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.5),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),

                    // Top Bar (Analysis Status & Timer)
                    Positioned(
                      top: 20,
                      left: 20,
                      right: 20,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              '00:08', // Decorative timer
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _isUploading
                                    ? const Color(0xFF00E5FF)
                                    : Colors.transparent,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: _isUploading
                                        ? const Color(0xFF00E5FF)
                                        : const Color(0xFF00E676),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: _isUploading
                                            ? const Color(
                                                0xFF00E5FF,
                                              ).withValues(alpha: 0.6)
                                            : const Color(
                                                0xFF00E676,
                                              ).withValues(alpha: 0.6),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isUploading
                                      ? 'Analyzing...'
                                      : (_scanResults != null
                                            ? 'Live AI Analysis'
                                            : 'Awaiting Scan'),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Metrics Overlay (Right Side)
                    if (_isUploading)
                      Center(
                        child: CircularProgressIndicator(
                          color: const Color(0xFF00E5FF),
                        ),
                      )
                    else if (_scanResults != null)
                      Positioned(
                        right: 20,
                        top: 80,
                        bottom: 40,
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _buildFloatingMetricCard(
                                icon: Icons.water_drop_outlined,
                                title: 'BODY FAT',
                                value:
                                    '${_scanResults!['body_fat_percentage']}',
                                unit: '%',
                                progress:
                                    (_scanResults!['body_fat_percentage']
                                            as num)
                                        .toDouble() /
                                    40.0,
                              ),
                              const SizedBox(height: 12),
                              _buildFloatingMetricCard(
                                icon: Icons.fitness_center,
                                title: 'MUSCLE',
                                value: '${_scanResults!['muscle_mass_kg']}',
                                unit: 'kg',
                                progress:
                                    (_scanResults!['muscle_mass_kg'] as num)
                                        .toDouble() /
                                    100.0,
                              ),
                              const SizedBox(height: 12),
                              _buildFloatingMetricCard(
                                icon: Icons.accessibility_new,
                                title: 'POSTURE',
                                value: '${_scanResults!['posture_score']}',
                                unit: '/100',
                                progress:
                                    (_scanResults!['posture_score'] as num)
                                        .toDouble() /
                                    100.0,
                              ),
                              const SizedBox(height: 12),
                              _buildFloatingMetricCard(
                                icon: Icons.bolt,
                                title: 'FITNESS SCORE',
                                value: '${_scanResults!['fitness_score']}',
                                unit: '/100',
                                progress:
                                    (_scanResults!['fitness_score'] as num)
                                        .toDouble() /
                                    100.0,
                                isPrimary: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Front / Side / Back Tabs
            Container(
              height: 50,
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  _buildTab('Front', isSelected: _selectedTab == 'Front'),
                  _buildTab('Side', isSelected: _selectedTab == 'Side'),
                  _buildTab('Back', isSelected: _selectedTab == 'Back'),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Progress Insights Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Progress Insights',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Dec 12, 2023', // Decorative date, could use actual date later
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Detailed Report / Insights Container
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF141414),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weight Change',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_scanResults != null)
                    _buildInsightRow()
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20.0),
                      child: Text(
                        'Upload a scan to view detailed progression insights.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 14,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 48), // Padding at bottom
            // Retain the ability to upload a new scan if one is already showing
            if (_scanResults != null && !_isUploading)
              Center(
                child: TextButton.icon(
                  onPressed: _showImageSourceDialog,
                  icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF)),
                  label: const Text(
                    'RE-SCAN',
                    style: TextStyle(
                      color: Color(0xFF00E5FF),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingMetricCard({
    required IconData icon,
    required String title,
    required String value,
    required String unit,
    required double progress,
    bool isPrimary = false,
  }) {
    final Color accentColor = isPrimary
        ? const Color(0xFFFF9800)
        : Colors.white;

    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPrimary
              ? const Color(0xFFFF9800).withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white.withValues(alpha: 0.5), size: 12),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2.0),
                child: Text(
                  unit,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress Bar
          Container(
            height: 3,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(1.5),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(1.5),
                  boxShadow: isPrimary
                      ? [
                          BoxShadow(
                            color: accentColor.withValues(alpha: 0.5),
                            blurRadius: 4,
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String title, {required bool isSelected}) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = title),
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFF9800) : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
          ),
          alignment: Alignment.center,
          child: Text(
            title,
            style: TextStyle(
              color: isSelected
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.5),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInsightRow() {
    // Generate text based on metrics matching previous body report logic

    String statusStr =
        (_scanResults!['suggestion'] as String?)?.toUpperCase() ??
        'MAINTAINING';
    Color statusColor = Colors.grey;

    if (statusStr.contains('CUT')) {
      statusColor = const Color(0xFFFF9800);
    } else if (statusStr.contains('LEAN') ||
        statusStr.contains('OPTIMAL') ||
        statusStr.contains('MAINTAIN')) {
      statusColor = const Color(0xFF00E676);
    } else if (statusStr.contains('BULK') || statusStr.contains('MUSCLE')) {
      statusColor = const Color(0xFF2196F3);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              '-2.1', // Decorative stat matching reference image
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Text(
                'kg',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Spacer(),
            // Decorative mini bar chart
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildMiniBar(12, color: Colors.white.withValues(alpha: 0.2)),
                _buildMiniBar(18, color: Colors.white.withValues(alpha: 0.2)),
                _buildMiniBar(14, color: Colors.white.withValues(alpha: 0.2)),
                _buildMiniBar(8, color: statusColor),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: statusColor.withValues(alpha: 0.3)),
          ),
          child: Text(
            statusStr,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w800,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _scanResults!['summary'] ??
              'Analyzing your physique for personalized insights...',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.7),
            height: 1.5,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildMiniBar(double height, {required Color color}) {
    return Container(
      margin: const EdgeInsets.only(left: 4),
      width: 6,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141414),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'SELECT SCAN SOURCE',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 24),
            ListTile(
              leading: const Icon(Icons.camera_alt, color: Color(0xFF00E5FF)),
              title: const Text(
                'Take a Photo',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            Divider(color: Colors.white.withValues(alpha: 0.1)),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: Color(0xFF00E5FF),
              ),
              title: const Text(
                'Choose from Gallery',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
