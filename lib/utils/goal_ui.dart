import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const Color kGoalBg = Color(0xFFF7FFF5);
const Color kGoalPrimary = Color(0xFF318B16);
const Color kGoalDark = Color(0xFF184A09);
const Color kGoalLight = Color(0xFFD3FFC5);
const Color kGoalSaving = Color(0xFF65B94B);
const Color kGoalGrey = Color(0xFF8B9A86);
const Color kGoalBar = Color(0xFF70D94F);
const Color kGoalBarBg = Color(0xFFE5F0E0);

final NumberFormat _rp = NumberFormat.decimalPattern('id_ID');
String goalRp(num v) => 'Rp ${_rp.format(v)}';

BoxDecoration goalCardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: const [
        BoxShadow(color: Color(0x18000000), blurRadius: 5, offset: Offset(0, 3)),
      ],
    );

class GoalIconOption {
  final String key;
  final String label;
  final IconData icon;
  const GoalIconOption(this.key, this.label, this.icon);
}

const Map<String, List<GoalIconOption>> goalIconCategories = {
  'Lifestyle & Shopping': [
    GoalIconOption('house', 'House', Icons.home_rounded),
    GoalIconOption('mobile', 'Mobile', Icons.smartphone_rounded),
    GoalIconOption('laptop', 'Laptop', Icons.laptop_rounded),
    GoalIconOption('shopping', 'Shopping', Icons.shopping_bag_rounded),
    GoalIconOption('clothes', 'Clothes', Icons.checkroom_rounded),
    GoalIconOption('jewelry', 'Jewelry', Icons.diamond_rounded),
  ],
  'Travel & Entertainment': [
    GoalIconOption('travel', 'Travel', Icons.flight_rounded),
    GoalIconOption('car', 'Car', Icons.directions_car_rounded),
    GoalIconOption('camera', 'Camera', Icons.photo_camera_rounded),
    GoalIconOption('bicycle', 'Bicycle', Icons.pedal_bike_rounded),
    GoalIconOption('gaming', 'Gaming', Icons.sports_esports_rounded),
    GoalIconOption('concert', 'Concert', Icons.confirmation_number_rounded),
  ],
  'Education & Future': [
    GoalIconOption('education', 'Education', Icons.school_rounded),
    GoalIconOption('books', 'Books', Icons.menu_book_rounded),
    GoalIconOption('career', 'Career', Icons.work_rounded),
    GoalIconOption('saving', 'Saving', Icons.savings_rounded),
    GoalIconOption('emergency', 'Emergency', Icons.warning_amber_rounded),
    GoalIconOption('gift', 'Gift', Icons.card_giftcard_rounded),
  ],
};

IconData goalIconFor(String key) {
  for (final list in goalIconCategories.values) {
    for (final o in list) {
      if (o.key == key) return o.icon;
    }
  }
  return Icons.savings_rounded;
}

/// Small rounded green box with the goal icon (used in list, home, detail).
class GoalIconBox extends StatelessWidget {
  final String iconKey;
  final double size;
  const GoalIconBox({super.key, required this.iconKey, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: kGoalLight,
        borderRadius: BorderRadius.circular(size / 4),
      ),
      child: Icon(goalIconFor(iconKey), color: kGoalPrimary, size: size * 0.64),
    );
  }
}

class GoalProgressBar extends StatelessWidget {
  final double value;
  final double height;
  const GoalProgressBar({super.key, required this.value, this.height = 5});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LinearProgressIndicator(
        value: value,
        minHeight: height,
        backgroundColor: kGoalBarBg,
        color: kGoalBar,
      ),
    );
  }
}
