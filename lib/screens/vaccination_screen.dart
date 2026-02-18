import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pet_provider.dart';
import '../models/vaccine_model.dart';
import '../services/gemini_service.dart';
import '../widgets/vaccine_tile.dart';
import '../utils/constants.dart';

class VaccinationScreen extends StatefulWidget {
  const VaccinationScreen({super.key});

  @override
  State<VaccinationScreen> createState() => _VaccinationScreenState();
}

class _VaccinationScreenState extends State<VaccinationScreen> {
  final GeminiService _gemini = GeminiService();
  bool _isExtractingData = false;
  Map<String, dynamic>? _extractedData;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pet = context.read<PetProvider>().selectedPet;
      if (pet != null) {
        context.read<PetProvider>().loadVaccines(pet.id);
      }
    });
  }

  Future<void> _uploadVetRecord() async {
    // In real app, use image_picker to capture or select image
    // Then base64 encode and send to Gemini

    setState(() {
      _isExtractingData = true;
      _extractedData = null;
    });

    // Show picker options
    final method = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Upload Vet Record',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(Icons.camera_alt, color: AppColors.primary),
              ),
              title: const Text(
                'Take Photo',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Snap your vet record'),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.photo_library,
                  color: AppColors.primary,
                ),
              ),
              title: const Text(
                'From Gallery',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Choose existing photo'),
              onTap: () => Navigator.pop(context, 'gallery'),
            ),
          ],
        ),
      ),
    );

    if (method == null) {
      setState(() => _isExtractingData = false);
      return;
    }

    // Simulate extraction (in real app, pass actual image base64)
    await Future.delayed(const Duration(seconds: 2));

    final simulatedData = {
      'pet_name': 'Max',
      'vaccines': [
        {
          'name': 'Rabies',
          'date_given': '2024-03-10',
          'next_due': '2025-03-10',
          'vet_clinic': 'PawCare Veterinary Clinic',
          'batch_number': 'RB-2024-001',
        },
        {
          'name': 'DHPP',
          'date_given': '2024-01-20',
          'next_due': '2025-01-20',
          'vet_clinic': 'PawCare Veterinary Clinic',
        },
      ],
      'veterinarian': 'Dr. Maria Santos, DVM',
      'notes': 'Pet is in excellent health. Continue heartworm prevention.',
    };

    setState(() {
      _isExtractingData = false;
      _extractedData = simulatedData;
    });

    _showExtractedDataDialog();
  }

  void _showExtractedDataDialog() {
    if (_extractedData == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                          ),
                          child: const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI Extraction Complete',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              'Gemini parsed your vet record',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Extracted info
                    if (_extractedData!['veterinarian'] != null) ...[
                      _ExtractionRow(
                        icon: Icons.person,
                        label: 'Veterinarian',
                        value: _extractedData!['veterinarian'],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],

                    const Text(
                      'Detected Vaccines',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),

                    ...(_extractedData!['vaccines'] as List).map(
                      (v) => Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: AppColors.success.withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: AppColors.success,
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  v['name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                            if (v['date_given'] != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Given: ${v['date_given']} • Next: ${v['next_due'] ?? 'N/A'}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ],
                            if (v['vet_clinic'] != null)
                              Text(
                                v['vet_clinic'],
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textLight,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    if (_extractedData!['notes'] != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Vet Notes',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _extractedData!['notes'],
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Vaccine records saved successfully!',
                            ),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Save to Pet Record',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Vaccination Tracker'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_isExtractingData)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                  strokeWidth: 2,
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploadVetRecord,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.document_scanner),
        label: const Text(
          'Scan Vet Record',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Consumer<PetProvider>(
        builder: (_, provider, __) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusBanner(provider),
                const SizedBox(height: AppSpacing.md),
                _buildVaccineStats(provider),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Vaccination Timeline',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (provider.vaccines.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: Text(
                        'No vaccination records yet.\nTap the button below to scan a vet record.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textLight),
                      ),
                    ),
                  )
                else
                  ...provider.vaccines.asMap().entries.map((entry) {
                    final i = entry.key;
                    final vaccine = entry.value;
                    return VaccineTile(
                      vaccine: vaccine,
                      isFirst: i == 0,
                      isLast: i == provider.vaccines.length - 1,
                      onUploadProof: () => _uploadProofForVaccine(vaccine),
                    );
                  }),
                const SizedBox(height: 100),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBanner(PetProvider provider) {
    final hasExpired = provider.expiredVaccineCount > 0;
    final hasDueSoon = provider.dueSoonVaccineCount > 0;

    if (!hasExpired && !hasDueSoon) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.success.withOpacity(0.3)),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: 20),
            SizedBox(width: AppSpacing.sm),
            Text(
              'All vaccinations are up to date! 🎉',
              style: TextStyle(
                color: AppColors.success,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: hasExpired
            ? AppColors.danger.withOpacity(0.1)
            : AppColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: hasExpired
              ? AppColors.danger.withOpacity(0.3)
              : AppColors.warning.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            hasExpired ? Icons.error : Icons.warning_amber,
            color: hasExpired ? AppColors.danger : AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              hasExpired
                  ? '${provider.expiredVaccineCount} vaccine(s) overdue — schedule a vet visit!'
                  : '${provider.dueSoonVaccineCount} vaccine(s) due soon — don\'t forget!',
              style: TextStyle(
                color: hasExpired ? AppColors.danger : AppColors.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccineStats(PetProvider provider) {
    final total = provider.vaccines.length;
    final done = provider.vaccines
        .where((v) => v.status == VaccineStatus.done)
        .length;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              value: '$done',
              label: 'Up to date',
              color: AppColors.success,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(
            child: _StatItem(
              value: '${provider.dueSoonVaccineCount}',
              label: 'Due soon',
              color: AppColors.warning,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(
            child: _StatItem(
              value: '${provider.expiredVaccineCount}',
              label: 'Overdue',
              color: AppColors.secondary,
            ),
          ),
          Container(width: 1, height: 40, color: Colors.white24),
          Expanded(
            child: _StatItem(
              value: '$total',
              label: 'Total',
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  void _uploadProofForVaccine(Vaccine vaccine) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Upload proof for ${vaccine.name}...'),
        backgroundColor: AppColors.primary,
      ),
    );
    // In real app: image picker → upload to server
  }
}

class _ExtractionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ExtractionRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.primary),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(color: AppColors.textLight)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatItem({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.8)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
