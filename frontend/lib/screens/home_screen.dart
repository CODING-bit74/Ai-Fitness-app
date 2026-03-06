import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/greeting_header.dart';
import '../widgets/workout_card.dart';
import '../widgets/stats_section.dart';
import '../widgets/quick_actions.dart';
import '../widgets/diet_summary.dart';
import '../widgets/ai_recommendation.dart';
import 'workout_screen.dart';
import 'progress_screen.dart';
import 'profile_screen.dart';
import 'ai_coach_screen.dart';
import 'nutrition_scanner_screen.dart';
import 'jax_bodyscan_screen.dart';
import 'workout/workout_session_screen.dart';
import 'workout/daily_summary_screen.dart';
import 'history_screen.dart';
import '../services/health_service.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _animationController;
  late int _selectedIndex;
  Map<String, dynamic>? _homeData;
  bool _isLoading = true;
  String? _errorMessage;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animationController.forward();
    WidgetsBinding.instance.addObserver(this);
    _fetchHomeData();
    _startAutoRefresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint("HomeScreen: App resumed, triggering immediate sync...");
      _fetchHomeData(isBackground: true);
    }
  }

  void _startAutoRefresh() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) _fetchHomeData(isBackground: true);
    });
  }

  Future<void> _fetchHomeData({bool isBackground = false}) async {
    try {
      if (!isBackground) {
        setState(() {
          _isLoading = true;
          _errorMessage = null;
        });
      }

      // 1. Fetch Backend Data
      final data = await ApiService.getHomeData();

      // 2. Fetch Native Health Data (Apple Health/Google Fit)
      bool hasHealthPermissions = await HealthService.requestPermissions();
      debugPrint(
        "HomeScreen: Health permissions status: $hasHealthPermissions",
      );
      if (hasHealthPermissions) {
        final healthStats = await HealthService.fetchDailyStats();
        debugPrint("HomeScreen: Raw health stats: $healthStats");

        // Merge Native Stats, overriding backend defaults
        if (data['daily_stats'] != null) {
          data['daily_stats']['steps'] =
              healthStats['steps'] ?? data['daily_stats']['steps'];
          data['daily_stats']['calories'] =
              healthStats['calories'] ?? data['daily_stats']['calories'];
          data['daily_stats']['heart_rate'] =
              healthStats['heart_rate'] ?? data['daily_stats']['heart_rate'];

          // 3. Sync local Health data back to Backend
          debugPrint("HomeScreen: Syncing to backend: ${data['daily_stats']}");
          await ApiService.logActivity(
            data['daily_stats']['steps'],
            data['daily_stats']['calories'],
            data['daily_stats']['heart_rate'],
          );
        }
      }

      setState(() {
        _homeData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: IndexedStack(
        index: _selectedIndex == -1 ? 0 : _selectedIndex,
        children: [
          _buildHomeBody(),
          const WorkoutScreen(),
          const ProgressScreen(),
          ProfileScreen(
            onProfileUpdated: () {
              _fetchHomeData(isBackground: true);
            },
          ),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _selectedIndex == 0
          ? _buildFloatingAIButton()
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildHomeBody() {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _fetchHomeData,
        color: const Color(0xFFFF8C00),
        backgroundColor: const Color(0xFF1A1A1A),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFFFF8C00)),
              )
            : _errorMessage != null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _fetchHomeData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF8C00),
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            : FadeTransition(
                opacity: _animationController,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 120),
                  child: Column(
                    children: [
                      GreetingHeader(
                        name: _homeData?['name'] ?? 'User',
                        level: _homeData?['level'] ?? 1,
                        profileImageUrl: _homeData?['avatar_url'] != null
                            ? (_homeData!['avatar_url'].startsWith('/')
                                  ? '${ApiService.baseUrl}${_homeData!['avatar_url']}'
                                  : _homeData!['avatar_url'])
                            : 'https://api.dicebear.com/7.x/avataaars/png?seed=${_homeData?['name'] ?? 'User'}',
                        onProfileTap: () => setState(() => _selectedIndex = 3),
                      ),
                      const SizedBox(height: 32),
                      WorkoutCard(
                        title:
                            _homeData?['featured_workout']?['title'] ??
                            'Full Body Workout',
                        duration:
                            _homeData?['featured_workout']?['duration'] ??
                            '45 mins',
                        level:
                            _homeData?['featured_workout']?['level'] ??
                            'Intermediate',
                        imageUrl:
                            _homeData?['featured_workout']?['image_url'] ??
                            'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?auto=format&fit=crop&q=80&w=1000',
                        progress:
                            (_homeData?['featured_workout']?['progress']
                                ?.toDouble() ??
                            0.0),
                        onStart: () {
                          if ((_homeData?['featured_workout']?['progress']
                                      ?.toDouble() ??
                                  0.0) >=
                              1.0) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const DailySummaryScreen(),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const WorkoutSessionScreen(),
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 32),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'DAILY PROGRESS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const HistoryScreen(),
                                ),
                              );
                            },
                            child: const Row(
                              children: [
                                Text(
                                  'VIEW HISTORY',
                                  style: TextStyle(
                                    color: Color(0xFF00F2FF),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: Color(0xFF00F2FF),
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => setState(() => _selectedIndex = 2),
                        child: StatsSection(
                          calories: _homeData?['daily_stats']?['calories'] ?? 0,
                          steps: _homeData?['daily_stats']?['steps'] ?? 0,
                          heartRate:
                              _homeData?['daily_stats']?['heart_rate'] ?? 0,
                        ),
                      ),
                      const SizedBox(height: 32),
                      QuickActions(
                        onStartWorkout: () =>
                            setState(() => _selectedIndex = 1),
                        onAskAI: () => setState(() => _selectedIndex = 2),
                        coachData: _homeData?['active_coach'],
                      ),
                      const SizedBox(height: 32),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const NutritionScannerScreen(),
                            ),
                          );
                        },
                        child: DietSummary(
                          consumed: _homeData?['diet_stats']?['consumed'] ?? 0,
                          goal: _homeData?['diet_stats']?['goal'] ?? 2200,
                          protein: _homeData?['diet_stats']?['protein'] ?? 0,
                          carbs: _homeData?['diet_stats']?['carbs'] ?? 0,
                          fat: _homeData?['diet_stats']?['fats'] ?? 0,
                          consumedProtein:
                              (_homeData?['diet_stats']?['consumed_protein'] ??
                                      0)
                                  .toInt(),
                          consumedCarbs:
                              (_homeData?['diet_stats']?['consumed_carbs'] ?? 0)
                                  .toInt(),
                          consumedFats:
                              (_homeData?['diet_stats']?['consumed_fats'] ?? 0)
                                  .toInt(),
                        ),
                      ),
                      const SizedBox(height: 32),
                      _buildQuickAIChat(),
                      const SizedBox(height: 32),
                      _buildBodyscanButton(),
                      const SizedBox(height: 32),
                      AIRecommendation(
                        text:
                            _homeData?['recommendation']?['text'] ??
                            'Incorporate at least 30 minutes of moderate exercise today.',
                        coachData: _homeData?['active_coach'],
                        aiCredits: _homeData?['ai_credits'] ?? 0,
                        currentPlan: _homeData?['current_plan'] ?? 'free_15',
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildBodyscanButton() {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const JaxBodyscanScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _homeData?['active_coach']?['id'] == 'daksha'
                ? [const Color(0xFF00F2FF), const Color(0xFF0077B6)]
                : (_homeData?['active_coach']?['id'] == 'shanti'
                      ? [Colors.purple, Colors.deepPurple]
                      : (_homeData?['active_coach']?['id'] == 'vikram'
                            ? [Colors.red, Colors.redAccent]
                            : [
                                const Color(0xFFFF8C00),
                                const Color(0xFFE67E22),
                              ])),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color:
                  (_homeData?['active_coach']?['id'] == 'daksha'
                          ? const Color(0xFF00F2FF)
                          : (_homeData?['active_coach']?['id'] == 'shanti'
                                ? Colors.purple
                                : (_homeData?['active_coach']?['id'] == 'vikram'
                                      ? Colors.red
                                      : const Color(0xFFFF8C00))))
                      .withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${(_homeData?['active_coach']?['name'] ?? 'JAX').toUpperCase()} LIVE BODYSCAN',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Real-time form monitoring',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.camera_front, color: Colors.white, size: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAIChat() {
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = 2),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFF00F2FF).withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: _homeData?['active_coach']?['id'] == 'daksha'
                  ? const AssetImage('assets/images/ai_agent.png')
                  : (_homeData?['active_coach']?['id'] == 'shanti'
                        ? const AssetImage('assets/images/coach_aura.png')
                        : (_homeData?['active_coach']?['id'] == 'vikram'
                              ? const AssetImage(
                                  'assets/images/coach_titan.png',
                                )
                              : const AssetImage(
                                  'assets/images/coach_jax.png',
                                ))),
              backgroundColor: Colors.black,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: IgnorePointer(
                child: TextField(
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText:
                        'Ask ${_homeData?['active_coach']?['name'] ?? 'AI Agent'} anything...',
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.3),
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.mic_none,
                color: (_homeData?['active_coach']?['id'] == 'daksha'
                    ? const Color(0xFF00F2FF)
                    : (_homeData?['active_coach']?['id'] == 'shanti'
                          ? Colors.purpleAccent
                          : (_homeData?['active_coach']?['id'] == 'vikram'
                                ? Colors.redAccent
                                : const Color(0xFFFF8C00)))),
                size: 20,
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) =>
                        const AICoachScreen(initialVoiceMode: true),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingAIButton() {
    return Container(
      width: 70,
      height: 70,
      margin: const EdgeInsets.only(top: 30),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: (_homeData?['active_coach']?['id'] == 'daksha'
            ? const Color(0xFF00F2FF)
            : (_homeData?['active_coach']?['id'] == 'shanti'
                  ? Colors.purple
                  : (_homeData?['active_coach']?['id'] == 'vikram'
                        ? Colors.red
                        : const Color(0xFFFF8C00)))),
        boxShadow: [
          BoxShadow(
            color:
                (_homeData?['active_coach']?['id'] == 'daksha'
                        ? const Color(0xFF00F2FF)
                        : (_homeData?['active_coach']?['id'] == 'shanti'
                              ? Colors.purple
                              : (_homeData?['active_coach']?['id'] == 'vikram'
                                    ? Colors.red
                                    : const Color(0xFFFF8C00))))
                    .withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const AICoachScreen()),
            );
          },
          customBorder: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
              ),
              child: ClipOval(
                child: Image.asset(
                  _homeData?['active_coach']?['id'] == 'daksha'
                      ? 'assets/images/ai_agent.png'
                      : (_homeData?['active_coach']?['id'] == 'shanti'
                            ? 'assets/images/coach_aura.png'
                            : (_homeData?['active_coach']?['id'] == 'vikram'
                                  ? 'assets/images/coach_titan.png'
                                  : 'assets/images/coach_jax.png')),
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.home_filled, 'HOME'),
          _buildNavItem(1, Icons.fitness_center, 'WORKOUT'),
          const SizedBox(width: 70), // Space for FAB
          _buildNavItem(2, Icons.bar_chart, 'PROGRESS'),
          _buildNavItem(3, Icons.person, 'PROFILE'),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isSelected = _selectedIndex == index;
    final Color color = isSelected ? const Color(0xFFFF8C00) : Colors.grey;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
