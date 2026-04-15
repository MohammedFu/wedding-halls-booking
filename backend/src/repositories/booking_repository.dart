import 'dart:math';

import 'package:core/models/marketplace/booking_models.dart';
import 'package:core/models/marketplace/catalog_models.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:mongo_dart/mongo_dart.dart';

import '../utils/extensions.dart';
import 'catalog_repository.dart';

abstract class BookingRepository {
  Future<List<AvailabilitySlot>> getAvailability({
    required String serviceId,
    required DateTime date,
  });

  Future<HoldResponse> createHold({
    required String userEmail,
    required HoldRequest request,
  });

  Future<QuoteResponse?> getQuote({
    required String eventOrderId,
    required String userEmail,
  });

  Future<DepositIntentResponse?> createDepositIntent({
    required String eventOrderId,
    required String userEmail,
  });

  Future<ConfirmCheckoutResponse?> confirmCheckout({
    required String eventOrderId,
    required String userEmail,
  });

  Future<PaymentWebhookResponse> processPaymentWebhook(
    PaymentWebhookRequest request,
  );

  Future<EventOrderDetailsResponse?> getOrderDetails({
    required String eventOrderId,
    required String userEmail,
  });

  Future<EventOrder?> getOrder({
    required String eventOrderId,
    required String userEmail,
  });

  Future<bool> cancelReservation({
    required String reservationId,
    required String userEmail,
  });
}

class MongoBookingRepository implements BookingRepository {
  MongoBookingRepository({
    required this.mongoDb,
    required this.catalogRepository,
  });

  final Db mongoDb;
  final CatalogRepository catalogRepository;

  @override
  Future<List<AvailabilitySlot>> getAvailability({
    required String serviceId,
    required DateTime date,
  }) async {
    final service = await catalogRepository.getService(serviceId);
    if (service == null) return [];
    final reservations = await mongoDb.reservationsCollection
        .find(
          where.eq('serviceId', serviceId),
        )
        .toList();
    final activeReservations = reservations
        .map((e) => Reservation.fromJson(Map<String, dynamic>.from(e)))
        .where(
          (e) =>
              e.status != ReservationStatus.cancelled &&
              e.status != ReservationStatus.rejected &&
              e.status != ReservationStatus.refunded,
        )
        .toList();
    final holds = await mongoDb.reservationHoldsCollection
        .find(
          where.eq('serviceId', serviceId),
        )
        .toList();
    final activeHoldKeys = holds
        .where(
          (raw) => DateTime.parse(raw['expiresAt'] as String)
              .isAfter(DateTime.now().toUtc()),
        )
        .map((e) => e['inventoryKey'] as String)
        .toSet();

    final slots = <AvailabilitySlot>[];
    final step = max(1, service.bookingRules.slotMinutes ~/ 60);
    for (var hour = 9; hour < 21; hour += step) {
      final startAt = DateTime.utc(date.year, date.month, date.day, hour);
      final endAt =
          startAt.add(Duration(hours: service.packages.first.durationHours));
      final inventoryKey = _inventoryKey(
        providerId: service.providerId,
        serviceId: service.id,
        eventDate: date,
        startHour: hour,
      );
      final blockedByReservation = activeReservations.any(
        (reservation) => reservation.inventoryKey == inventoryKey,
      );
      slots.add(
        AvailabilitySlot(
          inventoryKey: inventoryKey,
          startAt: startAt,
          endAt: endAt,
          available:
              !blockedByReservation && !activeHoldKeys.contains(inventoryKey),
          price: _priceForDate(service: service, date: date),
        ),
      );
    }
    return slots;
  }

