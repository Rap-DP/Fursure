import 'dart:convert';
//import 'package:http/http.dart' as http;
import '../models/service_model.dart';
import '../models/pet_model.dart';
import '../models/vaccine_model.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final String _baseUrl = AppStrings.baseApiUrl;

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    // 'Authorization': 'Bearer $token', // Add when auth is set up
  };

  // ─── Pets ────────────────────────────────────────────────────────────────

  Future<List<Pet>> fetchPets() async {
    // TODO: Uncomment API call when backend is ready
    // try {
    //   final response = await http.get(
    //     Uri.parse('$_baseUrl/pets'),
    //     headers: _headers,
    //   );
    //   if (response.statusCode == 200) {
    //     final List data = json.decode(response.body)['data'];
    //     return data.map((e) => Pet.fromJson(e)).toList();
    //   }
    // } catch (_) {}
    // Return placeholder data
    return samplePets;
  }

  // ─── Services ────────────────────────────────────────────────────────────

  Future<List<Service>> fetchServices({
    String? category,
    String? petSize,
  }) async {
    // TODO: Uncomment API call when backend is ready
    // try {
    //   final queryParams = <String, String>{};
    //   if (category != null) queryParams['category'] = category;
    //   if (petSize != null) queryParams['pet_size'] = petSize;
    //
    //   final uri = Uri.parse('$_baseUrl/services').replace(
    //     queryParameters: queryParams.isNotEmpty ? queryParams : null,
    //   );
    //
    //   final response = await http.get(uri, headers: _headers);
    //   if (response.statusCode == 200) {
    //     final List data = json.decode(response.body)['data'];
    //     var services = data.map((e) => Service.fromJson(e)).toList();
    //
    //     if (petSize == 'large') {
    //       services = services
    //           .where((s) => s.durationMinutes >= 120 || !s.requiresLargeSlot)
    //           .toList();
    //     }
    //     return services;
    //   }
    // } catch (_) {}
    // Return placeholder data
    return _filterSampleServices(category, petSize);
  }

  List<Service> _filterSampleServices(String? category, String? petSize) {
    var services = List<Service>.from(sampleServices);
    if (category != null) {
      services = services.where((s) => s.category == category).toList();
    }
    return services;
  }

  // ─── Time Slots ──────────────────────────────────────────────────────────

  Future<List<TimeSlot>> fetchTimeSlots({
    required String serviceId,
    required DateTime date,
    required String petSize,
  }) async {
    // TODO: Uncomment API call when backend is ready
    // try {
    //   final response = await http.get(
    //     Uri.parse(
    //       '$_baseUrl/time-slots?service_id=$serviceId'
    //       '&date=${date.toIso8601String().split('T')[0]}'
    //       '&pet_size=$petSize',
    //     ),
    //     headers: _headers,
    //   );
    //   if (response.statusCode == 200) {
    //     final List data = json.decode(response.body)['data'];
    //     var slots = data.map((e) => TimeSlot(
    //           id: e['id'].toString(),
    //           startTime: DateTime.parse(e['start_time']),
    //           endTime: DateTime.parse(e['end_time']),
    //           isAvailable: e['is_available'] ?? true,
    //           durationMinutes: e['duration_minutes'] ?? 60,
    //         )).toList();
    //
    //     if (petSize == 'large') {
    //       slots = slots.where((s) => s.isLargeSlot).toList();
    //     }
    //     return slots;
    //   }
    // } catch (_) {}
    // Return placeholder data
    return _generateSampleSlots(date, petSize);
  }

  List<TimeSlot> _generateSampleSlots(DateTime date, String petSize) {
    final slots = <TimeSlot>[];
    final isLarge = petSize == 'large';

    for (int hour = 8; hour < 18; hour += (isLarge ? 2 : 1)) {
      slots.add(
        TimeSlot(
          id: 'slot_${hour}',
          startTime: DateTime(date.year, date.month, date.day, hour),
          endTime: DateTime(
            date.year,
            date.month,
            date.day,
            hour + (isLarge ? 2 : 1),
          ),
          isAvailable: hour != 10 && hour != 14,
          durationMinutes: isLarge ? 120 : 60,
        ),
      );
    }
    return slots;
  }

  // ─── Booking ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> createBooking({
    required String petId,
    required String serviceId,
    required String timeSlotId,
    required List<String> addOnIds,
    required String paymentMethod,
  }) async {
    // TODO: Uncomment API call when backend is ready
    // try {
    //   final response = await http.post(
    //     Uri.parse('$_baseUrl/bookings'),
    //     headers: _headers,
    //     body: json.encode({
    //       'pet_id': petId,
    //       'service_id': serviceId,
    //       'time_slot_id': timeSlotId,
    //       'add_on_ids': addOnIds,
    //       'payment_method': paymentMethod,
    //     }),
    //   );
    //   if (response.statusCode == 201) {
    //     return json.decode(response.body);
    //   }
    // } catch (_) {}
    // Return placeholder data
    return {
      'success': true,
      'booking_id': 'BK${DateTime.now().millisecondsSinceEpoch}',
      'message': 'Booking confirmed!',
    };
  }

  // ─── Vaccines ─────────────────────────────────────────────────────────────

  Future<List<Vaccine>> fetchVaccines(String petId) async {
    // TODO: Uncomment API call when backend is ready
    // try {
    //   final response = await http.get(
    //     Uri.parse('$_baseUrl/pets/$petId/vaccines'),
    //     headers: _headers,
    //   );
    //   if (response.statusCode == 200) {
    //     final List data = json.decode(response.body)['data'];
    //     return data.map((e) => Vaccine.fromJson(e)).toList();
    //   }
    // } catch (_) {}
    // Return placeholder data
    return sampleVaccines.where((v) => v.petId == petId).toList();
  }

  // ─── Nearby Salons ───────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> fetchNearbySalons({
    required double lat,
    required double lng,
    double radiusKm = 5,
  }) async {
    // TODO: Uncomment API call when backend is ready
    // try {
    //   final response = await http.get(
    //     Uri.parse(
    //         '$_baseUrl/salons/nearby?lat=$lat&lng=$lng&radius=$radiusKm'),
    //     headers: _headers,
    //   );
    //   if (response.statusCode == 200) {
    //     return List<Map<String, dynamic>>.from(
    //         json.decode(response.body)['data']);
    //   }
    // } catch (_) {}
    // Return placeholder data
    return _sampleSalons;
  }

  static final List<Map<String, dynamic>> _sampleSalons = [
    {
      'id': '1',
      'name': 'PawPerfect Grooming',
      'address': '123 Bonifacio Ave, BGC',
      'rating': 4.8,
      'lat': 14.5547,
      'lng': 121.0244,
      'distance': 0.8,
    },
    {
      'id': '2',
      'name': 'Fluffy\'s Salon',
      'address': '456 McKinley Hill',
      'rating': 4.6,
      'lat': 14.5490,
      'lng': 121.0510,
      'distance': 1.2,
    },
    {
      'id': '3',
      'name': 'The Pet Studio',
      'address': '789 Ayala Ave, Makati',
      'rating': 4.9,
      'lat': 14.5583,
      'lng': 121.0177,
      'distance': 2.1,
    },
  ];
}
