import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/booking_provider.dart';
import '../services/payment_service.dart';
import '../utils/constants.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<BookingProvider>(
        builder: (_, provider, __) {
          if (provider.bookingConfirmationId != null) {
            return _buildSuccessView(provider);
          }
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBookingSummary(provider),
                      const SizedBox(height: AppSpacing.md),
                      _buildAddOns(provider),
                      const SizedBox(height: AppSpacing.md),
                      _buildSubscriptionToggle(provider),
                      const SizedBox(height: AppSpacing.md),
                      _buildPriceBreakdown(provider),
                      const SizedBox(height: AppSpacing.md),
                      _buildPaymentMethods(provider),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
              _buildConfirmButton(provider),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBookingSummary(BookingProvider provider) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Booking Summary',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (provider.selectedPet != null)
            _SummaryRow(
              icon: Icons.pets,
              label: 'Pet',
              value: provider.selectedPet!.displayName,
            ),
          if (provider.selectedService != null)
            _SummaryRow(
              icon: Icons.content_cut,
              label: 'Service',
              value: provider.selectedService!.name,
            ),
          if (provider.selectedTimeSlot != null) ...[
            _SummaryRow(
              icon: Icons.calendar_today,
              label: 'Date',
              value:
                  '${provider.selectedDate.day}/${provider.selectedDate.month}/${provider.selectedDate.year}',
            ),
            _SummaryRow(
              icon: Icons.access_time,
              label: 'Time',
              value: provider.selectedTimeSlot!.displayTime,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAddOns(BookingProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Add-Ons',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ...provider.addOns.map((addOn) {
          return Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: addOn.isSelected ? AppColors.primary : AppColors.divider,
              ),
              boxShadow: addOn.isSelected ? AppShadows.card : [],
            ),
            child: CheckboxListTile(
              value: addOn.isSelected,
              onChanged: (_) => provider.toggleAddOn(addOn.id),
              title: Text(
                addOn.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: addOn.isSelected
                      ? AppColors.primary
                      : AppColors.textDark,
                ),
              ),
              subtitle: Text(
                '+₱${addOn.price.toStringAsFixed(0)}',
                style: TextStyle(
                  color: addOn.isSelected
                      ? AppColors.primary
                      : AppColors.textLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              activeColor: AppColors.primary,
              controlAffinity: ListTileControlAffinity.trailing,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSubscriptionToggle(BookingProvider provider) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: provider.hasSubscription
            ? AppColors.accent.withOpacity(0.1)
            : Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: provider.hasSubscription
              ? AppColors.accent
              : AppColors.divider,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(Icons.star, color: AppColors.accent, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'PawHub Premium',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                Text(
                  'Apply 15% subscriber discount',
                  style: TextStyle(fontSize: 12, color: AppColors.textLight),
                ),
              ],
            ),
          ),
          Switch(
            value: provider.hasSubscription,
            onChanged: (_) => provider.toggleSubscription(),
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown(BookingProvider provider) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Breakdown',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _PriceRow(label: 'Service fee', amount: provider.servicePrice),
          if (provider.addOnsTotal > 0)
            _PriceRow(
              label: 'Add-ons (${provider.selectedAddOns.length})',
              amount: provider.addOnsTotal,
            ),
          if (provider.hasSubscription) ...[
            const Divider(),
            _PriceRow(label: 'Subtotal', amount: provider.subtotal),
            _PriceRow(
              label: 'Subscriber discount (15%)',
              amount: -provider.discountAmount,
              isDiscount: true,
            ),
          ],
          const Divider(thickness: 2),
          _PriceRow(label: 'Total', amount: provider.total, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods(BookingProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Method',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        _PaymentMethodTile(
          icon: Icons.credit_card,
          label: 'Credit / Debit Card',
          method: PaymentMethod.creditCard,
          isSelected: provider.paymentMethod == PaymentMethod.creditCard,
          onTap: () => provider.setPaymentMethod(PaymentMethod.creditCard),
        ),
        _PaymentMethodTile(
          icon: Icons.account_balance_wallet,
          label: 'GCash',
          method: PaymentMethod.gcash,
          isSelected: provider.paymentMethod == PaymentMethod.gcash,
          onTap: () => provider.setPaymentMethod(PaymentMethod.gcash),
          accentColor: const Color(0xFF007DFE),
        ),
        _PaymentMethodTile(
          icon: Icons.payment,
          label: 'Maya',
          method: PaymentMethod.maya,
          isSelected: provider.paymentMethod == PaymentMethod.maya,
          onTap: () => provider.setPaymentMethod(PaymentMethod.maya),
          accentColor: const Color(0xFF37B34A),
        ),
        _PaymentMethodTile(
          icon: Icons.payments_outlined,
          label: 'Pay at Counter',
          method: PaymentMethod.cash,
          isSelected: provider.paymentMethod == PaymentMethod.cash,
          onTap: () => provider.setPaymentMethod(PaymentMethod.cash),
          accentColor: AppColors.textMedium,
        ),
      ],
    );
  }

  Widget _buildConfirmButton(BookingProvider provider) {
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (provider.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(
                  provider.error!,
                  style: const TextStyle(color: AppColors.danger, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ),
            ElevatedButton(
              onPressed: provider.isBooking
                  ? null
                  : () async {
                      final success = await provider.confirmBooking();
                      if (!success && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(provider.error ?? 'Booking failed'),
                            backgroundColor: AppColors.danger,
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                elevation: 0,
              ),
              child: provider.isBooking
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Confirm & Pay ₱${provider.total.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessView(BookingProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: AppColors.success,
                size: 56,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text(
              'Booking Confirmed!',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Booking ID: ${provider.bookingConfirmationId}',
              style: const TextStyle(fontSize: 14, color: AppColors.textLight),
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                provider.resetBooking();
                Navigator.popUntil(context, (r) => r.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: const Text(
                'Back to Home',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Helper Widgets ──────────────────────────────────────────────────────────

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 14),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final double amount;
  final bool isTotal;
  final bool isDiscount;

  const _PriceRow({
    required this.label,
    required this.amount,
    this.isTotal = false,
    this.isDiscount = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w800 : FontWeight.w500,
              color: isTotal ? AppColors.textDark : AppColors.textMedium,
            ),
          ),
          Text(
            isDiscount
                ? '-₱${(-amount).toStringAsFixed(0)}'
                : '₱${amount.toStringAsFixed(0)}',
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
              color: isDiscount
                  ? AppColors.success
                  : isTotal
                  ? AppColors.primary
                  : AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final PaymentMethod method;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? accentColor;

  const _PaymentMethodTile({
    required this.icon,
    required this.label,
    required this.method,
    required this.isSelected,
    required this.onTap,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.06) : Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? color : AppColors.textDark,
                ),
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: color, size: 20),
          ],
        ),
      ),
    );
  }
}
