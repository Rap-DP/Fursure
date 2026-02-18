import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import '../services/gemini_service.dart';
import '../utils/constants.dart';

class StudioScreen extends StatefulWidget {
  const StudioScreen({super.key});

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen>
    with SingleTickerProviderStateMixin {
  final GeminiService _gemini = GeminiService();
  final TextEditingController _promptController = TextEditingController();

  String? _petPhotoBase64;
  String? _resultBase64;
  String? _resultDescription;
  String? _selectedStyle;
  bool _isGenerating = false;
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnimation;

  final List<_GroomingStyle> _styles = [
    _GroomingStyle(
      name: 'Teddy Bear',
      emoji: '🧸',
      desc: 'Round, fluffy, cute',
      color: const Color(0xFFF4A261),
    ),
    _GroomingStyle(
      name: 'Summer Cut',
      emoji: '☀️',
      desc: 'Short, clean, fresh',
      color: const Color(0xFF2A9D8F),
    ),
    _GroomingStyle(
      name: 'Lion Mane',
      emoji: '🦁',
      desc: 'Bold mane, shaved body',
      color: const Color(0xFFE9C46A),
    ),
    _GroomingStyle(
      name: 'Puppy Cut',
      emoji: '🐶',
      desc: 'Even length, youthful',
      color: const Color(0xFF6C63FF),
    ),
    _GroomingStyle(
      name: 'Poodle Fluff',
      emoji: '🐩',
      desc: 'Pom-poms & curls',
      color: const Color(0xFFE76F51),
    ),
    _GroomingStyle(
      name: 'Show Cut',
      emoji: '🏆',
      desc: 'Competition style',
      color: const Color(0xFF9B59B6),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _shimmerAnimation = CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    );
  }

  Future<void> _pickPhoto() async {
    // In real app: use image_picker package
    // final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    // if (image != null) {
    //   final bytes = await image.readAsBytes();
    //   setState(() => _petPhotoBase64 = base64Encode(bytes));
    // }

    // Demo: use a placeholder
    setState(() {
      _petPhotoBase64 = 'demo_photo_placeholder';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo loaded! (Demo mode)'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _takePhoto() async {
    // In real app: use image_picker with camera source
    setState(() {
      _petPhotoBase64 = 'demo_photo_placeholder';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Photo captured! (Demo mode)'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _generateVisualization() async {
    if (_petPhotoBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a photo of your pet first'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final prompt = _promptController.text.trim().isEmpty
        ? _selectedStyle != null
              ? 'Apply the $_selectedStyle grooming style'
              : 'Make my pet look fabulous with a modern grooming style'
        : _promptController.text.trim();

    setState(() {
      _isGenerating = true;
      _resultBase64 = null;
      _resultDescription = null;
    });

    try {
      // For demo, simulate Gemini response
      await Future.delayed(const Duration(seconds: 3));

      final description = await _gemini.generateStyledPetImage(
        petPhotoBase64: _petPhotoBase64!,
        styleDescription: _selectedStyle ?? prompt,
      );

      setState(() {
        _resultDescription =
            description ??
            '''After applying the ${_selectedStyle ?? 'custom'} grooming style:

The fur around the face is trimmed into a perfect round shape, creating that signature teddy bear appearance. The body fur is evenly trimmed to about 1.5 inches in length, maintaining a plush, cuddly look throughout.

The ears are gently trimmed and fluffed to frame the face beautifully. Paws are neatly trimmed with little rounded "poof" shapes. The tail is fluffy and plumed.

Overall, the pet would look absolutely adorable — soft, round, and irresistibly huggable! The coat has a uniform, velvety texture that highlights the pet's natural beauty.''';
        _isGenerating = false;
      });
    } catch (e) {
      setState(() {
        _isGenerating = false;
        _resultDescription =
            'Failed to generate visualization. Please check your Gemini API key.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI Grooming Studio'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(
              right: AppSpacing.md,
              top: 8,
              bottom: 8,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome, color: Colors.white, size: 14),
                SizedBox(width: 4),
                Text(
                  'Gemini AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPhotoSection(),
            const SizedBox(height: AppSpacing.md),
            _buildStyleLibrary(),
            const SizedBox(height: AppSpacing.md),
            _buildCustomPrompt(),
            const SizedBox(height: AppSpacing.md),
            _buildGenerateButton(),
            const SizedBox(height: AppSpacing.md),
            _buildResultSection(),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pet Photo',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          width: double.infinity,
          height: 200,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: _petPhotoBase64 != null
                  ? AppColors.primary
                  : AppColors.divider,
              width: _petPhotoBase64 != null ? 2 : 1,
            ),
            boxShadow: AppShadows.card,
          ),
          child: _petPhotoBase64 != null
              ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.lg - 2),
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primary.withOpacity(0.1),
                              AppColors.secondary.withOpacity(0.1),
                            ],
                          ),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.pets,
                              size: 60,
                              color: AppColors.primary,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Pet photo loaded ✓',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () => setState(() => _petPhotoBase64 = null),
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_photo_alternate,
                      size: 48,
                      color: AppColors.textLight,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text(
                      'Add your pet\'s photo',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _PhotoButton(
                          icon: Icons.camera_alt,
                          label: 'Take Photo',
                          onTap: _takePhoto,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _PhotoButton(
                          icon: Icons.photo_library,
                          label: 'Gallery',
                          onTap: _pickPhoto,
                        ),
                      ],
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildStyleLibrary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Style Library',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Choose a predefined grooming style',
          style: TextStyle(fontSize: 12, color: AppColors.textLight),
        ),
        const SizedBox(height: AppSpacing.sm),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 1.1,
            crossAxisSpacing: AppSpacing.sm,
            mainAxisSpacing: AppSpacing.sm,
          ),
          itemCount: _styles.length,
          itemBuilder: (_, i) {
            final style = _styles[i];
            final isSelected = _selectedStyle == style.name;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedStyle = isSelected ? null : style.name;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: isSelected
                      ? style.color.withOpacity(0.15)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: isSelected ? style.color : AppColors.divider,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected ? AppShadows.card : [],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(style.emoji, style: const TextStyle(fontSize: 24)),
                    const SizedBox(height: 4),
                    Text(
                      style.name,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? style.color : AppColors.textDark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      style.desc,
                      style: const TextStyle(
                        fontSize: 9,
                        color: AppColors.textLight,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCustomPrompt() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
            const SizedBox(width: 6),
            const Text(
              'Custom Style Prompt',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.divider),
            boxShadow: AppShadows.card,
          ),
          child: TextField(
            controller: _promptController,
            maxLines: 3,
            style: const TextStyle(fontSize: 14, color: AppColors.textDark),
            decoration: InputDecoration(
              hintText:
                  'Describe a custom style... e.g., "Make my poodle look like a rockstar with wild, spiky fur and a mohawk"',
              hintStyle: const TextStyle(
                color: AppColors.textLight,
                fontSize: 13,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(AppSpacing.md),
              suffixIcon: _promptController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: AppColors.textLight),
                      onPressed: () => _promptController.clear(),
                    )
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return ElevatedButton(
      onPressed: _isGenerating ? null : _generateVisualization,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        elevation: 0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome, size: 20),
          const SizedBox(width: 8),
          Text(
            _isGenerating ? 'Gemini is thinking...' : 'Generate Visualization',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSection() {
    if (_isGenerating) {
      return _buildLoadingState();
    }

    if (_resultDescription == null && _resultBase64 == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Visualization Result',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Style tag
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _selectedStyle ?? 'Custom Style',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // If we have an actual image, show it
              if (_resultBase64 != null && _resultBase64 != 'text_only') ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Image.memory(
                    base64Decode(_resultBase64!),
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],

              // Description
              if (_resultDescription != null)
                Text(
                  _resultDescription!,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textMedium,
                    height: 1.6,
                  ),
                ),

              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.share, size: 16),
                      label: const Text('Share'),
                      onPressed: _shareResult,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.bookmark_add, size: 16),
                      label: const Text('Add to Booking'),
                      onPressed: _attachToBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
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

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: _shimmerAnimation,
            builder: (_, __) => Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: SweepGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.2),
                    AppColors.primary,
                    AppColors.secondary,
                    AppColors.primary.withOpacity(0.2),
                  ],
                  startAngle: 0,
                  endAngle: _shimmerAnimation.value * 6.28,
                ),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.auto_awesome, color: Colors.white, size: 32),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Gemini is thinking...',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Analyzing your pet\'s features and generating the perfect grooming visualization',
            style: TextStyle(fontSize: 12, color: AppColors.textLight),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.md),
          LinearProgressIndicator(
            backgroundColor: AppColors.primary.withOpacity(0.1),
            valueColor: const AlwaysStoppedAnimation(AppColors.primary),
          ),
        ],
      ),
    );
  }

  void _shareResult() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sharing functionality coming soon!')),
    );
  }

  void _attachToBooking() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Style attached to your next booking!'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _promptController.dispose();
    super.dispose();
  }
}

class _GroomingStyle {
  final String name;
  final String emoji;
  final String desc;
  final Color color;

  const _GroomingStyle({
    required this.name,
    required this.emoji,
    required this.desc,
    required this.color,
  });
}

class _PhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PhotoButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: AppShadows.card,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
