import 'package:flutter/material.dart';
import '../models/pet_model.dart';
import '../utils/constants.dart';

class PetIdCard extends StatelessWidget {
  final Pet pet;
  final VoidCallback? onTap;

  const PetIdCard({super.key, required this.pet, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 30,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              top: -30,
              right: -30,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -20,
              left: 60,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),

            // Card content
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  // Header
                  Row(
                    children: [
                      const Icon(Icons.pets, color: Colors.white, size: 16),
                      const SizedBox(width: 6),
                      const Text(
                        'PawHub Digital Pet ID',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: const Text(
                          'VERIFIED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Main content
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Pet photo
                      Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.4),
                            width: 2,
                          ),
                        ),
                        child: pet.photoUrl != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md - 2,
                                ),
                                child: Image.network(
                                  pet.photoUrl!,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.pets,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    pet.species.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                      const SizedBox(width: AppSpacing.md),

                      // Pet details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pet.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              pet.breed,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _PetDetailRow(
                              icon: Icons.straighten,
                              label: 'Size',
                              value: pet.size.toUpperCase(),
                            ),
                            if (pet.ageInYears != null)
                              _PetDetailRow(
                                icon: Icons.cake,
                                label: 'Age',
                                value: '${pet.ageInYears} yrs',
                              ),
                            _PetDetailRow(
                              icon: Icons.tag,
                              label: 'ID',
                              value: '#${pet.id.padLeft(6, '0')}',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // Bottom divider
                  Container(height: 1, color: Colors.white.withOpacity(0.2)),
                  const SizedBox(height: AppSpacing.md),

                  // QR code section
                  Row(
                    children: [
                      // Simulated QR code
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: _QrCodeSimulation(data: pet.qrCodeData),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Scan QR to view',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'full medical & visit history',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              pet.qrCodeData,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 9,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PetDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _PetDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          Icon(icon, size: 11, color: Colors.white70),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: TextStyle(
              color: Colors.white.withOpacity(0.6),
              fontSize: 11,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QrCodeSimulation extends StatelessWidget {
  final String data;

  const _QrCodeSimulation({required this.data});

  @override
  Widget build(BuildContext context) {
    // Visual QR code simulation using a grid pattern
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: CustomPaint(
        painter: _QrPainter(data: data),
        child: const SizedBox(width: 64, height: 64),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final String data;

  _QrPainter({required this.data});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    canvas.drawColor(Colors.white, BlendMode.src);

    const modules = 7;
    final cellSize = size.width / modules;

    // Generate a simple pseudo-random pattern from data hash
    final hash = data.hashCode;

    // Draw corner squares (QR finder patterns)
    _drawFinderPattern(canvas, paint, 0, 0, cellSize);
    _drawFinderPattern(canvas, paint, modules - 7.0, 0, cellSize);
    _drawFinderPattern(canvas, paint, 0, modules - 7.0, cellSize);

    // Fill center with a pattern
    for (int row = 0; row < modules; row++) {
      for (int col = 0; col < modules; col++) {
        if (_isFinderArea(row, col, modules)) continue;
        final bit = ((hash >> (row * modules + col)) & 1) == 1;
        if (bit) {
          canvas.drawRect(
            Rect.fromLTWH(col * cellSize, row * cellSize, cellSize, cellSize),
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
    // Outer square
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
    // Inner filled square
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
