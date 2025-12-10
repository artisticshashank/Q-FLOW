import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:q_flow/features/Orga_adminAuth/controller/Orga_adminAuth_controller.dart';
import 'package:q_flow/features/User_auth/controller/user_auth_controller.dart';
import 'package:q_flow/firebase_options.dart';
import 'package:q_flow/router.dart';
import 'package:routemaster/routemaster.dart';
import 'package:q_flow/core/providers/role_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  runApp(const ProviderScope(child: Myapp()));
}

class Myapp extends ConsumerWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRole = ref.watch(selectedRoleProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Q-Flow',
      routerDelegate: RoutemasterDelegate(
        routesBuilder: (context) {
          if (selectedRole == AppRole.none) {
            return RoleselectionRoute;
          }
          if (selectedRole == AppRole.user) {
            return ref
                .watch(authStateChangeProvider)
                .when(
                  data: (user) {
                    if (user != null) {
                      Future(() {
                        ref.read(userProvider.notifier).update((state) => user);
                      });
                      return userLoggedInRoutes;
                    }
                    return userloggedOutRoute;
                  },
                  loading: () => loaderRoute,
                  error: (e, s) => errorRouteWithMessage(e.toString()),
                );
          } else if (selectedRole == AppRole.orgAdmin) {
            return ref
                .watch(OrgadminAuthStateChangeProvider)
                .when(
                  data: (admin) {
                    if (admin != null) {
                      Future(() {
                        ref
                            .read(OrgAdminProvider.notifier)
                            .update((state) => admin);
                      });
                      return adminLoggedInRoutes;
                    }
                    return adminloggedOutRoute;
                  },
                  loading: () => loaderRoute,
                  error: (e, s) => errorRouteWithMessage(e.toString()),
                );
          }
          return RoleselectionRoute;
        },
      ),
      routeInformationParser: const RoutemasterParser(),
    );
  }
}

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:q_flow/firebase_options.dart';
// // You'll need to configure your firebase_options.dart for a command-line app
// // and ensure you have the necessary Firebase packages in your pubspec.yaml.

// Future<void> main() async {
//   // IMPORTANT: Ensure you have a firebase_options.dart file configured
//   // for your specific project to run this script.
//   WidgetsFlutterBinding.ensureInitialized();
//   if (Firebase.apps.isEmpty) {
//     await Firebase.initializeApp(
//       options: DefaultFirebaseOptions.currentPlatform,
//     );
//   }

//   final firestore = FirebaseFirestore.instance;
//   final categoriesCollection = firestore.collection('categories');

//   print('Starting to seed categories...');

//   // The new, comprehensive list of categories
//   final categories = [
//     {
//       'categoryId': 0,
//       'name': 'Beauty & Wellness',
//       'iconName': 'spa',
//       'subtitle': 'Salons, spas, and more',
//       'organizationCount': 0,
//     },
//     {
//       'categoryId': 1,
//       'name': 'Food & Dining',
//       'iconName': 'restaurant',
//       'subtitle': 'Restaurants and food stalls',
//       'organizationCount': 0,
//     },
//     {
//       'categoryId': 2,
//       'name': 'Healthcare',
//       'iconName': 'medical_services',
//       'subtitle': 'Clinics and appointments',
//       'organizationCount': 0,
//     },
//     {
//       'categoryId': 3,
//       'name': 'Fitness & Sports',
//       'iconName': 'fitness_center',
//       'subtitle': 'Gyms and sports facilities',
//       'organizationCount': 0,
//     },
//     {
//       'categoryId': 4,
//       'name': 'Professional Services',
//       'iconName': 'work',
//       'subtitle': 'Consultants, legal, etc.',
//       'organizationCount': 0,
//     },
//     {
//       'categoryId': 5,
//       'name': 'Retail & Shopping',
//       'iconName': 'shopping_bag',
//       'subtitle': 'Book store entry slots',
//       'organizationCount': 0,
//     },
//     {
//       'categoryId': 6,
//       'name': 'Entertainment',
//       'iconName': 'theaters',
//       'subtitle': 'Movies and events',
//       'organizationCount': 0,
//     },
//     {
//       'categoryId': 7,
//       'name': 'Education',
//       'iconName': 'school',
//       'subtitle': 'Labs and library slots',
//       'organizationCount': 0,
//     },
//     {
//       'categoryId': 8,
//       'name': 'Government',
//       'iconName': 'account_balance',
//       'subtitle': 'Official services',
//       'organizationCount': 0,
//     },
//     {
//       'categoryId': 9,
//       'name': 'Other',
//       'iconName': 'storefront',
//       'subtitle': 'Miscellaneous services',
//       'organizationCount': 0,
//     },
//   ];

//   // Use a WriteBatch for an efficient, atomic operation
//   final batch = firestore.batch();

//   for (final category in categories) {
//     // Use the categoryId as the document ID for easy lookup
//     final docRef = categoriesCollection.doc(category['categoryId'].toString());
//     batch.set(docRef, category);
//   }

//   // Commit all the changes at once
//   await batch.commit();

//   print('Successfully seeded ${categories.length} categories!');
// }
