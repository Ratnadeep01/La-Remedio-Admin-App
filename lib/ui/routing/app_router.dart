import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../auth/login_view.dart';
import '../auth/otp_view.dart';
import '../dashboard/dashboard_layout.dart';
import '../dashboard/views/placeholders.dart';
import '../dashboard/views/profile_view.dart';
import '../dashboard/views/outlets_view.dart';
import '../dashboard/views/images_view.dart';
import '../dashboard/views/services_view.dart';
import '../dashboard/views/schedule_view.dart';

class AppRouter {
  static GoRouter buildRouter(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/dashboard/profile',
      refreshListenable: authProvider,
      redirect: (context, state) {
        final isAuthenticated = authProvider.isAuthenticated;
        final isAuthRoute = state.uri.path.startsWith('/auth');

        // Loading states wait here
        if (authProvider.isLoading) return null;

        if (!isAuthenticated && !isAuthRoute) {
          return '/auth/login';
        }
        
        if (isAuthenticated && isAuthRoute) {
          return '/dashboard/profile';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/auth/login',
          builder: (context, state) => const LoginView(),
        ),
        GoRoute(
          path: '/auth/otp',
          builder: (context, state) {
            final phone = state.extra as String? ?? '';
            return OtpView(phone: phone);
          },
        ),
        ShellRoute(
          builder: (context, state, child) {
            return DashboardLayout(child: child);
          },
          routes: [
            GoRoute(
              path: '/dashboard/profile',
              builder: (context, state) => const ProfileView(),
            ),
            GoRoute(
              path: '/dashboard/outlets',
              builder: (context, state) => const OutletsView(),
            ),
            GoRoute(
              path: '/dashboard/images',
              builder: (context, state) => const ImagesView(),
            ),
            GoRoute(
              path: '/dashboard/services',
              builder: (context, state) => const ServicesView(),
            ),
            GoRoute(
              path: '/dashboard/schedule',
              builder: (context, state) => const ScheduleView(),
            ),
          ],
        ),
      ],
    );
  }
}
