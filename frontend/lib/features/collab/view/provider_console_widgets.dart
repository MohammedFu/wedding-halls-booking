import 'package:core/models/marketplace/booking_models.dart';
import 'package:core/models/marketplace/catalog_models.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:flutter/material.dart';
import 'package:frontend/common/view/app_colors.dart';
import 'package:frontend/utils/constants.dart';

class ProviderOnboardingCard extends StatelessWidget {
  const ProviderOnboardingCard({
    required this.businessNameController,
    required this.businessDescriptionController,
    required this.businessCityController,
    required this.coverageAreasController,
    required this.isSubmitting,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController businessNameController;
  final TextEditingController businessDescriptionController;
  final TextEditingController businessCityController;
  final TextEditingController coverageAreasController;
  final bool isSubmitting;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Provider onboarding',
            style: TextStyle(
              fontFamily: Constants.fontDMSerifDisplay,
              fontSize: 24,
              color: appColors.secondaryDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create the business profile customers will see before you start '
            'publishing services.',
            style: TextStyle(
              fontFamily: Constants.fontKantumruy,
              color: appColors.secondaryDark.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: businessNameController,
            decoration: const InputDecoration(labelText: 'Business name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: businessCityController,
            decoration: const InputDecoration(labelText: 'Primary city'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: coverageAreasController,
            decoration: const InputDecoration(
              labelText: 'Coverage areas',
              hintText: 'Aden, Sanaa',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: businessDescriptionController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              child: Text(
                isSubmitting
                    ? 'Creating profile...'
                    : 'Create provider profile',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ServiceComposerCard extends StatelessWidget {
  const ServiceComposerCard({
    required this.serviceTitleController,
    required this.serviceDescriptionController,
    required this.serviceCityController,
    required this.serviceLocationController,
    required this.serviceImageUrlController,
    required this.serviceTagsController,
    required this.serviceThemesController,
    required this.basePriceController,
    required this.depositPercentageController,
    required this.weekendMultiplierController,
    required this.overtimeRateController,
    required this.packageNameController,
    required this.packageDescriptionController,
    required this.durationHoursController,
    required this.guestCapacityController,
    required this.inclusionsController,
    required this.slotMinutesController,
    required this.minLeadHoursController,
    required this.maxBookingsController,
    required this.selectedCategory,
    required this.allowOvertime,
    required this.instantBookable,
    required this.isSubmitting,
    required this.onCategoryChanged,
    required this.onAllowOvertimeChanged,
    required this.onInstantBookableChanged,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController serviceTitleController;
  final TextEditingController serviceDescriptionController;
  final TextEditingController serviceCityController;
  final TextEditingController serviceLocationController;
  final TextEditingController serviceImageUrlController;
  final TextEditingController serviceTagsController;
  final TextEditingController serviceThemesController;
  final TextEditingController basePriceController;
  final TextEditingController depositPercentageController;
  final TextEditingController weekendMultiplierController;
  final TextEditingController overtimeRateController;
  final TextEditingController packageNameController;
  final TextEditingController packageDescriptionController;
  final TextEditingController durationHoursController;
  final TextEditingController guestCapacityController;
  final TextEditingController inclusionsController;
  final TextEditingController slotMinutesController;
  final TextEditingController minLeadHoursController;
  final TextEditingController maxBookingsController;
  final ServiceCategory selectedCategory;
  final bool allowOvertime;
  final bool instantBookable;
  final bool isSubmitting;
  final ValueChanged<ServiceCategory?> onCategoryChanged;
  final ValueChanged<bool> onAllowOvertimeChanged;
  final ValueChanged<bool> onInstantBookableChanged;
  final Future<void> Function() onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create service',
            style: TextStyle(
              fontFamily: Constants.fontDMSerifDisplay,
              fontSize: 24,
              color: appColors.secondaryDark,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ServiceCategory>(
            value: selectedCategory,
            decoration: const InputDecoration(labelText: 'Category'),
            items: ServiceCategory.values
                .map(
                  (category) => DropdownMenuItem(
                    value: category,
                    child: Text(categoryLabel(category)),
                  ),
                )
                .toList(),
            onChanged: onCategoryChanged,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceTitleController,
            decoration: const InputDecoration(labelText: 'Service title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceDescriptionController,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: serviceCityController,
                  decoration: const InputDecoration(labelText: 'City'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: serviceLocationController,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceImageUrlController,
            decoration: const InputDecoration(labelText: 'Image URL'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceTagsController,
            decoration: const InputDecoration(
              labelText: 'Tags',
              hintText: 'luxury, indoor, floral',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceThemesController,
            decoration: const InputDecoration(
              labelText: 'Themes',
              hintText: 'Royal, Modern',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: basePriceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Base price'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: depositPercentageController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Deposit percentage',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: weekendMultiplierController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Weekend multiplier',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: overtimeRateController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Overtime hourly rate',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: packageNameController,
            decoration: const InputDecoration(labelText: 'Package name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: packageDescriptionController,
            maxLines: 2,
            decoration: const InputDecoration(labelText: 'Package description'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: durationHoursController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Duration hours'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: guestCapacityController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Guest capacity'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: inclusionsController,
            decoration: const InputDecoration(
              labelText: 'Inclusions',
              hintText: 'Chauffeur, decor kit, lights',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: slotMinutesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Slot minutes'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: minLeadHoursController,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Min lead hours'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: maxBookingsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Max bookings per slot',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            value: instantBookable,
            contentPadding: EdgeInsets.zero,
            title: const Text('Instant booking'),
            onChanged: onInstantBookableChanged,
          ),
          SwitchListTile(
            value: allowOvertime,
            contentPadding: EdgeInsets.zero,
            title: const Text('Allow overtime'),
            onChanged: onAllowOvertimeChanged,
          ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              child: Text(
                isSubmitting ? 'Creating service...' : 'Create service',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProviderServiceCard extends StatelessWidget {
  const ProviderServiceCard({
    required this.service,
    required this.onEditPricing,
    required this.onEditAvailability,
    required this.onToggleBookingMode,
    required this.onDeactivate,
    super.key,
  });

  final ServiceItem service;
  final Future<void> Function() onEditPricing;
  final Future<void> Function() onEditAvailability;
  final Future<void> Function() onToggleBookingMode;
  final Future<void> Function() onDeactivate;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  service.title,
                  style: TextStyle(
                    fontFamily: Constants.fontDMSerifDisplay,
                    fontSize: 24,
                    color: appColors.secondaryDark,
                  ),
                ),
              ),
              Chip(
                label: Text(service.active ? 'Active' : 'Inactive'),
                backgroundColor: service.active
                    ? appColors.primaryLight
                    : appColors.secondaryLight,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${categoryLabel(service.category)} - ${service.city} - '
            '${service.location}',
            style: TextStyle(
              fontFamily: Constants.fontKantumruy,
              color: appColors.secondaryDark.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            service.description,
            style: TextStyle(
              fontFamily: Constants.fontKantumruy,
              color: appColors.secondaryDark,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                label: Text(
                  'Base \$${service.pricingRule.basePrice.toStringAsFixed(0)}',
                ),
              ),
              Chip(
                label: Text(
                  service.bookingRules.mode == BookingMode.instant
                      ? 'Instant booking'
                      : 'Approval required',
                ),
              ),
              Chip(
                label: Text(
                  'Slot ${service.bookingRules.slotMinutes} min',
                ),
              ),
              Chip(
                label: Text(
                  'Lead ${service.bookingRules.minLeadHours}h',
                ),
              ),
              Chip(
                label: Text(
                  'Max ${service.bookingRules.maxBookingsPerSlot}/slot',
                ),
              ),
              Chip(
                label: Text(
                  'Deposit '
                  '${(service.pricingRule.depositPercentage * 100).round()}%',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton(
                onPressed: onEditPricing,
                child: const Text('Edit pricing'),
              ),
              OutlinedButton(
                onPressed: onEditAvailability,
                child: const Text('Edit availability'),
              ),
              OutlinedButton(
                onPressed: onToggleBookingMode,
                child: const Text('Toggle booking mode'),
              ),
              TextButton(
                onPressed: onDeactivate,
                child: const Text('Deactivate'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appColors.primaryLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: Constants.fontKantumruy,
              color: appColors.secondaryDark.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: Constants.fontDMSerifDisplay,
              fontSize: 24,
              color: appColors.secondaryDark,
            ),
          ),
        ],
      ),
    );
  }
}

class ProviderReservationCard extends StatelessWidget {
  const ProviderReservationCard({
    required this.reservation,
    required this.isProcessing,
    required this.onApprove,
    required this.onReject,
    super.key,
  });

  final Reservation reservation;
  final bool isProcessing;
  final Future<void> Function() onApprove;
  final Future<void> Function() onReject;

  @override
  Widget build(BuildContext context) {
    final canReview = reservation.status == ReservationStatus.pendingProvider;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reservation.serviceTitle,
                      style: TextStyle(
                        fontFamily: Constants.fontDMSerifDisplay,
                        fontSize: 22,
                        color: appColors.secondaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${reservation.startAt.toLocal()} - '
                      '${reservation.providerName}',
                      style: TextStyle(
                        fontFamily: Constants.fontKantumruy,
                        color: appColors.secondaryDark.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(_reservationStatusLabel(reservation.status)),
                backgroundColor: _reservationStatusColor(reservation.status),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                label: Text(
                  'Deposit \$${reservation.depositAmount.toStringAsFixed(0)}',
                ),
              ),
              Chip(
                label: Text(
                  'Payment ${_paymentStatusLabel(reservation.paymentStatus)}',
                ),
              ),
              Chip(
                label: Text(
                  '${categoryLabel(reservation.category)} booking',
                ),
              ),
            ],
          ),
          if (canReview) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                FilledButton(
                  onPressed: isProcessing ? null : onApprove,
                  child: Text(isProcessing ? 'Working...' : 'Approve'),
                ),
                OutlinedButton(
                  onPressed: isProcessing ? null : onReject,
                  child: const Text('Reject'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

String categoryLabel(ServiceCategory category) => switch (category) {
      ServiceCategory.hall => 'Hall',
      ServiceCategory.car => 'Car',
      ServiceCategory.photographer => 'Photographer',
      ServiceCategory.entertainer => 'Entertainer',
    };

String _reservationStatusLabel(ReservationStatus status) => switch (status) {
      ReservationStatus.hold => 'On hold',
      ReservationStatus.pendingPayment => 'Pending payment',
      ReservationStatus.confirmed => 'Confirmed',
      ReservationStatus.pendingProvider => 'Awaiting decision',
      ReservationStatus.rejected => 'Rejected',
      ReservationStatus.cancelled => 'Cancelled',
      ReservationStatus.completed => 'Completed',
      ReservationStatus.refunded => 'Refunded',
    };

String _paymentStatusLabel(PaymentStatus status) => switch (status) {
      PaymentStatus.unpaid => 'Unpaid',
      PaymentStatus.depositPending => 'Deposit pending',
      PaymentStatus.depositPaid => 'Deposit paid',
      PaymentStatus.partiallyPaid => 'Partially paid',
      PaymentStatus.paid => 'Paid',
      PaymentStatus.refundPending => 'Refund review',
      PaymentStatus.refunded => 'Refunded',
    };

Color _reservationStatusColor(ReservationStatus status) => switch (status) {
      ReservationStatus.confirmed ||
      ReservationStatus.completed =>
        appColors.primaryLight,
      ReservationStatus.pendingProvider ||
      ReservationStatus.pendingPayment =>
        appColors.secondaryLight,
      ReservationStatus.rejected ||
      ReservationStatus.cancelled ||
      ReservationStatus.refunded =>
        Colors.red.withOpacity(0.14),
      ReservationStatus.hold => Colors.blueGrey.withOpacity(0.14),
    };
