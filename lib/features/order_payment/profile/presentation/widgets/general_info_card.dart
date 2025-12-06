import 'package:flutter/material.dart';

class GeneralInfoCard extends StatelessWidget {
  const GeneralInfoCard({
    super.key,
    required this.staffProfile,
  });

  final dynamic staffProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Thông tin chung',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          // Experience
          if (staffProfile.startDate.isNotEmpty)
            _buildInfoRow(
              icon: Icons.work_outline,
              text: _calculateExperience(staffProfile.startDate),
            ),
          if (staffProfile.startDate.isNotEmpty) const SizedBox(height: 12),
          // Verified
          _buildInfoRow(
            icon: Icons.verified,
            text: 'Đã xác minh',
          ),
          const SizedBox(height: 12),
          // Service area
          if (staffProfile.address.isNotEmpty)
            _buildInfoRow(
              icon: Icons.location_on,
              text: 'Khu vực : ${staffProfile.address}',
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF4CAF50),
          ),
          child: const Icon(
            Icons.check,
            size: 16,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.normal,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  String _calculateExperience(String startDate) {
    try {
      final start = DateTime.parse(startDate);
      final now = DateTime.now();
      final years = now.year - start.year;
      if (years > 0) {
        return '$years năm kinh nghiệm';
      }
      final months = now.month - start.month + (12 * (now.year - start.year));
      if (months > 0) {
        return '$months tháng kinh nghiệm';
      }
      return 'Mới bắt đầu';
    } catch (e) {
      return 'Kinh nghiệm chưa rõ';
    }
  }
}

