import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../screens/splash_screen.dart';
import '../../screens/role_selection_screen.dart';
import '../../screens/farmer/farmer_shell.dart';
import '../../screens/farmer/crop_detail_screen.dart';
import '../../screens/farmer/farm_registration_screen.dart';
import '../../screens/farmer/nearby_suppliers_screen.dart';
import '../../screens/farmer/settings_screen.dart';
import '../../screens/farmer/help_support_screen.dart';
import '../../screens/farmer/notifications_screen.dart';
import '../../screens/admin/admin_shell.dart';
import '../../screens/admin/crop_form_screen.dart';
import '../../screens/admin/supplier_form_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/role-selection',
      builder: (context, state) => const RoleSelectionScreen(),
    ),
    GoRoute(
      path: '/farmer',
      builder: (context, state) => const FarmerShell(),
      routes: [
        GoRoute(
          path: 'crop/:id',
          builder: (context, state) => CropDetailScreen(
            cropId: state.pathParameters['id']!,
          ),
        ),
        GoRoute(
          path: 'register-farm',
          builder: (context, state) => const FarmRegistrationScreen(),
        ),
        GoRoute(
          path: 'suppliers',
          builder: (context, state) {
            final cropId = state.uri.queryParameters['cropId'];
            return NearbySuppliersScreen(cropId: cropId);
          },
        ),
        GoRoute(
          path: 'settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: 'help',
          builder: (context, state) => const HelpSupportScreen(),
        ),
        GoRoute(
          path: 'notifications',
          builder: (context, state) => const NotificationsScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/admin',
      builder: (context, state) => const AdminShell(),
      routes: [
        GoRoute(
          path: 'crop/new',
          builder: (context, state) => const CropFormScreen(),
        ),
        GoRoute(
          path: 'crop/:id/edit',
          builder: (context, state) => CropFormScreen(
            cropId: state.pathParameters['id'],
          ),
        ),
        GoRoute(
          path: 'supplier/new',
          builder: (context, state) => const SupplierFormScreen(),
        ),
        GoRoute(
          path: 'supplier/:id/edit',
          builder: (context, state) => SupplierFormScreen(
            supplierId: state.pathParameters['id'],
          ),
        ),
      ],
    ),
  ],
);
