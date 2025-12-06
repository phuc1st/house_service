import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:project/features/auth/presentation/providers/auth_provider.dart';
import 'package:project/features/message_profile/house_profile/presentation/providers/house_profile_provider.dart';
import 'package:project/features/order_payment/booking_detail/presentation/providers/booking_provider.dart';
import 'package:project/shared/widgets/app_gradient_background.dart';
import 'package:project/shared/widgets/app_header.dart';
import 'package:project/shared/widgets/app_primary_button.dart';
import 'package:project/shared/widgets/staff_bottom_navigation_bar.dart';
import 'package:url_launcher/url_launcher.dart';

class StaffJobDetailScreen extends ConsumerStatefulWidget {
  final String? bookingId;

  const StaffJobDetailScreen({super.key, this.bookingId});

  @override
  ConsumerState<StaffJobDetailScreen> createState() => _StaffJobDetailScreenState();
}

class _StaffJobDetailScreenState extends ConsumerState<StaffJobDetailScreen> {
  final Map<String, bool> _checklist = {};

  @override
  Widget build(BuildContext context) {
    if (widget.bookingId == null) {
      return AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const AppHeader(
            title: 'Chi tiết công việc',
          ),
          body: const Center(
            child: Text('Không tìm thấy thông tin công việc'),
          ),
        ),
      );
    }

    final bookingAsync = ref.watch(bookingByIdProvider(widget.bookingId!));
    final updateStatusState = ref.watch(updateBookingStatusProvider);

    return bookingAsync.when(
      loading: () => AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const AppHeader(
            title: 'Chi tiết công việc',
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const AppHeader(
            title: 'Chi tiết công việc',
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
      data: (booking) => _buildContent(context, booking, updateStatusState),
    );
  }

  Widget _buildContent(BuildContext context, dynamic booking, UpdateBookingStatusState updateStatusState) {
    // Parse date and time
    final date = DateFormat('yyyy-MM-dd').parse(booking.selectedDate);
    final startTimeParts = booking.startTime.split(':');
    final startHour = int.parse(startTimeParts[0]);
    final endHour = startHour + booking.duration;
    final endTime = '${endHour.toString().padLeft(2, '0')}:${startTimeParts[1]}';
    
    // Format date text
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final jobDate = DateTime(date.year, date.month, date.day);
    
    String dateText;
    if (jobDate == today) {
      dateText = 'Hôm nay, ${DateFormat('dd MMM').format(date)}';
    } else if (jobDate == today.add(const Duration(days: 1))) {
      dateText = 'Ngày mai, ${DateFormat('dd MMM').format(date)}';
    } else {
      dateText = DateFormat('dd MMM yyyy').format(date);
    }
    
    // Fetch customer info
    final customerAsync = ref.watch(userByIdProvider(booking.customerId));
    
    // Fetch rooms if houseProfileId exists
    final roomsAsync = booking.houseProfileId != null && booking.houseProfileId!.isNotEmpty
        ? ref.watch(roomsByHouseProfileIdProvider(booking.houseProfileId!))
        : null;
    
    // Initialize checklist from rooms
    if (roomsAsync != null && roomsAsync.hasValue && roomsAsync.value != null) {
      final rooms = roomsAsync.value!;
      if (_checklist.isEmpty && rooms.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() {
            for (final room in rooms) {
              if (room.priorityNotes != null && room.priorityNotes!.isNotEmpty) {
                final task = '${room.name}: ${room.priorityNotes}';
                _checklist[task] = false;
              } else {
                _checklist[room.name] = false;
              }
            }
          });
        });
      }
    }
    
    // Check if job can be started (only CONFIRMED status)
    final canStartJob = booking.status == 'CONFIRMED';
    final isInProgress = booking.status == 'IN_PROGRESS';
    final isCompleted = booking.status == 'COMPLETED';

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const AppHeader(
          title: 'Chi tiết công việc',
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            children: [
              const SizedBox(height: 8),
              // Job Details Card
              _buildJobDetailsCard(booking, startHour, startTimeParts[1], endTime, dateText),
              const SizedBox(height: 16),
              // Customer & Address Card
              _buildCustomerAddressCard(context, booking, customerAsync),
              const SizedBox(height: 16),
              // Customer Notes Card
              _buildCustomerNotesCard(booking),
              const SizedBox(height: 16),
              // Checklist Card
              _buildChecklistCard(roomsAsync),
              const SizedBox(height: 16),
            ],
          ),
        ),
        bottomNavigationBar: const StaffBottomNavigationBar(
          currentIndex: 1,
        ),
        bottomSheet: canStartJob || isInProgress
            ? Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: AppPrimaryButton(
                    label: isInProgress ? 'Đang thực hiện...' : 'Bắt đầu công việc',
                    onPressed: updateStatusState.isLoading
                        ? null
                        : () {
                            _showStartJobModal(context, booking.id);
                          },
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildJobDetailsCard(dynamic booking, int startHour, String startMinute, String endTime, String dateText) {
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
          Text(
            booking.serviceName,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                '$startHour:$startMinute - $endTime ($dateText)',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Mã đơn: #${booking.id.substring(0, min(13, booking.id.length))}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  int min(int a, int b) => a < b ? a : b;

  Widget _buildCustomerAddressCard(BuildContext context, dynamic booking, AsyncValue<dynamic> customerAsync) {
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
            'Khách hàng & Địa chỉ',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          // Customer info
          customerAsync.when(
            loading: () => const Row(
              children: [
                CircularProgressIndicator(),
                SizedBox(width: 12),
                Text('Đang tải thông tin khách hàng...'),
              ],
            ),
            error: (error, stack) => const Text('Không tải được thông tin khách hàng'),
            data: (customer) => Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, size: 30, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        customer.phone ?? 'Không có số điện thoại',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Color(0xFFB23D0A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.phone, color: Colors.white, size: 20),
                  ),
                  onPressed: customer.phone != null
                      ? () {
                          _makePhoneCall(customer.phone!);
                        }
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            booking.address,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          if (booking.addressDetail != null && booking.addressDetail!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              booking.addressDetail!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              _openGoogleMaps(booking.address);
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.black87,
              side: BorderSide(color: Colors.grey[300]!),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.directions, size: 20),
            label: const Text(
              'Chỉ đường Google Map',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerNotesCard(dynamic booking) {
    if (booking.notes == null || booking.notes!.isEmpty) {
      return const SizedBox.shrink();
    }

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
            'Ghi chú từ khách hàng',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8E1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              booking.notes!,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistCard(AsyncValue<List<dynamic>>? roomsAsync) {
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
            'Checklist công việc',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          if (roomsAsync == null)
            const Text(
              'Không có thông tin phòng',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            )
          else
            roomsAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stack) => Text(
                'Lỗi tải checklist: ${error.toString()}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.red,
                ),
              ),
              data: (rooms) {
                if (rooms.isEmpty) {
                  return const Text(
                    'Không có checklist',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  );
                }
                
                if (_checklist.isEmpty) {
                  return const SizedBox.shrink();
                }
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _checklist.entries.map((entry) => _buildChecklistItem(
                        entry.key,
                        entry.value,
                        (value) {
                          setState(() {
                            _checklist[entry.key] = value;
                          });
                        },
                      )).toList(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(
    String task,
    bool isChecked,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: isChecked,
            onChanged: (value) => onChanged(value ?? false),
            activeColor: const Color(0xFFB23D0A),
          ),
          Expanded(
            child: Text(
              task,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black87,
                decoration: isChecked ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showStartJobModal(BuildContext context, String bookingId) {
    // Update booking status to IN_PROGRESS
    final updateNotifier = ref.read(updateBookingStatusProvider.notifier);
    
    updateNotifier.updateStatus(bookingId, 'IN_PROGRESS').then((_) {
      final updateState = ref.read(updateBookingStatusProvider);
      
      if (updateState.error != null) {
        // Show error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: ${updateState.error}')),
        );
        return;
      }
      
      // Show success modal
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Success Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: Color(0xFF4CAF50),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Title
                  const Text(
                    'Bắt đầu công việc thành công',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  // Message
                  const Text(
                    'Công việc đã được bắt đầu. Hãy hoàn thành các checklist để hoàn tất công việc.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Refresh booking data
                        ref.refresh(bookingByIdProvider(bookingId));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB23D0A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Xác nhận',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể thực hiện cuộc gọi')),
        );
      }
    }
  }

  Future<void> _openGoogleMaps(String address) async {
    final Uri googleMapsUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}',
    );
    if (await canLaunchUrl(googleMapsUri)) {
      await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể mở Google Maps')),
        );
      }
    }
  }
}
