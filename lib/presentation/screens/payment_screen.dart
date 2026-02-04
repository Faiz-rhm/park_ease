import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import '../../core/constants/route_names.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/extensions.dart';
import '../../domain/use_cases/book_ticket_use_case.dart';
import '../providers/providers.dart';
import '../widgets/animated_button.dart';

/// Payment screen with order summary and confirmation
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  late ConfettiController _confettiController;
  bool _isProcessing = false;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _isProcessing || _isSuccess ? null : () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Summary Card
                      _OrderSummaryCard(
                        visitorName: bookingState.visitorName,
                        visitorEmail: bookingState.visitorEmail,
                        visitDate: bookingState.selectedDate!,
                        timeSlot: bookingState.selectedTimeSlot!.time,
                        ticketCount: bookingState.ticketCount,
                        totalPrice: bookingState.totalPrice,
                      ),
                      const SizedBox(height: 24),
                      // Payment Method Section
                      _PaymentMethodSection(),
                      const SizedBox(height: 24),
                      // Terms
                      _TermsSection(),
                    ],
                  ),
                ),
              ),
              // Bottom Action
              _BottomActionBar(
                totalPrice: bookingState.totalPrice,
                isProcessing: _isProcessing,
                isSuccess: _isSuccess,
                onConfirm: () => _confirmPayment(),
              ),
            ],
          ),
          // Confetti
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [
                context.colorScheme.primary,
                context.colorScheme.secondary,
                context.colorScheme.tertiary,
                Colors.amber,
                Colors.pink,
              ],
              numberOfParticles: 30,
              gravity: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmPayment() async {
    if (_isProcessing || _isSuccess) return;

    setState(() => _isProcessing = true);

    final bookingState = ref.read(bookingNotifierProvider);
    final bookTicketUseCase = ref.read(bookTicketUseCaseProvider);

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));

    final result = await bookTicketUseCase.call(
      BookTicketParams(
        visitorName: bookingState.visitorName,
        visitorEmail: bookingState.visitorEmail,
        visitDate: bookingState.selectedDate!,
        timeSlot: bookingState.selectedTimeSlot!.time,
        numberOfTickets: bookingState.ticketCount,
        totalPrice: bookingState.totalPrice,
      ),
    );

    switch (result) {
      case BookTicketSuccess(ticket: final ticket):
        ref.read(currentTicketProvider.notifier).state = ticket;
        ref.read(paymentConfirmedProvider.notifier).state = true;
        
        // Refresh the tickets list to show updated availability and new ticket
        ref.read(ticketRefreshProvider.notifier).state++;
        
        setState(() {
          _isProcessing = false;
          _isSuccess = true;
        });
        
        _confettiController.play();
        
        // Navigate to ticket screen after animation
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          context.go('${RouteNames.ticket}/${ticket.bookingId}');
        }
        break;
        
      case BookTicketError(failure: final failure):
        setState(() => _isProcessing = false);
        if (mounted) {
          context.showErrorSnackBar(failure.message);
        }
        break;
    }
  }
}

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({
    required this.visitorName,
    required this.visitorEmail,
    required this.visitDate,
    required this.timeSlot,
    required this.ticketCount,
    required this.totalPrice,
  });

  final String visitorName;
  final String visitorEmail;
  final DateTime visitDate;
  final String timeSlot;
  final int ticketCount;
  final double totalPrice;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.receipt_long,
                  color: context.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Order Summary',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),
          // Attraction Name
          Text(
            'Dubai Frame',
            style: context.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Entry Ticket',
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          // Details
          _SummaryRow(
            label: 'Visitor',
            value: Formatters.formatName(visitorName),
          ),
          _SummaryRow(
            label: 'Email',
            value: visitorEmail.toLowerCase(),
          ),
          _SummaryRow(
            label: 'Date',
            value: Formatters.formatFullDate(visitDate),
          ),
          _SummaryRow(
            label: 'Time',
            value: timeSlot,
          ),
          _SummaryRow(
            label: 'Tickets',
            value: Formatters.formatTicketCount(ticketCount),
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          // Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                Formatters.formatPrice(totalPrice),
                style: context.textTheme.titleLarge?.copyWith(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: context.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment Method',
          style: context.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.colorScheme.primaryContainer.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: context.colorScheme.primary.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: context.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.credit_card,
                  color: context.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Demo Payment',
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'No real payment will be processed',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.check_circle,
                color: context.colorScheme.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TermsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 20,
            color: context.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'By confirming, you agree to our Terms of Service and acknowledge that this is a demo application with no real transactions.',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.totalPrice,
    required this.isProcessing,
    required this.isSuccess,
    required this.onConfirm,
  });

  final double totalPrice;
  final bool isProcessing;
  final bool isSuccess;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: context.padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: AnimatedButton(
          label: isSuccess
              ? 'Payment Successful!'
              : isProcessing
                  ? 'Processing...'
                  : 'Confirm Payment • ${Formatters.formatPrice(totalPrice)}',
          icon: isSuccess ? Icons.check_circle : Icons.lock_outline,
          isLoading: isProcessing,
          backgroundColor: isSuccess ? Colors.green : null,
          onPressed: isProcessing || isSuccess ? null : onConfirm,
        ),
      ),
    );
  }
}
