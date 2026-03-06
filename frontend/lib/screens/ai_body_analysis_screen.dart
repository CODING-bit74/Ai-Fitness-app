import 'package:flutter/material.dart';
import 'dart:ui'; // For BackdropFilter
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class AiBodyAnalysisScreen extends StatefulWidget {
  const AiBodyAnalysisScreen({super.key});

  @override
  State<AiBodyAnalysisScreen> createState() => _AiBodyAnalysisScreenState();
}

class _AiBodyAnalysisScreenState extends State<AiBodyAnalysisScreen>
    with TickerProviderStateMixin {
  late AnimationController _scannerController;
  late AnimationController _pulseController;
  int _selectedView = 0; // 0=Front, 1=Back, 2=Left, 3=Right
  final Map<int, File?> _viewImages = {};
  final Map<int, Map<String, dynamic>> _viewResults = {};

  bool _isLoading = true;
  bool _isAnalyzing = false;

  // Global/Aggregated metrics
  double _bodyFat = 0.0;
  double _muscleMass = 0.0;
  int _postureScore = 0;
  int _fitnessScore = 0;
  double _weight = 0.0;

  // Progress Trends
  double _weightChange = 0.0;
  double _bodyFatChange = 0.0;
  String _lastScanDate = '---';
  List<double> _weightTrend = [0.5, 0.5, 0.5, 0.5];
  List<double> _bodyFatTrend = [0.5, 0.5, 0.5, 0.5];

  @override
  void initState() {
    super.initState();
    _scannerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _loadLatestScan();
  }

  Future<void> _loadLatestScan() async {
    try {
      final response = await ApiService.getLatestBodyScan();
      if (response['success'] == true) {
        final data = response['data'];
        setState(() {
          _bodyFat = (data['body_fat_percentage'] as num).toDouble();
          _muscleMass = (data['muscle_mass_kg'] as num).toDouble();
          _postureScore = (data['posture_score'] as num).toInt();
          _fitnessScore = (data['fitness_score'] as num).toInt();
          _weight = (data['weight_kg'] as num).toDouble();

          if (response['created_at'] != null) {
            final date = DateTime.parse(response['created_at']);
            _lastScanDate =
                "${_getMonth(date.month)} ${date.day}, ${date.year}";
          }
          _isLoading = false;
        });
        _loadHistory();
      }
    } catch (e) {
      debugPrint('Error loading scan: $e');
      setState(() => _isLoading = false);
    }
  }

  String _getMonth(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  Future<void> _loadHistory() async {
    try {
      final history = await ApiService.getBodyScanHistory();
      if (history.length >= 2) {
        final latest = history[0];
        final previous = history[1];

        setState(() {
          _weightChange =
              (latest['weight_kg'] as num).toDouble() -
              (previous['weight_kg'] as num).toDouble();
          _bodyFatChange =
              (latest['body_fat_percentage'] as num).toDouble() -
              (previous['body_fat_percentage'] as num).toDouble();

          // Generate trend points for bars (simplified normalization)
          _weightTrend = history.reversed.take(4).map((s) {
            double w = (s['weight_kg'] as num).toDouble();
            return (w / 150.0).clamp(0.1, 1.0); // Example normalization
          }).toList();

          _bodyFatTrend = history.reversed.take(4).map((s) {
            double bf = (s['body_fat_percentage'] as num).toDouble();
            return (bf / 40.0).clamp(0.1, 1.0); // Example normalization
          }).toList();

          while (_weightTrend.length < 4) {
            _weightTrend.insert(0, 0.1);
          }
          while (_bodyFatTrend.length < 4) {
            _bodyFatTrend.insert(0, 0.1);
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading history: $e');
    }
  }

  Future<void> _showImageSourceDialog() async {
    if (_isAnalyzing) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFFFF8C00)),
                title: const Text(
                  'Take Photo',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _processImageUpload(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library,
                  color: Color(0xFFFF8C00),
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
            ],
          ),
        );
      },
    );
  }

  Future<void> _processImageUpload(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile == null) return;

    setState(() {
      _viewImages[_selectedView] = File(pickedFile.path);
      _isAnalyzing = true;
    });

    // Speed up scanner animation for dramatic effect
    _scannerController.duration = const Duration(milliseconds: 1500);
    _pulseController.duration = const Duration(milliseconds: 300);
    _scannerController.repeat(reverse: true);
    _pulseController.repeat(reverse: true);

    try {
      final response = await ApiService.uploadBodyScanImage(pickedFile.path);

      // Simulate real processing time
      await Future.delayed(const Duration(seconds: 2));

      if (response['success'] == true) {
        final data = response['data'];
        setState(() {
          _viewImages[_selectedView] = File(pickedFile.path);
          _viewResults[_selectedView] = data;

          // Update global metrics (using the latest scan result for now, or averaging)
          _bodyFat = (data['body_fat_percentage'] as num).toDouble();
          _muscleMass = (data['muscle_mass_kg'] as num).toDouble();
          _postureScore = (data['posture_score'] as num).toInt();
          _fitnessScore = (data['fitness_score'] as num).toInt();
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('AI Image Analysis Complete!'),
              backgroundColor: Color(0xFF00FF41),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error running scan: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to complete analysis: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          // Restore normal animation speeds
          _scannerController.duration = const Duration(seconds: 4);
          _pulseController.duration = const Duration(seconds: 1);
          _scannerController.repeat(reverse: true);
          _pulseController.repeat(reverse: true);
        });
      }
    }
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F), // Deep premium black
      body: Stack(
        children: [
          // Subtle top gradient glow (Black to Dark Brown/Orange)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 300,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF3A1A00).withValues(alpha: 0.4),
                    const Color(0xFF0F0F0F),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAppBar(context),
                    const SizedBox(height: 24),
                    _buildScannerWindow(),
                    if (!_isAnalyzing && !_isLoading) ...[
                      const SizedBox(height: 24),
                      _buildAiPhysiqueSummary(),
                    ],
                    const SizedBox(height: 32),
                    _buildSegmentedControl(),
                    const SizedBox(height: 40),
                    _buildProgressInsightsHeader(),
                    const SizedBox(height: 16),
                    _buildProgressInsightsCard(),
                    const SizedBox(height: 32),
                    _buildRunNewScanButton(),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Row(
      children: [
        IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'JAX BodyScan™',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'REAL-TIME PHYSIQUE INTELLIGENCE',
              style: TextStyle(
                color: const Color(0xFFFF8C00).withValues(alpha: 0.8),
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAiPhysiqueSummary() {
    if (_viewResults.length < 4) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: [
            const Icon(Icons.info_outline, color: Colors.white54, size: 24),
            const SizedBox(height: 12),
            Text(
              'Complete all 4 views (Front, Back, Left, Right) to unlock the full body AI analysis and goal suggestions.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'CURRENT PROGRESS: ${_viewResults.length}/4 VIEWS',
              style: const TextStyle(
                color: Color(0xFFFF8C00),
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    String physiqueFeedback = 'Full body analysis complete.';
    if (_bodyFat < 10) {
      physiqueFeedback =
          'Exceptional lean mass. Muscle definition is highly visible across all views.';
    } else if (_bodyFat < 18) {
      physiqueFeedback =
          'Healthy fat levels with good athletic definition overall.';
    } else if (_bodyFat < 25) {
      physiqueFeedback = 'Average fat levels with moderate muscle visibility.';
    } else {
      physiqueFeedback =
          'Higher fat levels detected. Full body scan suggests entering a dedicated focus phase.';
    }

    String postureFeedback = '';
    if (_postureScore > 85) {
      postureFeedback = 'Excellent spinal alignment across all dimensions.';
    } else if (_postureScore > 75) {
      postureFeedback = 'Good posture, slightly imbalanced in lateral views.';
    } else {
      postureFeedback =
          'Posture needs attention; focus on core stability and corrective exercises.';
    }

    String fitnessFeedback = '';
    if (_fitnessScore > 80) {
      fitnessFeedback = 'High performance level.';
    } else if (_fitnessScore > 60) {
      fitnessFeedback = 'Solid fitness foundation.';
    } else {
      fitnessFeedback = 'Beginning fitness journey.';
    }

    // Goal Suggestion Logic (Aligned with FitnessGoalScreen)
    String goalTitle = 'Stay Fit';
    String goalDesc = 'Focus on maintenance and general health optimization.';

    if (_bodyFat > 22) {
      goalTitle = 'Lose Weight';
      goalDesc = 'Focus on calorie burning and cardiovascular health.';
    } else if (_bodyFat < 18 && _fitnessScore < 85) {
      goalTitle = 'Build Muscle';
      goalDesc = 'Focus on strength training and progressive hypertrophy.';
    } else if (_postureScore < 70) {
      goalTitle = 'Stay Fit';
      goalDesc = 'Priority: Posture correction and core stability.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFFF8C00).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF8C00).withValues(alpha: 0.05),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: Color(0xFFFF8C00),
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'FULL BODY AI SUMMARY',
                style: TextStyle(
                  color: const Color(0xFFFF8C00).withValues(alpha: 0.9),
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$physiqueFeedback $postureFeedback $fitnessFeedback',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF8C00).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFFF8C00),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RECOMMENDED GOAL: $goalTitle',
                        style: const TextStyle(
                          color: Color(0xFFFF8C00),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        goalDesc,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScannerWindow() {
    return Container(
      height: 460,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 30,
            spreadRadius: -5,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(40),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Stack(
            children: [
              // 3D Anatomy Model Animation
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20, right: 40),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                    child: _viewImages[_selectedView] != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.file(
                              _viewImages[_selectedView]!,
                              key: ValueKey<String>(
                                'scanned_image_$_selectedView',
                              ),
                              height: 380,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.asset(
                            _selectedView == 0
                                ? 'assets/images/ai_anatomy.png'
                                : _selectedView == 1
                                ? 'assets/images/ai_anatomy_back.png'
                                : _selectedView == 2
                                ? 'assets/images/ai_anatomy_side.png' // Left
                                : 'assets/images/ai_anatomy_side.png', // Right
                            key: ValueKey<int>(_selectedView),
                            height: 380,
                            fit: BoxFit.contain,
                          ),
                  ),
                ),
              ),

              // Scanner Line Animation
              AnimatedBuilder(
                animation: _scannerController,
                builder: (context, child) {
                  return Positioned(
                    top: 24 + (_scannerController.value * (460 - 48)),
                    left: 24,
                    right: 24,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        color: const Color(0xFF00F2FF).withValues(alpha: 0.7),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xFF00F2FF,
                            ).withValues(alpha: 0.8),
                            blurRadius: 15,
                            spreadRadius: 3,
                          ),
                          BoxShadow(
                            color: const Color(
                              0xFF00F2FF,
                            ).withValues(alpha: 0.4),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Top Bar inside Scanner
              Positioned(
                top: 20,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Timer
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      child: const Text(
                        '00:08',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),

                    // Live AI Analysis Pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              return Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00FF41),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF00FF41).withValues(
                                        alpha: _pulseController.value * 0.8,
                                      ),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Live AI Analysis',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Floating Metrics Panel (Right Side)
              Positioned(
                top: 80,
                right: 16,
                bottom: 20,
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFFFF8C00),
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildPremiumMetricPill(
                            icon: Icons.water_drop_outlined,
                            label: 'Body Fat',
                            value: _bodyFat.toStringAsFixed(1),
                            unit: '%',
                            progress: (_bodyFat / 30.0).clamp(0.0, 1.0),
                          ),
                          _buildPremiumMetricPill(
                            icon: Icons.fitness_center,
                            label: 'Muscle',
                            value: _muscleMass.toStringAsFixed(1),
                            unit: 'kg',
                            progress: (_muscleMass / 100.0).clamp(0.0, 1.0),
                          ),
                          _buildPremiumMetricPill(
                            icon: Icons.accessibility_new_rounded,
                            label: 'Posture',
                            value: _postureScore.toString(),
                            unit: '/100',
                            progress: _postureScore / 100.0,
                          ),
                          _buildPremiumMetricPill(
                            icon: Icons.bolt,
                            label: 'Fitness Score',
                            value: _fitnessScore.toString(),
                            unit: '/100',
                            progress: _fitnessScore / 100.0,
                            isHero: true,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumMetricPill({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    required double progress,
    bool isHero = false,
  }) {
    final highlightColor = isHero ? const Color(0xFFFF8C00) : Colors.white;

    return Container(
      width: 120,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHero
              ? const Color(0xFFFF8C00).withValues(alpha: 0.3)
              : Colors.white.withValues(alpha: 0.05),
        ),
        boxShadow: isHero
            ? [
                BoxShadow(
                  color: const Color(0xFFFF8C00).withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: -5,
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white54, size: 10),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: highlightColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 2),
              Text(
                unit,
                style: TextStyle(
                  color: highlightColor.withValues(alpha: 0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Micro Progress Bar
          Container(
            height: 3,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(1.5),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  color: highlightColor,
                  borderRadius: BorderRadius.circular(1.5),
                  boxShadow: [
                    BoxShadow(
                      color: highlightColor.withValues(alpha: 0.6),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl() {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          _buildSegmentTab('Front', 0),
          _buildSegmentTab('Back', 1),
          _buildSegmentTab('Left', 2),
          _buildSegmentTab('Right', 3),
        ],
      ),
    );
  }

  Widget _buildSegmentTab(String title, int index) {
    final isSelected = _selectedView == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _selectedView = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFF8C00) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: const Color(0xFFFF8C00).withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressInsightsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Text(
          'Progress Insights',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        Text(
          _lastScanDate,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressInsightsCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          _buildInsightRow(
            label: 'Weight Change',
            value: _weightChange.toStringAsFixed(1),
            unit: 'kg',
            percentage:
                '${((_weightChange / (_weight > 0 ? _weight : 1)) * 100).abs().toStringAsFixed(1)}%',
            isDecrease: _weightChange <= 0,
            bars: _weightTrend,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(color: Colors.white10, height: 1),
          ),
          _buildInsightRow(
            label: 'Body Fat Change',
            value: _bodyFatChange.toStringAsFixed(1),
            unit: '%',
            percentage:
                '${((_bodyFatChange / (_bodyFat > 0 ? _bodyFat : 1)) * 100).abs().toStringAsFixed(1)}%',
            isDecrease: _bodyFatChange <= 0,
            bars: _bodyFatTrend,
          ),
        ],
      ),
    );
  }

  Widget _buildInsightRow({
    required String label,
    required String value,
    required String unit,
    required String percentage,
    required bool isDecrease,
    required List<double> bars,
  }) {
    final trendColor = isDecrease
        ? const Color(0xFF00FF41)
        : const Color(0xFFFF3B30);
    final trendIcon = isDecrease ? Icons.trending_down : Icons.trending_up;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(width: 2),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: trendColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(trendIcon, color: trendColor, size: 12),
                      const SizedBox(width: 4),
                      Text(
                        percentage,
                        style: TextStyle(
                          color: trendColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),

        // Premium Mini Bar Chart
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(bars.length, (index) {
            final isLast = index == bars.length - 1;
            return Container(
              width: 12,
              height: 40 * bars[index],
              margin: const EdgeInsets.only(left: 6),
              decoration: BoxDecoration(
                color: isLast
                    ? const Color(0xFFFF8C00)
                    : Colors.white.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildRunNewScanButton() {
    return Container(
      width: double.infinity,
      height: 64,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF8C00), Color(0xFFFF5E00)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF8C00).withValues(alpha: 0.4),
            blurRadius: 24,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _isLoading || _isAnalyzing ? null : _showImageSourceDialog,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
        ),
        child: _isAnalyzing
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Run New Scan',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
      ),
    );
  }
}
