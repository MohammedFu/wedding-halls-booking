import 'package:core/models/marketplace/booking_models.dart';
import 'package:core/models/marketplace/enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/common/view/app_colors.dart';
import 'package:frontend/features/main/provider/main_screen_state.dart';
import 'package:frontend/features/main/view/main_screen.dart';
import 'package:frontend/features/marketplace/provider/marketplace_providers.dart';
import 'package:frontend/utils/extensions.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String? _cancellingReservationId;

  @override
  Widget build(BuildContext context) {
    final orderDetailsAsync = ref.watch(currentEventOrderDetailsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(currentEventOrderDetailsProvider);
            await ref.read(currentEventOrderDetailsProvider.future);
          },
          child: orderDetailsAsync.when(
            data: (details) {
              if (details == null) {
                return _buildEmptyState(context);
              }

              final order = details.order;
              final reservations = [...order.reservations]
                ..sort((a, b) => a.startAt.compareTo(b.startAt));
              final totalPaid = details.payments.fold<double>(
                0,
                (sum, payment) => sum + payment.amount,
              );
              final remaining =
                  (order.totalAmount - totalPaid).clamp(0, double.infinity);

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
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
                          context.l10n.eventDashboard,
                          style: TextStyle(
                            fontFamily: context.bodyFontFamily,
                            color: appColors.surface.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          order.eventName,
                          style: TextStyle(
                            fontFamily: context.displayFontFamily,
                            fontSize: 30,
                            color: appColors.surface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Chip(label: Text(order.city)),
                            Chip(
                              label: Text(
                                context.l10n.orderStatusLabel(order.status),
                              ),
                            ),
                            if (reservations.isNotEmpty)
                              Chip(
                                label: Text(
                                  DateFormat(
                                    'EEE, MMM d - h:mm a',
                                  ).format(
                                      reservations.first.startAt.toLocal()),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _metricTile(
                                context.l10n.depositPaid,
                                '\$${totalPaid.toStringAsFixed(0)}',
                                dark: true,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _metricTile(
                                context.l10n.remaining,
                                '\$${remaining.toStringAsFixed(0)}',
                                dark: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.45,
                    children: [
                      _metricTile(
                        context.l10n.servicesBooked,
                        '${reservations.length}',
                      ),
                      _metricTile(
                        context.l10n.confirmed,
                        '${reservations.where(
                              (item) =>
                                  item.status == ReservationStatus.confirmed,
                            ).length}',
                      ),
                      _metricTile(
                        context.l10n.awaitingProvider,
                        '${reservations.where(
                              (item) =>
                                  item.status ==
                                  ReservationStatus.pendingProvider,
                            ).length}',
                      ),
                      _metricTile(
                        context.l10n.refundReview,
                        '${details.payments.where(
                              (item) =>
                                  item.status == PaymentStatus.refundPending,
                            ).length}',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _sectionTitle(context.l10n.bookingTimeline),
                  const SizedBox(height: 12),
                  if (reservations.isEmpty)
                    _messageCard(
                      title: context.l10n.checkoutStillInProgress,
                      message: context.l10n.checkoutStillInProgressMessage,
                    )
                  else
                    ...reservations.map(_reservationCard),
                  const SizedBox(height: 20),
                  _sectionTitle(context.l10n.payments),
                  const SizedBox(height: 12),
                  if (details.payments.isEmpty)
                    _messageCard(
                      title: context.l10n.noPaymentsYet,
                      message: context.l10n.noPaymentsYetMessage,
                    )
                  else
                    ...details.payments.map(_paymentCard),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: () => ref
                        .read(mainSelectedScreenTypeProvider.notifier)
                        .changeScreen(MainScreenType.vendors),
                    child: Text(context.l10n.bookMoreServices),
                  ),
                  SizedBox(height: MainScreen.bottomNavBarHeight(context)),
                ],
              );
            },
            error: (error, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              children: [
                _messageCard(
                  title: context.l10n.couldNotLoadEventOrder,
                  message: '$error',
                  actionLabel: context.l10n.retry,
                  onAction: () =>
                      ref.invalidate(currentEventOrderDetailsProvider),
                ),
                SizedBox(height: MainScreen.bottomNavBarHeight(context)),
              ],
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      children: [
        _messageCard(
          title: context.l10n.noActiveEventOrderYet,
          message: context.l10n.noActiveEventOrderMessage,
          actionLabel: context.l10n.startBooking,
          onAction: () => ref
              .read(mainSelectedScreenTypeProvider.notifier)
              .changeScreen(MainScreenType.vendors),
        ),
        SizedBox(height: MainScreen.bottomNavBarHeight(context)),
      ],
    );
  }

  Widget _metricTile(String label, String value, {bool dark = false}) {
    final backgroundColor =
        dark ? Colors.white.withOpacity(0.12) : appColors.primaryLight;
    final foregroundColor = dark ? appColors.surface : appColors.secondaryDark;

    return Builder(
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontFamily: context.bodyFontFamily,
                  color: foregroundColor.withOpacity(0.75),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontFamily: context.displayFontFamily,
                  fontSize: 28,
                  color: foregroundColor,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Builder(
      builder: (context) {
        return Text(
          title,
          style: TextStyle(
            fontFamily: context.displayFontFamily,
            fontSize: 26,
            color: appColors.secondaryDark,
          ),
        );
      },
    );
  }

  Widget _messageCard({
    required String title,
    required String message,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Builder(
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: appColors.primaryLight,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: context.displayFontFamily,
                  fontSize: 26,
                  color: appColors.secondaryDark,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                style: TextStyle(
                  fontFamily: context.bodyFontFamily,
                  color: appColors.secondaryDark.withOpacity(0.75),
                  height: 1.5,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 16),
                FilledButton(onPressed: onAction, child: Text(actionLabel)),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _reservationCard(Reservation reservation) {
    return Builder(
      builder: (context) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: appColors.surface,
            borderRadius: BorderRadius.circular(20),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          reservation.serviceTitle,
                          style: TextStyle(
                            fontFamily: context.displayFontFamily,
                            fontSize: 24,
                            color: appColors.secondaryDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${reservation.providerName} - '
                          '${context.l10n.categoryLabel(reservation.category)}',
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
                      context.l10n.reservationStatusLabel(reservation.status),
                    ),
                    backgroundColor:
                        _statusColor(reservation.status).withOpacity(0.12),
                    labelStyle: TextStyle(
                      color: _statusColor(reservation.status),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    label: Text(
                      DateFormat(
                        'EEE, MMM d - h:mm a',
                      ).format(reservation.startAt.toLocal()),
                    ),
                  ),
                  Chip(
                      label:
                          Text(context.l10n.guestsCount(reservation.guests))),
                  Chip(
                    label: Text(
                      context.l10n.paymentWithStatus(
                        reservation.paymentStatus,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.depositAndTotal(
                  reservation.depositAmount,
                  reservation.totalAmount,
                ),
                style: TextStyle(
                  fontFamily: context.bodyFontFamily,
                  fontWeight: FontWeight.w700,
                  color: appColors.accent,
                ),
              ),
              if (_canCancel(reservation)) ...[
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: _cancellingReservationId == reservation.id
                      ? null
                      : () => _cancelReservation(reservation),
                  child: Text(
                    _cancellingReservationId == reservation.id
                        ? context.l10n.cancelling
                        : context.l10n.cancelReservation,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _paymentCard(PaymentRecord payment) {
    return Builder(
      builder: (context) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: appColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.paymentRecordTitle(payment.kind),
                      style: TextStyle(
                        fontFamily: context.displayFontFamily,
                        fontSize: 22,
                        color: appColors.secondaryDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.l10n.statusWithLabel(payment.status),
                      style: TextStyle(
                        fontFamily: context.bodyFontFamily,
                        color: appColors.secondaryDark.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '\$${payment.amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontFamily: context.bodyFontFamily,
                  fontWeight: FontWeight.w700,
                  color: appColors.accent,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _canCancel(Reservation reservation) {
    return reservation.status == ReservationStatus.confirmed ||
        reservation.status == ReservationStatus.pendingProvider;
  }

  Future<void> _cancelReservation(Reservation reservation) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(context.l10n.cancelReservation),
          content: Text(
            context.l10n.cancelReservationPrompt(reservation.serviceTitle),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(context.l10n.keep),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(context.l10n.cancelReservation),
            ),
          ],
        );
      },
    );
    if (confirmed != true) {
      return;
    }

    setState(() => _cancellingReservationId = reservation.id);
    try {
      await ref.read(marketplaceApiProvider).cancelReservation(reservation.id);
      ref.invalidate(currentEventOrderDetailsProvider);
      if (!mounted) return;
      context
          .showSnackbar(context.l10n.reservationCancelledRefundReviewStarted);
    } catch (e) {
      if (!mounted) return;
      context.showSnackbar('${e.dioHandledError}');
    } finally {
      if (mounted) {
        setState(() => _cancellingReservationId = null);
      }
    }
  }
}

Color _statusColor(ReservationStatus status) => switch (status) {
      ReservationStatus.confirmed ||
      ReservationStatus.completed =>
        Colors.green.shade700,
      ReservationStatus.pendingProvider ||
      ReservationStatus.pendingPayment =>
        Colors.orange.shade800,
      ReservationStatus.cancelled ||
      ReservationStatus.rejected ||
      ReservationStatus.refunded =>
        Colors.red.shade700,
      ReservationStatus.hold => Colors.blueGrey.shade700,
    };
