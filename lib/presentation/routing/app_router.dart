import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/route_names.dart';
import '../screens/home_screen.dart';
import '../screens/booking_screen.dart';
import '../screens/payment_screen.dart';
import '../screens/ticket_screen.dart';

/// Application router configuration using GoRouter
class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: RouteNames.home,
    debugLogDiagnostics: true,
    routes: [
      GoRoute(
        path: RouteNames.home,
        name: RouteNames.homeName,
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.booking,
        name: RouteNames.bookingName,
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const BookingScreen(),
          transitionType: TransitionType.slideUp,
        ),
      ),
      GoRoute(
        path: RouteNames.payment,
        name: RouteNames.paymentName,
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const PaymentScreen(),
          transitionType: TransitionType.slideRight,
        ),
      ),
      GoRoute(
        path: '${RouteNames.ticket}/:bookingId',
        name: RouteNames.ticketName,
        pageBuilder: (context, state) {
          final bookingId = state.pathParameters['bookingId'] ?? '';
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: TicketScreen(bookingId: bookingId),
            transitionType: TransitionType.scale,
          );
        },
      ),
    ],
    errorBuilder: (context, state) => _ErrorScreen(error: state.error),
  );

  static Page<dynamic> _buildPageWithTransition({
    required BuildContext context,
    required GoRouterState state,
    required Widget child,
    TransitionType transitionType = TransitionType.fade,
  }) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return switch (transitionType) {
          TransitionType.fade => FadeTransition(
              opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
              child: child,
            ),
          TransitionType.slideRight => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).chain(CurveTween(curve: Curves.easeInOut)).animate(animation),
              child: child,
            ),
          TransitionType.slideUp => SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 1.0),
                end: Offset.zero,
              ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            ),
          TransitionType.scale => ScaleTransition(
              scale: Tween<double>(
                begin: 0.8,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeOutBack)).animate(animation),
              child: FadeTransition(
                opacity: animation,
                child: child,
              ),
            ),
        };
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}

enum TransitionType {
  fade,
  slideRight,
  slideUp,
  scale,
}

class _ErrorScreen extends StatelessWidget {
  const _ErrorScreen({this.error});

  final Exception? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              error?.toString() ?? 'The requested page could not be found.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.go(RouteNames.home),
              icon: const Icon(Icons.home),
              label: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}