  @override
  Future<HoldResponse> createHold({
    required String userEmail,
    required HoldRequest request,
  }) async {
    final orderId = 'order-${ObjectId().oid}';
    final expiresAt = DateTime.now().toUtc().add(const Duration(minutes: 10));
    final holds = <HeldReservation>[];

    for (final item in request.items) {
      final service = await catalogRepository.getService(item.serviceId);
      if (service == null) {
        throw StateError('Service ${item.serviceId} not found');
      }
      final inventoryKey = _inventoryKey(
        providerId: service.providerId,
        serviceId: service.id,
        eventDate: item.eventDate,
        startHour: item.startHour,
      );
      final availability = await getAvailability(
        serviceId: item.serviceId,
        date: item.eventDate,
      );
      final matchedSlot =
          availability.where((slot) => slot.inventoryKey == inventoryKey);
      if (matchedSlot.isEmpty || !matchedSlot.first.available) {
        throw StateError(
          'Selected slot for ${service.title} is no longer available',
        );
      }
      await mongoDb.reservationHoldsCollection.insertOne({
        '_id': ObjectId(),
        'eventOrderId': orderId,
        'userEmail': userEmail,
        'serviceId': item.serviceId,
        'inventoryKey': inventoryKey,
        'expiresAt': expiresAt.toIso8601String(),
      });
      holds.add(
        HeldReservation(
          serviceId: item.serviceId,
          inventoryKey: inventoryKey,
          expiresAt: expiresAt,
        ),
      );
    }

    final quoteData = await _quoteLines(request.items);
    final order = EventOrder(
      id: orderId,
      consumerEmail: userEmail,
      eventName: request.eventName,
      city: request.city,
      timezone: request.timezone,
      status: EventOrderStatus.held,
      items: request.items,
      reservations: const [],
      totalAmount: quoteData.$2,
      depositAmount: quoteData.$3,
      createdAt: DateTime.now().toUtc(),
    );
    await _upsertEventOrder(order);
    return HoldResponse(
      eventOrderId: orderId,
      expiresAt: expiresAt,
      holds: holds,
    );
  }

  @override
  Future<QuoteResponse?> getQuote({
    required String eventOrderId,
    required String userEmail,
  }) async {
    final order =
        await getOrder(eventOrderId: eventOrderId, userEmail: userEmail);
    if (order == null) return null;
    final quoteData = await _quoteLines(order.items);
    await _upsertEventOrder(
      EventOrder(
        id: order.id,
        consumerEmail: order.consumerEmail,
        eventName: order.eventName,
        city: order.city,
        timezone: order.timezone,
        status: order.status,
        items: order.items,
        reservations: order.reservations,
        totalAmount: quoteData.$2,
        depositAmount: quoteData.$3,
        createdAt: order.createdAt,
      ),
    );
    return QuoteResponse(
      eventOrderId: order.id,
      currency: 'USD',
      lines: quoteData.$1,
      totalAmount: quoteData.$2,
      depositAmount: quoteData.$3,
    );
  }

  @override
  Future<DepositIntentResponse?> createDepositIntent({
    required String eventOrderId,
    required String userEmail,
  }) async {
    final order =
        await getOrder(eventOrderId: eventOrderId, userEmail: userEmail);
    final quote =
        await getQuote(eventOrderId: eventOrderId, userEmail: userEmail);
    if (order == null || quote == null) return null;

    final rawOrder = await mongoDb.eventOrdersCollection.findOne(
      where.eq('_id', eventOrderId).eq('consumerEmail', userEmail),
    );
    if (rawOrder == null) return null;

    final paymentIntentId =
        rawOrder['paymentIntentId'] as String? ?? 'pi_${ObjectId().oid}';
    final clientSecret = rawOrder['paymentClientSecret'] as String? ??
        'demo_client_secret_$paymentIntentId';

    await mongoDb.eventOrdersCollection.updateOne(
      where.eq('_id', eventOrderId).eq('consumerEmail', userEmail),
      modify
        ..set('paymentProvider', _paymentProvider)
        ..set('paymentIntentId', paymentIntentId)
        ..set('paymentClientSecret', clientSecret)
        ..set('paymentIntentStatus', PaymentStatus.depositPending.name)
        ..set('updatedAt', DateTime.now().toUtc().toIso8601String()),
    );

    return DepositIntentResponse(
      eventOrderId: order.id,
      paymentIntentId: paymentIntentId,
      amount: quote.depositAmount,
      currency: quote.currency,
      status: PaymentStatus.depositPending.name,
      provider: _paymentProvider,
      clientSecret: clientSecret,
    );
  }

