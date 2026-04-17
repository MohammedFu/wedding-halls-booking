import 'package:core/models/marketplace/catalog_models.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/common/view/app_colors.dart';
import 'package:frontend/features/collab/view/provider_console_widgets.dart';
import 'package:frontend/features/main/view/main_screen.dart';
import 'package:frontend/features/marketplace/provider/marketplace_providers.dart';
import 'package:frontend/utils/extensions.dart';

class CollabScreen extends ConsumerStatefulWidget {
  const CollabScreen({super.key});

  @override
  ConsumerState<CollabScreen> createState() => _CollabScreenState();
}

class _CollabScreenState extends ConsumerState<CollabScreen> {
  final _businessNameController = TextEditingController();
  final _businessDescriptionController = TextEditingController();
  final _businessCityController = TextEditingController();
  final _coverageAreasController = TextEditingController();
  final _serviceTitleController = TextEditingController();
  final _serviceDescriptionController = TextEditingController();
  final _serviceCityController = TextEditingController();
  final _serviceLocationController = TextEditingController();
  final _serviceImageUrlController = TextEditingController();
  final _serviceTagsController = TextEditingController();
  final _serviceThemesController = TextEditingController();
  final _basePriceController = TextEditingController(text: '500');
  final _depositPercentageController = TextEditingController(text: '0.30');
  final _weekendMultiplierController = TextEditingController(text: '1.10');
  final _overtimeRateController = TextEditingController(text: '50');
  final _packageNameController = TextEditingController();
  final _packageDescriptionController = TextEditingController();
  final _durationHoursController = TextEditingController(text: '4');
  final _guestCapacityController = TextEditingController(text: '100');
  final _inclusionsController = TextEditingController();
  final _slotMinutesController = TextEditingController(text: '60');
  final _minLeadHoursController = TextEditingController(text: '24');
  final _maxBookingsController = TextEditingController(text: '1');

  ServiceCategory _selectedCategory = ServiceCategory.hall;
  bool _allowOvertime = true;
  bool _instantBookable = false;
  bool _isRegisteringProvider = false;
  bool _isCreatingService = false;
  String? _processingReservationId;

