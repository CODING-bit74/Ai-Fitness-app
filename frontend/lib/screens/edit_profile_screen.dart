import 'package:flutter/material.dart';
import '../services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;
  final Function(Map<String, dynamic>)? onProfileUpdated;

  const EditProfileScreen({super.key, this.userData, this.onProfileUpdated});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _weightController;
  late TextEditingController _heightController;
  late TextEditingController _ageController;
  late TextEditingController _targetWeightController;

  String _weightUnit = 'kg';
  String _heightUnit = 'cm';
  String? _primaryGoal;
  bool _isSaving = false;
  bool _hasChanges = false;

  final _formKey = GlobalKey<FormState>();

  static const _accentColor = Color(0xFFFF8C00);
  static const _bgColor = Color(0xFF0D0D0D);
  static const _cardColor = Color(0xFF131313);
  static const _inputColor = Color(0xFF1A1A1A);

  @override
  void initState() {
    super.initState();
    final d = widget.userData ?? {};
    _nameController = TextEditingController(text: d['name'] ?? '');
    _bioController = TextEditingController(text: d['bio'] ?? '');
    _weightController = TextEditingController(
      text: (d['weight'] ?? '').toString() == '0'
          ? ''
          : (d['weight'] ?? '').toString(),
    );
    _heightController = TextEditingController(
      text: (d['height'] ?? '').toString() == '0'
          ? ''
          : (d['height'] ?? '').toString(),
    );
    _ageController = TextEditingController(
      text: (d['age'] ?? '').toString() == '0'
          ? ''
          : (d['age'] ?? '').toString(),
    );
    _targetWeightController = TextEditingController(
      text: (d['target_weight'] ?? '').toString() == '0'
          ? ''
          : (d['target_weight'] ?? '').toString(),
    );
    _weightUnit = d['weight_unit'] ?? 'kg';
    _heightUnit = d['height_unit'] ?? 'cm';
    _primaryGoal = d['primary_goal'];

    // Listen for changes
    for (var c in [
      _nameController,
      _bioController,
      _weightController,
      _heightController,
      _ageController,
      _targetWeightController,
    ]) {
      c.addListener(_onFieldChanged);
    }
  }

  void _onFieldChanged() {
    if (!_hasChanges && mounted) {
      setState(() => _hasChanges = true);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      final data = <String, dynamic>{};

      if (_nameController.text.trim().isNotEmpty) {
        data['name'] = _nameController.text.trim();
      }
      if (_bioController.text.trim().isNotEmpty) {
        data['bio'] = _bioController.text.trim();
      }
      if (_weightController.text.trim().isNotEmpty) {
        data['weight'] = double.tryParse(_weightController.text.trim());
      }
      if (_heightController.text.trim().isNotEmpty) {
        data['height'] = int.tryParse(_heightController.text.trim());
      }
      if (_targetWeightController.text.trim().isNotEmpty) {
        data['target_weight'] = double.tryParse(
          _targetWeightController.text.trim(),
        );
      }
      data['weight_unit'] = _weightUnit;
      data['height_unit'] = _heightUnit;
      if (_primaryGoal != null) {
        data['primary_goal'] = _primaryGoal;
      }

      final updatedUser = await ApiService.updateProfile(data);
      if (mounted) {
        widget.onProfileUpdated?.call(updatedUser);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Text('Profile updated successfully!'),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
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
          'Edit Profile',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          if (_hasChanges)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton(
                onPressed: _isSaving ? null : _saveProfile,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: _accentColor,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Save',
                        style: TextStyle(
                          color: _accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- Personal Info Section ---
              _buildSectionHeader('PERSONAL INFO', Icons.person_outline),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                icon: Icons.badge_outlined,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _bioController,
                label: 'Bio',
                icon: Icons.edit_note,
                maxLines: 3,
                hint: 'Tell us about your fitness journey...',
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _ageController,
                label: 'Age',
                icon: Icons.cake_outlined,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 32),

              // --- Body Stats Section ---
              _buildSectionHeader('BODY STATS', Icons.monitor_weight_outlined),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _weightController,
                      label: 'Weight',
                      icon: Icons.fitness_center,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildUnitToggle(
                    value: _weightUnit,
                    options: const ['kg', 'lbs'],
                    onChanged: (v) {
                      setState(() {
                        _weightUnit = v;
                        _hasChanges = true;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _heightController,
                      label: 'Height',
                      icon: Icons.height,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildUnitToggle(
                    value: _heightUnit,
                    options: const ['cm', 'ft'],
                    onChanged: (v) {
                      setState(() {
                        _heightUnit = v;
                        _hasChanges = true;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildTextField(
                controller: _targetWeightController,
                label: 'Target Weight ($_weightUnit)',
                icon: Icons.flag_outlined,
                keyboardType: TextInputType.number,
              ),

              const SizedBox(height: 32),

              // --- Goal Section ---
              _buildSectionHeader('FITNESS GOAL', Icons.emoji_events_outlined),
              const SizedBox(height: 16),
              _buildGoalSelector(),

              const SizedBox(height: 40),

              // --- Save Button ---
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _accentColor,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.black,
                            strokeWidth: 2.5,
                          ),
                        )
                      : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.save_outlined, size: 20),
                            SizedBox(width: 10),
                            Text(
                              'Save Changes',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _accentColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: _accentColor, size: 18),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Icon(icon, color: Colors.white38, size: 20),
          ),
          hintText: hint ?? label,
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.2),
            fontSize: 14,
          ),
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.white.withOpacity(0.4),
            fontSize: 13,
          ),
          floatingLabelStyle: const TextStyle(
            color: _accentColor,
            fontSize: 14,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
        ),
      ),
    );
  }

  Widget _buildUnitToggle({
    required String value,
    required List<String> options,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((option) {
          final isSelected = value == option;
          return GestureDetector(
            onTap: () => onChanged(option),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? _accentColor : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                option,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white54,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGoalSelector() {
    final goals = [
      {'id': 'Lose Weight', 'icon': Icons.trending_down, 'color': Colors.cyan},
      {
        'id': 'Build Muscle',
        'icon': Icons.fitness_center,
        'color': _accentColor,
      },
      {'id': 'Stay Fit', 'icon': Icons.favorite, 'color': Colors.green},
    ];

    return Column(
      children: goals.map((goal) {
        final isSelected = _primaryGoal == goal['id'];
        final color = goal['color'] as Color;
        return GestureDetector(
          onTap: () {
            setState(() {
              _primaryGoal = goal['id'] as String;
              _hasChanges = true;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.1) : _cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? color.withOpacity(0.5)
                    : Colors.white.withOpacity(0.05),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected ? color.withOpacity(0.15) : _inputColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    goal['icon'] as IconData,
                    color: isSelected ? color : Colors.white38,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  goal['id'] as String,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.white54,
                    fontSize: 16,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
                const Spacer(),
                AnimatedOpacity(
                  opacity: isSelected ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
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
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
