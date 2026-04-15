import 'enums.dart';

class AvailabilitySlot {
  const AvailabilitySlot({
    required this.inventoryKey,
    required this.startAt,
    required this.endAt,
    required this.available,
    required this.price,
  });

  factory AvailabilitySlot.fromJson(Map<String, dynamic> json) {
    return AvailabilitySlot(
      inventoryKey: json['inventoryKey'] as String,
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: DateTime.parse(json['endAt'] as String),
      available: json['available'] as bool,
      price: (json['price'] as num).toDouble(),
    );
  }

  final String inventoryKey;
  final DateTime startAt;
  final DateTime endAt;
  final bool available;
  final double price;

  Map<String, dynamic> toJson() => {
        'inventoryKey': inventoryKey,
        'startAt': startAt.toIso8601String(),
        'endAt': endAt.toIso8601String(),
        'available': available,
        'price': price,
      };
}

class EventOrderItemInput {
  const EventOrderItemInput({
    required this.serviceId,
    required this.packageId,
    required this.eventDate,
    required this.startHour,
    required this.durationHours,
    required this.guests,
  });

  factory EventOrderItemInput.fromJson(Map<String, dynamic> json) {
    return EventOrderItemInput(
      serviceId: json['serviceId'] as String,
      packageId: json['packageId'] as String,
      eventDate: DateTime.parse(json['eventDate'] as String),
      startHour: json['startHour'] as int,
      durationHours: json['durationHours'] as int,
      guests: json['guests'] as int,
    );
  }

  final String serviceId;
  final String packageId;
  final DateTime eventDate;
  final int startHour;
  final int durationHours;
  final int guests;

  Map<String, dynamic> toJson() => {
        'serviceId': serviceId,
        'packageId': packageId,
        'eventDate': eventDate.toIso8601String(),
        'startHour': startHour,
        'durationHours': durationHours,
        'guests': guests,
      };
}

class HoldRequest {
  const HoldRequest({
    required this.items,
    required this.eventName,
    required this.city,
    required this.timezone,
  });

  factory HoldRequest.fromJson(Map<String, dynamic> json) {
    return HoldRequest(
      items: (json['items'] as List<dynamic>)
          .map((item) => EventOrderItemInput.fromJson(
              Map<String, dynamic>.from(item as Map)))
          .toList(),
      eventName: json['eventName'] as String,
      city: json['city'] as String,
      timezone: json['timezone'] as String,
    );
  }

  final List<EventOrderItemInput> items;
  final String eventName;
  final String city;
  final String timezone;

  Map<String, dynamic> toJson() => {
        'items': items.map((item) => item.toJson()).toList(),
        'eventName': eventName,
        'city': city,
        'timezone': timezone,
      };
}

class HeldReservation {
  const HeldReservation({
    required this.serviceId,
    required this.inventoryKey,
    required this.expiresAt,
  });

