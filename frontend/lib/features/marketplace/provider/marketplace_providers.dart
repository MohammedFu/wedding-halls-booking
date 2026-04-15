import 'package:core/models/marketplace/booking_models.dart';
import 'package:core/models/marketplace/catalog_models.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/common/providers.dart';
import 'package:frontend/features/marketplace/data/marketplace_api.dart';
import 'package:frontend/utils/extensions.dart';

final marketplaceApiProvider = Provider<MarketplaceApi>(
  (ref) => MarketplaceApi(ref.watch(dioProvider)),
);

final selectedCategoryProvider = StateProvider<ServiceCategory?>((_) => null);
final selectedCityProvider = StateProvider<String?>((_) => null);
final instantOnlyProvider = StateProvider<bool>((_) => false);
final selectedEventDateProvider = StateProvider<DateTime>(
  (_) => DateTime.now().add(const Duration(days: 14)),
);
final selectedStartHourProvider = StateProvider<int>((_) => 17);
final selectedEventOrderIdProvider = StateProvider<String?>((_) => null);

final catalogProvider = FutureProvider<CatalogSearchResponse>((ref) async {
  final api = ref.watch(marketplaceApiProvider);
  final category = ref.watch(selectedCategoryProvider);
  final city = ref.watch(selectedCityProvider);
  final instantOnly = ref.watch(instantOnlyProvider);
  return api.fetchCatalog(
    category: category?.name,
    city: city,
    instantBookable: instantOnly ? true : null,
  );
});

class CheckoutState {
  const CheckoutState({
    this.items = const [],
    this.hold,
    this.quote,
    this.depositIntent,
    this.confirmation,
    this.isLoading = false,
    this.error,
  });

  final List<EventOrderItemInput> items;
  final HoldResponse? hold;
  final QuoteResponse? quote;
  final DepositIntentResponse? depositIntent;
  final ConfirmCheckoutResponse? confirmation;
  final bool isLoading;
  final String? error;

  CheckoutState copyWith({
    List<EventOrderItemInput>? items,
    HoldResponse? hold,
    QuoteResponse? quote,
    DepositIntentResponse? depositIntent,
    ConfirmCheckoutResponse? confirmation,
    bool? isLoading,
    String? error,
    bool clearTransient = false,
  }) {
    return CheckoutState(
      items: items ?? this.items,
      hold: clearTransient ? hold : hold ?? this.hold,
      quote: clearTransient ? quote : quote ?? this.quote,
      depositIntent:
          clearTransient ? depositIntent : depositIntent ?? this.depositIntent,
      confirmation:
          clearTransient ? confirmation : confirmation ?? this.confirmation,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class CheckoutController extends StateNotifier<CheckoutState> {
  CheckoutController(this._ref) : super(const CheckoutState());

  final Ref _ref;

  void addService(ServiceItem service, DateTime eventDate, int startHour) {
    final package = service.packages.first;
    final alreadyExists =
        state.items.any((item) => item.serviceId == service.id);
    if (alreadyExists) return;
    state = state.copyWith(
      items: [
        ...state.items,
        EventOrderItemInput(
          serviceId: service.id,
          packageId: package.id,
          eventDate: DateTime(eventDate.year, eventDate.month, eventDate.day),
          startHour: startHour,
          durationHours: package.durationHours,
          guests: package.guestCapacity ?? 1,
        ),
      ],
    );
  }

  void removeService(String serviceId) {
    state = state.copyWith(
      items: state.items.where((item) => item.serviceId != serviceId).toList(),
    );
  }

  Future<void> createHoldAndQuote() async {
    if (state.items.isEmpty) return;
    state = state.copyWith(isLoading: true, clearTransient: true);
    try {
      final api = _ref.read(marketplaceApiProvider);
      final hold = await api.createHold(
        HoldRequest(
          items: state.items,
          eventName: 'Wedding Celebration',
          city: _ref.read(selectedCityProvider) ?? 'Aden',
          timezone: 'Asia/Aden',
        ),
      );
      final quote = await api.getQuote(hold.eventOrderId);
      await _rememberActiveOrder(hold.eventOrderId);
      state = state.copyWith(
        hold: hold,
        quote: quote,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> confirmCheckout() async {
    final orderId = state.hold?.eventOrderId;
    if (orderId == null) return;
    state = state.copyWith(isLoading: true);
    try {
      final api = _ref.read(marketplaceApiProvider);
      final depositIntent = await api.createDepositIntent(orderId);
      final webhook = await api.processPaymentWebhook(
        PaymentWebhookRequest(
          provider: depositIntent.provider,
          eventType: 'payment_intent.succeeded',
          externalEventId:
              'evt_demo_${DateTime.now().toUtc().microsecondsSinceEpoch}',
          eventOrderId: orderId,
          paymentIntentId: depositIntent.paymentIntentId,
        ),
      );
      final response = webhook.confirmation;
      if (response == null) {
        throw StateError(
          'Deposit was accepted but no booking confirmation returned.',
        );
      }
      await _rememberActiveOrder(response.order.id);
      state = state.copyWith(
        depositIntent: depositIntent,
        confirmation: response,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _rememberActiveOrder(String orderId) async {
    final sharedPreferences = await _ref.read(sharedPreferencesProvider.future);
    await sharedPreferences.setActiveEventOrderId(orderId);
    _ref.read(selectedEventOrderIdProvider.notifier).state = orderId;
    _ref
      ..invalidate(activeEventOrderIdProvider)
      ..invalidate(currentEventOrderDetailsProvider);
  }
}

final checkoutControllerProvider =
    StateNotifierProvider<CheckoutController, CheckoutState>(
  CheckoutController.new,
);

final providerDashboardSummaryProvider =
    FutureProvider<ProviderDashboardSummary>((ref) async {
  return ref.watch(marketplaceApiProvider).fetchProviderSummary();
});

final providerReservationsProvider =
    FutureProvider<ProviderReservationsResponse>((ref) async {
  return ref.watch(marketplaceApiProvider).fetchProviderReservations();
});

final providerServicesProvider =
    FutureProvider<ProviderServicesResponse>((ref) async {
  return ref.watch(marketplaceApiProvider).fetchProviderServices();
});

final activeEventOrderIdProvider = FutureProvider<String?>((ref) async {
  final selectedOrderId = ref.watch(selectedEventOrderIdProvider);
  if (selectedOrderId != null && selectedOrderId.isNotEmpty) {
    return selectedOrderId;
  }

  final sharedPreferences = await ref.watch(sharedPreferencesProvider.future);
  return sharedPreferences.activeEventOrderId;
});

final currentEventOrderDetailsProvider =
    FutureProvider<EventOrderDetailsResponse?>((ref) async {
  final orderId = await ref.watch(activeEventOrderIdProvider.future);
  if (orderId == null || orderId.isEmpty) {
    return null;
  }

  return ref.watch(marketplaceApiProvider).fetchOrderDetails(orderId);
});
