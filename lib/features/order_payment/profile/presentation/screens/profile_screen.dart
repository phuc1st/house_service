import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:project/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:project/shared/widgets/app_gradient_background.dart';
import 'package:project/shared/widgets/app_header.dart';
import 'package:project/shared/widgets/app_primary_button.dart';
import 'package:project/features/staff/staff_profile/presentation/providers/staff_profile_provider.dart';
import '../widgets/profile_card.dart';
import '../widgets/general_info_card.dart';
import '../widgets/introduction_card.dart';

class ProfileScreen extends ConsumerWidget {
  final String? staffId;
  
  const ProfileScreen({super.key, this.staffId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (staffId == null) {
      return AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppHeader(
            title: 'Hồ sơ',
            backgroundColor: Colors.transparent,
          ),
          body: const Center(
            child: Text('Thiếu thông tin nhân viên'),
          ),
        ),
      );
    }

    final staffProfileAsync = ref.watch(staffProfileByIdProvider(staffId!));

    return staffProfileAsync.when(
      loading: () => AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppHeader(
            title: 'Hồ sơ',
            backgroundColor: Colors.transparent,
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppHeader(
            title: 'Hồ sơ',
            backgroundColor: Colors.transparent,
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lỗi: ${error.toString()}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.refresh(staffProfileByIdProvider(staffId!)),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (staffProfile) {
        return _buildProfileScreen(context, staffProfile);
      },
    );
  }

  Widget _buildProfileScreen(BuildContext context, dynamic staffProfile) {
    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppHeader(
          title: 'Hồ sơ',
          backgroundColor: Colors.transparent,
          trailing: IconButton(
            icon: const Icon(Icons.more_vert),
            color: Colors.black87,
            onPressed: () {
              // Handle more options
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 24),
              // Profile Card
              ProfileCard(staffProfile: staffProfile),
              const SizedBox(height: 16),
              // General Info Card
              GeneralInfoCard(staffProfile: staffProfile),
              const SizedBox(height: 16),
              // Introduction Card
              IntroductionCard(staffProfile: staffProfile),
              const SizedBox(height: 24),
              // Book Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: AppPrimaryButton(
                  label: 'Đặt lịch ngay',
                  onPressed: () {
                    // Navigate to booking screen
                    context.push('/booking');
                  },
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNavigationBar(
          currentIndex: 0,
        ),
      ),
    );
  }
}


