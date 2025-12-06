import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/app_bottom_navigation_bar.dart';
import '../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../features/order_payment/booking_detail/presentation/providers/booking_provider.dart';
import '../../../features/staff/staff_profile/presentation/providers/staff_profile_provider.dart';
import '../../../features/order_payment/order_payment_router.dart';
import '../models/activity_model.dart';
import '../widgets/activity_card.dart';
import '../widgets/in_progress_activity_card.dart';
import '../widgets/completed_activity_card.dart';
import 'rating_screen.dart';

// MAIN ACTIVITY SCREEN
class WaitingActivityScreen extends ConsumerStatefulWidget {
  const WaitingActivityScreen({super.key});

  @override
  ConsumerState<WaitingActivityScreen> createState() => _WaitingActivityScreenState();
}

class _WaitingActivityScreenState extends ConsumerState<WaitingActivityScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 1; // Select "Activity" tab in Bottom Nav Bar
  late TabController _tabController;
  final List<String> _tabs = [
    'Đang chờ',
    'Đang làm',
    'Hoàn thành',
    'Đã hủy'
  ];

  @override
  void initState() {
    super.initState();
    // Initialize TabController with 4 tabs, starting at "Canceled" (index 3)
    _tabController = TabController(length: _tabs.length, vsync: this, initialIndex: 3);

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Function to navigate to the Rating Screen
  void _navigateToRatingScreen(CompletedActivityModel activity) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RatingScreen(activity: activity),
      ),
    ).then((_) {
      // Refresh bookings after rating
      final currentUser = ref.read(currentUserProvider);
      if (currentUser != null) {
        ref.refresh(bookingsByCustomerIdProvider(currentUser.id));
      }
    });
  }

  // Helper to format date
  String _formatDate(String dateStr) {
    try {
      final date = DateFormat('yyyy-MM-dd').parse(dateStr);
      final weekdays = ['Chủ nhật', 'Thứ Hai', 'Thứ Ba', 'Thứ Tư', 'Thứ Năm', 'Thứ Sáu', 'Thứ Bảy'];
      final weekday = weekdays[date.weekday % 7];
      return '$weekday, ${DateFormat('dd MMM yyyy').format(date)}';
    } catch (e) {
      return dateStr;
    }
  }

  // Helper to format time range
  String _formatTimeRange(String startTime, int duration) {
    final startParts = startTime.split(':');
    final startHour = int.parse(startParts[0]);
    final endHour = startHour + duration;
    final endTime = '${endHour.toString().padLeft(2, '0')}:${startParts[1]}';
    return '$startTime - $endTime ($duration giờ)';
  }

  // Helper to get status display
  String _getStatusText(String status) {
    switch (status) {
      case 'PENDING':
        return 'Chờ xác nhận';
      case 'CONFIRMED':
        return 'Đã lên lịch';
      case 'IN_PROGRESS':
        return 'Đang thực hiện';
      case 'COMPLETED':
        return 'Đã hoàn thành';
      case 'CANCELLED':
        return 'Đã hủy';
      default:
        return status;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'PENDING':
      case 'CONFIRMED':
        return const Color(0xFFE6FFE9);
      case 'IN_PROGRESS':
        return const Color(0xFFFFF0E6);
      case 'COMPLETED':
        return const Color(0xFFE6FFE9);
      case 'CANCELLED':
        return const Color(0xFFFFECE6);
      default:
        return Colors.grey[200]!;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status) {
      case 'PENDING':
      case 'CONFIRMED':
        return const Color(0xFF28A745);
      case 'IN_PROGRESS':
        return const Color(0xFFD97200);
      case 'COMPLETED':
        return const Color(0xFF28A745);
      case 'CANCELLED':
        return const Color(0xFFE55D30);
      default:
        return Colors.black87;
    }
  }

  // Convert BookingModel to ActivityModel
  ActivityModel _bookingToActivityModel(dynamic booking) {
    return ActivityModel(
      orderCode: '#${booking.id.substring(0, min(13, booking.id.length))}',
      date: _formatDate(booking.selectedDate),
      time: _formatTimeRange(booking.startTime, booking.duration),
      location: booking.address,
      status: _getStatusText(booking.status),
      statusColor: _getStatusColor(booking.status),
      statusTextColor: _getStatusTextColor(booking.status),
    );
  }

  int min(int a, int b) => a < b ? a : b;

  // Widget to display the Waiting activities list
  Widget _buildWaitingList(List<dynamic> bookings) {
    if (bookings.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Không có đơn hàng đang chờ',
            style: TextStyle(color: Colors.black54),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final activity = _bookingToActivityModel(bookings[index]);
        return ActivityCard(activity: activity, showFullDetails: true);
      },
    );
  }

  // Widget to display the In Progress activities list
  Widget _buildInProgressList(List<dynamic> bookings) {
    if (bookings.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Không có đơn hàng đang thực hiện',
            style: TextStyle(color: Colors.black54),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        final staffProfileAsync = ref.watch(staffProfileByIdProvider(booking.staffId));
        
        return staffProfileAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stack) => ActivityCard(
            activity: _bookingToActivityModel(booking),
            showFullDetails: true,
          ),
          data: (staffProfile) {
            final inProgressActivity = InProgressActivityModel(
              orderCode: '#${booking.id.substring(0, min(13, booking.id.length))}',
              staffName: staffProfile?.name ?? 'Nhân viên',
              staffRating: '5.0/5', // TODO: Get from staff profile if available
              staffJobs: 400, // TODO: Get from staff profile if available
              staffAvatarUrl: staffProfile?.avatarUrl ?? '',
              date: _formatDate(booking.selectedDate),
              time: _formatTimeRange(booking.startTime, booking.duration),
              location: booking.address,
              currentStatus: 'Đang di chuyển', // TODO: Get from booking if available
              statusColor: const Color(0xFFFFF0E6),
              statusTextColor: const Color(0xFFD97200),
            );
            return InProgressActivityCard(activity: inProgressActivity);
          },
        );
      },
    );
  }

  // Widget to display the Completed activities list
  Widget _buildCompletedList(List<dynamic> bookings) {
    if (bookings.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Không có đơn hàng đã hoàn thành',
            style: TextStyle(color: Colors.black54),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final booking = bookings[index];
        final staffProfileAsync = ref.watch(staffProfileByIdProvider(booking.staffId));
        
        return staffProfileAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stack) => ActivityCard(
            activity: _bookingToActivityModel(booking),
            showFullDetails: true,
          ),
          data: (staffProfile) {
            final completedActivity = CompletedActivityModel(
              orderCode: '#${booking.id.substring(0, min(13, booking.id.length))}',
              staffName: staffProfile?.name ?? 'Nhân viên',
              staffAvatarUrl: staffProfile?.avatarUrl ?? '',
              date: _formatDate(booking.selectedDate),
              time: _formatTimeRange(booking.startTime, booking.duration),
              location: booking.address,
              status: _getStatusText(booking.status),
              statusColor: const Color(0xFFE6FFE9),
              hasRated: false, // TODO: Check if booking has rating
            );
            return CompletedActivityCard(
              activity: completedActivity,
              onRatePressed: () => _navigateToRatingScreen(completedActivity),
            );
          },
        );
      },
    );
  }

  // Widget to display the Canceled activities list
  Widget _buildCanceledList(List<dynamic> bookings) {
    if (bookings.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: Text(
            'Không có đơn hàng đã hủy',
            style: TextStyle(color: Colors.black54),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final activity = _bookingToActivityModel(bookings[index]);
        return CanceledActivityCard(activity: activity);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);

    if (currentUser == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFFFF7F0),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Padding(
            padding: EdgeInsets.only(left: 0.0),
            child: Text('Hoạt động', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: const Center(
          child: Text('Vui lòng đăng nhập để xem hoạt động'),
        ),
        bottomNavigationBar: const AppBottomNavigationBar(
          currentIndex: 1,
        ),
      );
    }

    final bookingsAsync = ref.watch(bookingsByCustomerIdProvider(currentUser.id));

    return bookingsAsync.when(
      loading: () => Scaffold(
        backgroundColor: const Color(0xFFFFF7F0),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Padding(
            padding: EdgeInsets.only(left: 0.0),
            child: Text('Hoạt động', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: const Center(child: CircularProgressIndicator()),
        bottomNavigationBar: const AppBottomNavigationBar(
          currentIndex: 1,
        ),
      ),
      error: (error, stack) => Scaffold(
        backgroundColor: const Color(0xFFFFF7F0),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Padding(
            padding: EdgeInsets.only(left: 0.0),
            child: Text('Hoạt động', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Lỗi: ${error.toString()}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(bookingsByCustomerIdProvider(currentUser.id)),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppBottomNavigationBar(
          currentIndex: 1,
        ),
      ),
      data: (bookings) {
        // Filter bookings by status
        final waitingBookings = bookings.where((b) => 
          b.status == 'PENDING' || b.status == 'CONFIRMED'
        ).toList();
        
        final inProgressBookings = bookings.where((b) => 
          b.status == 'IN_PROGRESS'
        ).toList();
        
        final completedBookings = bookings.where((b) => 
          b.status == 'COMPLETED'
        ).toList();
        
        final canceledBookings = bookings.where((b) => 
          b.status == 'CANCELLED'
        ).toList();

        return Scaffold(
          backgroundColor: const Color(0xFFFFF7F0), // Light cream background
          // AppBar
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: const Padding(
              padding: EdgeInsets.only(left: 0.0),
              child: Text('Hoạt động', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.black87, size: 20),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(OrderPaymentRouter.home);
                }
              },
            ),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: Icon(Icons.more_vert, color: Colors.black87),
              ),
            ],
            backgroundColor: Colors.white,
            elevation: 0,
            // Custom TabBar
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(50.0),
              child: Container(
                color: Colors.white,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    indicatorPadding: EdgeInsets.zero,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4.0),
                    indicatorColor: Colors.transparent,
                    indicator: const BoxDecoration(
                      color: Colors.transparent,
                    ),
                    tabs: _tabs.map((name) {
                      // Custom TabBar button
                      final isSelected = _tabController.index == _tabs.indexOf(name);
                      return Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFD97200) // Dark Orange when selected
                                : Colors.grey[200], // Light gray when not selected
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            name,
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),

          // Body containing the TabBarView content
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildWaitingList(waitingBookings),
              _buildInProgressList(inProgressBookings),
              _buildCompletedList(completedBookings),
              _buildCanceledList(canceledBookings),
            ],
          ),

          // Bottom Navigation Bar
          bottomNavigationBar: const AppBottomNavigationBar(
            currentIndex: 1,
          ),
        );
      },
    );
  }
}
