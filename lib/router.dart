import 'package:flutter/material.dart';
import 'package:q_flow/core/common/errorscreen.dart';
import 'package:q_flow/landing_screen.dart';
import 'package:q_flow/features/Orga_adminAuth/screens/Orga_adminAuth_screen.dart';
import 'package:q_flow/features/Orga_admin_dashboard/screens/qr_scanner_screen.dart';
import 'package:q_flow/features/User_auth/screens/user_auth_screen.dart';
import 'package:q_flow/features/Orga_admin_dashboard/screens/orga_admin_dashboard_screen.dart';
import 'package:q_flow/features/add_services/screens/add_service_screen.dart';
import 'package:q_flow/features/user_dashboard/screens/all_bookings_screen.dart';
import 'package:q_flow/features/user_dashboard/screens/booking_flow_screen.dart';
import 'package:q_flow/features/user_dashboard/screens/user_dashboard.dart';
import 'package:q_flow/features/user_dashboard/screens/organization_services_screen.dart';

import 'package:q_flow/models/service_model.dart';
import 'package:q_flow/roleselection_screen.dart';
import 'package:routemaster/routemaster.dart';
import 'core/common/loader.dart';
import 'package:q_flow/features/user_dashboard/screens/organization_search_screen.dart';

final userloggedOutRoute = RouteMap(
  routes: {'/': (_) => const MaterialPage(child: UserAuthScreen())},
);

final adminloggedOutRoute = RouteMap(
  routes: {'/': (_) => const MaterialPage(child: OrgaAdminAuthScreen())},
);

final RoleselectionRoute = RouteMap(
  routes: {
    '/': (_) => const MaterialPage(child: LandingScreen()),
    '/roleselection': (_) => const MaterialPage(child: RoleselectionScreen()),
  },
);

RouteMap errorRouteWithMessage(String message) {
  return RouteMap(
    routes: {'/': (_) => MaterialPage(child: Errorscreen(message: message))},
  );
}

final loaderRoute = RouteMap(
  routes: {'/': (_) => const MaterialPage(child: Loader())},
);

final userLoggedInRoutes = RouteMap(
  routes: {
    '/': (_) => const MaterialPage(child: UserdashBoard()),
    '/search': (_) => const MaterialPage(child: OrganizationSearchScreen()),
    // This route now correctly finds the screen file.
    '/organization-services/:organizationId': (route) => MaterialPage(
      child: OrganizationServicesScreen(
        organizationId: route.pathParameters['organizationId']!,
      ),
    ),
    '/booking-flow': (route) {
      final OrganizationId = route.queryParameters['OrganizationId'];
      final serviceJson = route.queryParameters['service'];
      if (serviceJson != null) {
        return MaterialPage(
          child: BookingFlowScreen(
            service: ServiceModel.fromJson(serviceJson),
            OrganizationId: OrganizationId!,
          ),
        );
      } else {
        return const MaterialPage(
          child: Errorscreen(message: 'Service data is missing.'),
        );
      }
    },
    '/bookings': (_) => const MaterialPage(child: AllBookingsScreen()),
  },
);

final adminLoggedInRoutes = RouteMap(
  routes: {
    '/': (_) => const MaterialPage(child: OrganizationDashboard()),
    '/add-service': (_) => const MaterialPage(child: AddService()),
    '/qr-scanner': (_) => const MaterialPage(child: QrScannerScreen()),
  },
);
