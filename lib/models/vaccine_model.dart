enum VaccineStatus { done, dueSoon, expired, notGiven }

class Vaccine {
  final String id;
  final String name;
  final String description;
  final DateTime? lastGiven;
  final DateTime? nextDue;
  final VaccineStatus status;
  final String? vetClinic;
  final String? batchNumber;
  final String? photoProofUrl;
  final String petId;

  Vaccine({
    required this.id,
    required this.name,
    required this.description,
    this.lastGiven,
    this.nextDue,
    required this.status,
    this.vetClinic,
    this.batchNumber,
    this.photoProofUrl,
    required this.petId,
  });

  factory Vaccine.fromJson(Map<String, dynamic> json) {
    VaccineStatus parseStatus(String s) {
      switch (s) {
        case 'done':
          return VaccineStatus.done;
        case 'due_soon':
          return VaccineStatus.dueSoon;
        case 'expired':
          return VaccineStatus.expired;
        default:
          return VaccineStatus.notGiven;
      }
    }

    return Vaccine(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      lastGiven: json['last_given'] != null
          ? DateTime.tryParse(json['last_given'])
          : null,
      nextDue: json['next_due'] != null
          ? DateTime.tryParse(json['next_due'])
          : null,
      status: parseStatus(json['status'] ?? 'not_given'),
      vetClinic: json['vet_clinic'],
      batchNumber: json['batch_number'],
      photoProofUrl: json['photo_proof_url'],
      petId: json['pet_id'].toString(),
    );
  }

  String get statusLabel {
    switch (status) {
      case VaccineStatus.done:
        return 'Up to date';
      case VaccineStatus.dueSoon:
        return 'Due soon';
      case VaccineStatus.expired:
        return 'Overdue';
      case VaccineStatus.notGiven:
        return 'Not recorded';
    }
  }

  String get nextDueLabel {
    if (nextDue == null) return 'N/A';
    final now = DateTime.now();
    final diff = nextDue!.difference(now).inDays;
    if (diff < 0) return 'Overdue by ${-diff} days';
    if (diff == 0) return 'Due today';
    if (diff <= 30) return 'Due in $diff days';
    return '${nextDue!.day}/${nextDue!.month}/${nextDue!.year}';
  }
}

// Sample data for pet with id '1'
List<Vaccine> sampleVaccines = [
  Vaccine(
    id: 'v1',
    name: 'Rabies',
    description: 'Anti-rabies vaccination',
    lastGiven: DateTime(2024, 3, 10),
    nextDue: DateTime(2025, 3, 10),
    status: VaccineStatus.done,
    vetClinic: 'PawCare Veterinary Clinic',
    batchNumber: 'RB-2024-001',
    petId: '1',
  ),
  Vaccine(
    id: 'v2',
    name: 'Distemper (DHPP)',
    description: 'Combined distemper, hepatitis, parvo, parainfluenza',
    lastGiven: DateTime(2024, 1, 20),
    nextDue: DateTime(2025, 1, 20),
    status: VaccineStatus.dueSoon,
    vetClinic: 'PawCare Veterinary Clinic',
    petId: '1',
  ),
  Vaccine(
    id: 'v3',
    name: 'Bordetella',
    description: 'Kennel cough prevention',
    lastGiven: DateTime(2023, 6, 5),
    nextDue: DateTime(2024, 6, 5),
    status: VaccineStatus.expired,
    vetClinic: 'Happy Tails Vet',
    petId: '1',
  ),
  Vaccine(
    id: 'v4',
    name: 'Leptospirosis',
    description: 'Bacterial infection prevention',
    lastGiven: DateTime(2024, 4, 12),
    nextDue: DateTime(2025, 4, 12),
    status: VaccineStatus.done,
    vetClinic: 'PawCare Veterinary Clinic',
    petId: '1',
  ),
  Vaccine(
    id: 'v5',
    name: 'Canine Influenza',
    description: 'Dog flu prevention',
    lastGiven: null,
    nextDue: null,
    status: VaccineStatus.notGiven,
    petId: '1',
  ),
];
