import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'support_chat_screen.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen>
    with SingleTickerProviderStateMixin {
  static const _accent = Color(0xFF00E5FF); // Cyan accent matching AI Agent

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  String _appVersion = "1.0.0";
  String _buildNumber = "1";

  final List<Map<String, dynamic>> _faqs = [
    {
      'question': 'How do I earn AI Credits?',
      'answer':
          'You can earn credits by completing daily workout goals, or purchase them directly in the Subscription & Billing section.',
      'icon': Icons.monetization_on_outlined,
      'isHelpful': null,
    },
    {
      'question': 'Can I use the app offline?',
      'answer':
          'Most workout features work offline, but AI-powered diet planning and voice chat require an active internet connection to process data.',
      'icon': Icons.wifi_off_outlined,
      'isHelpful': null,
    },
    {
      'question': 'How do I connect my Smart Watch?',
      'answer':
          'Go to "Connected Devices" in settings and select "Smart Watch / Band". Make sure your Bluetooth is turned on.',
      'icon': Icons.watch_outlined,
      'isHelpful': null,
    },
    {
      'question': 'What happens if I cancel my subscription?',
      'answer':
          'You will keep your Pro or Elite features until the end of your current billing cycle, after which your account will revert to the Free Pack.',
      'icon': Icons.card_membership_outlined,
      'isHelpful': null,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = info.version;
      _buildNumber = info.buildNumber;
    });
  }

  Future<void> _launchURL(String urlString) async {
    debugPrint('Attempting to launch URL: $urlString');
    final Uri url = Uri.parse(urlString);
    try {
      // First check if it can be launched
      final canLaunch = await canLaunchUrl(url);

      if (canLaunch) {
        final launched = await launchUrl(
          url,
          mode: urlString.startsWith('mailto:')
              ? LaunchMode.externalApplication
              : LaunchMode.externalNonBrowserApplication,
        );

        if (launched) return;
      }

      // Fallback for mailto - Copy to clipboard
      if (urlString.startsWith('mailto:')) {
        final email = urlString.split(':')[1].split('?')[0];
        await Clipboard.setData(ClipboardData(text: email));
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Support email copied to clipboard'),
              backgroundColor: Colors.green,
            ),
          );
        }
        return;
      }

      // Final fallback - try opening in browser anyway for non-mailto links
      if (!urlString.startsWith('mailto:')) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Cannot launch';
      }
    } catch (e) {
      debugPrint('Error launching URL: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Could not open app. Please contact Support@starappai.com',
            ),
            action: SnackBarAction(
              label: 'Copy Email',
              onPressed: () {
                Clipboard.setData(
                  const ClipboardData(text: 'Support@starappai.com'),
                );
              },
            ),
          ),
        );
      }
    }
  }

  void _sendEmail() {
    debugPrint('Preparing email...');
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'Support@starappai.com',
      queryParameters: {
        'subject': 'Support Request - AI Fitness App',
        'body':
            'Hello AI Fitness Support,\n\nI am reaching out regarding [Issue/Question].\n\n---\nDevice Info:\nApp Version: $_appVersion\nBuild: $_buildNumber\nOS: ${Platform.isAndroid ? "Android" : "iOS"}\n---',
      },
    );
    _launchURL(emailLaunchUri.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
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
          'Help & Support',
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
            _buildSupportHeader(),
            const SizedBox(height: 24),
            _buildSearchBar(),
            const SizedBox(height: 32),
            _buildFAQSection(),
            const SizedBox(height: 32),
            _buildContactSection(),
            const SizedBox(height: 48),
            _buildFooter(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF131313).withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _accent.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: _accent.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: -10,
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ScaleTransition(
                scale: _pulseAnimation,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(2), // Reduced padding for image
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                  border: Border.all(color: _accent.withOpacity(0.3)),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/ai_agent.png',
                    width:
                        44, // 32 icon size + 16 total padding from before ≈ 48, using 44
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.support_agent,
                      color: _accent,
                      size: 32,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.black, width: 2),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'How can we help?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'AI Support Live',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF131313),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
          });
        },
        style: const TextStyle(color: Colors.white, fontSize: 14),
        decoration: InputDecoration(
          hintText: 'Search for questions...',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
          prefixIcon: Icon(
            Icons.search,
            color: _accent.withOpacity(0.5),
            size: 20,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildFAQSection() {
    final filteredFaqs = _faqs.where((faq) {
      return faq['question'].toLowerCase().contains(_searchQuery) ||
          faq['answer'].toLowerCase().contains(_searchQuery);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'FREQUENTLY ASKED QUESTIONS',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            if (_searchQuery.isNotEmpty)
              Text(
                '${filteredFaqs.length} results',
                style: const TextStyle(color: _accent, fontSize: 10),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (filteredFaqs.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No results found for "$_searchQuery"',
                style: const TextStyle(color: Colors.white38, fontSize: 13),
              ),
            ),
          )
        else
          ...filteredFaqs.map((faq) => _buildFAQTile(faq)).toList(),
      ],
    );
  }

  Widget _buildFAQTile(Map<String, dynamic> faq) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF131313),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _accent.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(faq['icon'], color: _accent, size: 20),
          ),
          title: Text(
            faq['question'],
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          iconColor: _accent,
          collapsedIconColor: Colors.white54,
          childrenPadding: const EdgeInsets.only(
            left: 56,
            right: 16,
            bottom: 16,
          ),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  faq['answer'],
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(color: Colors.white10),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text(
                      'Was this helpful?',
                      style: TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                    const Spacer(),
                    _buildFeedbackBtn(faq, true),
                    const SizedBox(width: 8),
                    _buildFeedbackBtn(faq, false),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackBtn(Map<String, dynamic> faq, bool isUpvote) {
    final bool isSelected = faq['isHelpful'] == isUpvote;
    return GestureDetector(
      onTap: () {
        setState(() {
          faq['isHelpful'] = isUpvote;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? _accent.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? _accent : Colors.white10),
        ),
        child: Row(
          children: [
            Icon(
              isUpvote
                  ? Icons.thumb_up_alt_outlined
                  : Icons.thumb_down_alt_outlined,
              color: isSelected ? _accent : Colors.white38,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              isUpvote ? 'Yes' : 'No',
              style: TextStyle(
                color: isSelected ? _accent : Colors.white38,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'STILL NEED HELP?',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildContactCard(
                icon: Icons.email_outlined,
                label: 'Email Us',
                subtitle: 'Get help via email',
                onTap: _sendEmail,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildContactCard(
                icon: Icons.chat_bubble_outline,
                label: 'WhatsApp',
                subtitle: 'Chat with us live',
                onTap: () {
                  final text = Uri.encodeComponent(
                    "Hello AI Fitness Support, I need help with...",
                  );
                  _launchURL('https://wa.me/1234567890?text=$text');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildContactCard(
          icon: Icons.auto_awesome_outlined,
          label: 'Chat with AI Support',
          subtitle: 'Instant technical assistance 24/7',
          isFullWidth: true,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const SupportChatScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
    bool isFullWidth = false,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      decoration: BoxDecoration(
        color: const Color(0xFF131313),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            debugPrint('Tapped: $label');
            onTap();
          },
          borderRadius: BorderRadius.circular(16),
          splashColor: _accent.withOpacity(0.1),
          highlightColor: _accent.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _accent.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: _accent, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Image.asset(
            'assets/images/app_logo.png',
            height: 40,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.flash_on, color: _accent, size: 40),
          ),
          const SizedBox(height: 12),
          const Text(
            'AI FITNESS',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Version $_appVersion (Build $_buildNumber)',
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 4),
          const Text(
            '© 2026 AI Fitness Inc. All rights reserved.',
            style: TextStyle(color: Colors.white24, fontSize: 10),
          ),
        ],
      ),
    );
  }
}
