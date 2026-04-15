import 'package:core/models/auth/dta_user.dart';
import 'package:core/models/marketplace/booking_models.dart';
import 'package:core/models/marketplace/catalog_models.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:mongo_dart/mongo_dart.dart';

import '../utils/extensions.dart';

abstract class ProviderRepository {
  Future<ProviderProfile> registerProvider({
    required DTAUser user,
    required ProviderRegistrationRequest request,
  });

  Future<ProviderDashboardSummary?> getDashboardSummary(String userEmail);

  Future<ProviderReservationsResponse> listReservations(String userEmail);

  Future<bool> approveReservation({
    required String userEmail,
    required String reservationId,
  });

  Future<bool> rejectReservation({
    required String userEmail,
    required String reservationId,
  });

  Future<ProviderServicesResponse> listServices(String userEmail);

  Future<ServiceItem?> createService({
    required String userEmail,
    required ProviderServiceUpsertRequest request,
  });

  Future<ServiceItem?> updateService({
    required String userEmail,
    required String serviceId,
    required ProviderServiceUpsertRequest request,
  });

  Future<bool> deactivateService({
    required String userEmail,
    required String serviceId,
  });

  Future<bool> updateAvailability({
    required String userEmail,
    required String serviceId,
    required BookingRules bookingRules,
  });

  Future<bool> updatePricingRules({
    required String userEmail,
    required String serviceId,
    required PricingRule pricingRule,
  });

  Future<bool> updateBookingRules({
    required String userEmail,
    required String serviceId,
    required BookingRules bookingRules,
  });
}

class MongoProviderRepository implements ProviderRepository {
  MongoProviderRepository({required this.mongoDb});

  final Db mongoDb;

  @override
  Future<ProviderProfile> registerProvider({
    required DTAUser user,
    required ProviderRegistrationRequest request,
  }) async {
    final providerId = 'provider-${ObjectId().oid}';
    final modifier = modify
      ..set('userEmail', user.email)
      ..set('businessName', request.businessName)
      ..set('description', request.description)
      ..set('city', request.city)
      ..set('coverageAreas', request.coverageAreas)
      ..set('rating', 0)
      ..set('reviewCount', 0)
      ..set('verified', false)
      ..set('responseTimeHours', request.responseTimeHours);
    await mongoDb.providerProfilesCollection.updateOne(
      where.eq('userEmail', user.email),
      modifier,
      upsert: true,
    );
    final persisted = await mongoDb.providerProfilesCollection.findOne(
      where.eq('userEmail', user.email),
    );
    return ProviderProfile.fromJson({
      'id': persisted?['_id'] ?? providerId,
      ...(persisted == null ? {} : Map<String, dynamic>.from(persisted)),
    });
  }

