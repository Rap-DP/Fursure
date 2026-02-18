import 'package:flutter/material.dart';
import '../models/vaccine_model.dart';
import '../utils/constants.dart';

class VaccineTile extends StatelessWidget {
  final Vaccine vaccine;
  final VoidCallback? onUploadProof;
  final bool isFirst;
  final bool isLast;

  const VaccineTile({
    super.key,
    required this.vaccine,
    this.onUploadProof,
    this.isFirst = false,
    this.isLast = false,
  });

  Color get _statusColor {
    switch (vaccine.status) {
      case VaccineStatus.done:
        return AppColors.success;
      case VaccineStatus.dueSoon:
        return AppColors.warning;
      case VaccineStatus.expired:
        return AppColors.danger;
      case VaccineStatus.notGiven:
        return AppColors.textLight;
    }
  }

  IconData get _statusIcon {
    switch (vaccine.status) {
      case VaccineStatus.done:
        return Icons.check_circle;
      case VaccineStatus.dueSoon:
        return Icons.warning_amber;
      case VaccineStatus.expired:
        return Icons.error;
      case VaccineStatus.notGiven:
        return Icons.radio_button_unchecked;
    }
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          SizedBox(
            width: 40,
            child: Column(
              children: [
                if (!isFirst)
                  Container(
                    width: 2,
                    height: 12,
                    color: AppColors.divider,
                  )
                else
                  const SizedBox(height: 12),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: _statusColor, width: 2),
                  ),
                  child: Icon(
                    _statusIcon,
                    color: _statusColor,
                    size: 14,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.divider,
                    ),
                  )
                else
                  const SizedBox(height: 12),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),

          // Content
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(AppRadius.md),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          vaccine.name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(AppRadius.full),
                        ),
                        child: Text(
                          vaccine.statusLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vaccine.description,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textLight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (vaccine.lastGiven != null) ...[
                        _InfoChip(
                          icon: Icons.event_available,
                          label:
                              'Given: ${_formatDate(vaccine.lastGiven!)}',
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (vaccine.nextDue != null)
                        _InfoChip(
                          icon: Icons.calendar_today,
                          label: vaccine.nextDueLabel,
                          color: _statusColor,
                        ),
                    ],
                  ),
                  if (vaccine.vetClinic != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.local_hospital,
                          size: 12,
                          color: AppColors.textLight,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          vaccine.vetClinic!,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (vaccine.photoProofUrl != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.attachment,
                            size: 12, color: AppColors.primary),
                        const SizedBox(width: 4),
                        Text(
                          'Proof uploaded',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (onUploadProof != null) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: onUploadProof,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.primary),
                          borderRadius:
                              BorderRadius.circular(AppRadius.full),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.upload, size: 14, color: AppColors.primary),
                            SizedBox(width: 4),
                            Text(
                              'Upload Proof',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}