  @override
  void dispose() {
    _businessNameController.dispose();
    _businessDescriptionController.dispose();
    _businessCityController.dispose();
    _coverageAreasController.dispose();
    _serviceTitleController.dispose();
    _serviceDescriptionController.dispose();
    _serviceCityController.dispose();
    _serviceLocationController.dispose();
    _serviceImageUrlController.dispose();
    _serviceTagsController.dispose();
    _serviceThemesController.dispose();
    _basePriceController.dispose();
    _depositPercentageController.dispose();
    _weekendMultiplierController.dispose();
    _overtimeRateController.dispose();
    _packageNameController.dispose();
    _packageDescriptionController.dispose();
    _durationHoursController.dispose();
    _guestCapacityController.dispose();
    _inclusionsController.dispose();
    _slotMinutesController.dispose();
    _minLeadHoursController.dispose();
    _maxBookingsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summaryAsync = ref.watch(providerDashboardSummaryProvider);
    final reservationsAsync = ref.watch(providerReservationsProvider);
    final servicesAsync = ref.watch(providerServicesProvider);
    final hasProviderProfile = summaryAsync.maybeWhen(
      data: (_) => true,
      orElse: () => false,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          children: [
            Text(
              context.l10n.providerConsole,
              style: TextStyle(
                fontFamily: context.displayFontFamily,
                fontSize: 32,
                color: appColors.secondaryDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.providerConsoleIntro,
              style: TextStyle(
                fontFamily: context.bodyFontFamily,
                color: appColors.secondaryDark.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 20),
            if (!hasProviderProfile)
              ProviderOnboardingCard(
                businessNameController: _businessNameController,
                businessDescriptionController: _businessDescriptionController,
                businessCityController: _businessCityController,
                coverageAreasController: _coverageAreasController,
                isSubmitting: _isRegisteringProvider,
                onSubmit: _registerProvider,
              )
            else
              summaryAsync.when(
                data: (summary) => GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.25,
                  children: [
                    MetricCard(context.l10n.business, summary.businessName),
                    MetricCard(
                      context.l10n.activeServices,
                      '${summary.activeServices}',
                    ),
                    MetricCard(
                      context.l10n.pendingApprovals,
                      '${summary.pendingReservations}',
                    ),
                    MetricCard(
                      context.l10n.confirmed,
                      '${summary.confirmedReservations}',
                    ),
                    MetricCard(
                      context.l10n.revenue,
                      '\$${summary.monthlyRevenue.toStringAsFixed(0)}',
                    ),
                    MetricCard(
                      context.l10n.rating,
                      summary.averageRating.toStringAsFixed(1),
                    ),
                  ],
                ),
                error: (error, _) =>
                    MetricCard(context.l10n.providerStatus, '$error'),
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            if (hasProviderProfile) const SizedBox(height: 20),
            if (hasProviderProfile)
              ServiceComposerCard(
                serviceTitleController: _serviceTitleController,
                serviceDescriptionController: _serviceDescriptionController,
                serviceCityController: _serviceCityController,
                serviceLocationController: _serviceLocationController,
                serviceImageUrlController: _serviceImageUrlController,
                serviceTagsController: _serviceTagsController,
                serviceThemesController: _serviceThemesController,
                basePriceController: _basePriceController,
                depositPercentageController: _depositPercentageController,
                weekendMultiplierController: _weekendMultiplierController,
                overtimeRateController: _overtimeRateController,
                packageNameController: _packageNameController,
                packageDescriptionController: _packageDescriptionController,
                durationHoursController: _durationHoursController,
                guestCapacityController: _guestCapacityController,
                inclusionsController: _inclusionsController,
                slotMinutesController: _slotMinutesController,
                minLeadHoursController: _minLeadHoursController,
                maxBookingsController: _maxBookingsController,
                selectedCategory: _selectedCategory,
                allowOvertime: _allowOvertime,
                instantBookable: _instantBookable,
                isSubmitting: _isCreatingService,
                onCategoryChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
                onAllowOvertimeChanged: (value) {
                  setState(() => _allowOvertime = value);
                },
                onInstantBookableChanged: (value) {
                  setState(() => _instantBookable = value);
                },
                onSubmit: _createService,
              ),
            if (hasProviderProfile) const SizedBox(height: 20),
            if (hasProviderProfile)
              Text(
                context.l10n.yourServices,
                style: TextStyle(
                  fontFamily: context.displayFontFamily,
                  fontSize: 24,
                  color: appColors.secondaryDark,
                ),
              ),
            if (hasProviderProfile) const SizedBox(height: 12),
            if (hasProviderProfile)
              servicesAsync.when(
                data: (response) {
                  if (response.items.isEmpty) {
                    return MetricCard(
                      context.l10n.noServicesYet,
                      context.l10n.noServicesYetMessage,
                    );
                  }
                  return Column(
                    children: response.items
                        .map(
                          (service) => ProviderServiceCard(
                            service: service,
                            onDeactivate: () => _deactivateService(service.id),
                            onEditPricing: () => _editPricing(service),
                            onEditAvailability: () =>
                                _editAvailability(service),
                            onToggleBookingMode: () =>
                                _toggleBookingMode(service),
                          ),
                        )
                        .toList(),
                  );
                },
                error: (error, _) =>
                    MetricCard(context.l10n.serviceManager, '$error'),
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            if (hasProviderProfile) const SizedBox(height: 20),
            if (hasProviderProfile)
              Text(
                context.l10n.upcomingReservations,
                style: TextStyle(
                  fontFamily: context.displayFontFamily,
                  fontSize: 24,
                  color: appColors.secondaryDark,
                ),
              ),
            if (hasProviderProfile) const SizedBox(height: 12),
            if (hasProviderProfile)
              reservationsAsync.when(
                data: (response) {
                  if (response.items.isEmpty) {
                    return MetricCard(
                      context.l10n.noReservationsYet,
                      context.l10n.noReservationsYetMessage,
                    );
                  }
                  return Column(
                    children: response.items
                        .map(
                          (item) => ProviderReservationCard(
                            reservation: item,
                            isProcessing: _processingReservationId == item.id,
                            onApprove: () => _approveReservation(item.id),
                            onReject: () => _rejectReservation(item.id),
                          ),
                        )
                        .toList(),
                  );
                },
                error: (_, __) => const SizedBox.shrink(),
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
            SizedBox(height: MainScreen.bottomNavBarHeight(context)),
          ],
        ),
      ),
    );
  }

  Future<void> _registerProvider() async {
    final businessName = _businessNameController.text.trim();
    final description = _businessDescriptionController.text.trim();
    final city = _businessCityController.text.trim();
    final coverageAreas = _csv(_coverageAreasController.text);
    if (businessName.isEmpty || description.isEmpty || city.isEmpty) {
      context.showSnackbar(context.l10n.fillBusinessFields);
      return;
    }

    setState(() => _isRegisteringProvider = true);
    try {
      await ref.read(marketplaceApiProvider).registerProvider(
            ProviderRegistrationRequest(
              businessName: businessName,
              description: description,
              city: city,
              coverageAreas: coverageAreas.isEmpty ? [city] : coverageAreas,
            ),
          );
      if (!mounted) return;
      ref
        ..invalidate(providerDashboardSummaryProvider)
        ..invalidate(providerServicesProvider);
      context.showSnackbar(context.l10n.providerProfileCreated);
    } catch (e) {
      if (!mounted) return;
      context.showSnackbar('$e');
    } finally {
      if (mounted) {
        setState(() => _isRegisteringProvider = false);
      }
    }
  }

  Future<void> _createService() async {
    if (_serviceTitleController.text.trim().isEmpty ||
        _serviceDescriptionController.text.trim().isEmpty ||
        _serviceCityController.text.trim().isEmpty ||
        _serviceLocationController.text.trim().isEmpty ||
        _serviceImageUrlController.text.trim().isEmpty ||
        _packageNameController.text.trim().isEmpty ||
        _packageDescriptionController.text.trim().isEmpty) {
      context.showSnackbar(context.l10n.completeServiceFields);
      return;
    }

    setState(() => _isCreatingService = true);
    try {
      await ref.read(marketplaceApiProvider).createProviderService(
            _serviceRequestFromInputs(),
          );
      if (!mounted) return;
      _clearServiceForm();
      ref
        ..invalidate(providerServicesProvider)
        ..invalidate(providerDashboardSummaryProvider)
        ..invalidate(catalogProvider);
      context.showSnackbar(context.l10n.serviceCreatedPublished);
    } catch (e) {
      if (!mounted) return;
      context.showSnackbar('$e');
    } finally {
      if (mounted) {
        setState(() => _isCreatingService = false);
      }
    }
  }

  Future<void> _toggleBookingMode(ServiceItem service) async {
    try {
      final currentRules = service.bookingRules;
      final nextMode = currentRules.mode == BookingMode.instant
          ? BookingMode.approvalRequired
          : BookingMode.instant;
      await ref.read(marketplaceApiProvider).updateProviderBookingRules(
            serviceId: service.id,
            bookingRules: BookingRules(
              mode: nextMode,
              slotMinutes: currentRules.slotMinutes,
              minLeadHours: currentRules.minLeadHours,
              maxBookingsPerSlot: currentRules.maxBookingsPerSlot,
              allowOvertime: currentRules.allowOvertime,
            ),
          );
      if (!mounted) return;
      ref
        ..invalidate(providerServicesProvider)
        ..invalidate(catalogProvider);
      context.showSnackbar(context.l10n.bookingModeUpdated);
    } catch (e) {
      if (!mounted) return;
      context.showSnackbar('$e');
    }
  }

  Future<void> _editPricing(ServiceItem service) async {
    final priceController = TextEditingController(
      text: service.pricingRule.basePrice.toStringAsFixed(0),
    );
    final depositController = TextEditingController(
      text: service.pricingRule.depositPercentage.toStringAsFixed(2),
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(context.l10n.editPricing),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: priceController,
                decoration: InputDecoration(labelText: context.l10n.basePrice),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: depositController,
                decoration: InputDecoration(
                  labelText: context.l10n.depositPercentage,
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(context.l10n.save),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      priceController.dispose();
      depositController.dispose();
      return;
    }

    try {
      await ref.read(marketplaceApiProvider).updateProviderPricing(
            serviceId: service.id,
            pricingRule: PricingRule(
              basePrice: double.tryParse(priceController.text) ??
                  service.pricingRule.basePrice,
              depositPercentage: double.tryParse(depositController.text) ??
                  service.pricingRule.depositPercentage,
              weekendMultiplier: service.pricingRule.weekendMultiplier,
              overtimeHourlyRate: service.pricingRule.overtimeHourlyRate,
              currency: service.pricingRule.currency,
            ),
          );
      if (!mounted) return;
      ref
        ..invalidate(providerServicesProvider)
        ..invalidate(catalogProvider);
      context.showSnackbar(context.l10n.pricingUpdated);
    } catch (e) {
      if (!mounted) return;
      context.showSnackbar('$e');
    } finally {
      priceController.dispose();
      depositController.dispose();
    }
  }

  Future<void> _editAvailability(ServiceItem service) async {
    final slotController = TextEditingController(
      text: service.bookingRules.slotMinutes.toString(),
    );
    final leadController = TextEditingController(
      text: service.bookingRules.minLeadHours.toString(),
    );
    final maxBookingsController = TextEditingController(
      text: service.bookingRules.maxBookingsPerSlot.toString(),
    );
    var allowOvertime = service.bookingRules.allowOvertime;

    final bookingRules = await showDialog<BookingRules>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(context.l10n.editAvailability),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: slotController,
                    decoration: InputDecoration(
                      labelText: context.l10n.slotMinutes,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: leadController,
                    decoration: InputDecoration(
                      labelText: context.l10n.minimumLeadHours,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: maxBookingsController,
                    decoration: InputDecoration(
                      labelText: context.l10n.maxBookingsPerSlot,
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: allowOvertime,
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.l10n.allowOvertime),
                    onChanged: (value) {
                      setDialogState(() => allowOvertime = value);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(context.l10n.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(
                      BookingRules(
                        mode: service.bookingRules.mode,
                        slotMinutes: int.tryParse(slotController.text) ??
                            service.bookingRules.slotMinutes,
                        minLeadHours: int.tryParse(leadController.text) ??
                            service.bookingRules.minLeadHours,
                        maxBookingsPerSlot:
                            int.tryParse(maxBookingsController.text) ??
                                service.bookingRules.maxBookingsPerSlot,
                        allowOvertime: allowOvertime,
                      ),
                    );
                  },
                  child: Text(context.l10n.save),
                ),
              ],
            );
          },
        );
      },
    );