  @override
  Future<ConfirmCheckoutResponse?> confirmCheckout({
    required String eventOrderId,
    required String userEmail,
  }) async {
    final order =
        await getOrder(eventOrderId: eventOrderId, userEmail: userEmail);
    final quote =
        await getQuote(eventOrderId: eventOrderId, userEmail: userEmail);
    if (order == null || quote == null) return null;
    return _finalizeCheckout(
      order: order,
      quote: quote,
      paymentIntentId: 'manual_confirm_${ObjectId().oid}',
      paymentProvider: 'manual_confirm',
    );
  }

  @override
  Future<PaymentWebhookResponse> processPaymentWebhook(
    PaymentWebhookRequest request,
  ) async {
    final existingEvent = await mongoDb.webhookEventsCollection.findOne(
      where
          .eq('provider', request.provider)
          .eq('externalEventId', request.externalEventId),
    );
    if (existingEvent != null) {
      final confirmation = await _confirmationFromOrderId(request.eventOrderId);
      return PaymentWebhookResponse(
        received: true,
        processed: false,
        duplicate: true,
        eventType: request.eventType,
        confirmation: confirmation,
      );
    }

    final rawOrder = await mongoDb.eventOrdersCollection.findOne(
      where.eq('_id', request.eventOrderId),
    );
    if (rawOrder == null) {
      await _recordWebhookEvent(
        request: request,
        processed: false,
        reason: 'order_not_found',
      );
      return PaymentWebhookResponse(
        received: true,
        processed: false,
        duplicate: false,
        eventType: request.eventType,
      );
    }

    final expectedPaymentIntentId = rawOrder['paymentIntentId'] as String?;
    if (expectedPaymentIntentId != null &&
        expectedPaymentIntentId != request.paymentIntentId) {
      await _recordWebhookEvent(
        request: request,
        processed: false,
        reason: 'payment_intent_mismatch',
      );
      return PaymentWebhookResponse(
        received: true,
        processed: false,
        duplicate: false,
        eventType: request.eventType,
      );
    }

    if (request.eventType != _paymentSucceededEvent) {
      await _recordWebhookEvent(
        request: request,
        processed: true,
        reason: 'ignored_event',
      );
      return PaymentWebhookResponse(
        received: true,
        processed: true,
        duplicate: false,
        eventType: request.eventType,
      );
    }

    final order = EventOrder.fromJson(Map<String, dynamic>.from(rawOrder));
    final confirmation = order.reservations.isNotEmpty
        ? await _confirmationFromExistingOrder(order)
        : await _finalizeCheckout(
            order: order,
            quote: await _quoteForOrder(order),
            paymentIntentId: request.paymentIntentId,
            paymentProvider: request.provider,
          );

    await mongoDb.eventOrdersCollection.updateOne(
      where.eq('_id', request.eventOrderId),
      modify
        ..set('paymentProvider', request.provider)
        ..set('paymentIntentId', request.paymentIntentId)
        ..set('paymentIntentStatus', PaymentStatus.depositPaid.name)
        ..set('paymentSettledAt', DateTime.now().toUtc().toIso8601String()),
    );
    await _recordWebhookEvent(request: request, processed: true);

    return PaymentWebhookResponse(
      received: true,
      processed: true,
      duplicate: false,
      eventType: request.eventType,
      confirmation: confirmation,
    );
  }

  @override
  Future<EventOrderDetailsResponse?> getOrderDetails({
    required String eventOrderId,
    required String userEmail,
  }) async {
    final order =
        await getOrder(eventOrderId: eventOrderId, userEmail: userEmail);
    if (order == null) return null;

    final refreshedOrder = await _refreshOrderSnapshot(order);
    final payments =
        await _paymentsForReservations(refreshedOrder.reservations);

    await _upsertEventOrder(refreshedOrder);

    return EventOrderDetailsResponse(
      order: refreshedOrder,
      payments: payments,
    );
  }

