import 'package:flutter/material.dart';
import 'included_service_item.dart';

class ContentCard extends StatelessWidget {
  const ContentCard({
    super.key,
    required this.staffProfile,
  });

  final dynamic staffProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          // Service Description Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mô tả dịch vụ',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                    letterSpacing: -0.36,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  staffProfile.professionalDescription.isNotEmpty
                      ? staffProfile.professionalDescription
                      : 'Chưa có mô tả dịch vụ',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    color: staffProfile.professionalDescription.isNotEmpty
                        ? Colors.black87
                        : Colors.grey.shade500,
                    height: 1.36,
                    fontStyle: staffProfile.professionalDescription.isEmpty
                        ? FontStyle.italic
                        : FontStyle.normal,
                    letterSpacing: -0.07,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          // Included Services Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 44),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bao gồm',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: -0.07,
                  ),
                ),
                const SizedBox(height: 16),
                if (staffProfile.skills.isNotEmpty)
                  ...staffProfile.skills.map((skill) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: IncludedServiceItem(serviceName: skill),
                      ))
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Chưa có kỹ năng nào',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