    slotController.dispose();
    leadController.dispose();
    maxBookingsController.dispose();

    if (bookingRules == null) {
      return;
    }

    try {
      await ref.read(marketplaceApiProvider).updateProviderAvailability(
            serviceId: service.id,
            bookingRules: bookingRules,
          );
      if (!mounted) return;
      ref
        ..invalidate(providerServicesProvider)
        ..invalidate(catalogProvider);
      context.showSnackbar(context.l10n.availabilityUpdated);
    } catch (e) {
      if (!mounted) return;
      context.showSnackbar('$e');
    }
  }

  Future<void> _deactivateService(String serviceId) async {
    try {
      await ref
          .read(marketplaceApiProvider)
          .deactivateProviderService(serviceId);
      if (!mounted) return;
      ref
        ..invalidate(providerServicesProvider)
        ..invalidate(providerDashboardSummaryProvider)
        ..invalidate(catalogProvider);
      context.showSnackbar(context.l10n.serviceDeactivated);
    } catch (e) {
      if (!mounted) return;
      context.showSnackbar('$e');
    }
  }

  Future<void> _approveReservation(String reservationId) async {
    setState(() => _processingReservationId = reservationId);
    try {
      await ref
          .read(marketplaceApiProvider)
          .approveProviderReservation(reservationId);
      if (!mounted) return;
      ref
        ..invalidate(providerReservationsProvider)
        ..invalidate(providerDashboardSummaryProvider)
        ..invalidate(currentEventOrderDetailsProvider);
      context.showSnackbar(context.l10n.reservationApproved);
    } catch (e) {
      if (!mounted) return;
      context.showSnackbar('$e');
    } finally {
      if (mounted) {
        setState(() => _processingReservationId = null);
      }
    }
  }

  Future<void> _rejectReservation(String reservationId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.rejectReservation),
          content: Text(context.l10n.rejectReservationDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.keep),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.l10n.reject),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }

    setState(() => _processingReservationId = reservationId);
    try {
      await ref
          .read(marketplaceApiProvider)
          .rejectProviderReservation(reservationId);
      if (!mounted) return;
      ref
        ..invalidate(providerReservationsProvider)
        ..invalidate(providerDashboardSummaryProvider)
        ..invalidate(currentEventOrderDetailsProvider);
      context.showSnackbar(
        context.l10n.reservationRejectedRefundReviewStarted,
      );
    } catch (e) {
      if (!mounted) return;
      context.showSnackbar('$e');
    } finally {
      if (mounted) {
        setState(() => _processingReservationId = null);
      }
    }
  }

  ProviderServiceUpsertRequest _serviceRequestFromInputs() {
    return ProviderServiceUpsertRequest(
      category: _selectedCategory,
      title: _serviceTitleController.text.trim(),
      description: _serviceDescriptionController.text.trim(),
      city: _serviceCityController.text.trim(),
      location: _serviceLocationController.text.trim(),
      imageUrl: _serviceImageUrlController.text.trim(),
      tags: _csv(_serviceTagsController.text),
      themes: _csv(_serviceThemesController.text),
      basePrice: double.tryParse(_basePriceController.text) ?? 500,
      depositPercentage:
          double.tryParse(_depositPercentageController.text) ?? 0.30,
      weekendMultiplier:
          double.tryParse(_weekendMultiplierController.text) ?? 1.10,
      overtimeHourlyRate: double.tryParse(_overtimeRateController.text) ?? 50,
      currency: 'USD',
      packageName: _packageNameController.text.trim(),
      packageDescription: _packageDescriptionController.text.trim(),
      durationHours: int.tryParse(_durationHoursController.text) ?? 4,
      guestCapacity: int.tryParse(_guestCapacityController.text),
      inclusions: _csv(_inclusionsController.text),
      slotMinutes: int.tryParse(_slotMinutesController.text) ?? 60,
      minLeadHours: int.tryParse(_minLeadHoursController.text) ?? 24,
      maxBookingsPerSlot: int.tryParse(_maxBookingsController.text) ?? 1,
      allowOvertime: _allowOvertime,
      instantBookable: _instantBookable,
    );
  }

  void _clearServiceForm() {
    _serviceTitleController.clear();
    _serviceDescriptionController.clear();
    _serviceCityController.clear();
    _serviceLocationController.clear();
    _serviceImageUrlController.clear();
    _serviceTagsController.clear();
    _serviceThemesController.clear();
    _packageNameController.clear();
    _packageDescriptionController.clear();
    _inclusionsController.clear();
    setState(() {
      _selectedCategory = ServiceCategory.hall;
      _allowOvertime = true;
      _instantBookable = false;
    });
  }

  List<String> _csv(String raw) {
    return raw
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
  }
}