  @override
  Future<ProviderDashboardSummary?> getDashboardSummary(
    String userEmail,
  ) async {
    final profile = await mongoDb.providerProfilesCollection.findOne(
      where.eq('userEmail', userEmail),
    );
    if (profile == null) return null;
    final providerId = _stringId(profile['_id']);
    final services = await mongoDb.servicesCollection
        .find(
          where.eq('providerId', providerId),
        )
        .toList();
    final reservations = await mongoDb.reservationsCollection
        .find(
          where.eq('providerId', providerId),
        )
        .toList();
    final items = reservations
        .map((e) => Reservation.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return ProviderDashboardSummary(
      businessName: profile['businessName'] as String,
      activeServices:
          services.where((service) => service['active'] == true).length,
      pendingReservations: items
          .where((item) => item.status == ReservationStatus.pendingProvider)
          .length,
      confirmedReservations: items
          .where((item) => item.status == ReservationStatus.confirmed)
          .length,
      monthlyRevenue: items
          .where(
            (item) =>
                item.status != ReservationStatus.rejected &&
                item.status != ReservationStatus.cancelled &&
                item.status != ReservationStatus.refunded,
          )
          .fold<double>(0, (sum, item) => sum + item.depositAmount),
      averageRating: (profile['rating'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  Future<ProviderReservationsResponse> listReservations(
    String userEmail,
  ) async {
    final profile = await mongoDb.providerProfilesCollection.findOne(
      where.eq('userEmail', userEmail),
    );
    if (profile == null) {
      return const ProviderReservationsResponse(items: []);
    }
    final items = await mongoDb.reservationsCollection
        .find(
          where.eq('providerId', _stringId(profile['_id'])),
        )
        .toList();
    return ProviderReservationsResponse(
      items: items
          .map((e) => Reservation.fromJson(Map<String, dynamic>.from(e)))
          .toList()
        ..sort((a, b) => a.startAt.compareTo(b.startAt)),
    );
  }

  @override
  Future<bool> approveReservation({
    required String userEmail,
    required String reservationId,
  }) async {
    return _reviewReservation(
      userEmail: userEmail,
      reservationId: reservationId,
      nextStatus: ReservationStatus.confirmed,
      paymentStatus: PaymentStatus.depositPaid,
    );
  }

  @override
  Future<bool> rejectReservation({
    required String userEmail,
    required String reservationId,
  }) async {
    return _reviewReservation(
      userEmail: userEmail,
      reservationId: reservationId,
      nextStatus: ReservationStatus.rejected,
      paymentStatus: PaymentStatus.refundPending,
    );
  }

  @override
  Future<ProviderServicesResponse> listServices(String userEmail) async {
    final profile = await _providerProfile(userEmail);
    if (profile == null) {
      return const ProviderServicesResponse(items: []);
    }
    final providerId = _stringId(profile['_id']);
    final services = await mongoDb.servicesCollection
        .find(where.eq('providerId', providerId))
        .toList();
    final providerProfile = ProviderProfile.fromJson({
      'id': providerId,
      ...Map<String, dynamic>.from(profile),
    });
    return ProviderServicesResponse(
      items: services
          .map(
            (raw) => _serviceFromRaw(
              raw: Map<String, dynamic>.from(raw),
              provider: providerProfile,
            ),
          )
          .toList()
        ..sort((a, b) => a.title.compareTo(b.title)),
    );
  }

  @override
  Future<ServiceItem?> createService({
    required String userEmail,
    required ProviderServiceUpsertRequest request,
  }) async {
    final profile = await _providerProfile(userEmail);
    if (profile == null) return null;
    final providerId = _stringId(profile['_id']);
    final serviceId = 'service-${ObjectId().oid}';
    final packageId = 'pkg-${ObjectId().oid}';
    final payload = _servicePayload(
      serviceId: serviceId,
      providerId: providerId,
      packageId: packageId,
      request: request,
    );
    final result = await mongoDb.servicesCollection.insertOne(payload);
    if (!result.isSuccess) return null;
    return _serviceFromRaw(
      raw: payload,
      provider: ProviderProfile.fromJson({
        'id': providerId,
        ...Map<String, dynamic>.from(profile),
      }),
    );
  }

  @override
  Future<ServiceItem?> updateService({
    required String userEmail,
    required String serviceId,
    required ProviderServiceUpsertRequest request,
  }) async {
    final profile = await _providerProfile(userEmail);
    if (profile == null) return null;
    final providerId = _stringId(profile['_id']);
    final existing = await mongoDb.servicesCollection.findOne(
      where.eq('_id', serviceId).eq('providerId', providerId),
    );
    if (existing == null) return null;
    final existingPackages =
        (existing['packages'] as List<dynamic>? ?? const <dynamic>[])
            .cast<Map<dynamic, dynamic>>();
    final packageId = existingPackages.isEmpty
        ? 'pkg-${ObjectId().oid}'
        : '${existingPackages.first['id']}';
    final payload = _servicePayload(
      serviceId: serviceId,
      providerId: providerId,
      packageId: packageId,
      request: request,
      rating: (existing['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: existing['reviewCount'] as int? ?? 0,
    );
    final modifier = modify;
    payload.forEach((key, value) {
      if (key != '_id') {
        modifier.set(key, value);
      }
    });
    final result = await mongoDb.servicesCollection.updateOne(
      where.eq('_id', serviceId).eq('providerId', providerId),
      modifier,
    );
    if (!result.isSuccess) return null;
    return _serviceFromRaw(
      raw: payload,
      provider: ProviderProfile.fromJson({
        'id': providerId,
        ...Map<String, dynamic>.from(profile),
      }),
    );
  }

  @override
  Future<bool> deactivateService({
    required String userEmail,
    required String serviceId,
  }) async {
    if (!await _ownsService(userEmail: userEmail, serviceId: serviceId)) {
      return false;
    }
    final result = await mongoDb.servicesCollection.updateOne(
      where.eq('_id', serviceId),
      modify
        ..set('active', false)
        ..set('instantBookable', false),
    );
    return result.isSuccess;
  }

  @override
  Future<bool> updateAvailability({
    required String userEmail,
    required String serviceId,
    required BookingRules bookingRules,
  }) {
    return updateBookingRules(
      userEmail: userEmail,
      serviceId: serviceId,
      bookingRules: bookingRules,
    );
  }

  @override
  Future<bool> updatePricingRules({
    required String userEmail,
    required String serviceId,
    required PricingRule pricingRule,
  }) async {
    if (!await _ownsService(userEmail: userEmail, serviceId: serviceId)) {
      return false;
    }
    final result = await mongoDb.servicesCollection.updateOne(
      where.eq('_id', serviceId),
      modify.set('pricingRule', pricingRule.toJson()),
    );
    return result.isSuccess;
  }

  @override
  Future<bool> updateBookingRules({
    required String userEmail,
    required String serviceId,
    required BookingRules bookingRules,
  }) async {
    if (!await _ownsService(userEmail: userEmail, serviceId: serviceId)) {
      return false;
    }
    final result = await mongoDb.servicesCollection.updateOne(
      where.eq('_id', serviceId),
      modify
        ..set('bookingRules', bookingRules.toJson())
        ..set('instantBookable', bookingRules.mode == BookingMode.instant),
    );
    return result.isSuccess;
  }

  Future<bool> _ownsService({
    required String userEmail,
    required String serviceId,
  }) async {
    final profile = await _providerProfile(userEmail);
    if (profile == null) return false;
    final service = await mongoDb.servicesCollection.findOne(
      where.eq('_id', serviceId).eq('providerId', _stringId(profile['_id'])),
    );
    return service != null;
  }

  Future<bool> _reviewReservation({
    required String userEmail,
    required String reservationId,
    required ReservationStatus nextStatus,
    required PaymentStatus paymentStatus,
  }) async {
    final profile = await _providerProfile(userEmail);
    if (profile == null) return false;

    final providerId = _stringId(profile['_id']);
    final existing = await mongoDb.reservationsCollection.findOne(
      where
          .eq('_id', reservationId)
          .eq('providerId', providerId)
          .eq('status', ReservationStatus.pendingProvider.name),
    );
    if (existing == null) return false;

    final result = await mongoDb.reservationsCollection.updateOne(
      where.eq('_id', reservationId).eq('providerId', providerId),
      modify
        ..set('status', nextStatus.name)
        ..set('paymentStatus', paymentStatus.name),
    );
    if (!result.isSuccess) return false;

    if (nextStatus == ReservationStatus.rejected) {
      final payments = await mongoDb.paymentsCollection
          .find(where.eq('reservationId', reservationId))
          .toList();
      for (final payment in payments) {
        await mongoDb.paymentsCollection.updateOne(
          where.eq('_id', '${payment['_id']}'),
          modify.set('status', PaymentStatus.refundPending.name),
        );
      }
    }

    return true;
  }

  Future<Map<String, dynamic>?> _providerProfile(String userEmail) {
    return mongoDb.providerProfilesCollection.findOne(
      where.eq('userEmail', userEmail),
    );
  }

  Map<String, dynamic> _servicePayload({
    required String serviceId,
    required String providerId,
    required String packageId,
    required ProviderServiceUpsertRequest request,
    double rating = 0,
    int reviewCount = 0,
  }) {
    final bookingRules = BookingRules(
      mode: request.instantBookable
          ? BookingMode.instant
          : BookingMode.approvalRequired,
      slotMinutes: request.slotMinutes,
      minLeadHours: request.minLeadHours,
      maxBookingsPerSlot: request.maxBookingsPerSlot,
      allowOvertime: request.allowOvertime,
    );
    return {
      '_id': serviceId,
      'providerId': providerId,
      'category': request.category.name,
      'title': request.title,
      'description': request.description,
      'city': request.city,
      'location': request.location,
      'imageUrl': request.imageUrl,
      'tags': request.tags,
      'themes': request.themes,
      'active': request.active,
      'instantBookable': request.instantBookable,
      'rating': rating,
      'reviewCount': reviewCount,
      'pricingRule': PricingRule(
        basePrice: request.basePrice,
        depositPercentage: request.depositPercentage,
        weekendMultiplier: request.weekendMultiplier,
        overtimeHourlyRate: request.overtimeHourlyRate,
        currency: request.currency,
      ).toJson(),
      'bookingRules': bookingRules.toJson(),
      'packages': [
        ServicePackage(
          id: packageId,
          name: request.packageName,
          description: request.packageDescription,
          basePrice: request.basePrice,
          durationHours: request.durationHours,
          guestCapacity: request.guestCapacity,
          inclusions: request.inclusions,
        ).toJson(),
      ],
    };
  }

  ServiceItem _serviceFromRaw({
    required Map<String, dynamic> raw,
    required ProviderProfile provider,
  }) {
    return ServiceItem.fromJson({
      ...raw,
      'provider': provider.toJson(),
    });
  }

  String _stringId(Object? rawId) {
    return rawId is ObjectId ? rawId.oid : rawId! as String;
  }
}
