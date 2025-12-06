import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/staff/staff_profile/presentation/providers/staff_profile_provider.dart';
import 'search_result_card.dart';

class SearchResultsList extends ConsumerWidget {
  const SearchResultsList({
    super.key,
    required this.searchQuery,
    this.location,
    this.category,
  });

  final String searchQuery;
  final String? location;
  final String? category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Build search keyword (combine searchQuery and category)
    String? searchKeyword;
    if (searchQuery.isNotEmpty) {
      searchKeyword = searchQuery;
    } else if (category != null && category != 'Xem tất cả') {
      searchKeyword = category;
    }

    final staffProfilesAsync = ref.watch(searchStaffProfilesProvider(searchKeyword));

    return staffProfilesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'Không thể tải kết quả tìm kiếm',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.refresh(searchStaffProfilesProvider(searchKeyword)),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      ),
      data: (staffProfiles) {
        // Filter by location if specified
        final filteredResults = staffProfiles.where((profile) {
          final matchesLocation = location == null ||
              (profile.address.isNotEmpty &&
                  profile.address.toLowerCase().contains(location!.toLowerCase()));
          return matchesLocation;
        }).toList();

        if (filteredResults.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'Không tìm thấy kết quả',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Thử tìm kiếm với từ khóa khác',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: filteredResults.length,
          itemBuilder: (context, index) {
            final profile = filteredResults[index];
            return SearchResultCard(profile: profile);
          },
        );
      },
    );
  }
}

