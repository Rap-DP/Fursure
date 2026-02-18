class ServiceCategory {
  static const String grooming = 'grooming';
  static const String vetVisit = 'vet_visit';
  static const String petCafe = 'pet_cafe';
}

class Service {
  final String id;
  final String name;
  final String category;
  final String description;
  final double basePrice;
  final Map<String, double> sizePricing; // 'small', 'medium', 'large'
  final int durationMinutes;
  final bool requiresLargeSlot; // requires 2-hour window
  final String iconName;

  Service({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.basePrice,
    required this.sizePricing,
    required this.durationMinutes,
    this.requiresLargeSlot = false,
    required this.iconName,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      description: json['description'] ?? '',
      basePrice: (json['base_price'] as num).toDouble(),
      sizePricing: Map<String, double>.from(
        (json['size_pricing'] as Map? ?? {}).map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        ),
      ),
      durationMinutes: json['duration_minutes'] ?? 60,
      requiresLargeSlot: json['requires_large_slot'] ?? false,
      iconName: json['icon_name'] ?? 'pets',
    );
  }

  double getPriceForSize(String size) {
    return sizePricing[size] ?? basePrice;
  }
}

class TimeSlot {
  final String id;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAvailable;
  final int durationMinutes;

  TimeSlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.isAvailable,
    required this.durationMinutes,
  });

  bool get isLargeSlot => durationMinutes >= 120;

  String get displayTime {
    final hour = startTime.hour;
    final minute = startTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}

class AddOn {
  final String id;
  final String name;
  final double price;
  bool isSelected;

  AddOn({
    required this.id,
    required this.name,
    required this.price,
    this.isSelected = false,
  });
}

// Sample data
List<Service> sampleServices = [
  Service(
    id: 's1',
    name: 'Full Grooming',
    category: ServiceCategory.grooming,
    description: 'Bath, haircut, nail trim, ear cleaning',
    basePrice: 800,
    sizePricing: {'small': 600, 'medium': 900, 'large': 1400},
    durationMinutes: 120,
    requiresLargeSlot: true,
    iconName: 'content_cut',
  ),
  Service(
    id: 's2',
    name: 'Bath & Blow Dry',
    category: ServiceCategory.grooming,
    description: 'Shampoo, condition, and blowdry',
    basePrice: 400,
    sizePricing: {'small': 350, 'medium': 500, 'large': 750},
    durationMinutes: 60,
    iconName: 'water_drop',
  ),
  Service(
    id: 's3',
    name: 'Nail Trimming',
    category: ServiceCategory.grooming,
    description: 'Professional nail trim and filing',
    basePrice: 150,
    sizePricing: {'small': 120, 'medium': 180, 'large': 200},
    durationMinutes: 30,
    iconName: 'front_hand',
  ),
  Service(
    id: 's4',
    name: 'General Checkup',
    category: ServiceCategory.vetVisit,
    description: 'Comprehensive health examination',
    basePrice: 500,
    sizePricing: {'small': 500, 'medium': 500, 'large': 600},
    durationMinutes: 45,
    iconName: 'medical_services',
  ),
  Service(
    id: 's5',
    name: 'Vaccination',
    category: ServiceCategory.vetVisit,
    description: 'Core and non-core vaccine administration',
    basePrice: 350,
    sizePricing: {'small': 350, 'medium': 350, 'large': 400},
    durationMinutes: 30,
    iconName: 'vaccines',
  ),
  Service(
    id: 's6',
    name: 'Pet Cafe Visit',
    category: ServiceCategory.petCafe,
    description: '2-hour cafe access with your pet',
    basePrice: 250,
    sizePricing: {'small': 250, 'medium': 250, 'large': 300},
    durationMinutes: 120,
    requiresLargeSlot: true,
    iconName: 'coffee',
  ),
];

List<AddOn> sampleAddOns = [
  AddOn(id: 'a1', name: 'Teeth Brushing', price: 150),
  AddOn(id: 'a2', name: 'Ear Cleaning', price: 100),
  AddOn(id: 'a3', name: 'Paw Massage', price: 200),
  AddOn(id: 'a4', name: 'Flea Treatment', price: 300),
  AddOn(id: 'a5', name: 'Blueberry Facial', price: 180),
];
