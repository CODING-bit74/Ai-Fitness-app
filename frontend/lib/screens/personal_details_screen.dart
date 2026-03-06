import 'package:flutter/material.dart';
import 'fitness_goal_screen.dart';

class PersonalDetailsScreen extends StatefulWidget {
  const PersonalDetailsScreen({super.key});

  @override
  State<PersonalDetailsScreen> createState() => _PersonalDetailsScreenState();
}

class _PersonalDetailsScreenState extends State<PersonalDetailsScreen>
    with SingleTickerProviderStateMixin {
  int age = 24;
  double weight = 72.5;
  bool isKg = true;
  int height = 178;
  bool isCm = true;

  late ScrollController _weightScrollController;
  final double _tickWidth = 12.0;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Assuming 20.0 max weight index 0, each tick = 0.5 => 72.5 is index 105
    double initialOffset = 105 * _tickWidth;
    _weightScrollController = ScrollController(
      initialScrollOffset: initialOffset,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _weightScrollController.addListener(() {
        double offset = _weightScrollController.offset;
        int index = (offset / _tickWidth).round();
        if (index < 0) index = 0;
        double newWeight = 20.0 + (index * 0.5);
        if (newWeight != weight) {
          setState(() => weight = newWeight);
        }
      });
      _animationController.forward();
    });
  }

  @override
  void dispose() {
    _weightScrollController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF161618),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              _buildAnimatedItem(
                delay: 0.0,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFF1E1E20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: Color(0xFFFF9800),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'STEP 2 OF 5',
                                style: TextStyle(
                                  color: Color(0xFFFF9800),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              Text(
                                'Personal Details',
                                style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Stack(
                            children: [
                              Container(
                                height: 4,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1E20),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              FractionallySizedBox(
                                widthFactor: 0.4, // Step 2/5
                                child: Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF9800),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.question_mark,
                        color: Colors.white54,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Title
              _buildAnimatedItem(
                delay: 0.1,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Let\'s get to know\nyou.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'This helps our AI tailor your workout and nutrition plans.',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Age Card
              _buildAnimatedItem(
                delay: 0.2,
                child: _buildCard(
                  child: Row(
                    children: [
                      const Text(
                        'Age',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          if (age > 10) setState(() => age--);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(
                                0xFFFF9800,
                              ).withValues(alpha: 0.3),
                            ),
                          ),
                          child: const Icon(
                            Icons.remove,
                            color: Color(0xFFFF9800),
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Text(
                        '$age',
                        style: const TextStyle(
                          color: Color(0xFFFF9800),
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 20),
                      GestureDetector(
                        onTap: () {
                          if (age < 100) setState(() => age++);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFFFF9800),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Weight Card
              _buildAnimatedItem(
                delay: 0.3,
                child: _buildCard(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Weight',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          _buildToggle(
                            option1: 'KG',
                            option2: 'LBS',
                            isFirstSelected: isKg,
                            onChanged: (val) => setState(() => isKg = val),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        weight.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Color(0xFFFF9800),
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildRuler(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Height Card
              _buildAnimatedItem(
                delay: 0.4,
                child: _buildCard(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Height',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          _buildToggle(
                            option1: 'CM',
                            option2: 'FT',
                            isFirstSelected: isCm,
                            onChanged: (val) => setState(() => isCm = val),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '$height',
                            style: const TextStyle(
                              color: Color(0xFFFF9800),
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isCm ? 'cm' : 'ft',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: const Color(0xFFFF9800),
                          inactiveTrackColor: Colors.white.withValues(
                            alpha: 0.1,
                          ),
                          thumbColor: const Color(0xFFFF9800),
                          overlayColor: const Color(
                            0xFFFF9800,
                          ).withValues(alpha: 0.2),
                          trackHeight: 2,
                        ),
                        child: Slider(
                          value: height.toDouble(),
                          min: 100,
                          max: 250,
                          onChanged: (val) =>
                              setState(() => height = val.round()),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [160, 170, 180, 190, 200]
                              .map(
                                (h) => Text(
                                  '$h',
                                  style: TextStyle(
                                    color: Colors.white.withValues(
                                      alpha: h == 180 ? 0.8 : 0.3,
                                    ),
                                    fontSize: 10,
                                    fontWeight: h == 180
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // AI Tip Card
              _buildAnimatedItem(
                delay: 0.5,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9800).withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFFF9800).withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.tips_and_updates,
                        color: Color(0xFFFF9800),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: RichText(
                          text: const TextSpan(
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              height: 1.5,
                            ),
                            children: [
                              TextSpan(
                                text: 'AI Tip: ',
                                style: TextStyle(
                                  color: Color(0xFFFF9800),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'These metrics help me calculate your Basal Metabolic Rate (BMR) for precise calorie targeting.',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Analyze Button
              _buildAnimatedItem(
                delay: 0.6,
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    color: const Color(0xFFFF9800),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF9800).withValues(alpha: 0.2),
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
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FitnessGoalScreen(
                              age: age,
                              weight: weight,
                              weightUnit: isKg ? 'KG' : 'LBS',
                              height: height,
                              heightUnit: isCm ? 'CM' : 'FT',
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(28),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Analyze My Profile',
                            style: TextStyle(
                              color: Color(0xFF161618),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward,
                            color: Color(0xFF161618),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Footer
              _buildAnimatedItem(
                delay: 0.7,
                child: const Center(
                  child: Text(
                    'You can update these details at any time in settings.',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedItem({required double delay, required Widget child}) {
    final double end = (delay + 0.2).clamp(0.0, 1.0);
    return FadeTransition(
      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(delay, end, curve: Curves.easeIn),
        ),
      ),
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
            .animate(
              CurvedAnimation(
                parent: _animationController,
                curve: Interval(delay, end, curve: Curves.easeOutCubic),
              ),
            ),
        child: child,
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E20),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: child,
    );
  }

  Widget _buildToggle({
    required String option1,
    required String option2,
    required bool isFirstSelected,
    required Function(bool) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFF161618),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () => onChanged(true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isFirstSelected
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                option1,
                style: TextStyle(
                  color: isFirstSelected ? Colors.white : Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: () => onChanged(false),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: !isFirstSelected
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                option2,
                style: TextStyle(
                  color: !isFirstSelected ? Colors.white : Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRuler() {
    return SizedBox(
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollEndNotification) {
                double offset = _weightScrollController.offset;
                int index = (offset / _tickWidth).round();
                _weightScrollController.animateTo(
                  index * _tickWidth,
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                );
              }
              return true;
            },
            child: ListView.builder(
              controller: _weightScrollController,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              // Use large enough padding to center the start and end values
              padding: EdgeInsets.symmetric(
                horizontal: MediaQuery.of(context).size.width / 2 - 48,
              ),
              itemCount: 200, // 20.0 to 120.0
              itemBuilder: (context, index) {
                final isTenth = index % 10 == 0;
                final isFifth = index % 5 == 0 && !isTenth;
                final h = isTenth ? 30.0 : (isFifth ? 20.0 : 10.0);
                return Container(
                  width: _tickWidth,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 2,
                    height: h,
                    color: Colors.white.withValues(alpha: isTenth ? 0.3 : 0.1),
                  ),
                );
              },
            ),
          ),
          // Center Pointer
          Container(
            width: 2,
            height: 40,
            color: const Color(0xFFFF9800),
            margin: const EdgeInsets.only(left: 2),
          ),
        ],
      ),
    );
  }
}
