import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';
import '../utils/credit_handler.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  bool _isSending = false;
  Map<String, dynamic>? _userData;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    _loadChatHistory();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadChatHistory() async {
    setState(() => _isLoading = true);
    try {
      final history = await ApiService.getChatHistory();
      setState(() {
        _messages.addAll(
          history.map(
            (m) => {
              'role': m['role'],
              'content': m['content'],
              'time': m['created_at'],
            },
          ),
        );
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        if (!CreditHandler.handlePotentialCreditError(context, e)) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Failed to load history: $e')));
        }
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _fetchProfile() async {
    try {
      final data = await ApiService.getProfile();
      if (mounted) {
        setState(() {
          _userData = data;
        });
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _isSending) return;

    setState(() {
      _messages.add({
        'role': 'user',
        'content': text,
        'time': DateTime.now().toIso8601String(),
      });
      _messageController.clear();
      _isSending = true;
    });
    _scrollToBottom();

    try {
      final response = await ApiService.agentChat(text);
      setState(() {
        _messages.add({
          'role': 'ai',
          'content': response['reply'],
          'time': DateTime.now().toIso8601String(),
        });
        _isSending = false;
      });
      _scrollToBottom();
    } catch (e) {
      setState(() => _isSending = false);
      if (mounted) {
        if (!CreditHandler.handlePotentialCreditError(context, e)) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  void _showAiSettingsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                        _userData?['active_coach']?['avatar_url'] != null
                        ? NetworkImage(_userData!['active_coach']['avatar_url'])
                        : AssetImage(
                                _userData?['active_coach']?['id'] == 'daksha'
                                    ? 'assets/images/ai_agent.png'
                                    : (_userData?['active_coach']?['id'] ==
                                              'shanti'
                                          ? 'assets/images/coach_aura.png'
                                          : (_userData?['active_coach']?['id'] ==
                                                    'vikram'
                                                ? 'assets/images/coach_titan.png'
                                                : 'assets/images/coach_jax.png')),
                              )
                              as ImageProvider,
                    backgroundColor: const Color(0xFF2A1F14),
                  ),
                  title: Text(
                    _userData?['active_coach']?['name'] ?? 'Ai Agent Persona',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    _userData?['active_coach']?['role'] ??
                        'Fitness & Wellness Coach',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  trailing: Icon(
                    Icons.info_outline,
                    color: (_userData?['active_coach']?['id'] == 'daksha'
                        ? const Color(0xFF00F2FF)
                        : (_userData?['active_coach']?['id'] == 'shanti'
                              ? Colors.purple
                              : (_userData?['active_coach']?['id'] == 'vikram'
                                    ? Colors.red
                                    : const Color(0xFFFF8C00)))),
                  ),
                  onTap: () => Navigator.pop(context),
                ),
                const Divider(color: Colors.white10, height: 32),
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  title: const Text(
                    'Clear Chat History',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    // Provide a visual clearing capability
                    setState(() {
                      _messages.clear();
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Chat history cleared temporarily'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            GestureDetector(
              onTap: _showAiSettingsMenu,
              child: AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _pulseAnimation.value,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF00F2FF).withOpacity(
                            0.5 * (_pulseAnimation.value - 1.0) / 0.15,
                          ),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00F2FF).withOpacity(
                              0.3 * (_pulseAnimation.value - 1.0) / 0.15,
                            ),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _userData?['active_coach']?['avatar_url'] != null
                            ? Image.network(
                                _userData!['active_coach']['avatar_url'],
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                _userData?['active_coach']?['id'] == 'daksha'
                                    ? 'assets/images/ai_agent.png'
                                    : (_userData?['active_coach']?['id'] ==
                                              'shanti'
                                          ? 'assets/images/coach_aura.png'
                                          : (_userData?['active_coach']?['id'] ==
                                                    'vikram'
                                                ? 'assets/images/coach_titan.png'
                                                : 'assets/images/coach_jax.png')),
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (_userData?['active_coach']?['name'] ?? 'AI COACH')
                      .toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Always Active',
                  style: TextStyle(
                    color: (_userData?['active_coach']?['id'] == 'daksha'
                        ? const Color(0xFF00F2FF)
                        : (_userData?['active_coach']?['id'] == 'shanti'
                              ? Colors.purpleAccent
                              : (_userData?['active_coach']?['id'] == 'vikram'
                                    ? Colors.redAccent
                                    : const Color(0xFFFF8C00)))),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF00F2FF)),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(20),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final msg = _messages[index];
                      final isAI = msg['role'] == 'ai';
                      return _buildMessageBubble(
                        msg['content'],
                        isAI,
                        msg['time'],
                      );
                    },
                  ),
          ),
          if (_isSending)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'AI is typing...',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(String content, bool isAI, String time) {
    final DateTime dateTime = DateTime.parse(time);
    final String timeStr = DateFormat('jm').format(dateTime);

    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isAI
              ? const Color(0xFF1A1A1A)
              : (_userData?['active_coach']?['id'] == 'daksha'
                    ? const Color(0xFF00F2FF)
                    : (_userData?['active_coach']?['id'] == 'shanti'
                          ? Colors.purple
                          : (_userData?['active_coach']?['id'] == 'vikram'
                                ? Colors.red
                                : const Color(0xFFFF8C00)))),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isAI ? 0 : 20),
            bottomRight: Radius.circular(isAI ? 20 : 0),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              content,
              style: TextStyle(
                color: isAI ? Colors.white : Colors.black,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              timeStr,
              style: TextStyle(
                color: (isAI ? Colors.white : Colors.black).withOpacity(0.5),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: TextField(
                controller: _messageController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Ask anything...',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _sendMessage,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFFFF8C00),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.send, color: Colors.black, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
