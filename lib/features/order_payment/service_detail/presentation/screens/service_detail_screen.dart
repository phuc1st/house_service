import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:project/features/order_payment/order_payment_router.dart';
import 'package:project/shared/routing/app_router.dart';
import 'package:project/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:project/shared/widgets/app_gradient_background.dart';
import 'package:project/shared/widgets/app_header.dart';
import 'package:project/shared/widgets/app_primary_button.dart';
import 'package:project/features/staff/staff_profile/presentation/providers/staff_profile_provider.dart';
import '../widgets/profile_section.dart';
import '../widgets/content_card.dart';
import '../widgets/more_options_bottom_sheet.dart';

class ServiceDetailScreen extends ConsumerWidget {
  final String? staffId;
  
  const ServiceDetailScreen({super.key, this.staffId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (staffId == null) {
      return AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppHeader(
            title: 'Chi tiết dịch vụ',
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
            title: 'Chi tiết dịch vụ',
            backgroundColor: Colors.transparent,
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppHeader(
            title: 'Chi tiết dịch vụ',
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
        return _buildServiceDetailScreen(context, staffProfile);
      },
    );
  }

  Widget _buildServiceDetailScreen(BuildContext context, dynamic staffProfile) {
    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppHeader(
          title: 'Chi tiết dịch vụ',
          backgroundColor: Colors.transparent,
          trailing: IconButton(
            icon: const Icon(Icons.more_vert),
            color: Colors.black87,
            onPressed: () {
              _showMoreOptions(context);
            },
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Profile Section
              ProfileSection(staffProfile: staffProfile),
              // Content Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ContentCard(staffProfile: staffProfile),
              ),
              const SizedBox(height: 16),
              // Book Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: AppPrimaryButton(
                  label: 'Đặt lịch ngay',
                  onPressed: () {
                    context.push('${OrderPaymentRouter.bookingDetail}?staffId=$staffId');
                  },
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNavigationBar(
          currentIndex: 0,
        ),
      ),
    );
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const MoreOptionsBottomSheet(),
    );
  }
}

