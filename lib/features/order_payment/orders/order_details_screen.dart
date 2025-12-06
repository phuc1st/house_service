import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:project/features/cancel_change_wallet/cancel_order/presentation/widgets/cancel_order_modal.dart';
import 'package:project/features/cancel_change_wallet/reschedule/presentation/widgets/reschedule_calendar_modal.dart';
import 'package:project/features/cancel_change_wallet/reschedule/presentation/widgets/reschedule_time_modal.dart';
import 'package:project/features/order_payment/booking_detail/data/models/booking_model.dart';
import 'package:project/features/staff/staff_profile/presentation/providers/staff_profile_provider.dart';

import 'package:project/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:project/shared/widgets/app_gradient_background.dart';
import 'package:project/shared/widgets/app_header.dart';
import 'package:project/shared/widgets/app_primary_button.dart';
import '../booking_detail/presentation/providers/booking_provider.dart';

class OrderDetailsScreen extends ConsumerStatefulWidget {
  final String? bookingId;

  const OrderDetailsScreen({super.key, this.bookingId});

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    if (widget.bookingId == null) {
      return AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const AppHeader(
            title: 'Chi tiết đơn hàng',
            backgroundColor: Colors.transparent,
          ),
          body: const Center(child: Text('Không tìm thấy thông tin đơn hàng')),
        ),
      );
    }

    final bookingAsync = ref.watch(bookingByIdProvider(widget.bookingId!));

    return bookingAsync.when(
      loading: () => AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const AppHeader(
            title: 'Chi tiết đơn hàng',
            backgroundColor: Colors.transparent,
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppHeader(
            title: 'Chi tiết đơn hàng',
            backgroundColor: Colors.transparent,
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              color: Colors.black87,
              onPressed: () {},
            ),
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lỗi: ${error.toString()}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.refresh(bookingByIdProvider(widget.bookingId!)),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      ),
          data: (BookingModel booking) {
        // Fetch staff profile to get avatar and name
        final staffProfileAsync = ref.watch(staffProfileByIdProvider(booking.staffId));
        
        return staffProfileAsync.when(
          loading: () => AppGradientBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: const AppHeader(
                title: 'Chi tiết đơn hàng',
                backgroundColor: Colors.transparent,
              ),
              body: const Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (error, stack) => _buildContent(context, booking, null),
          data: (staffProfile) => _buildContent(context, booking, staffProfile),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, BookingModel booking, dynamic staffProfile) {
    final formatter = NumberFormat('#,###', 'vi');
    final date = DateFormat('yyyy-MM-dd').parse(booking.selectedDate);
    final dateStr = DateFormat('E, dd MMM').format(date);
    
    // Calculate end time
    final startTimeParts = booking.startTime.split(':');
    final startHour = int.parse(startTimeParts[0]);
    final endHour = startHour + booking.duration;
    final endTime = '${endHour.toString().padLeft(2, '0')}:${startTimeParts[1]}';
    
    // Get status display
    String statusText = 'Đã lên lịch';
    Color statusColor = const Color(0xFF34A853);
    
    switch (booking.status) {
      case 'PENDING':
        statusText = 'Chờ xác nhận';
        statusColor = Colors.orange;
        break;
      case 'CONFIRMED':
        statusText = 'Đã lên lịch';
        statusColor = const Color(0xFF34A853);
        break;
      case 'IN_PROGRESS':
        statusText = 'Đang thực hiện';
        statusColor = Colors.blue;
        break;
      case 'COMPLETED':
        statusText = 'Đã hoàn thành';
        statusColor = Colors.green;
        break;
      case 'CANCELLED':
        statusText = 'Đã hủy';
        statusColor = Colors.red;
        break;
    }
    
    final discount = 20000.0;
    final finalTotal = booking.totalPrice - discount;

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppHeader(
          title: 'Chi tiết đơn hàng',
          backgroundColor: Colors.transparent,
          trailing: IconButton(
            icon: const Icon(Icons.more_vert),
            color: Colors.black87,
            onPressed: () {},
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              // Service Information Card
              _buildServiceCard(booking, staffProfile),
              const SizedBox(height: 16),
              // Appointment Details Card
              _buildAppointmentCard(booking, dateStr, endTime, statusText, statusColor),
              const SizedBox(height: 16),
              // Payment Summary Card
              _buildPaymentSummaryCard(booking, formatter, discount, finalTotal),
              const SizedBox(height: 16),
              // Action Buttons
              _buildActionButtons(context, booking),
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

  Widget _buildServiceCard(dynamic booking, dynamic staffProfile) {
    final staffAvatar = staffProfile?.avatarUrl ?? '';
    final staffName = staffProfile?.name ?? 'Nhân viên';
    
    return Container(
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
          Row(
            children: [
              // Avatar
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  shape: BoxShape.circle,
                ),
                child: ClipOval(
                  child: staffAvatar.isNotEmpty
                      ? Image.network(
                          staffAvatar,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.person, size: 30, color: Colors.grey);
                          },
                        )
                      : const Icon(Icons.person, size: 30, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.serviceName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mã đơn: #${booking.id.substring(0, min(13, booking.id.length))}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Nested provider card
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: staffAvatar.isNotEmpty
                        ? Image.network(
                            staffAvatar,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.person, size: 20, color: Colors.grey);
                            },
                          )
                        : const Icon(Icons.person, size: 20, color: Colors.grey),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        staffName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        '5.0/5 (400 việc)',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int min(int a, int b) => a < b ? a : b;

  Widget _buildAppointmentCard(dynamic booking, String dateStr, String endTime, String statusText, Color statusColor) {
    return Container(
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
          const Text(
            'Chi tiết lịch hẹn',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(Icons.calendar_today, 'Ngày', dateStr),
          const SizedBox(height: 12),
          _buildDetailRow(Icons.access_time, 'Thời gian', '${booking.startTime} - $endTime (${booking.duration} giờ)'),
          const SizedBox(height: 12),
          _buildDetailRow(Icons.location_on, 'Địa điểm', booking.address),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.grey, size: 20),
              const SizedBox(width: 12),
              const Text(
                'Trạng thái',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey, size: 20),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black54,
          ),
        ),
        const Spacer(),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            textAlign: TextAlign.right,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSummaryCard(BookingModel booking, NumberFormat formatter, double discount, double finalTotal) {
    return Container(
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
          const Text(
            'Tóm tắt thanh toán',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          _buildPaymentRow('Chi phí dịch vụ (${booking.duration} giờ)', '${formatter.format(booking.totalServicePrice)} VNĐ'),
          const SizedBox(height: 12),
          _buildPaymentRow('Phí dịch vụ', '${formatter.format(booking.serviceFee)} VNĐ'),
          const SizedBox(height: 12),
          _buildPaymentRow(
            'Giảm giá',
            '-${formatter.format(discount)} VNĐ',
            valueColor: const Color(0xFF34A853),
          ),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tổng cộng',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                '${formatter.format(finalTotal)} VNĐ',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Đã thanh toán qua Visa ****4921',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, dynamic booking) {
    // Only show action buttons if booking is not completed or cancelled
    final showActions = booking.status != 'COMPLETED' && booking.status != 'CANCELLED';
    
    if (!showActions) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        AppPrimaryButton(
          label: 'Hủy đơn hàng',
          onPressed: () {
            _showCancelOrderModal(context, booking);
          },
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () {
            _showRescheduleModal(context, booking);
          },
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            side: const BorderSide(color: Color(0xFFB23D0A)),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const SizedBox(
            width: double.infinity,
            child: Text(
              'Thay đổi lịch hẹn',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black54,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    );
  }

  void _showCancelOrderModal(BuildContext context, BookingModel booking) {
    final updateStatusNotifier = ref.read(updateBookingStatusProvider.notifier);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CancelOrderModal(
          onConfirm: (String reason, String? otherReason) async {
            // Update booking status to CANCELLED
            await updateStatusNotifier.updateStatus(booking.id, 'CANCELLED');
            
            final updateState = ref.read(updateBookingStatusProvider);
            
            if (updateState.error != null) {
              // Show error if update failed
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Lỗi hủy đơn hàng: ${updateState.error}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
              return;
            }
            
            // Refresh booking data
            ref.refresh(bookingByIdProvider(booking.id));
            
            // Note: CancelOrderModal will automatically show success modal
            // and close itself after onConfirm is called
          },
        );
      },
    );
    
    // Listen to update status state changes
    ref.listen<UpdateBookingStatusState>(
      updateBookingStatusProvider,
      (previous, next) {
        if (next.error != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi hủy đơn hàng: ${next.error}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  void _showRescheduleModal(BuildContext context, dynamic booking) {
    final currentDate = DateFormat('yyyy-MM-dd').parse(booking.selectedDate);
    final startTimeParts = booking.startTime.split(':');
    final startHour = int.parse(startTimeParts[0]);
    final startMinute = int.parse(startTimeParts[1]);
    final initialStartTime = TimeOfDay(hour: startHour, minute: startMinute);
    final initialDuration = booking.duration;
    
    final updateBookingNotifier = ref.read(updateBookingProvider.notifier);
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return RescheduleCalendarModal(
          initialDate: currentDate,
          bookingId: booking.id,
          currentStartTime: booking.startTime, // Format: HH:mm
          currentDuration: booking.duration, // in hours
          onDateSelected: (DateTime selectedDate) {
            // Fallback: Show time modal after date selection if user wants to change time too
            Navigator.of(dialogContext).pop(); // Close calendar modal first
            _showRescheduleTimeModal(
              context,
              booking,
              selectedDate,
              initialStartTime,
              initialDuration,
              updateBookingNotifier,
            );
          },
          onBookingUpdated: () {
            // Refresh booking data after successful update
            ref.refresh(bookingByIdProvider(booking.id));
          },
        );
      },
    );
    
    // Listen to update booking state changes
    ref.listen<UpdateBookingState>(
      updateBookingProvider,
      (previous, next) {
        if (next.error != null && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Lỗi thay đổi lịch hẹn: ${next.error}'),
              backgroundColor: Colors.red,
            ),
          );
        } else if (next.data != null && !next.isLoading && mounted) {
          // Success - refresh booking data
          ref.refresh(bookingByIdProvider(booking.id));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Thay đổi lịch hẹn thành công!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      },
    );
  }

  void _showRescheduleTimeModal(
    BuildContext context,
    dynamic booking,
    DateTime selectedDate,
    TimeOfDay initialStartTime,
    int initialDuration,
    UpdateBookingNotifier updateNotifier,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return RescheduleTimeModal(
          initialStartTime: initialStartTime,
          initialDuration: initialDuration,
          selectedDate: selectedDate,
          onTimeConfirmed: (TimeOfDay startTime, int duration) async {
            // Convert time to 24-hour format (HH:mm)
            final startTime24 = '${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}';
            
            // Format date to yyyy-MM-dd
            final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
            
            // Update booking
            await updateNotifier.updateBooking(
              bookingId: booking.id,
              selectedDate: formattedDate,
              startTime: startTime24,
              duration: duration,
            );
            
            // Close modal
            Navigator.of(context).pop(); // Close time modal
          },
        );
      },
    );
  }
}
