import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/booking_screen.dart';
import '../screens/checkout_screen.dart';
import '../screens/studio_screen.dart';
import '../screens/pet_id_screen.dart';
import '../screens/vaccination_screen.dart';

class AppRoutes {
  static const String home = '/';
  static const String booking = '/booking';
  static const String checkout = '/checkout';
  static const String studio = '/studio';
  static const String petId = '/pet-id';
  static const String vaccination = '/vaccination';

  static Map<String, WidgetBuilder> get routes => {
    home: (_) => const HomeScreen(),
    booking: (_) => const BookingScreen(),
    checkout: (_) => const CheckoutScreen(),
    studio: (_) => const StudioScreen(),
    petId: (_) => const PetIdScreen(),
    vaccination: (_) => const VaccinationScreen(),
  };
}
