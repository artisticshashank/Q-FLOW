
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:q_flow/features/user_dashboard/repositories/service_search_repository.dart';
import 'package:q_flow/models/category_model.dart';
import 'package:q_flow/models/organization_model.dart';
import 'package:q_flow/models/service_model.dart';

// ... (OrgSearchFilterState, OrgSearchFilterController, allOrganizationsProvider, orgCategoriesProvider, filteredOrganizationsProvider remain the same)
class OrgSearchFilterState {
  final String searchQuery;
  final int? categoryId;

  OrgSearchFilterState({
    this.searchQuery = '',
    this.categoryId,
  });

  OrgSearchFilterState copyWith({String? searchQuery, int? categoryId, bool resetCategory = false}) {
    return OrgSearchFilterState(
      searchQuery: searchQuery ?? this.searchQuery,
      categoryId: resetCategory ? null : categoryId ?? this.categoryId,
    );
  }
}

final orgSearchFilterProvider = StateNotifierProvider<OrgSearchFilterController, OrgSearchFilterState>((ref) {
  return OrgSearchFilterController();
});

class OrgSearchFilterController extends StateNotifier<OrgSearchFilterState> {
  OrgSearchFilterController() : super(OrgSearchFilterState());

  void setSearchQuery(String query) => state = state.copyWith(searchQuery: query);
  void setCategory(int? categoryId) => state = state.copyWith(categoryId: categoryId, resetCategory: categoryId == null);
  void reset() => state = OrgSearchFilterState();
}

final allOrganizationsProvider = StreamProvider<List<Organization>>((ref) {
  final repo = ref.watch(organizationSearchRepositoryProvider);
  return repo.getOrganizations();
});

final orgCategoriesProvider = StreamProvider<List<Category>>((ref) {
  final repo = ref.watch(organizationSearchRepositoryProvider);
  return repo.getCategories();
});

final filteredOrganizationsProvider = Provider<List<Organization>>((ref) {
  final filters = ref.watch(orgSearchFilterProvider);
  final allOrgsAsync = ref.watch(allOrganizationsProvider);

  return allOrgsAsync.when(
    data: (orgs) {
      return orgs.where((org) {
        final searchLower = filters.searchQuery.toLowerCase();
        final matchesSearch = filters.searchQuery.isEmpty ||
                              org.name.toLowerCase().contains(searchLower);
                              
        final matchesCategory = filters.categoryId == null || org.categoryId == filters.categoryId;

        return matchesSearch && matchesCategory;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// NEW: Provider to get services, using the correct repository
final getServicesForOrganizationProvider = StreamProvider.family<List<ServiceModel>, String>((ref, organizationId) {
  final repo = ref.watch(organizationSearchRepositoryProvider);
  return repo.getServicesForOrganization(organizationId);
});

//
final getOrganizationByIdProvider = StreamProvider.family<Organization, String>((ref, organizationId) {
  final repo = ref.watch(organizationSearchRepositoryProvider);
  return repo.getOrganizationById(organizationId);
});
