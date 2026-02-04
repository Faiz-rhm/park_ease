import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/route_names.dart';
import '../../core/themes/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/extensions.dart';
import '../../domain/entities/ticket.dart';
import '../providers/providers.dart';
import '../widgets/animated_button.dart';

/// Ticket screen displaying booking summary and QR code
class TicketScreen extends ConsumerWidget {
  const TicketScreen({
    super.key,
    required this.bookingId,
  });

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // First check current ticket (from fresh booking)
    final currentTicket = ref.watch(currentTicketProvider);
    
    // If no current ticket, fetch from storage
    if (currentTicket != null && currentTicket.bookingId == bookingId) {
      return _TicketContent(ticket: currentTicket);
    }

    final ticketAsync = ref.watch(ticketByIdProvider(bookingId));

    return Scaffold(
      body: ticketAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _ErrorView(
          message: error.toString(),
          onGoHome: () => context.go(RouteNames.home),
        ),
        data: (ticket) {
          if (ticket == null) {
            return _ErrorView(
              message: 'Ticket not found',
              onGoHome: () => context.go(RouteNames.home),
            );
          }
          return _TicketContent(ticket: ticket);
        },
      ),
    );
  }
}

class _TicketContent extends StatelessWidget {
  const _TicketContent({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: context.colorScheme.surface,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Your Ticket',
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              centerTitle: true,
            ),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => context.go(RouteNames.home),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: () => _shareTicket(context),
              ),
            ],
          ),
          // Ticket Card
          SliverToBoxAdapter(
            child: _FullTicketCard(ticket: ticket),
          ),
          // Action Buttons
          SliverToBoxAdapter(
            child: _ActionButtons(
              ticket: ticket,
              onShare: () => _shareTicket(context),
              onAddToCalendar: () => _addToCalendar(context),
            ),
          ),
          // Bottom Padding
          const SliverToBoxAdapter(
            child: SizedBox(height: 40),
          ),
        ],
      ),
    );
  }

  void _shareTicket(BuildContext context) {
    final shareText = '''
🎫 Dubai Frame Ticket

Booking Reference: ${ticket.bookingReference}
Visitor: ${ticket.visitorName}
Date: ${Formatters.formatFullDate(ticket.visitDate)}
Time: ${ticket.timeSlot}
Tickets: ${ticket.numberOfTickets}

Show this QR code at the entrance for entry.
    ''';

    Share.share(shareText, subject: 'Dubai Frame Ticket - ${ticket.bookingReference}');
  }

  void _addToCalendar(BuildContext context) {
    // Simulate adding to calendar
    HapticFeedback.mediumImpact();
    context.showSuccessSnackBar('Calendar event created for ${Formatters.formatShortDate(ticket.visitDate)}');
  }
}

class _FullTicketCard extends StatelessWidget {
  const _FullTicketCard({required this.ticket});

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.ticketGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.4),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: ticket.isValid
                        ? Colors.white.withOpacity(0.2)
                        : Colors.red.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        ticket.isValid
                            ? Icons.verified
                            : Icons.cancel,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        ticket.isValid ? 'VALID TICKET' : 'EXPIRED',
                        style: context.textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Attraction Name
                Text(
                  'Dubai Frame',
                  style: context.textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Entry Ticket',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 24),
                // Visit Details Grid
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _DetailColumn(
                          icon: Icons.calendar_today,
                          label: 'DATE',
                          value: Formatters.formatShortDate(ticket.visitDate),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 50,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      Expanded(
                        child: _DetailColumn(
                          icon: Icons.access_time,
                          label: 'TIME',
                          value: ticket.timeSlot,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 50,
                        color: Colors.white.withOpacity(0.2),
                      ),
                      Expanded(
                        child: _DetailColumn(
                          icon: Icons.person,
                          label: 'TICKETS',
                          value: '${ticket.numberOfTickets}',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Cutout Divider
          Row(
            children: [
              _CircleCutout(color: context.colorScheme.surface, isLeft: true),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: CustomPaint(
                    size: const Size(double.infinity, 1),
                    painter: _DashedLinePainter(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                ),
              ),
              _CircleCutout(color: context.colorScheme.surface, isLeft: false),
            ],
          ),
          // QR Code Section
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // QR Code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: QrImageView(
                    data: ticket.qrCodeData,
                    version: QrVersions.auto,
                    size: 180,
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.H,
                    embeddedImage: null,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Scan this QR code at the entrance',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 20),
                // Booking Reference
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Booking Ref: ',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        ticket.bookingReference,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                // Visitor Info
                const Divider(color: Colors.white24),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ticket.visitorName,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ticket.visitorEmail,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Total Paid',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          Formatters.formatPrice(ticket.totalPrice),
                          style: context.textTheme.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailColumn extends StatelessWidget {
  const _DetailColumn({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Colors.white60, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: Colors.white60,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: context.textTheme.titleSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CircleCutout extends StatelessWidget {
  const _CircleCutout({
    required this.color,
    required this.isLeft,
  });

  final Color color;
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      transform: Matrix4.translationValues(isLeft ? -14 : 14, 0, 0),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    const dashWidth = 8.0;
    const dashSpace = 4.0;
    var startX = 0.0;

    while (startX < size.width) {
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + dashWidth, 0),
        paint,
      );
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({
    required this.ticket,
    required this.onShare,
    required this.onAddToCalendar,
  });

  final Ticket ticket;
  final VoidCallback onShare;
  final VoidCallback onAddToCalendar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Share Button
          AnimatedButton(
            label: 'Share Ticket',
            icon: Icons.share,
            onPressed: onShare,
          ),
          const SizedBox(height: 12),
          // Add to Calendar Button
          AnimatedOutlinedButton(
            label: 'Add to Calendar',
            icon: Icons.calendar_month,
            onPressed: onAddToCalendar,
          ),
          const SizedBox(height: 12),
          // Book Another Button
          TextButton.icon(
            onPressed: () => context.go(RouteNames.home),
            icon: const Icon(Icons.add),
            label: const Text('Book Another Ticket'),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.onGoHome,
  });

  final String message;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: context.colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Ticket Not Found',
              style: context.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AnimatedButton(
              label: 'Go Home',
              icon: Icons.home,
              onPressed: onGoHome,
              isExpanded: false,
            ),
          ],
        ),
      ),
    );
  }
}
