enum UserRole { consumer, provider, admin }

enum ServiceCategory { hall, car, photographer, entertainer }

enum BookingMode { instant, approvalRequired }

enum ReservationStatus {
  hold,
  pendingPayment,
  confirmed,
  pendingProvider,
  rejected,
  cancelled,
  completed,
  refunded,
}

enum PaymentStatus {
  unpaid,
  depositPending,
  depositPaid,
  partiallyPaid,
  paid,
  refundPending,
  refunded,
}

enum EventOrderStatus { draft, held, partiallyConfirmed, confirmed, cancelled }

enum FavoriteTargetType { service, provider }
