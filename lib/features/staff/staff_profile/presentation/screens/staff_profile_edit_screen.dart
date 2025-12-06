import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:project/features/auth/presentation/providers/auth_provider.dart';
import 'package:project/shared/widgets/app_gradient_background.dart';
import '../../data/models/staff_profile.dart';
import '../providers/staff_profile_provider.dart';

class StaffProfileEditScreen extends ConsumerStatefulWidget {
  final StaffProfileModel profile;

  const StaffProfileEditScreen({super.key, required this.profile});

  @override
  ConsumerState<StaffProfileEditScreen> createState() =>
      _StaffProfileEditScreenState();
}

class _StaffProfileEditScreenState
    extends ConsumerState<StaffProfileEditScreen> {
  late final TextEditingController occupationController;
  late final TextEditingController addressController;
  late final TextEditingController descriptionController;
  late final TextEditingController priceController;
  late final TextEditingController startDateController;
  late final TextEditingController skillsController;

  @override
  void initState() {
    super.initState();
    occupationController = TextEditingController(text: widget.profile.occupation);
    addressController = TextEditingController(text: widget.profile.address);
    descriptionController =
        TextEditingController(text: widget.profile.professionalDescription);
    priceController =
        TextEditingController(text: widget.profile.basicPricePerHour);
    startDateController = TextEditingController(text: widget.profile.startDate);
    skillsController =
        TextEditingController(text: widget.profile.skills.join(', '));
  }

  @override
  void dispose() {
    occupationController.dispose();
    addressController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    startDateController.dispose();
    skillsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final updateState = ref.watch(updateProfileProvider);

    // Listen for update success
    ref.listen<UpdateProfileState>(
      updateProfileProvider,
      (previous, next) {
        if (next.data != null && !next.isLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cập nhật thành công!')),
          );
          // Refresh profile
          final currentUser = ref.read(currentUserProvider);
          if (currentUser != null) {
            ref.read(fetchProfileProvider.notifier).loadProfile(currentUser.id);
          }
          Navigator.of(context).pop();
        }

        if (next.error != null && !next.isLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi: ${next.error}')),
          );
        }
      },
    );

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Chỉnh sửa hồ sơ'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                controller: occupationController,
                label: 'Nghề nghiệp',
                icon: Icons.work,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: addressController,
                label: 'Địa chỉ',
                icon: Icons.location_on,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: descriptionController,
                label: 'Mô tả chuyên môn',
                icon: Icons.description,
                maxLines: 4,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: priceController,
                label: 'Giá cơ bản (VD: 200k VND)',
                icon: Icons.attach_money,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: startDateController,
                label: 'Ngày bắt đầu (dd/MM/yyyy)',
                icon: Icons.calendar_today,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: skillsController,
                label: 'Kỹ năng (phân cách bằng dấu phẩy)',
                icon: Icons.settings,
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              const Text(
                '* Các trường Đánh giá và Đơn hàng hoàn thành chỉ được cập nhật bởi hệ thống',
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: updateState.isLoading ? null : _handleSave,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: updateState.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Lưu thay đổi'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  void _handleSave() {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không tìm thấy thông tin người dùng')),
      );
      return;
    }

    final request = UpdateStaffProfileRequest(
      occupation: occupationController.text,
      address: addressController.text,
      professionalDescription: descriptionController.text,
      basicPricePerHour: priceController.text,
      startDate: startDateController.text,
      skills: skillsController.text,
    );

    ref.read(updateProfileProvider.notifier).updateProfile(
          currentUser.id,
          request,
        );
  }
}