  @override
  Future<EventOrder?> getOrder({
    required String eventOrderId,
    required String userEmail,
  }) async {
    final raw = await mongoDb.eventOrdersCollection.findOne(
      where.eq('_id', eventOrderId).eq('consumerEmail', userEmail),
    );
    if (raw == null) return null;
    return EventOrder.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<bool> cancelReservation({
    required String reservationId,
    required String userEmail,
  }) async {
    final orders = await mongoDb.eventOrdersCollection
        .find(where.eq('consumerEmail', userEmail))
        .toList();
    Map<String, dynamic>? matchingOrder;

    for (final candidate in orders) {
      final reservations =
          (candidate['reservations'] as List<dynamic>? ?? const <dynamic>[])
              .cast<Map<dynamic, dynamic>>();
      final ownsReservation = reservations.any(
        (reservation) =>
            '${reservation['id'] ?? reservation['_id']}' == reservationId,
      );
      if (ownsReservation) {
        matchingOrder = Map<String, dynamic>.from(candidate);
        break;
      }
    }

    if (matchingOrder == null) return false;

    final result = await mongoDb.reservationsCollection.updateOne(
      where.eq('_id', reservationId),
      modify
        ..set('status', ReservationStatus.cancelled.name)
        ..set('paymentStatus', PaymentStatus.refundPending.name),
    );
    if (!result.isSuccess) return false;

    final payments = await mongoDb.paymentsCollection
        .find(where.eq('reservationId', reservationId))
        .toList();
    for (final payment in payments) {
      await mongoDb.paymentsCollection.updateOne(
        where.eq('_id', '${payment['_id']}'),
        modify.set('status', PaymentStatus.refundPending.name),
      );
    }

    final refreshedOrder = await _refreshOrderSnapshot(
      EventOrder.fromJson(matchingOrder),
    );
    await _upsertEventOrder(refreshedOrder);

    return true;
  }

  Future<(List<QuoteLine>, double, double)> _quoteLines(
    List<EventOrderItemInput> items,
  ) async {
    final lines = <QuoteLine>[];
    var total = 0.0;
    var deposit = 0.0;

    for (final item in items) {
      final service = await catalogRepository.getService(item.serviceId);
      if (service == null) continue;
      final baseAmount = _priceForDate(service: service, date: item.eventDate);
      final overtimeAmount =
          max(0, item.durationHours - service.packages.first.durationHours) *
              service.pricingRule.overtimeHourlyRate;
      final totalAmount = baseAmount + overtimeAmount;
      final depositAmount = totalAmount * service.pricingRule.depositPercentage;
      lines.add(
        QuoteLine(
          serviceId: service.id,
          serviceTitle: service.title,
          providerName: service.provider.businessName,
          category: service.category,
          baseAmount: baseAmount,
          depositAmount: depositAmount,
          totalAmount: totalAmount,
        ),
      );
      total += totalAmount;
      deposit += depositAmount;
    }

    return (lines, total, deposit);
  }

  Future<QuoteResponse> _quoteForOrder(EventOrder order) async {
    final quoteData = await _quoteLines(order.items);
    return QuoteResponse(
      eventOrderId: order.id,
      currency: 'USD',
      lines: quoteData.$1,
      totalAmount: quoteData.$2,
      depositAmount: quoteData.$3,
    );
  }

  Future<ConfirmCheckoutResponse> _finalizeCheckout({
    required EventOrder order,
    required QuoteResponse quote,
    required String paymentIntentId,
    required String paymentProvider,
  }) async {
    if (order.reservations.isNotEmpty ||
        order.status != EventOrderStatus.held) {
      return _confirmationFromExistingOrder(order);
    }

    final reservations = <Reservation>[];
    final payments = <PaymentRecord>[];

    for (final item in order.items) {
      final service = await catalogRepository.getService(item.serviceId);
      if (service == null) continue;

      final inventoryKey = _inventoryKey(
        providerId: service.providerId,
        serviceId: service.id,
        eventDate: item.eventDate,
        startHour: item.startHour,
      );
      final startAt = DateTime.utc(
        item.eventDate.year,
        item.eventDate.month,
        item.eventDate.day,
        item.startHour,
      );
      final conflict = await mongoDb.reservationsCollection.findOne(
        where
            .eq('inventoryKey', inventoryKey)
            .eq('startAt', startAt.toIso8601String()),
      );
      if (conflict != null) {
        throw StateError(
          'A reservation conflict occurred for ${service.title}',
        );
      }

      final line = quote.lines
          .firstWhere((quoteLine) => quoteLine.serviceId == item.serviceId);
      final reservation = Reservation(
        id: 'reservation-${ObjectId().oid}',
        serviceId: service.id,
        serviceTitle: service.title,
        providerId: service.providerId,
        providerName: service.provider.businessName,
        inventoryKey: inventoryKey,
        startAt: startAt,
        endAt: startAt.add(Duration(hours: item.durationHours)),
        guests: item.guests,
        status: service.bookingRules.mode == BookingMode.instant
            ? ReservationStatus.confirmed
            : ReservationStatus.pendingProvider,
        paymentStatus: PaymentStatus.depositPaid,
        totalAmount: line.totalAmount,
        depositAmount: line.depositAmount,
        category: service.category,
      );
      await mongoDb.reservationsCollection.insertOne({
        '_id': reservation.id,
        ...reservation.toJson(),
      });
      reservations.add(reservation);

      final payment = PaymentRecord(
        id: 'payment-${ObjectId().oid}',
        reservationId: reservation.id,
        amount: reservation.depositAmount,
        status: PaymentStatus.depositPaid,
        kind: 'deposit',
        currency: service.pricingRule.currency,
      );
      await mongoDb.paymentsCollection.insertOne({
        '_id': payment.id,
        ...payment.toJson(),
        'eventOrderId': order.id,
        'paymentIntentId': paymentIntentId,
        'provider': paymentProvider,
      });
      payments.add(payment);
    }

    final updatedOrder = EventOrder(
      id: order.id,
      consumerEmail: order.consumerEmail,
      eventName: order.eventName,
      city: order.city,
      timezone: order.timezone,
      status: reservations
              .every((item) => item.status == ReservationStatus.confirmed)
          ? EventOrderStatus.confirmed
          : EventOrderStatus.partiallyConfirmed,
      items: order.items,
      reservations: reservations,
      totalAmount: quote.totalAmount,
      depositAmount: quote.depositAmount,
      createdAt: order.createdAt,
    );
    await _upsertEventOrder(updatedOrder);
    await mongoDb.reservationHoldsCollection.deleteMany(
      where.eq('eventOrderId', order.id),
    );

    return ConfirmCheckoutResponse(order: updatedOrder, payments: payments);
  }

  Future<ConfirmCheckoutResponse> _confirmationFromExistingOrder(
    EventOrder order,
  ) async {
    final refreshedOrder = await _refreshOrderSnapshot(order);
    final payments =
        await _paymentsForReservations(refreshedOrder.reservations);
    await _upsertEventOrder(refreshedOrder);
    return ConfirmCheckoutResponse(order: refreshedOrder, payments: payments);
  }

  Future<ConfirmCheckoutResponse?> _confirmationFromOrderId(
    String eventOrderId,
  ) async {
    final rawOrder = await mongoDb.eventOrdersCollection.findOne(
      where.eq('_id', eventOrderId),
    );
    if (rawOrder == null) return null;

    return _confirmationFromExistingOrder(
      EventOrder.fromJson(Map<String, dynamic>.from(rawOrder)),
    );
  }

  Future<void> _recordWebhookEvent({
    required PaymentWebhookRequest request,
    required bool processed,
    String? reason,
  }) async {
    await mongoDb.webhookEventsCollection.insertOne({
      '_id': ObjectId(),
      'provider': request.provider,
      'externalEventId': request.externalEventId,
      'eventType': request.eventType,
      'eventOrderId': request.eventOrderId,
      'paymentIntentId': request.paymentIntentId,
      'processed': processed,
      'reason': reason,
      'receivedAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  double _priceForDate({
    required ServiceItem service,
    required DateTime date,
  }) {
    final isWeekend =
        date.weekday == DateTime.friday || date.weekday == DateTime.saturday;
    if (!isWeekend) return service.pricingRule.basePrice;
    return service.pricingRule.basePrice *
        service.pricingRule.weekendMultiplier;
  }

  Future<void> _upsertEventOrder(EventOrder order) async {
    final modifier = modify
      ..set('id', order.id)
      ..set('consumerEmail', order.consumerEmail)
      ..set('eventName', order.eventName)
      ..set('city', order.city)
      ..set('timezone', order.timezone)
      ..set('status', order.status.name)
      ..set('items', order.items.map((item) => item.toJson()).toList())
      ..set(
        'reservations',
        order.reservations.map((item) => item.toJson()).toList(),
      )
      ..set('totalAmount', order.totalAmount)
      ..set('depositAmount', order.depositAmount)
      ..set('createdAt', order.createdAt.toIso8601String());
    await mongoDb.eventOrdersCollection.updateOne(
      where.eq('_id', order.id),
      modifier,
      upsert: true,
    );
  }

  Future<EventOrder> _refreshOrderSnapshot(EventOrder order) async {
    final reservations = <Reservation>[];

    for (final reservation in order.reservations) {
      final raw = await mongoDb.reservationsCollection.findOne(
        where.eq('_id', reservation.id),
      );
      reservations.add(
        raw == null
            ? reservation
            : Reservation.fromJson(Map<String, dynamic>.from(raw)),
      );
    }

    return EventOrder(
      id: order.id,
      consumerEmail: order.consumerEmail,
      eventName: order.eventName,
      city: order.city,
      timezone: order.timezone,
      status: _deriveOrderStatus(
        fallback: order.status,
        reservations: reservations,
      ),
      items: order.items,
      reservations: reservations,
      totalAmount: order.totalAmount,
      depositAmount: order.depositAmount,
      createdAt: order.createdAt,
    );
  }

  Future<List<PaymentRecord>> _paymentsForReservations(
    List<Reservation> reservations,
  ) async {
    final payments = <PaymentRecord>[];

    for (final reservation in reservations) {
      final records = await mongoDb.paymentsCollection
          .find(where.eq('reservationId', reservation.id))
          .toList();
      payments.addAll(
        records.map(
          (record) => PaymentRecord.fromJson(Map<String, dynamic>.from(record)),
        ),
      );
    }

    return payments;
  }

  EventOrderStatus _deriveOrderStatus({
    required EventOrderStatus fallback,
    required List<Reservation> reservations,
  }) {
    if (reservations.isEmpty) {
      return fallback;
    }

    final cancelledStatuses = {
      ReservationStatus.cancelled,
      ReservationStatus.rejected,
      ReservationStatus.refunded,
    };
    final confirmedStatuses = {
      ReservationStatus.confirmed,
      ReservationStatus.completed,
    };

    if (reservations.every((item) => cancelledStatuses.contains(item.status))) {
      return EventOrderStatus.cancelled;
    }

    if (reservations.every((item) => confirmedStatuses.contains(item.status))) {
      return EventOrderStatus.confirmed;
    }

    return EventOrderStatus.partiallyConfirmed;
  }

  String _inventoryKey({
    required String providerId,
    required String serviceId,
    required DateTime eventDate,
    required int startHour,
  }) {
    return '$providerId:$serviceId:'
        '${eventDate.toIso8601String().split('T').first}:$startHour';
  }
}

const _paymentProvider = 'stripe_stub';
const _paymentSucceededEvent = 'payment_intent.succeeded';
