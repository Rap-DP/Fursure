import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pet_provider.dart';
import '../models/pet_model.dart';
import '../widgets/pet_id_card.dart';
import '../utils/constants.dart';
import '../routes.dart';

class PetIdScreen extends StatefulWidget {
  const PetIdScreen({super.key});

  @override
  State<PetIdScreen> createState() => _PetIdScreenState();
}

class _PetIdScreenState extends State<PetIdScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _cardFlipController;
  bool _isFlipped = false;

  @override
  void initState() {
    super.initState();
    _cardFlipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    context.read<PetProvider>().loadPets();
  }

  void _flipCard() {
    setState(() => _isFlipped = !_isFlipped);
    if (_isFlipped) {
      _cardFlipController.forward();
    } else {
      _cardFlipController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Digital Pet ID'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sharing pet ID...')),
              );
            },
          ),
        ],
      ),
      body: Consumer<PetProvider>(
        builder: (_, provider, __) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (provider.pets.isEmpty) {
            return _buildEmptyState(context);
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.md),
                _buildPetSelector(provider),
                const SizedBox(height: AppSpacing.lg),
                if (provider.selectedPet != null) ...[
                  _buildCard(provider.selectedPet!),
                  const SizedBox(height: AppSpacing.sm),
                  _buildFlipHint(),
                  const SizedBox(height: AppSpacing.lg),
                  _buildHealthBadges(provider),
                  const SizedBox(height: AppSpacing.md),
                  _buildQuickStats(provider.selectedPet!),
                  const SizedBox(height: AppSpacing.md),
                  _buildActionButtons(context),
                ],
                const SizedBox(height: 60),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPetSelector(PetProvider provider) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: provider.pets.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, i) {
          final pet = provider.pets[i];
          final isSelected = provider.selectedPet?.id == pet.id;
          return GestureDetector(
            onTap: () => provider.selectPet(pet),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                gradient: isSelected ? AppColors.primaryGradient : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.full),
                border: Border.all(
                  color: isSelected ? Colors.transparent : AppColors.divider,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.pets,
                    size: 14,
                    color: isSelected ? Colors.white : AppColors.textLight,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    pet.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard(Pet pet) {
    return GestureDetector(
      onTap: _flipCard,
      child: AnimatedBuilder(
        animation: _cardFlipController,
        builder: (_, __) {
          final angle = _cardFlipController.value * 3.14159;
          final showFront = angle < 1.5707;
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            alignment: Alignment.center,
            child: showFront
                ? PetIdCard(pet: pet)
                : Transform(
                    transform: Matrix4.identity()..rotateY(3.14159),
                    alignment: Alignment.center,
                    child: _buildCardBack(pet),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildCardBack(Pet pet) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Emergency Contact',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(Icons.emergency, color: AppColors.secondary, size: 18),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _BackInfoRow(label: 'Owner', value: 'Pet Parent Name'),
          _BackInfoRow(label: 'Phone', value: '+63 9XX XXX XXXX'),
          _BackInfoRow(label: 'Vet', value: 'PawCare Veterinary'),
          _BackInfoRow(label: 'Vet Phone', value: '+63 2 XXX XXXX'),
          const SizedBox(height: AppSpacing.md),
          Container(height: 1, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Blood Type / Special Notes',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Allergic to NSAIDs',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Text(
                  'pawhub.app',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFlipHint() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.touch_app, size: 14, color: AppColors.textLight),
        const SizedBox(width: 4),
        Text(
          'Tap card to see ${_isFlipped ? 'front' : 'back'}',
          style: const TextStyle(fontSize: 12, color: AppColors.textLight),
        ),
      ],
    );
  }

  Widget _buildHealthBadges(PetProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          _HealthBadge(
            icon: Icons.vaccines,
            label: 'Vaccines',
            count: provider.dueSoonVaccineCount + provider.expiredVaccineCount,
            isWarning: provider.expiredVaccineCount > 0,
            onTap: () => Navigator.pushNamed(context, AppRoutes.vaccination),
          ),
          const SizedBox(width: AppSpacing.sm),
          _HealthBadge(
            icon: Icons.favorite,
            label: 'Health',
            status: 'Good',
            isGood: true,
          ),
          const SizedBox(width: AppSpacing.sm),
          _HealthBadge(
            icon: Icons.calendar_today,
            label: 'Next Visit',
            status: 'In 14d',
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(Pet pet) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pet Details',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _DetailItem(
                    icon: Icons.pets,
                    label: 'Species',
                    value: pet.species,
                  ),
                ),
                Expanded(
                  child: _DetailItem(
                    icon: Icons.straighten,
                    label: 'Size',
                    value: pet.size,
                  ),
                ),
                Expanded(
                  child: _DetailItem(
                    icon: Icons.cake,
                    label: 'Age',
                    value: pet.ageInYears != null
                        ? '${pet.ageInYears} yrs'
                        : 'N/A',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.download, size: 16),
              label: const Text('Download'),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Downloading ID card...')),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.qr_code, size: 16),
              label: const Text('Show QR'),
              onPressed: _showQrDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showQrDialog() {
    final pet = context.read<PetProvider>().selectedPet;
    if (pet == null) return;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pet QR Code',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Scan at the grooming shop to\nview ${pet.name}\'s full history',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textLight,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: AppShadows.elevated,
                ),
                child: CustomPaint(
                  painter: _LargeQrPainter(data: pet.qrCodeData),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.pets, size: 80, color: AppColors.textLight),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'No pets added yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Add your first pet to create their digital ID',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textLight),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cardFlipController.dispose();
    super.dispose();
  }
}

// ─── Helper Widgets ──────────────────────────────────────────────────────────

class _BackInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _BackInfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HealthBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? count;
  final String? status;
  final bool isWarning;
  final bool isGood;
  final VoidCallback? onTap;

  const _HealthBadge({
    required this.icon,
    required this.label,
    this.count,
    this.status,
    this.isWarning = false,
    this.isGood = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = isWarning
        ? AppColors.danger
        : isGood
        ? AppColors.success
        : AppColors.primary;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                count != null
                    ? '$count alert${count != 1 ? 's' : ''}'
                    : status!,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10,
                  color: AppColors.textLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(height: 4),
        Text(
          value.toUpperCase(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textLight),
        ),
      ],
    );
  }
}

class _LargeQrPainter extends CustomPainter {
  final String data;

  _LargeQrPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    canvas.drawColor(Colors.white, BlendMode.src);

    const modules = 10;
    final cellSize = size.width / modules;
    final hash = data.hashCode;

    // Draw finder patterns (corners)
    _drawFinderPattern(canvas, paint, 0, 0, cellSize);
    _drawFinderPattern(canvas, paint, modules - 7.0, 0, cellSize);
    _drawFinderPattern(canvas, paint, 0, modules - 7.0, cellSize);

    for (int row = 0; row < modules; row++) {
      for (int col = 0; col < modules; col++) {
        if (_isFinderArea(row, col, modules)) continue;
        final bit = ((hash >> ((row * modules + col) % 32)) & 1) == 1;
        if (bit) {
          canvas.drawRect(
            Rect.fromLTWH(
              col * cellSize + 1,
              row * cellSize + 1,
              cellSize - 2,
              cellSize - 2,
            ),
            paint,
          );
        }
      }
    }
  }

  void _drawFinderPattern(
    Canvas canvas,
    Paint paint,
    double col,
    double row,
    double cell,
  ) {
    final outer = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = cell;
    canvas.drawRect(
      Rect.fromLTWH(
        col * cell + cell / 2,
        row * cell + cell / 2,
        6 * cell - cell,
        6 * cell - cell,
      ),
      outer,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        col * cell + 2 * cell,
        row * cell + 2 * cell,
        2 * cell,
        2 * cell,
      ),
      paint,
    );
  }

  bool _isFinderArea(int row, int col, int modules) {
    if (row < 7 && col < 7) return true;
    if (row < 7 && col >= modules - 7) return true;
    if (row >= modules - 7 && col < 7) return true;
    return false;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
