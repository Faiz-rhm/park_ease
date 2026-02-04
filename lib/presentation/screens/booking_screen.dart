import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/route_names.dart';
import '../../core/utils/validators.dart';
import '../../core/utils/extensions.dart';
import '../providers/providers.dart';
import '../widgets/date_picker_card.dart';
import '../widgets/time_slot_chip.dart';
import '../widgets/ticket_counter.dart';
import '../widgets/animated_button.dart';

/// Booking screen for ticket selection
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({super.key});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  bool _isInitialized = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookingState = ref.watch(bookingNotifierProvider);
    final bookingNotifier = ref.read(bookingNotifierProvider.notifier);

    // Auto-select today's date on first build if no date is selected
    if (!_isInitialized && !bookingState.hasDate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_isInitialized) {
          final today = DateTime.now();
          bookingNotifier.selectDate(today);
          _isInitialized = true;
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Tickets'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // Date Picker
                    DatePickerCard(
                      selectedDate: bookingState.selectedDate,
                      onDateSelected: (date) {
                        bookingNotifier.selectDate(date);
                      },
                    ),
                    const SizedBox(height: 24),
                    // Time Slots
                    if (bookingState.hasDate) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Select Time',
                              style: context.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (bookingState.isLoading)
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    context.colorScheme.primary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      TimeSlotGrid(
                        slots: bookingState.availableSlots,
                        selectedSlot: bookingState.selectedTimeSlot,
                        onSlotSelected: bookingNotifier.selectTimeSlot,
                        isLoading: bookingState.isLoading,
                      ),
                    ],
                    const SizedBox(height: 24),
                    // Ticket Counter
                    if (bookingState.hasTimeSlot) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TicketCounter(
                          count: bookingState.ticketCount,
                          totalPrice: bookingState.totalPrice,
                          onIncrement: bookingNotifier.incrementTickets,
                          onDecrement: bookingNotifier.decrementTickets,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // User Details Form
                      _UserDetailsForm(
                        nameController: _nameController,
                        emailController: _emailController,
                        nameFocus: _nameFocus,
                        emailFocus: _emailFocus,
                        onNameChanged: bookingNotifier.updateVisitorName,
                        onEmailChanged: bookingNotifier.updateVisitorEmail,
                      ),
                    ],
                    const SizedBox(height: 24),
                    // Error Message
                    if (bookingState.error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: context.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: context.colorScheme.onErrorContainer,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  bookingState.error!,
                                  style: TextStyle(
                                    color: context.colorScheme.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
          // Bottom Action Bar
          _BottomActionBar(
            totalPrice: bookingState.totalPrice,
            canProceed: bookingState.hasTimeSlot,
            onProceed: () => _proceedToPayment(bookingNotifier),
          ),
        ],
      ),
    );
  }

  void _proceedToPayment(bookingNotifier) {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validate booking state
    final error = bookingNotifier.validate();
    if (error != null) {
      bookingNotifier.setError(error);
      return;
    }

    // Navigate to payment
    context.push(RouteNames.payment);
  }
}

class _UserDetailsForm extends StatelessWidget {
  const _UserDetailsForm({
    required this.nameController,
    required this.emailController,
    required this.nameFocus,
    required this.emailFocus,
    required this.onNameChanged,
    required this.onEmailChanged,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final FocusNode nameFocus;
  final FocusNode emailFocus;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onEmailChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Visitor Details',
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'This information will be used for your ticket',
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          // Name Field
          TextFormField(
            controller: nameController,
            focusNode: nameFocus,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Enter your full name',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: Validators.validateName,
            onChanged: onNameChanged,
            onFieldSubmitted: (_) {
              FocusScope.of(context).requestFocus(emailFocus);
            },
          ),
          const SizedBox(height: 16),
          // Email Field
          TextFormField(
            controller: emailController,
            focusNode: emailFocus,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'Enter your email address',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: Validators.validateEmail,
            onChanged: onEmailChanged,
          ),
        ],
      ),
    );
  }
}

class _BottomActionBar extends StatelessWidget {
  const _BottomActionBar({
    required this.totalPrice,
    required this.canProceed,
    required this.onProceed,
  });

  final double totalPrice;
  final bool canProceed;
  final VoidCallback onProceed;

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
          label: 'Continue to Payment',
          icon: Icons.arrow_forward,
          onPressed: canProceed ? onProceed : null,
        ),
      ),
    );
  }
}
