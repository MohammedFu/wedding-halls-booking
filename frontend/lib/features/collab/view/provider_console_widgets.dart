import 'package:core/models/marketplace/booking_models.dart';
import 'package:core/models/marketplace/catalog_models.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:flutter/material.dart';
import 'package:frontend/common/view/app_colors.dart';
import 'package:frontend/utils/extensions.dart';
import 'package:intl/intl.dart';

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
            context.l10n.providerOnboarding,
            style: TextStyle(
              fontFamily: context.displayFontFamily,
              fontSize: 24,
              color: appColors.secondaryDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.providerOnboardingDescription,
            style: TextStyle(
              fontFamily: context.bodyFontFamily,
              color: appColors.secondaryDark.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: businessNameController,
            decoration: InputDecoration(labelText: context.l10n.businessName),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: businessCityController,
            decoration: InputDecoration(labelText: context.l10n.primaryCity),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: coverageAreasController,
            decoration: InputDecoration(
              labelText: context.l10n.coverageAreas,
              hintText: context.l10n.coverageAreasHint,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: businessDescriptionController,
            maxLines: 3,
            decoration: InputDecoration(labelText: context.l10n.description),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              child: Text(
                isSubmitting
                    ? context.l10n.creatingProfile
                    : context.l10n.createProviderProfile,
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
            context.l10n.createService,
            style: TextStyle(
              fontFamily: context.displayFontFamily,
              fontSize: 24,
              color: appColors.secondaryDark,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ServiceCategory>(
            value: selectedCategory,
            decoration: InputDecoration(labelText: context.l10n.category),
            items: ServiceCategory.values
                .map(
                  (category) => DropdownMenuItem(
                    value: category,
                    child: Text(context.l10n.categoryLabel(category)),
                  ),
                )
                .toList(),
            onChanged: onCategoryChanged,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceTitleController,
            decoration: InputDecoration(labelText: context.l10n.serviceTitle),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceDescriptionController,
            maxLines: 3,
            decoration: InputDecoration(labelText: context.l10n.description),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: serviceCityController,
                  decoration: InputDecoration(labelText: context.l10n.city),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: serviceLocationController,
                  decoration: InputDecoration(labelText: context.l10n.location),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceImageUrlController,
            decoration: InputDecoration(labelText: context.l10n.imageUrl),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceTagsController,
            decoration: InputDecoration(
              labelText: context.l10n.tags,
              hintText: context.l10n.tagsHint,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: serviceThemesController,
            decoration: InputDecoration(
              labelText: context.l10n.themes,
              hintText: context.l10n.themesHint,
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
                  decoration:
                      InputDecoration(labelText: context.l10n.basePrice),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: depositPercentageController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: context.l10n.depositPercentage,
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
                  decoration: InputDecoration(
                    labelText: context.l10n.weekendMultiplier,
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
                  decoration: InputDecoration(
                    labelText: context.l10n.overtimeHourlyRate,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: packageNameController,
            decoration: InputDecoration(labelText: context.l10n.packageName),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: packageDescriptionController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: context.l10n.packageDescription,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: durationHoursController,
                  keyboardType: TextInputType.number,
                  decoration:
                      InputDecoration(labelText: context.l10n.durationHours),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: guestCapacityController,
                  keyboardType: TextInputType.number,
                  decoration:
                      InputDecoration(labelText: context.l10n.guestCapacity),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: inclusionsController,
            decoration: InputDecoration(
              labelText: context.l10n.inclusions,
              hintText: context.l10n.inclusionsHint,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: slotMinutesController,
                  keyboardType: TextInputType.number,
                  decoration:
                      InputDecoration(labelText: context.l10n.slotMinutes),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: minLeadHoursController,
                  keyboardType: TextInputType.number,
                  decoration:
                      InputDecoration(labelText: context.l10n.minLeadHours),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: maxBookingsController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: context.l10n.maxBookingsPerSlot,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            value: instantBookable,
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.instantBooking),
            onChanged: onInstantBookableChanged,
          ),
          SwitchListTile(
            value: allowOvertime,
            contentPadding: EdgeInsets.zero,
            title: Text(context.l10n.allowOvertime),
            onChanged: onAllowOvertimeChanged,
          ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isSubmitting ? null : onSubmit,
              child: Text(
                isSubmitting
                    ? context.l10n.creatingService
                    : context.l10n.createService,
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
                    fontFamily: context.displayFontFamily,
                    fontSize: 24,
                    color: appColors.secondaryDark,
                  ),
                ),
              ),
              Chip(
                label: Text(
                  service.active ? context.l10n.active : context.l10n.inactive,
                ),
                backgroundColor: service.active
                    ? appColors.primaryLight
                    : appColors.secondaryLight,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${context.l10n.categoryLabel(service.category)} - ${service.city} - '
            '${service.location}',
            style: TextStyle(
              fontFamily: context.bodyFontFamily,
              color: appColors.secondaryDark.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            service.description,
            style: TextStyle(
              fontFamily: context.bodyFontFamily,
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
                  context.l10n.basePriceChip(
                    service.pricingRule.basePrice,
                  ),
                ),
              ),
              Chip(
                label: Text(
                  context.l10n.bookingModeLabel(service.bookingRules.mode),
                ),
              ),
              Chip(
                label: Text(
                  context.l10n.slotMinutesChip(
                    service.bookingRules.slotMinutes,
                  ),
                ),
              ),
              Chip(
                label: Text(
                  context.l10n.leadHoursChip(
                    service.bookingRules.minLeadHours,
                  ),
                ),
              ),
              Chip(
                label: Text(
                  context.l10n.maxBookingsChip(
                    service.bookingRules.maxBookingsPerSlot,
                  ),
                ),
              ),
              Chip(
                label: Text(
                  context.l10n.depositPercentChip(
                    (service.pricingRule.depositPercentage * 100).round(),
                  ),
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
                child: Text(context.l10n.editPricing),
              ),
              OutlinedButton(
                onPressed: onEditAvailability,
                child: Text(context.l10n.editAvailability),
              ),
              OutlinedButton(
                onPressed: onToggleBookingMode,
                child: Text(context.l10n.toggleBookingMode),
              ),
              TextButton(
                onPressed: onDeactivate,
                child: Text(context.l10n.deactivate),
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
              fontFamily: context.bodyFontFamily,
              color: appColors.secondaryDark.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontFamily: context.displayFontFamily,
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
                        fontFamily: context.displayFontFamily,
                        fontSize: 22,
                        color: appColors.secondaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormat('EEE, MMM d - h:mm a').format(reservation.startAt.toLocal())} - '
                      '${reservation.providerName}',
                      style: TextStyle(
                        fontFamily: context.bodyFontFamily,
                        color: appColors.secondaryDark.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(
                  context.l10n.providerReservationStatusLabel(
                    reservation.status,
                  ),
                ),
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
                  context.l10n.depositNow(reservation.depositAmount),
                ),
              ),
              Chip(
                label: Text(
                  context.l10n.paymentWithStatus(reservation.paymentStatus),
                ),
              ),
              Chip(
                label: Text(
                  '${context.l10n.categoryLabel(reservation.category)} '
                  '${context.l10n.booking}',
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
                  child: Text(
                    isProcessing ? context.l10n.working : context.l10n.approve,
                  ),
                ),
                OutlinedButton(
                  onPressed: isProcessing ? null : onReject,
                  child: Text(context.l10n.reject),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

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
