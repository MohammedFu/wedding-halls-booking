import 'package:core/models/marketplace/booking_models.dart';
import 'package:core/models/marketplace/catalog_models.dart';
import 'package:dio/dio.dart';

class MarketplaceApi {
  const MarketplaceApi(this._dio);

  final Dio _dio;

  Future<CatalogSearchResponse> fetchCatalog({
    String? category,
    String? city,
    bool? instantBookable,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/catalog/services',
      queryParameters: {
        if (category != null) 'category': category,
        if (city != null && city.isNotEmpty) 'city': city,
        if (instantBookable != null) 'instantBookable': instantBookable,
      },
    );
    return CatalogSearchResponse.fromJson(response.data!);
  }

  Future<List<AvailabilitySlot>> fetchAvailability({
    required String serviceId,
    required DateTime date,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/availability/services/$serviceId',
      queryParameters: {'date': date.toIso8601String()},
    );
    final items = (response.data?['items'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();
    return items.map(AvailabilitySlot.fromJson).toList();
  }

  Future<HoldResponse> createHold(HoldRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/checkout/hold',
      data: request.toJson(),
    );
    return HoldResponse.fromJson(response.data!);
  }

  Future<QuoteResponse> getQuote(String eventOrderId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/checkout/quote',
      data: {'eventOrderId': eventOrderId},
    );
    return QuoteResponse.fromJson(response.data!);
  }

  Future<ConfirmCheckoutResponse> confirmCheckout(String eventOrderId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/checkout/confirm',
      data: {'eventOrderId': eventOrderId},
    );
    return ConfirmCheckoutResponse.fromJson(response.data!);
  }

  Future<DepositIntentResponse> createDepositIntent(String eventOrderId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/payments/deposit-intent',
      data: {'eventOrderId': eventOrderId},
    );
    return DepositIntentResponse.fromJson(response.data!);
  }

  Future<PaymentWebhookResponse> processPaymentWebhook(
    PaymentWebhookRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/payments/webhook',
      data: request.toJson(),
    );
    return PaymentWebhookResponse.fromJson(response.data!);
  }

  Future<EventOrderDetailsResponse> fetchOrderDetails(
    String eventOrderId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/orders/$eventOrderId',
    );
    return EventOrderDetailsResponse.fromJson(response.data!);
  }

  Future<void> cancelReservation(String reservationId) async {
    await _dio.post<void>('/reservations/$reservationId/cancel');
  }

  Future<void> toggleFavorite(String serviceId) async {
    await _dio.post<void>('/catalog/services/$serviceId/favorite');
  }

  Future<ProviderProfile> registerProvider(
    ProviderRegistrationRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/provider/register',
      data: request.toJson(),
    );
    return ProviderProfile.fromJson(response.data!);
  }

  Future<ProviderDashboardSummary> fetchProviderSummary() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/provider/dashboard/summary',
    );
    return ProviderDashboardSummary.fromJson(response.data!);
  }

  Future<ProviderReservationsResponse> fetchProviderReservations() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/provider/reservations',
    );
    return ProviderReservationsResponse.fromJson(response.data!);
  }

  Future<void> approveProviderReservation(String reservationId) async {
    await _dio.post<void>('/provider/reservations/$reservationId/approve');
  }

  Future<void> rejectProviderReservation(String reservationId) async {
    await _dio.post<void>('/provider/reservations/$reservationId/reject');
  }

  Future<ProviderServicesResponse> fetchProviderServices() async {
    final response = await _dio.get<Map<String, dynamic>>('/provider/services');
    return ProviderServicesResponse.fromJson(response.data!);
  }

  Future<ServiceItem> createProviderService(
    ProviderServiceUpsertRequest request,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/provider/services',
      data: request.toJson(),
    );
    return ServiceItem.fromJson(response.data!);
  }

  Future<ServiceItem> updateProviderService({
    required String serviceId,
    required ProviderServiceUpsertRequest request,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/provider/services/$serviceId',
      data: request.toJson(),
    );
    return ServiceItem.fromJson(response.data!);
  }

  Future<void> deactivateProviderService(String serviceId) async {
    await _dio.delete<void>('/provider/services/$serviceId');
  }

  Future<void> updateProviderPricing({
    required String serviceId,
    required PricingRule pricingRule,
  }) async {
    await _dio.patch<void>(
      '/provider/pricing-rules',
      data: {
        'serviceId': serviceId,
        'pricingRule': pricingRule.toJson(),
      },
    );
  }

  Future<void> updateProviderAvailability({
    required String serviceId,
    required BookingRules bookingRules,
  }) async {
    await _dio.patch<void>(
      '/provider/availability',
      data: {
        'serviceId': serviceId,
        'bookingRules': bookingRules.toJson(),
      },
    );
  }

  Future<void> updateProviderBookingRules({
    required String serviceId,
    required BookingRules bookingRules,
  }) async {
    await _dio.patch<void>(
      '/provider/booking-rules',
      data: {
        'serviceId': serviceId,
        'bookingRules': bookingRules.toJson(),
      },
    );
  }
}
