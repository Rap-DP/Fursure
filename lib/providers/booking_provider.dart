import 'package:flutter/material.dart';
import '../models/service_model.dart';
import '../models/pet_model.dart';
import '../services/api_service.dart';
import '../services/payment_service.dart';

class BookingProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final PaymentService _payment = PaymentService();

  // State
  String? _selectedCategory;
  Service? _selectedService;
  Pet? _selectedPet;
  TimeSlot? _selectedTimeSlot;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  List<AddOn> _addOns = List.from(sampleAddOns);
  PaymentMethod _paymentMethod = PaymentMethod.gcash;
  bool _hasSubscription = false;

  // Data
  List<Service> _services = [];
  List<TimeSlot> _timeSlots = [];
  bool _isLoadingServices = false;
  bool _isLoadingSlots = false;
  bool _isBooking = false;
  String? _bookingConfirmationId;
  String? _error;

  // Getters
  String? get selectedCategory => _selectedCategory;
  Service? get selectedService => _selectedService;
  Pet? get selectedPet => _selectedPet;
  TimeSlot? get selectedTimeSlot => _selectedTimeSlot;
  DateTime get selectedDate => _selectedDate;
  List<AddOn> get addOns => _addOns;
  PaymentMethod get paymentMethod => _paymentMethod;
  bool get hasSubscription => _hasSubscription;
  List<Service> get services => _services;
  List<TimeSlot> get timeSlots => _timeSlots;
  bool get isLoadingServices => _isLoadingServices;
  bool get isLoadingSlots => _isLoadingSlots;
  bool get isBooking => _isBooking;
  String? get bookingConfirmationId => _bookingConfirmationId;
  String? get error => _error;

  List<AddOn> get selectedAddOns => _addOns.where((a) => a.isSelected).toList();

  double get servicePrice {
    if (_selectedService == null || _selectedPet == null) return 0;
    return _selectedService!.getPriceForSize(_selectedPet!.size);
  }

  double get addOnsTotal => selectedAddOns.fold(0.0, (sum, a) => sum + a.price);

  double get subtotal => servicePrice + addOnsTotal;

  double get discountAmount => _hasSubscription ? subtotal * 0.15 : 0;

  double get total => subtotal - discountAmount;

  // ─── Actions ─────────────────────────────────────────────────────────────

  void selectCategory(String category) {
    _selectedCategory = category;
    _selectedService = null;
    _selectedTimeSlot = null;
    _services = [];
    notifyListeners();
    loadServices(category);
  }

  Future<void> loadServices(String category) async {
    _isLoadingServices = true;
    notifyListeners();

    try {
      _services = await _api.fetchServices(
        category: category,
        petSize: _selectedPet?.size,
      );
    } catch (_) {
      _services = sampleServices.where((s) => s.category == category).toList();
    } finally {
      _isLoadingServices = false;
      notifyListeners();
    }
  }

  void selectService(Service service) {
    _selectedService = service;
    _selectedTimeSlot = null;
    notifyListeners();
    if (_selectedPet != null) {
      loadTimeSlots();
    }
  }

  void selectPet(Pet pet) {
    _selectedPet = pet;
    _selectedTimeSlot = null;
    if (_selectedService != null) {
      loadTimeSlots();
    }
    notifyListeners();
  }

  void selectDate(DateTime date) {
    _selectedDate = date;
    _selectedTimeSlot = null;
    if (_selectedService != null && _selectedPet != null) {
      loadTimeSlots();
    }
    notifyListeners();
  }

  Future<void> loadTimeSlots() async {
    if (_selectedService == null || _selectedPet == null) return;

    _isLoadingSlots = true;
    notifyListeners();

    try {
      _timeSlots = await _api.fetchTimeSlots(
        serviceId: _selectedService!.id,
        date: _selectedDate,
        petSize: _selectedPet!.size,
      );
    } catch (_) {
      _timeSlots = [];
    } finally {
      _isLoadingSlots = false;
      notifyListeners();
    }
  }

  void selectTimeSlot(TimeSlot slot) {
    _selectedTimeSlot = slot;
    notifyListeners();
  }

  void toggleAddOn(String addOnId) {
    final index = _addOns.indexWhere((a) => a.id == addOnId);
    if (index != -1) {
      _addOns[index].isSelected = !_addOns[index].isSelected;
      notifyListeners();
    }
  }

  void setPaymentMethod(PaymentMethod method) {
    _paymentMethod = method;
    notifyListeners();
  }

  void toggleSubscription() {
    _hasSubscription = !_hasSubscription;
    notifyListeners();
  }

  bool get canProceedToCheckout =>
      _selectedPet != null &&
      _selectedService != null &&
      _selectedTimeSlot != null;

  Future<bool> confirmBooking() async {
    if (!canProceedToCheckout) return false;

    _isBooking = true;
    _error = null;
    notifyListeners();

    try {
      // Initialize payment
      final paymentResult = await _payment.initializePayment(
        amount: total,
        method: _paymentMethod,
        bookingId: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        description: '${_selectedService!.name} for ${_selectedPet!.name}',
      );

      if (!paymentResult.success) {
        _error = 'Payment failed: ${paymentResult.message}';
        _isBooking = false;
        notifyListeners();
        return false;
      }

      // Create booking
      final result = await _api.createBooking(
        petId: _selectedPet!.id,
        serviceId: _selectedService!.id,
        timeSlotId: _selectedTimeSlot!.id,
        addOnIds: selectedAddOns.map((a) => a.id).toList(),
        paymentMethod: _paymentMethod.name,
      );

      if (result['success'] == true) {
        _bookingConfirmationId = result['booking_id']?.toString();
        _isBooking = false;
        notifyListeners();
        return true;
      }

      _error = result['message']?.toString() ?? 'Booking failed';
      _isBooking = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isBooking = false;
      notifyListeners();
      return false;
    }
  }

  void resetBooking() {
    _selectedCategory = null;
    _selectedService = null;
    _selectedTimeSlot = null;
    _bookingConfirmationId = null;
    _error = null;
    for (final a in _addOns) {
      a.isSelected = false;
    }
    notifyListeners();
  }
}
