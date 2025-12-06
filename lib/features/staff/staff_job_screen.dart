import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:project/features/auth/presentation/providers/auth_provider.dart';
import 'package:project/features/order_payment/booking_detail/presentation/providers/booking_provider.dart';
import 'package:project/features/staff/staff_router.dart';
import 'package:project/shared/widgets/app_gradient_background.dart';
import 'package:project/shared/widgets/app_header.dart';
import 'package:project/shared/widgets/app_primary_button.dart';
import 'package:project/shared/widgets/staff_bottom_navigation_bar.dart';

class StaffJobScreen extends ConsumerStatefulWidget {
  const StaffJobScreen({super.key});

  @override
  ConsumerState<StaffJobScreen> createState() => _StaffJobScreenState();
}

class _StaffJobScreenState extends ConsumerState<StaffJobScreen> {
  int _selectedTabIndex = 0; // 0: Sắp tới (CONFIRMED), 1: Lịch sử (COMPLETED)

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    
    if (currentUser == null) {
      return AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const AppHeader(
            title: 'Việc làm của tôi',
          ),
          body: const Center(
            child: Text('Vui lòng đăng nhập để xem công việc'),
          ),
        ),
      );
    }

    // Determine status based on selected tab
    final status = _selectedTabIndex == 0 ? 'CONFIRMED' : 'COMPLETED';
    final bookingsAsync = ref.watch(bookingsByStaffIdAndStatusProvider(
      BookingStatusParams(staffId: currentUser.id, status: status),
    ));

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const AppHeader(
          title: 'Việc làm của tôi',
        ),
        body: Column(
          children: [
            // Tabs
            _buildTabs(),
            // Job list
            Expanded(
              child: bookingsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Lỗi: ${error.toString()}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.refresh(bookingsByStaffIdAndStatusProvider(
                          BookingStatusParams(staffId: currentUser.id, status: status),
                        )),
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
                data: (bookings) {
                  if (bookings.isEmpty) {
                    return Center(
                      child: Text(
                        _selectedTabIndex == 0 
                            ? 'Không có công việc sắp tới' 
                            : 'Không có lịch sử công việc',
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookings.length,
                    itemBuilder: (context, index) {
                      return _buildJobCard(context, ref, bookings[index]);
                    },
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: const StaffBottomNavigationBar(
          currentIndex: 1,
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final currentUser = ref.watch(currentUserProvider);
    if (currentUser == null) return const SizedBox.shrink();
    
    // Get counts for both tabs
    final upcomingAsync = ref.watch(bookingsByStaffIdAndStatusProvider(
      BookingStatusParams(staffId: currentUser.id, status: 'CONFIRMED'),
    ));
    final historyAsync = ref.watch(bookingsByStaffIdAndStatusProvider(
      BookingStatusParams(staffId: currentUser.id, status: 'COMPLETED'),
    ));
    
    final upcomingCount = upcomingAsync.value?.length ?? 0;
    final historyCount = historyAsync.value?.length ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTabIndex = 0;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _selectedTabIndex == 0
                          ? const Color(0xFFB23D0A)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  'Sắp tới ($upcomingCount)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _selectedTabIndex == 0
                        ? const Color(0xFFB23D0A)
                        : Colors.black87,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTabIndex = 1;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _selectedTabIndex == 1
                          ? const Color(0xFFB23D0A)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  'Lịch sử ($historyCount)',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _selectedTabIndex == 1
                        ? const Color(0xFFB23D0A)
                        : Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(BuildContext context, WidgetRef ref, dynamic booking) {
    final formatter = NumberFormat('#,###', 'vi');
    
    // Parse date and time
    final date = DateFormat('yyyy-MM-dd').parse(booking.selectedDate);
    final startTimeParts = booking.startTime.split(':');
    final startHour = int.parse(startTimeParts[0]);
    final endHour = startHour + booking.duration;
    final endTime = '${endHour.toString().padLeft(2, '0')}:${startTimeParts[1]}';
    
    // Format date label
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final jobDate = DateTime(date.year, date.month, date.day);
    
    String label;
    Color labelColor;
    
    if (jobDate == today) {
      label = 'Hôm nay';
      labelColor = const Color(0xFFFFE0B2);
    } else if (jobDate == today.add(const Duration(days: 1))) {
      label = 'Ngày mai';
      labelColor = Colors.grey[300]!;
    } else if (jobDate.isBefore(today)) {
      label = DateFormat('dd/MM/yyyy').format(date);
      labelColor = Colors.grey[300]!;
    } else {
      label = DateFormat('dd/MM/yyyy').format(date);
      labelColor = Colors.grey[300]!;
    }
    
    // Format time text
    String timeText;
    if (jobDate == today) {
      timeText = '$startHour:${startTimeParts[1]} - $endTime (Hôm nay)';
    } else if (jobDate == today.add(const Duration(days: 1))) {
      timeText = '$startHour:${startTimeParts[1]} - $endTime (Ngày mai)';
    } else {
      timeText = '$startHour:${startTimeParts[1]} - $endTime (${DateFormat('dd/MM/yyyy').format(date)})';
    }
    
    // Fetch customer info
    final customerAsync = ref.watch(userByIdProvider(booking.customerId));
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          // Label and price
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: labelColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ),
              Text(
                '${formatter.format(booking.totalPrice)} Đ',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFB23D0A),
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          // Title
          Text(
            booking.serviceName,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          // Job details
          _buildJobDetailRow(Icons.access_time, 'Thời gian', timeText),
          const SizedBox(height: 8),
          _buildJobDetailRow(Icons.location_on, 'Địa điểm', booking.address),
          const SizedBox(height: 8),
          customerAsync.when(
            loading: () => _buildJobDetailRow(Icons.person, 'Khách hàng', 'Đang tải...'),
            error: (error, stack) => _buildJobDetailRow(Icons.person, 'Khách hàng', 'Không tìm thấy'),
            data: (customer) => _buildJobDetailRow(Icons.person, 'Khách hàng', customer.name),
          ),
          const SizedBox(height: 16),
          // View details button
          AppPrimaryButton(
            label: 'Xem chi tiết',
            onPressed: () {
              context.go('${StaffRouter.jobDetail}?bookingId=${booking.id}');
            },
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildJobDetailRow(IconData icon, String title, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
