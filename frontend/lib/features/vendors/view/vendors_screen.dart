import 'package:core/models/marketplace/catalog_models.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/common/view/app_colors.dart';
import 'package:frontend/features/main/view/main_screen.dart';
import 'package:frontend/features/marketplace/provider/marketplace_providers.dart';
import 'package:frontend/utils/extensions.dart';
import 'package:intl/intl.dart';

class VendorsScreen extends ConsumerWidget {
  const VendorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final selectedCity = ref.watch(selectedCityProvider);
    final instantOnly = ref.watch(instantOnlyProvider);
    final eventDate = ref.watch(selectedEventDateProvider);
    final startHour = ref.watch(selectedStartHourProvider);
    final checkout = ref.watch(checkoutControllerProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: catalog.when(
          data: (response) {
            final items = response.items;
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(catalogProvider);
                await ref.read(catalogProvider.future);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                children: [
                  Text(
                    context.l10n.bookYourFullEventTeam,
                    style: TextStyle(
                      fontFamily: context.displayFontFamily,
                      fontSize: 32,
                      color: appColors.secondaryDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.vendorsIntro,
                    style: TextStyle(
                      fontFamily: context.bodyFontFamily,
                      fontSize: 15,
                      color: appColors.secondaryDark.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _PlannerBar(
                    eventDate: eventDate,
                    startHour: startHour,
                    selectedCity: selectedCity,
                    cities: response.availableCities,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: Text(context.l10n.all),
                        selected: selectedCategory == null,
                        onSelected: (_) => ref
                            .read(selectedCategoryProvider.notifier)
                            .state = null,
                      ),
                      ...ServiceCategory.values.map(
                        (category) => FilterChip(
                          label: Text(context.l10n.categoryLabel(category)),
                          selected: selectedCategory == category,
                          onSelected: (_) => ref
                              .read(selectedCategoryProvider.notifier)
                              .state = category,
                        ),
                      ),
                      FilterChip(
                        label: Text(context.l10n.instantOnly),
                        selected: instantOnly,
                        onSelected: (value) => ref
                            .read(instantOnlyProvider.notifier)
                            .state = value,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _CheckoutPanel(checkout: checkout, services: items),
                  const SizedBox(height: 20),
                  if (items.isEmpty)
                    _EmptyState(message: context.l10n.noServicesMatchFilters)
                  else
                    ...items.map(
                      (service) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _ServiceCard(service: service),
                      ),
                    ),
                  SizedBox(height: MainScreen.bottomNavBarHeight(context)),
                ],
              ),
            );
          },
          error: (error, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _EmptyState(message: context.l10n.couldNotLoadServices(error)),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}

class _PlannerBar extends ConsumerWidget {
  const _PlannerBar({
    required this.eventDate,
    required this.startHour,
    required this.selectedCity,
    required this.cities,
  });

  final DateTime eventDate;
  final int startHour;
  final String? selectedCity;
  final List<String> cities;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            context.l10n.plannerSettings,
            style: TextStyle(
              fontFamily: context.displayFontFamily,
              fontSize: 24,
              color: appColors.secondaryDark,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _PlannerField(
                  label: context.l10n.eventDate,
                  value: DateFormat('EEE, MMM d').format(eventDate),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: eventDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      ref.read(selectedEventDateProvider.notifier).state =
                          picked;
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: startHour,
                  decoration:
                      InputDecoration(labelText: context.l10n.startHour),
                  items: [
                    for (var hour = 9; hour <= 20; hour++)
                      DropdownMenuItem(
                        value: hour,
                        child: Text('${hour.toString().padLeft(2, '0')}:00'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      ref.read(selectedStartHourProvider.notifier).state =
                          value;
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String?>(
            value: selectedCity,
            decoration: InputDecoration(labelText: context.l10n.city),
            items: [
              DropdownMenuItem<String?>(
                child: Text(context.l10n.allCities),
              ),
              ...cities.map(
                (city) => DropdownMenuItem<String?>(
                  value: city,
                  child: Text(city),
                ),
              ),
            ],
            onChanged: (value) =>
                ref.read(selectedCityProvider.notifier).state = value,
          ),
        ],
      ),
    );
  }
}

class _PlannerField extends StatelessWidget {
  const _PlannerField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(value),
      ),
    );
  }
}

class _CheckoutPanel extends StatelessWidget {
  const _CheckoutPanel({
    required this.checkout,
    required this.services,
  });

  final CheckoutState checkout;
  final List<ServiceItem> services;

  @override
  Widget build(BuildContext context) {
    final selectedServices = checkout.items
        .map((item) {
          final matches =
              services.where((service) => service.id == item.serviceId);
          return matches.isEmpty ? null : matches.first;
        })
        .whereType<ServiceItem>()
        .toList();
    return Consumer(
      builder: (context, ref, _) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [appColors.secondaryDark, appColors.accent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.unifiedCheckout,
                style: TextStyle(
                  fontFamily: context.displayFontFamily,
                  fontSize: 24,
                  color: appColors.surface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                selectedServices.isEmpty
                    ? context.l10n.addServicesBelow
                    : selectedServices
                        .map((service) => service.title)
                        .join('  -  '),
                style: TextStyle(
                  fontFamily: context.bodyFontFamily,
                  color: appColors.surface.withOpacity(0.85),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: selectedServices
                    .map(
                      (service) => Chip(
                        label: Text(service.title),
                        onDeleted: () => ref
                            .read(checkoutControllerProvider.notifier)
                            .removeService(service.id),
                      ),
                    )
                    .toList(),
              ),
              if (checkout.quote != null) ...[
                const SizedBox(height: 16),
                Text(
                  context.l10n.depositNow(checkout.quote!.depositAmount),
                  style: TextStyle(
                    fontFamily: context.bodyFontFamily,
                    color: appColors.surface,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  context.l10n.totalPackageValue(checkout.quote!.totalAmount),
                  style: TextStyle(
                    fontFamily: context.bodyFontFamily,
                    color: appColors.surface.withOpacity(0.85),
                  ),
                ),
              ],
              if (checkout.depositIntent != null &&
                  checkout.confirmation == null) ...[
                const SizedBox(height: 12),
                Text(
                  context.l10n.paymentIntent(
                    checkout.depositIntent!.provider,
                    checkout.depositIntent!.status,
                  ),
                  style: TextStyle(
                    fontFamily: context.bodyFontFamily,
                    color: appColors.surface.withOpacity(0.85),
                  ),
                ),
              ],
              if (checkout.confirmation != null) ...[
                const SizedBox(height: 12),
                Text(
                  context.l10n.reservationStatus(
                    checkout.confirmation!.order.status,
                  ),
                  style: TextStyle(
                    fontFamily: context.bodyFontFamily,
                    color: appColors.primaryMedium,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              if (checkout.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  checkout.error!,
                  style: TextStyle(
                    color: Colors.white,
                    fontFamily: context.bodyFontFamily,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: checkout.isLoading || checkout.items.isEmpty
                          ? null
                          : () => ref
                              .read(checkoutControllerProvider.notifier)
                              .createHoldAndQuote(),
                      child: Text(
                        checkout.isLoading
                            ? context.l10n.working
                            : context.l10n.holdAndQuote,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: checkout.isLoading ||
                              checkout.hold == null ||
                              checkout.confirmation != null
                          ? null
                          : () => ref
                              .read(checkoutControllerProvider.notifier)
                              .confirmCheckout(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: appColors.surface,
                        side: BorderSide(color: appColors.surface),
                      ),
                      child: Text(context.l10n.payDemoDeposit),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ServiceCard extends ConsumerWidget {
  const _ServiceCard({required this.service});

  final ServiceItem service;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventDate = ref.watch(selectedEventDateProvider);
    final startHour = ref.watch(selectedStartHourProvider);
    return Container(
      decoration: BoxDecoration(
        color: appColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                service.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: appColors.secondaryLight,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: appColors.primaryLight,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(context.l10n.categoryLabel(service.category)),
                    ),
                    const Spacer(),
                    Text(
                      service.instantBookable
                          ? context.l10n.instant
                          : context.l10n.approval,
                      style: TextStyle(
                        color: service.instantBookable
                            ? Colors.green.shade700
                            : Colors.orange.shade800,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  service.title,
                  style: TextStyle(
                    fontFamily: context.displayFontFamily,
                    fontSize: 28,
                    color: appColors.secondaryDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${service.provider.businessName} - '
                  '${service.city} - ${service.location}',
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
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: service.tags
                      .map((tag) => Chip(label: Text(tag)))
                      .toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  context.l10n.availabilityPricing(
                    service.pricingRule.basePrice,
                    (service.pricingRule.depositPercentage * 100).round(),
                  ),
                  style: TextStyle(
                    fontFamily: context.bodyFontFamily,
                    fontWeight: FontWeight.w700,
                    color: appColors.accent,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => ref
                            .read(checkoutControllerProvider.notifier)
                            .addService(service, eventDate, startHour),
                        child: Text(context.l10n.addToEventOrder),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.outlined(
                      onPressed: () async {
                        await ref
                            .read(marketplaceApiProvider)
                            .toggleFavorite(service.id);
                        ref.invalidate(catalogProvider);
                      },
                      icon: const Icon(Icons.favorite_border),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: appColors.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: context.bodyFontFamily,
          color: appColors.secondaryDark,
        ),
      ),
    );
  }
}
