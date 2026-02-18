import 'package:flutter/material.dart';
import '../models/pet_model.dart';
import '../models/vaccine_model.dart';
import '../services/api_service.dart';

class PetProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<Pet> _pets = [];
  Pet? _selectedPet;
  List<Vaccine> _vaccines = [];
  bool _isLoading = false;
  String? _error;

  List<Pet> get pets => _pets;
  Pet? get selectedPet => _selectedPet;
  List<Vaccine> get vaccines => _vaccines;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadPets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _pets = await _api.fetchPets();
      if (_pets.isNotEmpty && _selectedPet == null) {
        _selectedPet = _pets.first;
        await loadVaccines(_selectedPet!.id);
      }
    } catch (e) {
      _error = e.toString();
      _pets = samplePets;
      _selectedPet = _pets.first;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectPet(Pet pet) {
    _selectedPet = pet;
    loadVaccines(pet.id);
    notifyListeners();
  }

  Future<void> loadVaccines(String petId) async {
    try {
      _vaccines = await _api.fetchVaccines(petId);
      notifyListeners();
    } catch (_) {
      _vaccines = sampleVaccines.where((v) => v.petId == petId).toList();
      notifyListeners();
    }
  }

  void addPet(Pet pet) {
    _pets.add(pet);
    notifyListeners();
  }

  void updatePet(Pet updatedPet) {
    final index = _pets.indexWhere((p) => p.id == updatedPet.id);
    if (index != -1) {
      _pets[index] = updatedPet;
      if (_selectedPet?.id == updatedPet.id) {
        _selectedPet = updatedPet;
      }
      notifyListeners();
    }
  }

  VaccineStatus get overallVaccineStatus {
    if (_vaccines.isEmpty) return VaccineStatus.notGiven;
    if (_vaccines.any((v) => v.status == VaccineStatus.expired)) {
      return VaccineStatus.expired;
    }
    if (_vaccines.any((v) => v.status == VaccineStatus.dueSoon)) {
      return VaccineStatus.dueSoon;
    }
    return VaccineStatus.done;
  }

  int get expiredVaccineCount =>
      _vaccines.where((v) => v.status == VaccineStatus.expired).length;

  int get dueSoonVaccineCount =>
      _vaccines.where((v) => v.status == VaccineStatus.dueSoon).length;
}
