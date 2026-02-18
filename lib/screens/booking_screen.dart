import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import '../providers/pet_provider.dart';
import '../models/service_model.dart';
import '../models/pet_model.dart';
import '../widgets/service_card.dart';
import '../utils/constants.dart';
import '../routes.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<BookingProvider>();
      if (provider.selectedCategory != null) {
        final idx = _categoryIndex(provider.selectedCategory!);
        _tabController.animateTo(idx);
        provider.loadServices(provider.selectedCategory!);
      }
      // Load pets if needed
      context.read<PetProvider>().loadPets();
    });
  }

  int _categoryIndex(String cat) {
    switch (cat) {
      case ServiceCategory.grooming:
        return 0;
      case ServiceCategory.vetVisit:
        return 1;
      case ServiceCategory.petCafe:
        return 2;
      default:
        return 0;
    }
  }

  String _categoryFromIndex(int idx) {
    switch (idx) {
      case 0:
        return ServiceCategory.grooming;
      case 1:
        return ServiceCategory.vetVisit;
      case 2:
        return ServiceCategory.petCafe;
      default:
        return ServiceCategory.grooming;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Book a Service'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: TabBar(
          controller: _tabController,
          onTap: (idx) {
            context.read<BookingProvider>().selectCategory(
              _categoryFromIndex(idx),
            );
          },
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textLight,
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.tab,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          tabs: const [
            Tab(text: 'Grooming'),
            Tab(text: 'Vet Visit'),
            Tab(text: 'Pet Café'),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _BookingContent(category: ServiceCategory.grooming),
                _BookingContent(category: ServiceCategory.vetVisit),
                _BookingContent(category: ServiceCategory.petCafe),
              ],
            ),
          ),
          _buildContinueButton(),
        ],
      ),
    );
  }

  Widget _buildContinueButton() {
    return Consumer<BookingProvider>(
      builder: (_, provider, __) {
        final canProceed =
            provider.selectedPet != null && provider.selectedService != null;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: SafeArea(
            child: AnimatedOpacity(
              opacity: canProceed ? 1.0 : 0.5,
              duration: const Duration(milliseconds: 200),
              child: ElevatedButton(
                onPressed: canProceed
                    ? () => Navigator.pushNamed(context, AppRoutes.checkout)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Continue to Schedule',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class _BookingContent extends StatelessWidget {
  final String category;

  const _BookingContent({required this.category});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Consumer2<BookingProvider, PetProvider>(
        builder: (_, booking, pets, __) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPetSelector(context, booking, pets),
              const SizedBox(height: AppSpacing.md),
              _buildLargeDogNotice(booking),
              _buildServiceList(context, booking),
              if (booking.selectedService != null) ...[
                const SizedBox(height: AppSpacing.md),
                _buildDatePicker(context, booking),
                const SizedBox(height: AppSpacing.md),
                _buildTimeSlots(booking),
              ],
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPetSelector(
    BuildContext context,
    BookingProvider booking,
    PetProvider pets,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Pet',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 80,
          child: pets.isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: pets.pets.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final pet = pets.pets[i];
                    final isSelected = booking.selectedPet?.id == pet.id;
                    return GestureDetector(
                      onTap: () => booking.selectPet(pet),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.divider,
                          ),
                          boxShadow: isSelected ? AppShadows.card : [],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.pets,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              pet.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textDark,
                              ),
                            ),
                            Text(
                              pet.size,
                              style: TextStyle(
                                fontSize: 10,
                                color: isSelected
                                    ? Colors.white70
                                    : AppColors.textLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildLargeDogNotice(BookingProvider booking) {
    if (booking.selectedPet?.isLargeDog != true) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: AppColors.warning, size: 16),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Large dog detected — showing only time slots with 2-hour windows',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceList(BuildContext context, BookingProvider booking) {
    if (booking.selectedPet == null) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(
          child: Text(
            'Select a pet to see available services',
            style: TextStyle(color: AppColors.textLight),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Choose Service',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (booking.isLoadingServices)
          const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          )
        else
          ...booking.services
              .where((s) => s.category == category)
              .map(
                (service) => ServiceCard(
                  service: service,
                  isSelected: booking.selectedService?.id == service.id,
                  petSize: booking.selectedPet!.size,
                  onTap: () => booking.selectService(service),
                ),
              ),
      ],
    );
  }

  Widget _buildDatePicker(BuildContext context, BookingProvider booking) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Date',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 70,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 14,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (_, i) {
              final date = DateTime.now().add(Duration(days: i + 1));
              final isSelected =
                  booking.selectedDate.day == date.day &&
                  booking.selectedDate.month == date.month;
              return GestureDetector(
                onTap: () => booking.selectDate(date),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 50,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.divider,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _dayName(date),
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected
                              ? Colors.white70
                              : AppColors.textLight,
                        ),
                      ),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.white : AppColors.textDark,
                        ),
                      ),
                      Text(
                        _monthName(date),
                        style: TextStyle(
                          fontSize: 10,
                          color: isSelected
                              ? Colors.white70
                              : AppColors.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSlots(BookingProvider booking) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Time',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (booking.isLoadingSlots)
          const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          )
        else
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: booking.timeSlots.map((slot) {
              final isSelected = booking.selectedTimeSlot?.id == slot.id;
              return GestureDetector(
                onTap: slot.isAvailable
                    ? () => booking.selectTimeSlot(slot)
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: !slot.isAvailable
                        ? AppColors.divider
                        : isSelected
                        ? AppColors.primary
                        : Colors.white,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    border: Border.all(
                      color: !slot.isAvailable
                          ? AppColors.divider
                          : isSelected
                          ? AppColors.primary
                          : AppColors.divider,
                    ),
                  ),
                  child: Text(
                    slot.displayTime,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: !slot.isAvailable
                          ? AppColors.textLight
                          : isSelected
                          ? Colors.white
                          : AppColors.textDark,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  String _dayName(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  String _monthName(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[date.month - 1];
  }
}
