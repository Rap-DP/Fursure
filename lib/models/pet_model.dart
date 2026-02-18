class Pet {
  final String id;
  final String name;
  final String breed;
  final String species;
  final String size; // 'small', 'medium', 'large'
  final String? photoUrl;
  final String? photoBase64;
  final DateTime? dateOfBirth;
  final String? ownerId;
  final String qrCodeData;

  Pet({
    required this.id,
    required this.name,
    required this.breed,
    required this.species,
    required this.size,
    this.photoUrl,
    this.photoBase64,
    this.dateOfBirth,
    this.ownerId,
    required this.qrCodeData,
  });

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      breed: json['breed'] ?? '',
      species: json['species'] ?? 'dog',
      size: json['size'] ?? 'medium',
      photoUrl: json['photo_url'],
      photoBase64: json['photo_base64'],
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.tryParse(json['date_of_birth'])
          : null,
      ownerId: json['owner_id']?.toString(),
      qrCodeData: json['qr_code_data'] ?? 'pet_id_${json['id']}',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'breed': breed,
    'species': species,
    'size': size,
    'photo_url': photoUrl,
    'date_of_birth': dateOfBirth?.toIso8601String(),
    'owner_id': ownerId,
    'qr_code_data': qrCodeData,
  };

  String get displayName => '$name - $breed';

  bool get isLargeDog => species == 'dog' && size == 'large';

  int? get ageInYears {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    return now.year - dateOfBirth!.year;
  }
}

// Sample data
List<Pet> samplePets = [
  Pet(
    id: '1',
    name: 'Max',
    breed: 'Golden Retriever',
    species: 'dog',
    size: 'large',
    photoUrl: null,
    dateOfBirth: DateTime(2020, 3, 15),
    ownerId: 'user_1',
    qrCodeData: 'https://pawhub.app/pet/1',
  ),
  Pet(
    id: '2',
    name: 'Luna',
    breed: 'Poodle',
    species: 'dog',
    size: 'small',
    photoUrl: null,
    dateOfBirth: DateTime(2022, 7, 20),
    ownerId: 'user_1',
    qrCodeData: 'https://pawhub.app/pet/2',
  ),
  Pet(
    id: '3',
    name: 'Oliver',
    breed: 'Tabby Cat',
    species: 'cat',
    size: 'medium',
    photoUrl: null,
    dateOfBirth: DateTime(2021, 1, 10),
    ownerId: 'user_1',
    qrCodeData: 'https://pawhub.app/pet/3',
  ),
];
