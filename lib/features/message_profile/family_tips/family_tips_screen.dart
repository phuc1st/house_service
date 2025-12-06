import 'package:flutter/material.dart';

import 'package:project/shared/widgets/app_bottom_navigation_bar.dart';
import 'package:project/shared/widgets/app_gradient_background.dart';
import 'package:project/shared/widgets/app_header.dart';

import 'family_tip_detail_screen.dart';
import 'models/family_tip.dart';

class FamilyTipsScreen extends StatefulWidget {
  const FamilyTipsScreen({super.key});

  @override
  State<FamilyTipsScreen> createState() => _FamilyTipsScreenState();
}

class _FamilyTipsScreenState extends State<FamilyTipsScreen> {
  int _selectedCategoryIndex = 0;
  final List<String> _categories = [
    'Dành cho bạn',
    'Mẹo dọn dẹp',
    'Sắp xếp',
    'Sửa chữa',
  ];

  final List<FamilyTip> _tips = const [
    FamilyTip(
      heroTitle: 'Clean Sofa',
      category: 'Mẹo Dọn Dẹp',
      title: '5 cách làm sạch vết ố trên sofa vải hiệu quả tại nhà',
      summary:
          'Chiếc sofa yêu quý của bạn bỗng nhiên xuất hiện những vết ố “khó ưa”? Đừng lo lắng, trước khi gọi thợ chuyên nghiệp, bạn có thể thử những cách đơn giản sau đây với nguyên liệu có sẵn trong bếp.',
      readTime: '5 phút đọc',
      date: '25 Th10, 2025',
      steps: [
        '1. Sử dụng Giấm trắng: Giấm trắng là chất tẩy rửa tự nhiên tuyệt vời. Pha giấm với nước ấm theo tỉ lệ 1:1, dùng khăn mềm thấm và lau nhẹ lên vết bẩn.',
        '2. Baking Soda hút ẩm & khử mùi: Rắc một lớp baking soda lên vết bẩn ướt, để khoảng 15-20 phút cho bột hút hết ẩm và mùi hôi, sau đó dùng máy hút bụi hút sạch.',
        '3. Dùng khăn microfiber ẩm: Sau khi xử lý, lau lại toàn bộ khu vực bằng khăn microfiber ẩm để làm đều bề mặt và tránh vệt nước.',
      ],
      relatedArticles: [
        RelatedArticle(
          highlight: 'Tip 1',
          title: 'Cách khử mùi hôi thú cưng trong nhà',
        ),
        RelatedArticle(
          highlight: 'Tip 2',
          title: 'Bí quyết đánh bóng lò nướng sau 5 phút',
        ),
      ],
    ),
    FamilyTip(
      heroTitle: 'Tidy Kitchen',
      category: 'Sắp xếp',
      title: '7 mẹo sắp xếp tủ bếp gọn gàng',
      summary:
          'Tủ bếp là nơi dễ bừa bộn nhất trong nhà. Với một vài mẹo nhỏ, bạn có thể tối ưu không gian, tìm đồ nhanh và giữ mọi thứ sạch sẽ hơn.',
      readTime: '7 phút đọc',
      date: '12 Th9, 2025',
      steps: [
        '1. Phân loại theo tần suất sử dụng: Đồ dùng hằng ngày luôn ở tầng mắt, đồ dùng đặc biệt để lên cao.',
        '2. Dùng khay trong suốt: Khay acrylic giúp bạn nhìn rõ nội dung, tránh quên thực phẩm.',
        '3. Gắn nhãn rõ ràng: Dùng label đơn giản cho từng ngăn để mọi thành viên đều biết chỗ để đồ.',
      ],
      relatedArticles: [
        RelatedArticle(
          highlight: 'Tip 3',
          title: 'Checklist dọn bếp theo tuần',
        ),
        RelatedArticle(
          highlight: 'Tip 4',
          title: 'Mẹo sắp xếp tủ lạnh thông minh',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const AppHeader(
          title: 'Mẹo vặt gia đình',
        ),
        body: Column(
          children: [
            // Category navigation tabs
            _buildCategoryTabs(),
            // Content list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _tips.length,
                itemBuilder: (context, index) {
                  final tip = _tips[index];
                  return _buildTipCard(tip);
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: const AppBottomNavigationBar(
          currentIndex: 0,
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedCategoryIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategoryIndex = index;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFB23D0A)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  _categories[index],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : Colors.black54,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTipCard(FamilyTip tip) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FamilyTipDetailScreen(tip: tip),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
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
            // Top section with image placeholder
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: const Color(0xFF5D4037),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Center(
                child: Text(
                  tip.heroTitle,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFFFF8E1).withOpacity(0.85),
                  ),
                ),
              ),
            ),
            // Bottom section with content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tip.category,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFB23D0A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tip.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tip.summary,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bởi House Service Experts',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black38,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.bookmark_border,
                          color: Colors.grey,
                          size: 24,
                        ),
                        onPressed: () {
                          // Handle bookmark
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

