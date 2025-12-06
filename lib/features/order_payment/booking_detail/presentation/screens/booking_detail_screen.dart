import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:project/features/order_payment/order_payment_router.dart';
import 'package:project/shared/routing/app_router.dart';
import 'package:project/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:project/shared/widgets/app_gradient_background.dart';
import 'package:project/shared/widgets/app_header.dart';
import 'package:project/shared/widgets/app_primary_button.dart';
import '../../data/models/booking_detail.dart';
import '../providers/booking_provider.dart';
import '../../../../staff/staff_profile/presentation/providers/staff_profile_provider.dart';
import '../../../../auth/presentation/providers/auth_provider.dart';
import '../../../../message_profile/house_profile/presentation/providers/house_profile_provider.dart';
import '../widgets/time_selection_section.dart';
import '../widgets/address_section.dart';
import '../widgets/notes_section.dart';
import '../widgets/price_summary_section.dart';

class BookingDetailScreen extends ConsumerStatefulWidget {
  final String? staffId;

  const BookingDetailScreen({
    super.key,
    this.staffId,
  });

  @override
  ConsumerState<BookingDetailScreen> createState() =>
      _BookingDetailScreenState();
}

class _BookingDetailScreenState extends ConsumerState<BookingDetailScreen> {
  DateTime _selectedDate = DateTime.now();
  String _startTime = '08:00';
  int _duration = 2;
  String _notes = '';
  String? _selectedHouseProfileId;

  @override
  void initState() {
    super.initState();
  }

  void _onDateChanged(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  void _onTimeChanged(String time) {
    setState(() {
      _startTime = time;
    });
  }

  void _onDurationChanged(int duration) {
    setState(() {
      _duration = duration;
    });
  }

  void _onNotesChanged(String notes) {
    setState(() {
      _notes = notes;
    });
  }

  // Convert 12h format to 24h format (e.g., "2:00 PM" -> "14:00")
  String _convertTo24HourFormat(String time12h) {
    try {
      // Parse input format like "2:00 PM"
      final timeParts = time12h.split(' ');
      if (timeParts.length != 2) return time12h; // Already in 24h format
      
      final timeComponents = timeParts[0].split(':');
      if (timeComponents.length != 2) return time12h;
      
      int hour = int.parse(timeComponents[0]);
      final minute = timeComponents[1];
      final period = timeParts[1].toUpperCase();
      
      // Convert to 24h
      if (period == 'PM' && hour != 12) {
        hour += 12;
      } else if (period == 'AM' && hour == 12) {
        hour = 0;
      }
      
      return '${hour.toString().padLeft(2, '0')}:$minute';
    } catch (e) {
      // If parsing fails, return original
      return time12h;
    }
  }

  Future<void> _onContinue(dynamic staffProfile, String address) async {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng đăng nhập')),
      );
      return;
    }

    final notifier = ref.read(createBookingProvider.notifier);
    final dateFormat = DateFormat('yyyy-MM-dd');

