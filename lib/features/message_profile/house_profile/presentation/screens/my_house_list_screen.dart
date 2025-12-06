import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../shared/widgets/app_header.dart';
import '../../data/models/house_profile_model.dart';
import '../providers/house_profile_provider.dart';
import '../../house_profile_screen.dart';
import '../../../../auth/presentation/providers/auth_provider.dart';

class MyHouseListScreen extends ConsumerWidget {
  const MyHouseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? '';

    if (userId.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hồ sơ nhà')),
        body: const Center(child: Text('Vui lòng đăng nhập')),
      );
    }

    final houseProfilesAsync = ref.watch(allHouseProfilesByUserIdProvider(userId));

    return Scaffold(
      body: Column(
        children: [
          const AppHeader(
            title: 'Hồ sơ nhà',
          ),
          Expanded(
            child: houseProfilesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Lỗi: ${error.toString()}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          ref.refresh(allHouseProfilesByUserIdProvider(userId)),
                      child: const Text('Thử lại'),
                    ),
                  ],
                ),
              ),
              data: (houses) {
                if (houses.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.home_outlined, size: 80, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text(
                          'Chưa có hồ sơ nhà nào',
                          style: TextStyle(fontSize: 16, color: Colors.grey),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: () => _navigateToAddHouse(context, ref),
                          icon: const Icon(Icons.add),
                          label: const Text('Thêm nhà mới'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4CAF50),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: houses.length,
                  itemBuilder: (context, index) {
                    final house = houses[index];
                    return _buildHouseCard(context, ref, house, userId);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddHouse(context, ref),
        backgroundColor: const Color(0xFF4CAF50),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHouseCard(BuildContext context, WidgetRef ref, HouseProfileModel house, String userId) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.home, color: Color(0xFF4CAF50), size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        house.houseType,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        house.address,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _navigateToEditHouse(context, ref, house),
                  icon: const Icon(Icons.edit, color: Color(0xFF4CAF50)),
                  tooltip: 'Chỉnh sửa',
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.square_foot, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  'Diện tích: ${house.area ?? "Chưa có"}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.meeting_room, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  'Số phòng: ${house.rooms.length}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
            if (house.specialNotes != null && house.specialNotes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.note, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      house.specialNotes!,
                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _navigateToAddHouse(BuildContext context, WidgetRef ref) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const HouseProfileScreen(),
      ),
    );

    if (result == true) {
      // Refresh list
      final currentUser = ref.read(currentUserProvider);
      final userId = currentUser?.id ?? '';
      if (userId.isNotEmpty) {
        ref.refresh(allHouseProfilesByUserIdProvider(userId));
      }
    }
  }

  void _navigateToEditHouse(BuildContext context, WidgetRef ref, HouseProfileModel house) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HouseProfileScreen(house: house),
      ),
    );

    if (result == true) {
      // Refresh list
      final currentUser = ref.read(currentUserProvider);
      final userId = currentUser?.id ?? '';
      if (userId.isNotEmpty) {
        ref.refresh(allHouseProfilesByUserIdProvider(userId));
      }
    }
  }
}


