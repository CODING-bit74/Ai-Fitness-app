import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'payment_screen.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  String _currentPlan = 'free_15';
  String _selectedPlan = 'free_15'; // current active selection
  int _credits = 0;
  bool _isLoading = true;
  bool _isPurchasing = false;

  static const _accent = Color(0xFFFF8C00);
  static const _bg = Color(0xFF0D0D0D);
  static const _card = Color(0xFF131313);

  @override
  void initState() {
    super.initState();
    _fetchCredits();
  }

  Future<void> _fetchCredits() async {
    try {
      final data = await ApiService.getCredits();
      setState(() {
        _credits = data['ai_credits'] ?? 0;
        _currentPlan = data['current_plan'] ?? 'free_15';
        _selectedPlan = _currentPlan; // Default selection to their active one
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading credits: $e')));
      }
    }
  }

  Future<void> _purchaseSelectedPlan() async {
    if (_isPurchasing) return;

    // Default config variables for the payment screen
    String name = 'Credit Pack';
    String price = '₹0';

    if (_selectedPlan == 'pro_250') {
      name = 'Pro Pack (250 Credits)';
      price = '₹399';
    } else if (_selectedPlan == 'elite_yearly') {
      name = 'Elite Pack (3000 Credits)';
      price = '₹3999';
    }

    final bool? paymentSuccess = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PaymentScreen(
          planId: _selectedPlan,
          planName: name,
          planPrice: price,
        ),
      ),
    );

    // If payment screen returns true, refresh credits and plan banner
    if (paymentSuccess == true) {
      _fetchCredits();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Subscription & Billing',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Current Plan Banner ---
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildCurrentPlanBanner(),
            const SizedBox(height: 28),

            // --- Plan Options ---
            _buildSectionHeader('CHOOSE CREDIT PACK', Icons.workspace_premium),
            const SizedBox(height: 16),
            _buildPlanCard(
              id: 'free_15',
              name: 'Free Pack',
              price: '₹0',
              period: 'monthly',
              features: [
                '15 AI Credits / mo',
                'Limited access',
                'Basic voice and text',
              ],
              color: Colors.grey,
              icon: Icons.bolt_outlined,
              isCurrentPlan: _currentPlan == 'free_15',
            ),
            _buildPlanCard(
              id: 'pro_250',
              name: 'Pro Pack',
              price: '₹399',
              period: 'monthly',
              features: [
                '250 AI Credits / mo',
                'Priority AI responses',
                'Full access to all AI tools',
                'Diet & Workout Generation',
              ],
              color: _accent,
              icon: Icons.bolt,
              isPopular: true,
              isCurrentPlan: _currentPlan == 'pro_250',
              hasFreeTrial: true,
              trialText: '1st Month Free',
            ),
            _buildPlanCard(
              id: 'elite_yearly',
              name: 'Elite Pack',
              price: '₹3999',
              period: 'yearly',
              features: [
                '3000 AI Credits / yr',
                'Premium priority queue',
                'Best value for daily users',
                'Unlimited saving and history',
              ],
              color: Colors.purple,
              icon: Icons.diamond_outlined,
              isCurrentPlan: _currentPlan == 'elite_yearly',
              hasFreeTrial: true,
              trialText: '1st Month Free',
            ),

            const SizedBox(height: 12),
            if (_selectedPlan != 'free_15')
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Your first month is completely free. You will not be charged until the trial period ends.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),

            // --- Purchase Button ---
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: (_isPurchasing || _selectedPlan == _currentPlan)
                    ? null
                    : _purchaseSelectedPlan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _selectedPlan == _currentPlan
                      ? Colors.grey.withOpacity(0.5)
                      : _accent,
                  foregroundColor: Colors.white,
                  elevation: _selectedPlan == _currentPlan ? 0 : 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _isPurchasing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _selectedPlan == _currentPlan
                            ? 'Current Plan'
                            : _selectedPlan == 'free_15'
                            ? 'Activate Free Pack'
                            : 'Start Free Trial',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 32),

            if (_currentPlan != 'free_15') ...[
              // --- Billing History ---
              _buildSectionHeader(
                'BILLING HISTORY',
                Icons.receipt_long_outlined,
              ),
              const SizedBox(height: 16),
              _buildBillingItem(
                _currentPlan == 'pro_250'
                    ? 'Pro Plan – Monthly'
                    : _currentPlan == 'elite_yearly'
                    ? 'Elite Plan – Yearly'
                    : 'Free Pack – Monthly',
                _currentPlan == 'pro_250'
                    ? '₹399'
                    : _currentPlan == 'elite_yearly'
                    ? '₹3999'
                    : '₹0',
                'Mar 01, 2026',
                true,
              ),

              const SizedBox(height: 28),

              // --- Payment Method ---
              _buildSectionHeader('PAYMENT METHOD', Icons.credit_card),
              const SizedBox(height: 16),
              _buildPaymentMethod(),

              const SizedBox(height: 32),

              // --- Cancel Subscription ---
              Center(
                child: TextButton(
                  onPressed: () {
                    _showCancelDialog();
                  },
                  child: const Text(
                    'Cancel Subscription',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPlanBanner() {
    List<Color> bannerColors;
    String planName;
    String description;
    String rateText;

    if (_currentPlan == 'pro_250') {
      bannerColors = [const Color(0xFFFF8C00), const Color(0xFFE67E22)];
      planName = 'Pro Plan Active';
      description = 'Priority access to all AI features';
      rateText = '1 / msg';
    } else if (_currentPlan == 'elite_yearly') {
      bannerColors = [Colors.purple, Colors.deepPurple];
      planName = 'Elite Plan Active';
      description = 'Premium access & unlimited saving';
      rateText = 'Priority';
    } else {
      bannerColors = [Colors.blueGrey, Colors.grey];
      planName = 'Free Pack Active';
      description = 'Top up or upgrade to keep using AI features';
      rateText = 'Basic';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bannerColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: bannerColors.first.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.stars_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      planName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$_credits Credits Available',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _PlanStatItem(label: 'Chat', value: rateText),
                _PlanStatItem(
                  label: 'Workout Gen',
                  value: _currentPlan == 'free_15' ? '15 / plan' : '1 / plan',
                ),
                _PlanStatItem(
                  label: 'Diet Gen',
                  value: _currentPlan == 'free_15' ? '15 / plan' : '1 / plan',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _accent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: _accent, size: 18),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildPlanCard({
    required String id,
    required String name,
    required String price,
    required String period,
    required List<String> features,
    required Color color,
    required IconData icon,
    bool isPopular = false,
    bool isCurrentPlan = false,
    bool hasFreeTrial = false,
    String? trialText,
  }) {
    final isSelected = _selectedPlan == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedPlan = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.08) : _card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? color.withOpacity(0.5)
                : Colors.white.withOpacity(0.05),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withOpacity(0.15)
                        : const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: isSelected ? color : Colors.white38,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            name,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white70,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (isCurrentPlan) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: Colors.green.withOpacity(0.5),
                                ),
                              ),
                              child: const Text(
                                'ACTIVE',
                                style: TextStyle(
                                  color: Colors.greenAccent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                          if (isPopular && !isCurrentPlan) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'POPULAR',
                                style: TextStyle(
                                  color: color,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (hasFreeTrial && trialText != null) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blueAccent.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: Colors.blueAccent.withOpacity(0.5),
                            ),
                          ),
                          child: Text(
                            trialText,
                            style: const TextStyle(
                              color: Colors.lightBlueAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            price,
                            style: TextStyle(
                              color: isSelected ? color : Colors.white54,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            period,
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white38
                                  : Colors.white24,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.black,
                      size: 16,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ...features.map(
              (f) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: isSelected ? color : Colors.white24,
                      size: 16,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        f,
                        style: TextStyle(
                          color: isSelected ? Colors.white70 : Colors.white38,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillingItem(
    String title,
    String amount,
    String date,
    bool isPaid,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  date,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethod() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.credit_card,
              color: Colors.white54,
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '•••• •••• •••• 4242',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Visa · Expires 12/28',
                  style: TextStyle(color: Colors.white38, fontSize: 12),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'Change',
              style: TextStyle(
                color: _accent,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Cancel Subscription?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'You will lose access to all Pro features at the end of your current billing cycle.',
          style: TextStyle(color: Colors.white54, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Keep Plan',
              style: TextStyle(color: _accent, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel Plan',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanStatItem extends StatelessWidget {
  final String label;
  final String value;

  const _PlanStatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
      ],
    );
  }
}