    await notifier.submit(
      customerId: currentUser.id,
      staffId: widget.staffId!,
      houseProfileId: _selectedHouseProfileId,
      serviceName: staffProfile.occupation ?? 'Dịch vụ',
      selectedDate: dateFormat.format(_selectedDate),
      startTime: _convertTo24HourFormat(_startTime), // Convert to 24h format
      duration: _duration,
      address: address,
      addressDetail: '',
      notes: _notes,
      servicePricePerHour: double.tryParse(
            staffProfile.basicPricePerHour?.replaceAll(',', '') ?? '0',
          ) ??
          0,
      serviceFeePercent: 10.0,
      quantity: 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.staffId == null) {
      return AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const AppHeader(
            title: 'Đặt hàng',
            backgroundColor: Colors.transparent,
          ),
          body: const Center(child: Text('Thiếu thông tin nhân viên')),
        ),
      );
    }

    final staffProfileAsync = ref.watch(staffProfileByIdProvider(widget.staffId!));
    final currentUser = ref.watch(currentUserProvider);
    final houseProfilesAsync = currentUser != null
        ? ref.watch(allHouseProfilesByUserIdProvider(currentUser.id))
        : null;

    // Listen to booking creation state
    ref.listen<CreateBookingState>(
      createBookingProvider,
      (previous, next) {
        if (next.data != null && !next.isLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Đặt lịch thành công!')),
          );
          context.push('${OrderPaymentRouter.orderConfirmation}?bookingId=${next.data!.id}');
        }

        if (next.error != null && !next.isLoading) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Lỗi: ${next.error}')),
          );
        }
      },
    );

    return staffProfileAsync.when(
      loading: () => AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const AppHeader(
            title: 'Đặt hàng',
            backgroundColor: Colors.transparent,
          ),
          body: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (error, stack) => AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const AppHeader(
            title: 'Đặt hàng',
            backgroundColor: Colors.transparent,
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Lỗi: ${error.toString()}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () =>
                      ref.refresh(staffProfileByIdProvider(widget.staffId!)),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (staffProfile) {
        final createBookingState = ref.watch(createBookingProvider);
        
        // Get default address and room from house profiles
        String defaultAddress = 'Chưa có địa chỉ';
        String? roomId;
        String roomName = 'Living Room';
        String roomImageUrl = '';
        
        if (houseProfilesAsync != null) {
          houseProfilesAsync.whenData((houses) {
            if (houses.isNotEmpty) {
              defaultAddress = houses.first.address;
              _selectedHouseProfileId = houses.first.id;
              
              // Get first room if available
              if (houses.first.rooms.isNotEmpty) {
                final firstRoom = houses.first.rooms.first;
                roomId = firstRoom.id;
                roomName = firstRoom.name;
                // roomImageUrl would come from room data if available
              }
            }
          });
        }

        // Calculate price per hour
        final pricePerHour = double.tryParse(
              staffProfile.basicPricePerHour?.replaceAll(',', '') ?? '0',
            ) ??
            0;
        final serviceFeePercent = 10.0;

        // Create temporary BookingDetail for widgets
        final tempBookingDetail = BookingDetail(
          roomId: roomId ?? 'temp',
          roomName: roomName,
          roomIcon: Icons.home,
          roomImageUrl: roomImageUrl,
          orderId: 'NEW',
          serviceName: staffProfile.occupation ?? 'Dịch vụ',
          serviceProviderAvatar: staffProfile.avatarUrl ?? '',
          selectedDate: _selectedDate,
          startTime: _startTime,
          duration: _duration,
          address: defaultAddress,
          addressDetail: '',
          notes: _notes,
          servicePricePerHour: pricePerHour,
          serviceFeePercent: serviceFeePercent,
          quantity: 1,
        );

        return AppGradientBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppHeader(
              title: 'Đặt hàng',
              backgroundColor: Colors.transparent,
              trailing: IconButton(
                icon: const Icon(Icons.more_vert),
                color: Colors.black87,
                onPressed: () {},
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  
                  // Service Info Card (Simple display)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.black.withOpacity(0.1),
                        width: 0.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.grey.shade300,
                          ),
                          child: ClipOval(
                            child: staffProfile.avatarUrl != null
                                ? Image.network(
                                    staffProfile.avatarUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Icon(
                                        Icons.person,
                                        size: 30,
                                        color: Colors.grey,
                                      );
                                    },
                                  )
                                : const Icon(
                                    Icons.person,
                                    size: 30,
                                    color: Colors.grey,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                staffProfile.occupation ?? 'Dịch vụ',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                  fontFamily: 'Quicksand',
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                staffProfile.name ?? '',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.black.withOpacity(0.5),
                                  fontFamily: 'Quicksand',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Time Selection using widget
                  TimeSelectionSection(
                    bookingDetail: tempBookingDetail,
                    onDateChanged: _onDateChanged,
                    onTimeChanged: _onTimeChanged,
                    onDurationChanged: _onDurationChanged,
                  ),
                  const SizedBox(height: 16),
                  
                  // Address using widget
                  AddressSection(
                    bookingDetail: tempBookingDetail,
                    onChangeAddress: () {
                      // TODO: Show address picker
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tính năng đổi địa chỉ đang phát triển')),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  // Notes using widget
                  NotesSection(
                    bookingDetail: tempBookingDetail,
                    onNotesChanged: _onNotesChanged,
                  ),
                  const SizedBox(height: 16),
                  
                  // Price Summary using widget
                  PriceSummarySection(
                    bookingDetail: tempBookingDetail,
                  ),
                  const SizedBox(height: 24),
                  
                  // Continue Button
                  AppPrimaryButton(
                    label: createBookingState.isLoading
                        ? 'Đang xử lý...'
                        : 'Tiếp tục đơn hàng',
                    onPressed: createBookingState.isLoading
                        ? null
                        : () => _onContinue(staffProfile, defaultAddress),
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
      },
    );
  }
}
