import 'dart:io';
import 'package:flutter/material.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../widgets/ai_coach/coach_avatar_header.dart';
import '../widgets/ai_coach/capabilities_section.dart';
import '../widgets/ai_coach/floating_voice_button.dart';
import '../widgets/ai_coach/voice_wave_painter.dart';
import '../services/api_service.dart';
import 'ai_chat_screen.dart';
import 'ai_notifications_screen.dart';
import 'workout_generation_screen.dart';
import 'ai_body_analysis_screen.dart';
import 'nutrition/diet_planning_screen.dart';
import '../utils/credit_handler.dart';

class AICoachScreen extends StatefulWidget {
  final bool initialVoiceMode;
  const AICoachScreen({super.key, this.initialVoiceMode = false});

  @override
  State<AICoachScreen> createState() => _AICoachScreenState();
}

class _AICoachScreenState extends State<AICoachScreen>
    with TickerProviderStateMixin {
  late bool _isVoiceMode;
  late AnimationController _waveController;
  late AnimationController _screenFadeController;
  String _lastMessage = 'Ready to push limits';
  bool _isLoadingHistory = false;
  Map<String, dynamic>? _userData;
  bool _isLoadingProfile = true;

  // Voice Interaction State
  final AudioRecorder _audioRecorder = AudioRecorder();
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isRecording = false;
  String _coachStatus = 'Ready to push limits';

  @override
  void initState() {
    super.initState();
    _isVoiceMode = widget.initialVoiceMode;
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _screenFadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _screenFadeController.forward();
    _fetchProfile();
    _loadHistory();
  }

  Future<void> _fetchProfile() async {
    try {
      final data = await ApiService.getProfile();
      setState(() {
        _userData = data;
        _isLoadingProfile = false;
      });
    } catch (e) {
      debugPrint('Error fetching profile: $e');
      setState(() => _isLoadingProfile = false);
    }
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoadingHistory = true);
    try {
      final history = await ApiService.getChatHistory();
      if (history.isNotEmpty) {
        setState(() {
          _lastMessage = history.last['content'];
        });
      }
    } catch (e) {
      debugPrint('Error loading history: $e');
    } finally {
      if (mounted) setState(() => _isLoadingHistory = false);
    }
  }

  Future<void> _generatePlan(String type) async {
    if (type.contains('Workout')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const WorkoutGenerationScreen(),
        ),
      );
      return;
    }

    if (type.contains('Diet')) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const DietPlanningScreen()),
      );
      return;
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _screenFadeController.dispose();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<bool> _toggleVoiceMode() async {
    if (!_isVoiceMode) {
      // Entering Voice Mode
      final status = await Permission.microphone.request();
      if (status.isPermanentlyDenied) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Microphone permission permanently denied. Please enable it in system settings.',
              ),
              action: SnackBarAction(
                label: 'Settings',
                onPressed: () => openAppSettings(),
              ),
            ),
          );
        }
        return false;
      }
      if (status != PermissionStatus.granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Microphone permission denied. Please enable it to use voice chat.',
              ),
            ),
          );
        }
        return false;
      }
      setState(() {
        _isVoiceMode = true;
        _coachStatus = 'Ready to listen...';
      });
      return true;
    } else {
      // Exiting Voice Mode
      if (_isRecording) {
        await _stopRecordingAndProcess();
      }
      setState(() {
        _isVoiceMode = false;
      });
      return false;
    }
  }

  Future<void> _handleVoiceButtonClick() async {
    if (!_isVoiceMode) {
      bool activated = await _toggleVoiceMode();
      if (activated) {
        await _startRecording();
      }
      return;
    }

    if (!_isRecording) {
      await _startRecording();
    } else {
      await _stopRecordingAndProcess();
    }
  }

  Future<void> _startRecording() async {
    try {
      if (await _audioRecorder.isRecording()) {
        debugPrint('Recorder is already recording');
        return;
      }

      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/user_input.m4a';
      debugPrint('Starting recording at: $path');

      const config = RecordConfig();
      await _audioRecorder.start(config, path: path);

      setState(() {
        _isRecording = true;
        _coachStatus = 'Listening...';
      });
    } catch (e) {
      debugPrint('Error starting recording: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not start recording: $e')),
        );
      }
    }
  }

  Future<void> _stopRecordingAndProcess() async {
    try {
      debugPrint('Stopping recording...');
      final path = await _audioRecorder.stop();
      debugPrint('Recording stopped, path: $path');
      setState(() {
        _isRecording = false;
        _coachStatus = 'Processing...';
      });

      if (path == null) return;

      // 1. STT
      final transcription = await ApiService.speechToText(path);

      if (transcription.trim().isEmpty) {
        setState(() {
          _lastMessage = "Didn't catch that.";
          _coachStatus = 'Speaking...';
        });

        // Play error message
        final audioBytes = await ApiService.textToSpeech(
          "I didn't quite catch that. Could you please repeat?",
        );
        final tempDir = await getTemporaryDirectory();
        final replyFile = File('${tempDir.path}/ai_reply.mp3');
        await replyFile.writeAsBytes(audioBytes);

        await _audioPlayer.play(DeviceFileSource(replyFile.path));

        _audioPlayer.onPlayerComplete.listen((event) {
          if (mounted) {
            setState(() {
              _coachStatus = 'Ready to push limits';
            });
          }
        });
        return;
      }

      // 2. Chat
      final response = await ApiService.agentChat(transcription);
      final aiReply = response['reply'];

      setState(() {
        _lastMessage = aiReply;
        _coachStatus = 'Speaking...';
      });

      // 3. TTS
      final audioBytes = await ApiService.textToSpeech(aiReply);

      // 4. Playback
      final tempDir = await getTemporaryDirectory();
      final replyFile = File('${tempDir.path}/ai_reply.mp3');
      await replyFile.writeAsBytes(audioBytes);

      await _audioPlayer.play(DeviceFileSource(replyFile.path));

      _audioPlayer.onPlayerComplete.listen((event) {
        if (mounted) {
          setState(() {
            _coachStatus = 'Ready to push limits';
          });
        }
      });
    } catch (e) {
      debugPrint('Error processing voice: $e');
      if (mounted) {
        setState(() => _coachStatus = 'Error occurred');
        CreditHandler.handlePotentialCreditError(context, e);
      }
    }
  }

  Future<void> _selectPersona(String personaId) async {
    if (_userData?['active_coach_id'] == personaId) return;

    // Optimistic Update
    final oldData = _userData;
    final personaImages = {
      'veer': 'assets/images/coach_jax.png',
      'daksha': 'assets/images/ai_agent.png',
      'shanti': 'assets/images/coach_aura.png',
      'vikram': 'assets/images/coach_titan.png',
    };

    setState(() {
      _userData = {
        ...?_userData,
        'active_coach_id': personaId,
        'active_coach': {
          'id': personaId,
          'avatar_url': personaImages[personaId],
        },
      };
    });

    try {
      await ApiService.updateProfile({'active_coach_id': personaId});
      // Sync with backend to get full coach details
      await _fetchProfile();
    } catch (e) {
      if (mounted) {
        setState(() => _userData = oldData);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to update persona: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      body: Stack(
        children: [
          // Background Glow for Voice Mode
          if (_isVoiceMode)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 1.5,
                    colors: [
                      (_userData?['active_coach']?['id'] == 'daksha' ||
                                  _userData?['active_coach']?['id'] ==
                                      'shanti' ||
                                  _userData?['active_coach']?['id'] == 'vikram'
                              ? (_userData?['active_coach']?['id'] == 'daksha'
                                    ? const Color(0xFF00F2FF)
                                    : (_userData?['active_coach']?['id'] ==
                                              'shanti'
                                          ? Colors.purple
                                          : Colors.red))
                              : const Color(0xFF00F2FF))
                          .withValues(alpha: 0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

          SafeArea(
            child: FadeTransition(
              opacity: _screenFadeController,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 150),
                child: _isLoadingProfile
                    ? const Center(child: CircularProgressIndicator())
                    : Column(
                        children: [
                          const SizedBox(height: 20),
                          _buildTopBar(),
                          const SizedBox(height: 40),
                          CoachAvatarHeader(
                            userData: _userData,
                            statusText: _isVoiceMode
                                ? _coachStatus
                                : (_userData?['active_coach']?['id'] == 'daksha'
                                      ? 'Analyzing biometrics...'
                                      : (_userData?['active_coach']?['id'] ==
                                                'shanti'
                                            ? 'Breathe and relax'
                                            : 'Ready to push limits')),
                            isListening: _isRecording,
                            aiCredits: _userData?['ai_credits'] ?? 0,
                          ),
                          const SizedBox(height: 40),
                          if (!_isVoiceMode) ...[
                            _buildLastMessagePreview(),
                            const SizedBox(height: 32),
                            _buildPrimaryActions(),
                            const SizedBox(height: 40),
                            CapabilitiesSection(
                              onCapabilityTap: (title) {
                                if (title.contains('Workout')) {
                                  _generatePlan('Workout Plan');
                                } else if (title.contains('Diet')) {
                                  _generatePlan('Diet Advice');
                                } else if (title.contains('Form')) {
                                  // Launch the newly built AI Body Analysis Scanner Screen
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const AiBodyAnalysisScreen(),
                                    ),
                                  );
                                } else if (title.contains('Voice')) {
                                  _handleVoiceButtonClick();
                                }
                              },
                            ),
                            const SizedBox(height: 40),
                            _buildFastTracks(),
                          ] else ...[
                            const SizedBox(height: 60),
                            _buildVoiceWaveSection(),
                          ],
                        ],
                      ),
              ),
            ),
          ),

          // Floating Voice Button
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingVoiceButton(
                isListening: _isRecording,
                onTap: _handleVoiceButtonClick,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
              GestureDetector(
                onTap: _showAiSettingsMenu,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF00F2FF).withOpacity(0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00F2FF).withOpacity(0.1),
                        blurRadius: 8,
                        spreadRadius: 1,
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
                                : (_userData?['active_coach']?['id'] == 'shanti'
                                      ? 'assets/images/coach_aura.png'
                                      : (_userData?['active_coach']?['id'] ==
                                                'vikram'
                                            ? 'assets/images/coach_titan.png'
                                            : 'assets/images/coach_jax.png')),
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
              ),
            ],
          ),
          IconButton(
            icon: Icon(
              Icons.notifications_none,
              color: Colors.white.withOpacity(0.6),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AiNotificationsScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLastMessagePreview() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          const Icon(Icons.forum_outlined, color: Colors.grey, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'LAST MESSAGE',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isLoadingHistory ? 'Fetching...' : _lastMessage,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          GestureDetector(
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AIChatScreen()),
              );
              _loadHistory();
            },
            child: _buildMainActionButton(
              'Chat with AI',
              Icons.chat_bubble_outline,
              true,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _handleVoiceButtonClick,
                  child: _buildMainActionButton(
                    'Voice Chat',
                    Icons.mic_none,
                    false,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AIChatScreen(),
                      ),
                    );
                  },
                  child: _buildMainActionButton(
                    'Ask Anything',
                    Icons.help_outline,
                    false,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMainActionButton(String label, IconData icon, bool isPrimary) {
    return Container(
      height: isPrimary ? 65 : 55,
      decoration: BoxDecoration(
        color: isPrimary ? const Color(0xFFFF8C00) : const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(30),
        border: isPrimary
            ? null
            : Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isPrimary ? Colors.black : const Color(0xFF00F2FF),
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: isPrimary ? Colors.black : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: isPrimary ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceWaveSection() {
    return Column(
      children: [
        const Text(
          'I\'M LISTENING...',
          style: TextStyle(
            color: Color(0xFF00F2FF),
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 40),
        AnimatedBuilder(
          animation: _waveController,
          builder: (context, child) {
            return SizedBox(
              width: double.infinity,
              height: 100,
              child: CustomPaint(
                painter: VoiceWavePainter(
                  animationValue: _waveController.value,
                  color: const Color(0xFF00F2FF),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFastTracks() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'FAST TRACKS',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => _generatePlan('Workout Plan'),
            child: _buildFastTrackItem(
              'Workout Plan',
              Icons.fitness_center,
              Colors.orange,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => _generatePlan('Diet Advice'),
            child: _buildFastTrackItem(
              'Diet Advice',
              Icons.restaurant,
              Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFastTrackItem(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(25),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.white.withOpacity(0.2)),
        ],
      ),
    );
  }

  void _showAiSettingsMenu() {
    final coaches = [
      {
        'id': 'veer',
        'name': 'Coach Veer',
        'role': 'Elite Performance',
        'image': 'assets/images/coach_jax.png',
      },
      {
        'id': 'daksha',
        'name': 'Daksha AI',
        'role': 'Data Analyst',
        'image': 'assets/images/ai_agent.png',
      },
      {
        'id': 'shanti',
        'name': 'Coach Shanti',
        'role': 'Mindfulness',
        'image': 'assets/images/coach_aura.png',
      },
      {
        'id': 'vikram',
        'name': 'Coach Vikram',
        'role': 'Strength & Power',
        'image': 'assets/images/coach_titan.png',
      },
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      isScrollControlled: true,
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
                const Padding(
                  padding: EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    'Select AI Agent Persona',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ...coaches.map((coach) {
                  final isSelected =
                      _userData?['active_coach_id'] == coach['id'];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    leading: CircleAvatar(
                      backgroundImage: AssetImage(coach['image']!),
                      backgroundColor: Colors.transparent,
                    ),
                    title: Text(
                      coach['name']!,
                      style: TextStyle(
                        color: isSelected
                            ? const Color(0xFF00F2FF)
                            : Colors.white,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      coach['role']!,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 12,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle,
                            color: Color(0xFF00F2FF),
                          )
                        : null,
                    onTap: () {
                      _selectPersona(coach['id']!);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}
