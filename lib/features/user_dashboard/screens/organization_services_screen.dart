import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/common/loader.dart';
import 'package:q_flow/core/widgets/GlassmorphicContainer.dart';
import 'package:q_flow/features/user_dashboard/controller/service_search_controller.dart';
import 'package:q_flow/models/service_model.dart';
import 'package:q_flow/theme/app_theme.dart';
import 'package:routemaster/routemaster.dart';

class OrganizationServicesScreen extends ConsumerWidget {
  final String organizationId;
  const OrganizationServicesScreen({super.key, required this.organizationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicesAsync = ref.watch(
      getServicesForOrganizationProvider(organizationId),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          "Services",
          style: TextStyle(color: AppColors.foreground),
        ),
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.foreground),
          onPressed: () => Routemaster.of(context).pop(),
        ),
        iconTheme: const IconThemeData(color: AppColors.foreground),
        elevation: 0,
      ),
      body: servicesAsync.when(
        data: (services) {
          if (services.isEmpty) {
            return const Center(
              child: Text("This place has no services available."),
            );
          }
          return LayoutBuilder(builder: (context, constraints) {
            if (constraints.maxWidth > 600) {
              int crossAxisCount = 2;
              if (constraints.maxWidth > 900) {
                crossAxisCount = 3;
              }
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.8, // Adjust as needed
                ),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  return _ServiceCard(
                    service: services[index],
                    organizationId: organizationId,
                  );
                },
              );
            } else {
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: services.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: _ServiceCard(
                      service: services[index],
                      organizationId: organizationId,
                    ),
                  );
                },
              );
            }
          });
        },
        loading: () => const Loader(),
        error: (err, stack) => Center(child: Text(err.toString())),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String organizationId;
  final ServiceModel service;
  const _ServiceCard({required this.service, required this.organizationId});

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.imageUrl.isNotEmpty)
            Image.network(
              service.imageUrl,
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const SizedBox(
                height: 150,
                child: Icon(Icons.image_not_supported),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: AppColors.foreground),
                ),
                const SizedBox(height: 8),
                Text(
                  service.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedForeground,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${service.duration} min • ₹${service.price.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: AppColors.accentForeground,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        Routemaster.of(context).push(
                          '/booking-flow',
                          queryParameters: {
                            'service': service.toJson(),
                            'OrganizationId': organizationId,
                          },
                        );
                      },
                      child: const Text("Book Now"),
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