import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/core/common/loader.dart';
import 'package:q_flow/core/enums/enums.dart';
import 'package:q_flow/core/widgets/GlassmorphicContainer.dart';
import 'package:q_flow/features/user_dashboard/controller/service_search_controller.dart';
import 'package:q_flow/models/organization_model.dart';
import 'package:q_flow/theme/app_theme.dart';
import 'package:routemaster/routemaster.dart';

class OrganizationSearchScreen extends ConsumerStatefulWidget {
  final int? categoryId;
  const OrganizationSearchScreen({super.key, this.categoryId});

  @override
  ConsumerState<OrganizationSearchScreen> createState() =>
      _OrganizationSearchScreenState();
}

class _OrganizationSearchScreenState
    extends ConsumerState<OrganizationSearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.categoryId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(orgSearchFilterProvider.notifier)
            .setCategory(widget.categoryId!);
      });
    }
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    ref
        .read(orgSearchFilterProvider.notifier)
        .setSearchQuery(_searchController.text);
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrgs = ref.watch(filteredOrganizationsProvider);
    final filters = ref.watch(orgSearchFilterProvider);
    final allOrgsAsync = ref.watch(allOrganizationsProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              children: [
                _buildHeader(),
                _buildSearchBar(),
                _buildFilters(filters),
                _buildResultsHeader(filteredOrgs.length),
                Expanded(
                  child: allOrgsAsync.when(
                    data: (_) => _buildOrgsList(filteredOrgs),
                    loading: () => const Loader(),
                    error: (err, stack) => Center(child: Text(err.toString())),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.arrow_back, color: AppColors.foreground),
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Text(
              'Find a Place',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassmorphicContainer(
        borderRadius: 12,
        child: TextField(
          controller: _searchController,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'Search organizations...',
            hintStyle: TextStyle(color: AppColors.mutedForeground),
            prefixIcon: Icon(Icons.search, color: AppColors.mutedForeground),
            suffixIcon: _searchController.text.isNotEmpty
                ? GestureDetector(
                    onTap: () => _searchController.clear(),
                    child: Icon(Icons.clear, color: AppColors.mutedForeground),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ),
    );
  }

  Widget _buildFilters(OrgSearchFilterState filters) {
    final categoriesAsync = ref.watch(orgCategoriesProvider);
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: categoriesAsync.when(
        data: (categories) {
          return Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: [
              _buildFilterChip('All', filters.categoryId == null, () {
                ref.read(orgSearchFilterProvider.notifier).setCategory(null);
              }),
              ...categories.map(
                (category) => _buildFilterChip(
                  category.name,
                  filters.categoryId == category.categoryId,
                  () {
                    ref
                        .read(orgSearchFilterProvider.notifier)
                        .setCategory(category.categoryId);
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: Loader()),
        error: (e, s) => Center(child: Text(e.toString())),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.accent : AppColors.muted,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppColors.accent : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.mutedForeground,
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsHeader(int count) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$count places found',
            style: TextStyle(color: AppColors.mutedForeground, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildOrgsList(List<Organization> orgs) {
    if (orgs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, color: AppColors.mutedForeground, size: 64),
            const SizedBox(height: 16),
            const Text(
              'No places found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filters',
              style: TextStyle(color: AppColors.mutedForeground, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: orgs.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildOrgCard(orgs[index]),
        );
      },
    );
  }

  Widget _buildOrgCard(Organization org) {
    OrgStatus staus = org.status;
    return GestureDetector(
      onTap: () {
        Routemaster.of(
          context,
        ).push('/organization-services/${org.organizationId}');
      },
      child: GlassmorphicContainer(
        borderRadius: 12,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.accent,
                child: Text(
                  org.name.substring(0, 1),
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      org.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: staus == OrgStatus.active
                                ? AppColors.success.withOpacity(0.2)
                                : AppColors.muted.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            staus == OrgStatus.active ? 'Active' : 'Inactive',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: staus == OrgStatus.active
                                      ? AppColors.success
                                      : AppColors.mutedForeground,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Icon(
                          Icons.location_on,
                          color: AppColors.success,
                          size: 16,
                        ),
                        Text(
                          org.address!.streetLine1,
                          style: TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          ',${org.address!.city}',
                          style: TextStyle(
                            color: AppColors.mutedForeground,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.mutedForeground),
            ],
          ),
        ),
      ),
    );
  }
}