  factory HeldReservation.fromJson(Map<String, dynamic> json) {
    return HeldReservation(
      serviceId: json['serviceId'] as String,
      inventoryKey: json['inventoryKey'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  final String serviceId;
  final String inventoryKey;
  final DateTime expiresAt;

  Map<String, dynamic> toJson() => {
        'serviceId': serviceId,
        'inventoryKey': inventoryKey,
        'expiresAt': expiresAt.toIso8601String(),
      };
}

class HoldResponse {
  const HoldResponse({
    required this.eventOrderId,
    required this.expiresAt,
    required this.holds,
  });

  factory HoldResponse.fromJson(Map<String, dynamic> json) {
    return HoldResponse(
      eventOrderId: json['eventOrderId'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      holds: (json['holds'] as List<dynamic>)
          .map((item) =>
              HeldReservation.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }

  final String eventOrderId;
  final DateTime expiresAt;
  final List<HeldReservation> holds;

  Map<String, dynamic> toJson() => {
        'eventOrderId': eventOrderId,
        'expiresAt': expiresAt.toIso8601String(),
        'holds': holds.map((item) => item.toJson()).toList(),
      };
}

class QuoteLine {
  const QuoteLine({
    required this.serviceId,
    required this.serviceTitle,
    required this.providerName,
    required this.category,
    required this.baseAmount,
    required this.depositAmount,
    required this.totalAmount,
  });

  factory QuoteLine.fromJson(Map<String, dynamic> json) {
    return QuoteLine(
      serviceId: json['serviceId'] as String,
      serviceTitle: json['serviceTitle'] as String,
      providerName: json['providerName'] as String,
      category: ServiceCategory.values
          .firstWhere((value) => value.name == json['category']),
      baseAmount: (json['baseAmount'] as num).toDouble(),
      depositAmount: (json['depositAmount'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
    );
  }

  final String serviceId;
  final String serviceTitle;
  final String providerName;
  final ServiceCategory category;
  final double baseAmount;
  final double depositAmount;
  final double totalAmount;

  Map<String, dynamic> toJson() => {
        'serviceId': serviceId,
        'serviceTitle': serviceTitle,
        'providerName': providerName,
        'category': category.name,
        'baseAmount': baseAmount,
        'depositAmount': depositAmount,
        'totalAmount': totalAmount,
      };
}

class QuoteResponse {
  const QuoteResponse({
    required this.eventOrderId,
    required this.currency,
    required this.lines,
    required this.totalAmount,
    required this.depositAmount,
  });

  factory QuoteResponse.fromJson(Map<String, dynamic> json) {
    return QuoteResponse(
      eventOrderId: json['eventOrderId'] as String,
      currency: json['currency'] as String,
      lines: (json['lines'] as List<dynamic>)
          .map((item) =>
              QuoteLine.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      depositAmount: (json['depositAmount'] as num).toDouble(),
    );
  }

  final String eventOrderId;
  final String currency;
  final List<QuoteLine> lines;
  final double totalAmount;
  final double depositAmount;

  Map<String, dynamic> toJson() => {
        'eventOrderId': eventOrderId,
        'currency': currency,
        'lines': lines.map((item) => item.toJson()).toList(),
        'totalAmount': totalAmount,
        'depositAmount': depositAmount,
      };
}

class ConfirmCheckoutRequest {
  const ConfirmCheckoutRequest({required this.eventOrderId});

  factory ConfirmCheckoutRequest.fromJson(Map<String, dynamic> json) {
    return ConfirmCheckoutRequest(eventOrderId: json['eventOrderId'] as String);
  }

  final String eventOrderId;

  Map<String, dynamic> toJson() => {'eventOrderId': eventOrderId};
}

class DepositIntentRequest {
  const DepositIntentRequest({required this.eventOrderId});

  factory DepositIntentRequest.fromJson(Map<String, dynamic> json) {
    return DepositIntentRequest(eventOrderId: json['eventOrderId'] as String);
  }

  final String eventOrderId;

  Map<String, dynamic> toJson() => {'eventOrderId': eventOrderId};
}

class DepositIntentResponse {
  const DepositIntentResponse({
    required this.eventOrderId,
    required this.paymentIntentId,
    required this.amount,
    required this.currency,
    required this.status,
    required this.provider,
    required this.clientSecret,
  });

  factory DepositIntentResponse.fromJson(Map<String, dynamic> json) {
    return DepositIntentResponse(
      eventOrderId: json['eventOrderId'] as String,
      paymentIntentId: json['paymentIntentId'] as String,
      amount: (json['amount'] as num).toDouble(),
      currency: json['currency'] as String,
      status: json['status'] as String,
      provider: json['provider'] as String,
      clientSecret: json['clientSecret'] as String,
    );
  }

  final String eventOrderId;
  final String paymentIntentId;
  final double amount;
  final String currency;
  final String status;
  final String provider;
  final String clientSecret;

  Map<String, dynamic> toJson() => {
        'eventOrderId': eventOrderId,
        'paymentIntentId': paymentIntentId,
        'amount': amount,
        'currency': currency,
        'status': status,
        'provider': provider,
        'clientSecret': clientSecret,
      };
}

class PaymentWebhookRequest {
  const PaymentWebhookRequest({
    required this.provider,
    required this.eventType,
    required this.externalEventId,
    required this.eventOrderId,
    required this.paymentIntentId,
  });

  factory PaymentWebhookRequest.fromJson(Map<String, dynamic> json) {
    return PaymentWebhookRequest(
      provider: json['provider'] as String,
      eventType: json['eventType'] as String,
      externalEventId: json['externalEventId'] as String,
      eventOrderId: json['eventOrderId'] as String,
      paymentIntentId: json['paymentIntentId'] as String,
    );
  }

  final String provider;
  final String eventType;
  final String externalEventId;
  final String eventOrderId;
  final String paymentIntentId;

  Map<String, dynamic> toJson() => {
        'provider': provider,
        'eventType': eventType,
        'externalEventId': externalEventId,
        'eventOrderId': eventOrderId,
        'paymentIntentId': paymentIntentId,
      };
}

class PaymentRecord {
  const PaymentRecord({
    required this.id,
    required this.reservationId,
    required this.amount,
    required this.status,
    required this.kind,
    required this.currency,
  });

  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    return PaymentRecord(
      id: json['id'] as String? ?? json['_id'] as String,
      reservationId: json['reservationId'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: PaymentStatus.values
          .firstWhere((value) => value.name == json['status']),
      kind: json['kind'] as String,
      currency: json['currency'] as String,
    );
  }

  final String id;
  final String reservationId;
  final double amount;
  final PaymentStatus status;
  final String kind;
  final String currency;

  Map<String, dynamic> toJson() => {
        'id': id,
        'reservationId': reservationId,
        'amount': amount,
        'status': status.name,
        'kind': kind,
        'currency': currency,
      };
}

class Reservation {
  const Reservation({
    required this.id,
    required this.serviceId,
    required this.serviceTitle,
    required this.providerId,
    required this.providerName,
    required this.inventoryKey,
    required this.startAt,
    required this.endAt,
    required this.guests,
    required this.status,
    required this.paymentStatus,
    required this.totalAmount,
    required this.depositAmount,
    required this.category,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
      id: json['id'] as String? ?? json['_id'] as String,
      serviceId: json['serviceId'] as String,
      serviceTitle: json['serviceTitle'] as String,
      providerId: json['providerId'] as String,
      providerName: json['providerName'] as String,
      inventoryKey: json['inventoryKey'] as String,
      startAt: DateTime.parse(json['startAt'] as String),
      endAt: DateTime.parse(json['endAt'] as String),
      guests: json['guests'] as int,
      status: ReservationStatus.values
          .firstWhere((value) => value.name == json['status']),
      paymentStatus: PaymentStatus.values
          .firstWhere((value) => value.name == json['paymentStatus']),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      depositAmount: (json['depositAmount'] as num).toDouble(),
      category: ServiceCategory.values
          .firstWhere((value) => value.name == json['category']),
    );
  }

  final String id;
  final String serviceId;
  final String serviceTitle;
  final String providerId;
  final String providerName;
  final String inventoryKey;
  final DateTime startAt;
  final DateTime endAt;
  final int guests;
  final ReservationStatus status;
  final PaymentStatus paymentStatus;
  final double totalAmount;
  final double depositAmount;
  final ServiceCategory category;

  Map<String, dynamic> toJson() => {
        'id': id,
        'serviceId': serviceId,
        'serviceTitle': serviceTitle,
        'providerId': providerId,
        'providerName': providerName,
        'inventoryKey': inventoryKey,
        'startAt': startAt.toIso8601String(),
        'endAt': endAt.toIso8601String(),
        'guests': guests,
        'status': status.name,
        'paymentStatus': paymentStatus.name,
        'totalAmount': totalAmount,
        'depositAmount': depositAmount,
        'category': category.name,
      };
}

class EventOrder {
  const EventOrder({
    required this.id,
    required this.consumerEmail,
    required this.eventName,
    required this.city,
    required this.timezone,
    required this.status,
    required this.items,
    required this.reservations,
    required this.totalAmount,
    required this.depositAmount,
    required this.createdAt,
  });

  factory EventOrder.fromJson(Map<String, dynamic> json) {
    return EventOrder(
      id: json['id'] as String? ?? json['_id'] as String,
      consumerEmail: json['consumerEmail'] as String,
      eventName: json['eventName'] as String,
      city: json['city'] as String,
      timezone: json['timezone'] as String,
      status: EventOrderStatus.values
          .firstWhere((value) => value.name == json['status']),
      items: (json['items'] as List<dynamic>)
          .map((item) => EventOrderItemInput.fromJson(
              Map<String, dynamic>.from(item as Map)))
          .toList(),
      reservations: (json['reservations'] as List<dynamic>)
          .map((item) =>
              Reservation.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      depositAmount: (json['depositAmount'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String consumerEmail;
  final String eventName;
  final String city;
  final String timezone;
  final EventOrderStatus status;
  final List<EventOrderItemInput> items;
  final List<Reservation> reservations;
  final double totalAmount;
  final double depositAmount;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'consumerEmail': consumerEmail,
        'eventName': eventName,
        'city': city,
        'timezone': timezone,
        'status': status.name,
        'items': items.map((item) => item.toJson()).toList(),
        'reservations': reservations.map((item) => item.toJson()).toList(),
        'totalAmount': totalAmount,
        'depositAmount': depositAmount,
        'createdAt': createdAt.toIso8601String(),
      };
}

class EventOrderDetailsResponse {
  const EventOrderDetailsResponse({
    required this.order,
    required this.payments,
  });

  factory EventOrderDetailsResponse.fromJson(Map<String, dynamic> json) {
    return EventOrderDetailsResponse(
      order:
          EventOrder.fromJson(Map<String, dynamic>.from(json['order'] as Map)),
      payments: (json['payments'] as List<dynamic>)
          .map((item) =>
              PaymentRecord.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }

  final EventOrder order;
  final List<PaymentRecord> payments;

  Map<String, dynamic> toJson() => {
        'order': order.toJson(),
        'payments': payments.map((item) => item.toJson()).toList(),
      };
}

class ConfirmCheckoutResponse {
  const ConfirmCheckoutResponse({
    required this.order,
    required this.payments,
  });

  factory ConfirmCheckoutResponse.fromJson(Map<String, dynamic> json) {
    return ConfirmCheckoutResponse(
      order:
          EventOrder.fromJson(Map<String, dynamic>.from(json['order'] as Map)),
      payments: (json['payments'] as List<dynamic>)
          .map((item) =>
              PaymentRecord.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }

  final EventOrder order;
  final List<PaymentRecord> payments;

  Map<String, dynamic> toJson() => {
        'order': order.toJson(),
        'payments': payments.map((item) => item.toJson()).toList(),
      };
}

class PaymentWebhookResponse {
  const PaymentWebhookResponse({
    required this.received,
    required this.processed,
    required this.duplicate,
    required this.eventType,
    this.confirmation,
  });

  factory PaymentWebhookResponse.fromJson(Map<String, dynamic> json) {
    return PaymentWebhookResponse(
      received: json['received'] as bool,
      processed: json['processed'] as bool,
      duplicate: json['duplicate'] as bool? ?? false,
      eventType: json['eventType'] as String,
      confirmation: json['confirmation'] == null
          ? null
          : ConfirmCheckoutResponse.fromJson(
              Map<String, dynamic>.from(json['confirmation'] as Map),
            ),
    );
  }

  final bool received;
  final bool processed;
  final bool duplicate;
  final String eventType;
  final ConfirmCheckoutResponse? confirmation;

  Map<String, dynamic> toJson() => {
        'received': received,
        'processed': processed,
        'duplicate': duplicate,
        'eventType': eventType,
        'confirmation': confirmation?.toJson(),
      };
}

class ProviderDashboardSummary {
  const ProviderDashboardSummary({
    required this.businessName,
    required this.activeServices,
    required this.pendingReservations,
    required this.confirmedReservations,
    required this.monthlyRevenue,
    required this.averageRating,
  });

  factory ProviderDashboardSummary.fromJson(Map<String, dynamic> json) {
    return ProviderDashboardSummary(
      businessName: json['businessName'] as String,
      activeServices: json['activeServices'] as int,
      pendingReservations: json['pendingReservations'] as int,
      confirmedReservations: json['confirmedReservations'] as int,
      monthlyRevenue: (json['monthlyRevenue'] as num).toDouble(),
      averageRating: (json['averageRating'] as num).toDouble(),
    );
  }

  final String businessName;
  final int activeServices;
  final int pendingReservations;
  final int confirmedReservations;
  final double monthlyRevenue;
  final double averageRating;

  Map<String, dynamic> toJson() => {
        'businessName': businessName,
        'activeServices': activeServices,
        'pendingReservations': pendingReservations,
        'confirmedReservations': confirmedReservations,
        'monthlyRevenue': monthlyRevenue,
        'averageRating': averageRating,
      };
}

class ProviderReservationsResponse {
  const ProviderReservationsResponse({required this.items});

  factory ProviderReservationsResponse.fromJson(Map<String, dynamic> json) {
    return ProviderReservationsResponse(
      items: (json['items'] as List<dynamic>)
          .map((item) =>
              Reservation.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }

  final List<Reservation> items;

  Map<String, dynamic> toJson() => {
        'items': items.map((item) => item.toJson()).toList(),
      };
}

class CatalogFilters {
  const CatalogFilters({
    this.category,
    this.city,
    this.instantBookable,
  });

  factory CatalogFilters.fromJson(Map<String, dynamic> json) {
    return CatalogFilters(
      category: json['category'] == null
          ? null
          : ServiceCategory.values
              .firstWhere((value) => value.name == json['category']),
      city: json['city'] as String?,
      instantBookable: json['instantBookable'] as bool?,
    );
  }

  final ServiceCategory? category;
  final String? city;
  final bool? instantBookable;

  Map<String, dynamic> toJson() => {
        'category': category?.name,
        'city': city,
        'instantBookable': instantBookable,
      };
}
